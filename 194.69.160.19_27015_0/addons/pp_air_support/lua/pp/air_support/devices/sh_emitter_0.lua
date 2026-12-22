-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/devices/sh_emitter.lua
local D = PPTabletDevices or include("pp/air_support/devices/sh_devices.lua") or PPTabletDevices
local M = include("pp/air_support/devices/sh_multidevice.lua")
local RANGE = 160
local PATIENT_LIMIT = 8
local SCAN_LIMIT = 56
local ACTIVE_STEP, IDLE_STEP = 0.25, 0.5
local DISCOVERY_STEP, LIFETIME = 1, 15 * 60
local ARM_DELAY, OPEN_TIME, HEAL_DELAY = 0.5, 1, 1
local RAMP_TIME = 2
local PCF = "particles/healingemitter_beam.pcf"
local MEDICAL_BEAM = "medicgun_beam_blue"
local HOSTILE_BEAM = "medicgun_beam_red"
local AMBER = Color(255, 186, 67, 230)
local EXTENT = Vector(RANGE, RANGE, RANGE)
local CONFIG = {
	medical = {name = "Émetteur médical", minimum = 5, maximum = 10},
	kevlar = {name = "Émetteur de kevlar", minimum = 4, maximum = 8},
}
local slots, lookup, assign = {}, {}, {}
for index = 1, PATIENT_LIMIT do
	slots[index] = "GadgetPatient" .. index
	lookup[index] = "Get" .. slots[index]
	assign[index] = "Set" .. slots[index]
end

local function camp(ply)
	local f = PPAirSupport and PPAirSupport.GetSupportCamp
	return f and f(ply)
end

local function identity(ply)
	local read = PPAirSupport and PPAirSupport.GetCharacterInfo
	local info = read and read(ply)
	local id = tonumber(info and info.id)
	if id and id > 0 then return id end
	if Aden_DC and Aden_DC.GetCharacterUniqueID then return Aden_DC:GetCharacterUniqueID(ply) end
	return ply:GetNWInt("PPChar_CharacterID", 0)
end

local function npcAllied(npc, owner, ownerCamp)
	local tagged = npc:GetNWString("PPOutpost_Camp", "")
	if tagged ~= "" and tagged ~= ownerCamp then return false end

	local method = npc.IsVJBaseSNPC and npc.CheckRelationship or npc.Disposition or npc.GetRelationship
	if not isfunction(method) then return tagged ~= "" and tagged == ownerCamp end
	local ok, result = pcall(method, npc, owner)
	if not ok then return false end
	if result == D_NU or result == D_FR or result == D_HT then return false end
	return result == D_LI or tagged ~= "" and tagged == ownerCamp
end

local function maximum(actor, armor)
	local vitals = PPGM and PPGM.Vitals
	if armor then
		return vitals and vitals.CurrentMaximumArmor and vitals.CurrentMaximumArmor(actor) or actor:GetMaxArmor()
	elseif actor:IsPlayer() and vitals and vitals.CurrentMaximumHealth then
		return vitals.CurrentMaximumHealth(actor)
	end
	return actor:GetMaxHealth()
end

local havePCF = file.Exists(PCF, "GAME")
if CLIENT and havePCF and not M.EmitterPCFLoaded then
	game.AddParticles(PCF)
	PrecacheParticleSystem(MEDICAL_BEAM)
	PrecacheParticleSystem(HOSTILE_BEAM)
	M.EmitterPCFLoaded = true
end

return function(ent, kind)
	local cfg = assert(CONFIG[kind], "type d'émetteur inconnu")
	local armor = kind == "kevlar"
	D.FixedDefinition(ent, cfg.name)
	ent.Model = M.Model.emitter
	ent.PPLVSLiveries = true
	ent.RenderGroup = RENDERGROUP_BOTH

	function ent.CanPPPrint()
		if not M.ModelMounted(M.Model.emitter) then return M.Printable(M.Model.emitter) end
		if not armor and not file.Exists(PCF, "GAME") then
			return false, "Effet THE FINALS de l'émetteur médical non monté."
		end

		return true
	end

	function ent:SetupDataTables()
		self:NetworkVar("Bool", 0, "Pulsing")
		self:NetworkVar("Bool", 1, "GadgetOpen")
		self:NetworkVar("Float", 0, "GadgetOpenedAt")
		self:NetworkVar("String", 0, "GadgetCamp")
		for i, name in ipairs(slots) do self:NetworkVar("Entity", i - 1, name) end
	end

	if CLIENT then
		local beam = Material("sprites/physbeam")
		local glow = Material("sprites/light_glow02_add")

		function ent:Initialize()
			self.PPGadgetBeams = {}
			self:SetRenderBounds(Vector(-185, -185, -185), Vector(185, 185, 185))
		end

		function ent:Draw()
			local model = self:GetModel()
			if model == M.Model.emitter and self.PPEmitterSequenceModel ~= model then
				self.PPEmitterSequences = {
					open = self:LookupSequence("open"),
					close = self:LookupSequence("close"),
					idle = self:LookupSequence("idle"),
					idleOpen = self:LookupSequence("idle_open"),
				}
				self.PPEmitterSequenceModel = model
			end
			local seq = self.PPEmitterSequences
			if seq then
				local isOpen = self:GetGadgetOpen()
				local now = math.max(0, CurTime() - self:GetGadgetOpenedAt())
				local playing = now < OPEN_TIME
				local index = playing and (isOpen and seq.open or seq.close) or (isOpen and seq.idleOpen or seq.idle)
				if index and index >= 0 then
					self:SetSequence(index)
					self:SetPlaybackRate(0)
					local dur = self:SequenceDuration(index)
					self:SetCycle(playing and math.min(0.999, now / OPEN_TIME)
						or (dur > 0 and ((now - OPEN_TIME) / dur) % 1 or 0))
					self:InvalidateBoneCache()
				end
			end
			self:DrawModel()
		end

		local function stopBeam(self, actor)
			local beamInfo = self.PPGadgetBeams[actor]
			local system = beamInfo and beamInfo.system
			if system and system:IsValid() then system:StopEmission(false, true) end
			self.PPGadgetBeams[actor] = nil
		end

		function ent:Think()
			if armor or not self.PPGadgetBeams or not havePCF then return end
			local seen, center = {}, self:WorldSpaceCenter()
			if self:GetPulsing() then
				local viewer = LocalPlayer()
				local side = IsValid(viewer) and camp(viewer)
				local owner = self:GetGadgetCamp()
				local particle = side and owner ~= "" and side ~= owner and HOSTILE_BEAM or MEDICAL_BEAM
				for _, get in ipairs(lookup) do
					local patient = self[get](self)
					if IsValid(patient) then
						seen[patient] = true
						local prev = self.PPGadgetBeams[patient]
						local system = prev and prev.system
						if not system or not system:IsValid() or prev.color ~= particle then
							if prev then stopBeam(self, patient) end
							system = CreateParticleSystemNoEntity(particle, center)
							if system then self.PPGadgetBeams[patient] = {color = particle, system = system} end
						end
						if system and system:IsValid() then
							system:SetControlPoint(0, center)
							system:SetControlPoint(1, patient:WorldSpaceCenter())
						end
					end
				end
			end
			for actor in pairs(self.PPGadgetBeams) do if not seen[actor] then stopBeam(self, actor) end end
			self:SetNextClientThink(CurTime() + 0.04)
			return true
		end

		function ent:DrawTranslucent()
			if not armor or not self:GetPulsing() then return end
			local center = self:WorldSpaceCenter()
			render.SetMaterial(glow)
			render.DrawSprite(center, 23, 23, AMBER)
			render.SetMaterial(beam)
			for _, get in ipairs(lookup) do
				local patient = self[get](self)
				if IsValid(patient) then render.DrawBeam(center, patient:WorldSpaceCenter(), 5, 0, 1, AMBER) end
			end
		end

		function ent:OnRemove()
			for patient in pairs(self.PPGadgetBeams or {}) do stopBeam(self, patient) end
		end
		return
	end

	function ent:Initialize()
		if not self.CanPPPrint() then self:Remove() return end
		if not D.InitFixed(self, M.Model.emitter, 11.4, armor and 100 or 500) or not D.Track(self) then return end
		local now = CurTime()
		self.PPEmitterArmAt = now + ARM_DELAY
		self.PPExpireAt = armor and math.huge or now + LIFETIME
		self:SetGadgetOpenedAt(now - OPEN_TIME)
		self.PPEmitterCamp = camp(self:GetCreator())
		self:SetGadgetCamp(self.PPEmitterCamp or "")
		self.PPEmitterCharacter = identity(self:GetCreator())
		self.PPPartialCare = setmetatable({}, {__mode = "k"})
		self.PPEmitterPatients = {}
		timer.Simple(LIFETIME, function()
			if IsValid(self) and CurTime() >= self.PPExpireAt then self:Remove() end
		end)
		M.PlayAt(self:WorldSpaceCenter(), "deploy", 72)
		M.PlayAt(self:WorldSpaceCenter(), "arriving", 66)
		self:NextThink(self.PPEmitterArmAt)
	end

	local function canHelp(self, owner, actor, center)
		if not IsValid(actor) or actor == self or actor:Health() <= 0 then return end
		local relations = PPGM and PPGM.TargetClassification
		if actor:IsPlayer() then
			if not D.IsAvailablePlayer(actor) then return end
			if actor ~= owner and (not self.PPEmitterCamp or camp(actor) ~= self.PPEmitterCamp
				or not relations or not isnumber(relations.STATUS_ALLY) or not isfunction(relations.GetTargetStatus)
				or relations.GetTargetStatus(actor, owner) ~= relations.STATUS_ALLY) then return end
		else
			if armor or (not actor:IsNPC() and not actor:IsNextBot()) then return end
			if not npcAllied(actor, owner, self.PPEmitterCamp) then return end
		end
		if not M.CanInteract(owner, actor) then return end
		local position = actor:WorldSpaceCenter()
		if center:DistToSqr(position) > RANGE * RANGE then return end
		local max = maximum(actor, armor)
		if not max or max <= 0 then return end
		local tr = util.TraceLine({start = center, endpos = position, filter = {self, actor}, mask = MASK_SOLID})
		if tr.Hit or tr.StartSolid then return end
		local value = armor and actor:Armor() or actor:Health()
		return {actor = actor, value = value, max = max, distance = center:DistToSqr(position)}
	end

	local function patients(self, owner, now)
		local center, list = self:WorldSpaceCenter(), {}
		if now < (self.PPNextPatientScan or 0) then
			-- Healing steps revalidate only the bounded nearby cache, never a world scan.
			for _, actor in ipairs(self.PPEmitterPatients) do
				local p = canHelp(self, owner, actor, center)
				if p then list[#list + 1] = p end
			end
			return list
		end
		self.PPNextPatientScan = now + DISCOVERY_STEP
		self.PPEmitterPatients = {}
		local options = ents.FindInBox(center - EXTENT, center + EXTENT)
		local size = #options
		if size == 0 then return list end
		local cursor = (self.PPEmitterCursor or 0) % size
		for _ = 1, math.min(size, SCAN_LIMIT) do
			cursor = cursor % size + 1
			local p = canHelp(self, owner, options[cursor], center)
			if p then list[#list + 1] = p end
		end
		self.PPEmitterCursor = cursor
		table.sort(list, function(a, b)
			local aNeed, bNeed = a.value < a.max, b.value < b.max
			if aNeed ~= bNeed then return aNeed end
			return a.distance < b.distance
		end)
		for i = 1, math.min(PATIENT_LIMIT, #list) do self.PPEmitterPatients[i] = list[i].actor end
		return list
	end

	local function changeOpen(self, opening, now)
		if opening == self:GetGadgetOpen() then return end
		local progress = now - self:GetGadgetOpenedAt()
		self:SetGadgetOpenedAt(now - math.max(0, OPEN_TIME - progress))
		self:SetGadgetOpen(opening)
		M.PlayAt(self:WorldSpaceCenter(), opening and "healOpen" or "healClose", 70)
	end

	local function stopLoops(self)
		if self.PPHealHum then self.PPHealHum:Stop() self.PPHealHum = nil end
		if self.PPHealBeam then self.PPHealBeam:Stop() self.PPHealBeam = nil end
	end

	local function setPulsing(self, active, now)
		if self:GetPulsing() == active then return end
		self:SetPulsing(active)
		if not active then stopLoops(self) return end
		self.PPHealRampStart = now
		M.PlayAt(self:WorldSpaceCenter(), "healStart", 70)
		self.PPHealHum = M.PlayLoop(self, "healHum", 0.43)
		self.PPHealBeam = M.PlayLoop(self, "healLoop", 0.48)
	end

	local gate = armor and "PPTabletNextKevlar" or "PPTabletNextMedical"
	local function runPulse(self, candidate, now)
		local actor, current, max = candidate.actor, candidate.value, candidate.max
		if current >= max then self.PPPartialCare[actor] = nil return end
		if (actor[gate] or 0) > now then return end
		local progress = math.Clamp((now - self.PPHealRampStart) / RAMP_TIME, 0, 1)
		local rate = cfg.minimum + (cfg.maximum - cfg.minimum) * progress
		local pending = (self.PPPartialCare[actor] or 0) + rate * ACTIVE_STEP
		local whole = math.floor(pending)
		self.PPPartialCare[actor] = pending - whole
		actor[gate] = now + ACTIVE_STEP - 0.01
		if whole == 0 then return end
		if armor then
			if self.PPTabletUsed then self:PPTabletUsed() end
			actor:SetArmor(math.min(max, current + whole))
		else actor:SetHealth(math.min(max, current + whole)) end
	end

	function ent:PPOnEMPStart()
		local now = CurTime()
		setPulsing(self, false, now)
		changeOpen(self, false, now)
		for i = 1, PATIENT_LIMIT do self[assign[i]](self, NULL) end
	end

	function ent:Think()
		local owner = self:GetCreator()
		local now = CurTime()
		if now >= self.PPExpireAt or not IsValid(owner) or not owner:IsPlayer() or owner.MRSCharacterDataLoading
			or camp(owner) ~= self.PPEmitterCamp or identity(owner) ~= self.PPEmitterCharacter then
			self:Remove()
			return
		end
		if PPGM.EMP.Active(self) then
			self:NextThink(math.min(PPGM.EMP.Until(self), self.PPExpireAt))
			return true
		end
		if now < self.PPEmitterArmAt then self:NextThink(self.PPEmitterArmAt) return true end
		local list = patients(self, owner, now)
		local opening = #list > 0
		changeOpen(self, opening, now)
		local active = opening and now >= self:GetGadgetOpenedAt() + OPEN_TIME + HEAL_DELAY
		setPulsing(self, active, now)
		for i = 1, PATIENT_LIMIT do
			local candidate = active and list[i]
			local actor = candidate and candidate.actor or NULL
			if self[lookup[i]](self) ~= actor then self[assign[i]](self, actor) end
			if candidate then runPulse(self, candidate, now) end
		end
		self:NextThink(math.min(self.PPExpireAt, now + (opening and ACTIVE_STEP or IDLE_STEP)))
		return true
	end

	ent.OnTakeDamage = D.DamageFixed

	ent.OnRemove = stopLoops
end

