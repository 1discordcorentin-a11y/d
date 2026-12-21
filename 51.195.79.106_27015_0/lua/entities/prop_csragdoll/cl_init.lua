-- oink.industries
-- lua source: lua/entities/prop_csragdoll/cl_init.lua
include("shared.lua")
--local ENT = ents.FindByClass("prop_csragdoll")[1]
--local ENT = scripted_ents.GetStored("prop_csragdoll").t

local col_red = Color(255,0,0)

local function OnDrawRagdoll(self)
	render.SetColorModulation(1, 1, 1)
	render.SetBlend(1)

	self:DrawModel()

	if IsValid(self.player) and not (self.player == LocalPlayer() and LocalPlayer():IsValid() and LocalPlayer():Health() <= 0) then
		nxshop.drawHat(self,nil,true)
	end
end

-- somehow even if its :GetRagdoll == true, it still uses :GetPlayerColor instead
-- but I decided to keep this thing for sake
local function GetRagdollOwner(self) -- matproxy uses this
	return self.player
end

local col_error = Vector(255,0,255)
local function GetPlayerColor(self) -- matproxy uses this
	--return col_error
	return IsValid(self.governor) and self.governor:GetPlayerColor() or col_error
end

function ENT:Initialize()
	self:SpawnRagdoll()
	self:EnableCustomCollisions(true)
end

local bodyBagModel = "models/nxserv/bodybag/bodybag.mdl"

local function getBodyPose(body, name)
	local bone = body:LookupBone(name)
	if not bone then return end
	local id = body:TranslateBoneToPhysBone(bone)
	if id >= 0 and body:TranslatePhysBoneToBone(id) == bone then
		local part = body:GetPhysicsObjectNum(id)
		if IsValid(part) then return part:GetPos(), part:GetAngles() end
	end

	local matrix = body:GetBoneMatrix(bone)
	if matrix then return matrix:GetTranslation(), matrix:GetAngles() end
end

function ENT:SpawnRagdoll(previous)
	self.correctingRagdoll = false
	self.heldRagdollPos = nil
	self.heldRagdollTarget = nil
	local model = self:GetRagdollModel()
	local ragdoll = ClientsideRagdoll(model ~= "" and model or self.default_model)
	if not IsValid(ragdoll) then return end
	self.spawnedRagdollModel = model
	self.ragdoll = ragdoll
	--ragdoll:SetNWEntity("death_ragdoll", self:GetNWEntity("death_ragdoll"))

	--self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	-- TODO: Is it possible to make it collide with other nonstatic stuff ?

	ragdoll:SetNoDraw(false)
	ragdoll:DrawShadow(true)
	--ragdoll:PhysicsInit(SOLID_VPHYSICS)

	ragdoll.GetRagdollOwner = GetRagdollOwner
	ragdoll.GetPlayerColor = GetPlayerColor


	local isBag = model == bodyBagModel
	local pl = not isBag and self:GetPlayer()
	ragdoll.player = pl
	ragdoll.governor = self

	if IsValid(pl) then -- pl can be nil, idk why
		ragdoll:SetSkin(pl:GetSkin())

		for id in pairs(pl:GetMaterials()) do
			ragdoll:SetSubMaterial(id - 1, pl:GetSubMaterial(id - 1))
		end

		for n = 0, pl:GetNumBodyGroups() do
			ragdoll:SetBodygroup(n, pl:GetBodygroup(n))
		end

		if nxshop then -- clone hats
			ragdoll.RenderOverride = OnDrawRagdoll
			for slot in pairs(nxshop.WearSlots) do
				local slotname = "nx_wear_"..slot
				ragdoll:SetNWString(slotname, pl:GetNWString(slotname))
			end
		end
	end


	local phys = ragdoll:GetPhysicsObject()
	if phys:IsValid() then
		local ppos = phys:GetPos()
		local pang = phys:GetAngles()
		local anchorPos, anchorAng = self:GetPos(), self:GetAngles()
		local useBodyOrigin = self:GetUseBodyOrigin()
		local poseOffset
		if useBodyOrigin and IsValid(pl) then
			local root = pl:LookupBone(ragdoll:GetBoneName(ragdoll:TranslatePhysBoneToBone(0)))
			if root then poseOffset = anchorPos - pl:GetBonePosition(root) end
		end
		if isBag then
			-- A newly transmitted bag has no local corpse pose. Lay its upright bind on its back.
			local _, flat = LocalToWorld(vector_origin, pang, vector_origin, Angle(-90, anchorAng.y, 0))
			anchorAng = flat
			if IsValid(previous) then
				previous:SetupBones()
				local pos, ang = getBodyPose(previous, ragdoll:GetBoneName(ragdoll:TranslatePhysBoneToBone(0)))
				if pos then anchorPos, anchorAng = pos, ang end
			end
		end
		for i = 0, ragdoll:GetPhysicsObjectCount() - 1 do
			local p = ragdoll:GetPhysicsObjectNum(i)

			local pos, ang

			if isBag and IsValid(previous) then
				pos, ang = getBodyPose(previous, ragdoll:GetBoneName(ragdoll:TranslatePhysBoneToBone(i)))
			elseif IsValid(pl) and CurTime() - self:GetCreationTime() < 5 and (not useBodyOrigin or poseOffset) then
				local bone = ragdoll:TranslatePhysBoneToBone(i)
				if bone and useBodyOrigin then bone = pl:LookupBone(ragdoll:GetBoneName(bone)) end
				if bone then
					pos, ang = pl:GetBonePosition(bone)
					if pos and poseOffset then pos = pos + poseOffset end
				end
			end

			if not pos then
				local lpos, lang = WorldToLocal(p:GetPos(), p:GetAngles(), ppos, pang)
				pos, ang = LocalToWorld(lpos, lang, anchorPos, anchorAng)
			end

			p:SetPos(pos)
			p:SetAngles(ang)
			p:Wake()
			p:EnableMotion(true)
			p:EnableGravity(p ~= phys) -- main part should not fall
			--debugoverlay.Line(pos, pos + ang:Forward()*8, 10, color_white, true)
		end
	end
	--debugoverlay.Line(self:GetPos(), self:GetPos() + self:GetAngles():Forward()*8, 10, col_red, true)
end

local lasttrace = {} -- I dont want GC madness
local col_hit = Color(64, 230, 32, 0.1)
local col_miss = Color(200, 32, 32, 0.1)
function ENT:TestCollision(startpos, dir, ishull, hull)
	--print(startpos)

	--[[debugoverlay.Cross(startpos,2)
	debugoverlay.Line(startpos,startpos+dir)]]
	local frac = 1
	local hitnorm = dir:GetNormalized()

	if ishull then
	-- We extend it by hull size to atleast look like its reachable
		dir = dir:GetNormalized() * hull
	end
	local hitpos = startpos + dir

	local ragdoll = self.ragdoll
	if ragdoll and ragdoll:IsValid() then
		--print("testing ragdoll")
		for i = 0, ragdoll:GetPhysicsObjectCount() - 1 do
			local p = ragdoll:GetPhysicsObjectNum(i)
			local abmin, abmax = p:GetAABB()
			local newhitpos, newhitnorm, newfrac = util.IntersectRayWithOBB(startpos, dir, p:GetPos(), p:GetAngles(), abmin, abmax) -- thx god it can
			--print(newhitpos, newhitnorm, newfrac)
			if newhitpos then -- we hit something
				--debugoverlay.Cross(p:GetPos(),3,0.1,col_white,true)

				if newfrac < frac then -- we're searching for the closest hit point
					frac = newfrac
					hitnorm = newhitnorm
					hitpos = newhitpos
				end
			end
			--debugoverlay.BoxAngles(p:GetPos(), abmin, abmax, p:GetAngles(), 0.1, newhitpos and col_hit or col_miss)
		end
	end
	lasttrace.HitPos = hitpos
	lasttrace.Fraction = frac
	lasttrace.Normal = hitnorm
	return lasttrace
end

function ENT:Think()
	self:EnableCustomCollisions(true)
	local ragdoll = self.ragdoll
	if IsValid(ragdoll) and self.spawnedRagdollModel ~= self:GetRagdollModel() then
		self:SpawnRagdoll(ragdoll)
		if self.ragdoll ~= ragdoll then ragdoll:Remove() end
		return
	end
	if ragdoll and ragdoll:IsValid() then
		local burning = self:GetNWBool("nxBodyBurning", false)
		if burning and not IsValid(ragdoll.bodyFire) then
			ragdoll.bodyFire = CreateParticleSystem(ragdoll, "env_fire_tiny", PATTACH_ABSORIGIN_FOLLOW, 0)
		elseif not burning and IsValid(ragdoll.bodyFire) then
			ragdoll.bodyFire:StopEmission(false, true)
			ragdoll.bodyFire = nil
		end

		-- Replicate the ragdoll bounds for clientside collision.
		local rbmin, rbmax = ragdoll:GetCollisionBounds()
		local rborigin = ragdoll:GetPos()
		self:SetCollisionBoundsWS(rborigin + rbmin, rborigin + rbmax)

		local phys = ragdoll:GetPhysicsObjectNum(0)
		if IsValid(phys) then
			local held = self:GetHeld()

			if not held then
				self.heldRagdollPos, self.heldRagdollTarget = nil, nil
			end

			local motionEnabled = self:GetFrozen() and not held -- Frozen historically means the proxy can move.

			if phys:IsMotionEnabled() ~= motionEnabled then
				phys:EnableMotion(motionEnabled)

				if motionEnabled then
					-- Enabling pelvis motion does not wake a ragdoll that slept while held.
					for physId = 0, ragdoll:GetPhysicsObjectCount() - 1 do
						local part = ragdoll:GetPhysicsObjectNum(physId)
						if IsValid(part) then part:Wake() end
					end
				end
			end

			local targetPos = self:GetPos()
			-- Filter lag must not be mistaken for a teleport of the held server proxy.
			local targetJumped = not self.heldRagdollTarget
				or (targetPos - self.heldRagdollTarget):Length() > self.teleport_range
			if held then self.heldRagdollTarget = targetPos end

			local offset = targetPos - phys:GetPos()
			local dist = offset:Length()

			if dist > self.teleport_range and (not held or targetJumped) then
				self.heldRagdollPos = held and targetPos or nil
				-- Translate the whole pose without stretching its joints or resetting its rotation.
				for physId = 0, ragdoll:GetPhysicsObjectCount() - 1 do
					local part = ragdoll:GetPhysicsObjectNum(physId)
					if IsValid(part) then part:SetPos(part:GetPos() + offset) end
				end
			elseif held then
				-- Anchor the held pelvis; gravity on the limbs must not repeatedly trigger catch-up kicks.
				local frameTime = FrameTime()
				local anchorPos = self.heldRagdollPos or phys:GetPos()
				local anchorOffset = targetPos - anchorPos

				if anchorOffset:Length() > .01 and frameTime > 0 then
					-- Keep filter state separate: physics positions may not update on every render frame.
					anchorOffset:Mul(1 - math.exp(-math.min(frameTime, .1) / .025))
					anchorPos = anchorPos + anchorOffset
				end

				self.heldRagdollPos = anchorPos

				if (anchorPos - phys:GetPos()):Length() > .01 and frameTime > 0 then
					phys:Wake()
					phys:SetPos(anchorPos)
				end

				self.correctingRagdoll = false
			elseif dist > self.push_range then
				-- Use bounded positional correction, not frame-derived velocity or impulses to every limb.
				offset:Mul(math.min(dist * 16, 1200) / dist)
				phys:SetVelocity(offset)
				self.correctingRagdoll = true
			elseif self.correctingRagdoll then
				-- Brake once on arrival instead of coasting through the free zone and correcting back.
				phys:SetVelocity(Vector())
				self.correctingRagdoll = false
			end
		end
	else
		self:SpawnRagdoll()
	end
end

function ENT:OnRemove()
	if self.ragdoll then
		self.ragdoll:Remove()
	end
end

