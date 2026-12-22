-- oink.industries
-- lua source: addons/pp_events/lua/entities/pp_minievent_vj_seat/shared.lua
ENT.Base = "base_gmodentity"
ENT.Type = "anim"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.PrintName = "Siège du mini-événement"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = false

ENT.FadeTime = .14
ENT.FallbackModel = "models/humans/group01/male_07.mdl"

local WEAPON_CLASS_NETVAR = "PPMiniEventNPCWeaponClass"
local RIGHT_HAND_BONE = "ValveBiped.Bip01_R_Hand"

-- On each spawn clip, the hands reach the final holding pose at a different frame.
local SEAT_DATA = {
	[1] = {
		Model = "models/marv/infil/heli/guy01.mdl",
		EndTime = 12.65,
		ExitPos = Vector(112.3, -73.6, -10),
		WeaponCycle = 356 / 450,
		NeckStart = 326 / 450,
		NeckEnd = 343 / 450,
		HeadLevelStart = 340 / 450,
		HeadLevelEnd = 360 / 450,
	},
	[2] = {
		Model = "models/marv/infil/heli/guy02.mdl",
		EndTime = 14.2,
		ExitPos = Vector(66.85, -115.5, -10),
		WeaponCycle = 403 / 450,
		NeckStart = 333 / 450,
		NeckEnd = 349 / 450,
		HeadLevelStart = 361 / 450,
		HeadLevelEnd = 373 / 450,
	},
	[3] = {
		Model = "models/marv/infil/heli/guy03.mdl",
		EndTime = 14.98,
		ExitPos = Vector(73.1, -40.8, -10),
		WeaponCycle = 435 / 450,
		NeckStart = 405 / 450,
		NeckEnd = 421 / 450,
		HeadLevelStart = 410 / 450,
		HeadLevelEnd = 423 / 450,
	},
}

local function deploymentWeapon(seat, npcClass)
	local loadout = seat.PPDeploymentLoadout
	if loadout and loadout.npcClass == npcClass then return loadout.weapon end

	local resolve = PPMiniEvents and PPMiniEvents.GetDefaultNPCWeapon
	if not resolve or npcClass == "" then return end
	local weapon = resolve(npcClass)
	seat.PPDeploymentLoadout = {npcClass = npcClass, weapon = weapon}

	return weapon
end

function ENT:UpdateTransmitState()

    return TRANSMIT_ALWAYS
end

function ENT:GetSeatData()
    return SEAT_DATA[self:GetNWInt("SeatIndex", 1)] or SEAT_DATA[1]
end

function ENT:Initialize()
    local seat = self:GetSeatData()
    if SERVER then
        self:SetModel(seat.Model)
        local className = self:GetNWString("PPMiniEventNPCClass", "")
        local definition = PPMiniEvents and PPMiniEvents.GetNPCDefinition and PPMiniEvents.GetNPCDefinition(className) or nil
        local model = definition and definition.Model or self.FallbackModel
        if self:GetNWString("PPMiniEventNPCModel", "") == "" then
            self:SetNWString("PPMiniEventNPCModel", tostring(model or self.FallbackModel))
        end
		-- Share the one existing loadout choice with the visual stand-in.
		local weaponClass = deploymentWeapon(self, className)
		if isstring(weaponClass) and weaponClass ~= "" then self:SetNWString(WEAPON_CLASS_NETVAR, weaponClass) end
    else

        self:SetRenderBounds(Vector(-12000, -12000, -4096), Vector(12000, 12000, 4096))
    end

    self.EndTime = seat.EndTime
    self:UseClientSideAnimation()
    self:ResetSequence(self:LookupSequence("spawn"))
    if CLIENT then self:SetPlaybackRate(0) return end

    local parent = self:GetParent()
    local elapsed = IsValid(parent) and parent.PPFlightTime and parent:PPFlightTime() or 0
    timer.Simple(math.max(0, self.EndTime - elapsed), function()
        if IsValid(self) then self:FinishDeployment() end
    end)
end

function ENT:FinishDeployment()
    if CLIENT then return end
    if self.PPDeploymentFinished then return end

    local seat = self:GetSeatData()
    local className = self:GetNWString("PPMiniEventNPCClass", "")
    local definition = PPMiniEvents and PPMiniEvents.GetNPCDefinition and PPMiniEvents.GetNPCDefinition(className) or nil
	local weapon = deploymentWeapon(self, className)
    local desired=self:LocalToWorld(seat.ExitPos)
    local safe=PPMiniEvents and PPMiniEvents.FindNPCDropSpot(desired,nil,self:GetParent())
    if not safe then

        ErrorNoHalt("[PP Mini Events] Pas de volume libre pour le débarquement.\n")
        self.PPDeploymentFinished=true self:Remove() return
    end
    self.PPDeploymentFinished=true
    local npc = ents.Create(className)

    if IsValid(npc) then
        npc.PPAppearance = self.PPDeploymentAppearance
        if weapon and weapon ~= "" then npc:SetKeyValue("additionalequipment", weapon) end
        npc:SetPos(safe)
        npc:SetAngles(self:GetAngles() + Angle(0, 180, 0))
        local parent = self:GetParent()
        local camp = IsValid(parent) and parent.PPReinforcementCamp
		local recon = IsValid(parent) and parent.PPReconCamp
		if camp or recon then
			-- Une unité de scan garde la durée de vie et le suivi du mini-événement.
			-- Elle ne devient pas un défenseur pouvant capturer un avant-poste.
			npc.PPReinforcementCamp = camp
			npc.PPReconCamp = recon
			npc:SetNWString("PPOutpost_Camp", camp or recon)
		end
        npc:Spawn()
        npc:Activate()

        local actual=PPMiniEvents.FindNPCDropSpot(safe,npc,parent)
        if not actual then npc:Remove() self:Remove() return end
        npc:SetPos(actual) npc:DropToFloor()

        if not camp and not recon and PPMiniEvents.ApplyVisualProfile then
            local visual = {
                skin = self:GetNWInt("PPMiniEventNPCSkin", 0),
                bodygroups = util.JSONToTable(self:GetNWString("PPMiniEventNPCBodygroups", "{}")) or {}
            }
            PPMiniEvents.ApplyVisualProfile(npc, visual)
            timer.Simple(0, function()
                if IsValid(npc) then PPMiniEvents.ApplyVisualProfile(npc, visual) end
            end)
        end

        if weapon and weapon ~= "" and not IsValid(npc:GetActiveWeapon()) and isfunction(npc.Give) then
            pcall(npc.Give, npc, weapon)
        end
        if PPMiniEvents and PPMiniEvents.PrepareDeployedNPC then
            PPMiniEvents.PrepareDeployedNPC(npc, className, self:GetParent(), definition)
        end
    else
        ErrorNoHalt("[PP Mini Events] Classe VJ introuvable au déploiement : " .. tostring(className) .. "\n")
    end

    self:Remove()
end

-- Mesure avant la fusion des os. Les modèles FIM ont des segments cervicaux
-- plus longs que les trois modèles qui portent l’animation du rappel.
local function landingProportions(fake, model)
	local uniform = PPChar and PPChar.Uniform
	if not uniform or model ~= uniform.Male and model ~= uniform.Female then return end
	fake:SetupBones()
	local spine = fake:LookupBone("ValveBiped.Bip01_Spine4")
	local neck = fake:LookupBone("ValveBiped.Bip01_Neck1")
	local head = fake:LookupBone("ValveBiped.Bip01_Head1")
	if not spine or not neck or not head or fake:GetBoneParent(neck) ~= spine or fake:GetBoneParent(head) ~= neck then return end
	local a, b, c = fake:GetBoneMatrix(spine), fake:GetBoneMatrix(neck), fake:GetBoneMatrix(head)
	if not a or not b or not c then return end
	local origin = b:GetTranslation()
	local lower, upper = origin:Distance(a:GetTranslation()), origin:Distance(c:GetTranslation())
	if lower > 0 and upper > 0 then return {lower = lower, upper = upper} end
end

function ENT:EnsureFakeNPC()
    if SERVER or IsValid(self.FakeNPC) then return self.FakeNPC end
    local model = string.Trim(self:GetNWString("PPMiniEventNPCModel", ""))
    local rawBodygroups = self:GetNWString("PPMiniEventNPCBodygroups", "")
    if model == "" or rawBodygroups == "" then return nil end

    local fake = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)
    if not IsValid(fake) then return nil end
    fake:SetNoDraw(true)
	self.PPLandingProportions = landingProportions(fake, model)
    fake:SetParent(self)
    fake:AddEffects(EF_BONEMERGE)
	if self.PPLandingProportions then fake:InvalidateBoneCache() end
    fake:SetSkin(self:GetNWInt("PPMiniEventNPCSkin", 0))
    local bodygroups = util.JSONToTable(rawBodygroups, false, true) or {}
    local groups = {}
    for groupID, value in pairs(bodygroups) do
        groupID = tonumber(groupID)
        value = tonumber(value)
        if groupID and value then fake:SetBodygroup(groupID, value) groups[groupID + 1] = value end
    end
    local role = self:GetNWString("PPMiniEventNPCVisualRole", "")
    local appearance = PP_PNJ and PP_PNJ.Appearance
    if role ~= "" and appearance and appearance.Apply then
        fake.PPRole = role
        fake.PPAppearance = {role = role, variant = model:match("/goc_([bp][lmh])%.mdl$"), skin = fake:GetSkin(), groups = groups}
        pcall(appearance.Apply, fake)
    end
    self.FakeNPC = fake
    return fake
end

if CLIENT then
	local NECK = "ValveBiped.Bip01_Neck1"
	local HEAD = "ValveBiped.Bip01_Head1"

	local function smoothStep(cycle, first, last)
		local t = math.Clamp((cycle - first) / (last - first), 0, 1)
		return t * t * (3 - 2 * t)
	end

	-- L’axe local +X du cou porte la tête. Conserver son orientation monde
	-- et ramener les longueurs de la tenue progressivement à l’atterrissage.
	local landingAngle = 32
	local function supportLandingNeck(driver)
		local rig = driver.PPLandingRig
		if not rig or rig.lift == 0 or driver:GetModel() ~= rig.model then return end
		if driver:GetBoneName(rig.neck) ~= NECK or driver:GetBoneName(rig.head) ~= HEAD then return end
		local neck = driver:GetBoneMatrix(rig.neck)
		local head = driver:GetBoneMatrix(rig.head)
		if not neck or not head then return end

		local angle = neck:GetAngles()
		local pitch = math.NormalizeAngle(angle.p)
		local rest = driver.PPLandingProportions
		local spine = rest and rig.spine and driver:GetBoneMatrix(rig.spine)
		if pitch <= -rig.lift and not spine then return end
		local origin = neck:GetTranslation()
		local length = head:GetTranslation():Distance(origin)
		if length <= 0 then return end

		if spine then
			local axis = origin - spine:GetTranslation()
			local lower = axis:Length()
			if lower > 0 then
				local progress = rig.lift / landingAngle
				origin = origin + axis * (progress * (rest.lower - lower) / lower)
				length = Lerp(progress, length, rest.upper)
				neck:SetTranslation(origin)
			end
		end
		if pitch > -rig.lift then
			angle.p = -rig.lift
			neck:SetAngles(angle)
		end
		head:SetTranslation(origin + angle:Forward() * length)
		driver:SetBoneMatrix(rig.neck, neck)
		driver:SetBoneMatrix(rig.head, head)
	end

	local function levelLandingHead(driver, pose, cycle)
		local rig = driver.PPLandingRig
		if not rig then
			if cycle <= pose.NeckStart or driver:GetBoneCount() <= 0 then return end
			local neck, head = driver:LookupBone(NECK), driver:LookupBone(HEAD)
			if not neck or not head or driver:GetBoneParent(head) ~= neck then return end
			rig = {model = pose.Model, neck = neck, head = head, lift = 0, blend = 0}
			local spine = driver:LookupBone("ValveBiped.Bip01_Spine4")
			if spine and driver:GetBoneParent(neck) == spine then rig.spine = spine end
			driver.PPLandingRig = rig
			driver:AddCallback("BuildBonePositions", supportLandingNeck)
		end

		-- Match the ~32 degree neck elevation before the crouch. The gaze
		-- settles independently, especially on the second clip.
		rig.lift = landingAngle * smoothStep(cycle, pose.NeckStart, pose.NeckEnd)
		local blend = smoothStep(cycle, pose.HeadLevelStart, pose.HeadLevelEnd)
		if blend == rig.blend then return end
		rig.blend = blend
		driver:ManipulateBoneAngles(rig.head, Angle(0, -12 * blend, 0), false)
	end

	local WEAPON_RETRY_DELAY = 0.25
	local function removeWeaponVisual(seat)
		local visual = seat.PPDeploymentWeaponVisual
		if not visual then return end
		if IsValid(visual.model) then visual.model:Remove() end
		seat.PPDeploymentWeaponVisual = nil
	end

	local function resolveWeaponVisual(seat)
		local class = seat:GetNWString(WEAPON_CLASS_NETVAR, "")
		local visual = seat.PPDeploymentWeaponVisual
		if visual and visual.class ~= class then
			removeWeaponVisual(seat)
			visual = nil
		end
		if class == "" then return end
		if not visual then
			visual = {class = class, retryAt = 0}
			seat.PPDeploymentWeaponVisual = visual
		end
		if IsValid(visual.model) then return visual end

		local now = CurTime()
		if now < visual.retryAt then return end
		visual.retryAt = now + WEAPON_RETRY_DELAY
		local data = weapons.GetStored(class)
		local path = data and data.WorldModel
		if not isstring(path) or not path:StartWith("models/") or path:sub(-4) ~= ".mdl" then return end
		-- An equipment model may not have been precached by the server before this pose.
		if not file.Exists(path, "GAME") then return end

		local boneName = RIGHT_HAND_BONE
		if data.WorldModel_UseCustomPosition and isstring(data.WorldModel_CustomPositionBone) then
			boneName = data.WorldModel_CustomPositionBone
		end
		local bone = seat:LookupBone(boneName)
		if not bone then return end

		local model = ClientsideModel(path, RENDERGROUP_TRANSLUCENT)
		if not IsValid(model) then return end
		local loaded = model:GetModel()
		if not loaded or loaded == "models/error.mdl" then
			model:Remove()
			return
		end
		model:SetNoDraw(true)
		model:SetRenderMode(RENDERMODE_TRANSALPHA)
		visual.model = model
		if data.WorldModel_UseCustomPosition then
			-- VJ's three rotations and translations are relative to the owner's hand.
			local offset = isvector(data.WorldModel_CustomPositionOrigin) and data.WorldModel_CustomPositionOrigin
				or vector_origin
			local rotation = isvector(data.WorldModel_CustomPositionAngle) and data.WorldModel_CustomPositionAngle
				or vector_origin
			local angle = Angle(0, 0, 0)
			angle:RotateAroundAxis(angle:Right(), rotation.x)
			angle:RotateAroundAxis(angle:Up(), rotation.y)
			angle:RotateAroundAxis(angle:Forward(), rotation.z)
			visual.offset = angle:Right() * offset.x + angle:Forward() * offset.y + angle:Up() * offset.z
			visual.angle = angle
			visual.bone = bone
		else
			model:SetParent(seat)
			model:AddEffects(EF_BONEMERGE)
			visual.bone = nil
		end
		visual.alpha = nil

		return visual
	end

	local function drawWeaponVisual(seat, flags, alpha)
		local visual = resolveWeaponVisual(seat)
		if not visual then return end
		local model = visual.model
		if visual.bone then
			seat:SetupBones()
			local matrix = seat:GetBoneMatrix(visual.bone)
			if not matrix then return end
			local pos, ang = LocalToWorld(visual.offset, visual.angle, matrix:GetTranslation(), matrix:GetAngles())
			model:SetPos(pos)
			model:SetAngles(ang)
		elseif model:GetParent() ~= seat then
			model:SetParent(seat)
		end

		if visual.alpha ~= alpha then
			model:SetColor(Color(255, 255, 255, alpha))
			visual.alpha = alpha
		end
		model:SetupBones()
		model:DrawModel(flags)
	end

	function ENT:UpdateClientVisual()
		local parent = self:GetParent()
		if not IsValid(parent) or not parent.PPFlightTime then return end
		local elapsed = parent:PPFlightTime()
		local seat = self:GetSeatData()
		if not elapsed or elapsed < 0 or self:GetModel() ~= seat.Model then return end
		-- Hold this seat's final frame while the server handoff is in flight.
		local cycle = math.Clamp(elapsed / 15, 0, seat.EndTime / 15)
		self:SetCycle(cycle)
		levelLandingHead(self, seat, cycle)
		local fake = self:EnsureFakeNPC()
		if not IsValid(fake) then return end
		if fake:GetParent() ~= self then fake:SetParent(self) end
		if cycle >= seat.WeaponCycle - .08 then resolveWeaponVisual(self) end
		-- Pas de vide à l'atterrissage si l'entité VJ arrive un tick plus tard.
		local alpha = math.floor(255 * math.Clamp((seat.EndTime - elapsed) / self.FadeTime, .58, 1))
		if fake.PPMiniEventFadeAlpha ~= alpha then
			fake:SetRenderMode(RENDERMODE_TRANSALPHA)
			fake:SetColor(Color(255,255,255,alpha))
			fake.PPMiniEventFadeAlpha = alpha
		end
		return fake, cycle >= seat.WeaponCycle and alpha
	end

	function ENT:DrawTranslucent(flags)
		local fake, alpha = self:UpdateClientVisual()
		if not IsValid(fake) then return end
		self:SetupBones()
		local uniform = PPChar and PPChar.Uniform
		if uniform and uniform.Before then uniform.Before(fake, false) end
		fake:SetupBones()
		if uniform and uniform.AlignProxyEyes then uniform.AlignProxyEyes(fake) end
		fake:DrawModel(flags)
		if uniform and uniform.After then uniform.After(fake, false, flags) end
		if alpha then drawWeaponVisual(self, flags, alpha) end
	end

	function ENT:OnRemove()
		removeWeaponVisual(self)
		if IsValid(self.FakeNPC) then self.FakeNPC:Remove() end
	end
end

