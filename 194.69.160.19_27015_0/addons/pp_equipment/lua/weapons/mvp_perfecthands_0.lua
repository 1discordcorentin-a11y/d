-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/mvp_perfecthands.lua
if (SERVER) then
    AddCSLuaFile()
end

local P = include("mvp/packages/perfecthands/sh_package.lua")

SWEP.PrintName = "Mains"
SWEP.Author = "Kot @ Multiverse Project"
SWEP.Purpose = "Des mains élégantes avec interactions et animations."
SWEP.Spawnable = true

SWEP.Category = "Projet Patate"

-- Conserver un modèle valide pour les calculs de mouvement du moteur.
SWEP.ViewModel = "models/weapons/c_arms_citizen.mdl"
SWEP.UseHands = false

function SWEP:PreDrawViewModel()
	return true
end

SWEP.WorldModel = ""

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawCrosshair = false

SWEP.HideHUDHints = true

function SWEP:Initialize()
    self.PrintName = "Mains"
    self:SetHoldType("normal")

	self.interactionRange = math.Clamp(tonumber(P.Get("phands.interactionDistance", 100)) or 100, 16, 512)
end

local function releaseGrip(hands)
	hands.dragging = nil
	hands.ppWaitForRelease = nil
end

local weaponMeta, entMeta = FindMetaTable("Weapon"), FindMetaTable("Entity")
local metaIndex = weaponMeta and weaponMeta.__index
local indexInfo = isfunction(metaIndex) and debug.getinfo(metaIndex, "S")
local readState = indexInfo and indexInfo.source:match("/includes/extensions/weapon%.lua$") and entMeta.GetTable

function SWEP:Think()
	-- PrimaryAttack lit la pose au début de la prise. Seules les indications de visée
	-- et les prises en cours en ont besoin entre deux commandes.
	-- Avec les métatables du moteur, les trois champs proviennent de la même instance.
	local state = readState and metaIndex == weaponMeta.__index and readState == entMeta.GetTable and readState(self) or self
	if (SERVER or state.HideHUDHints) and not state.dragging and not state.ppWaitForRelease then return end
	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then
		releaseGrip(self)

		return
	end

	self.ownerPos = owner:GetShootPos()
	self.ownerAng = owner:GetAimVector()
	if not self.dragging and not self.ppWaitForRelease then return end
	if not owner:KeyDown(IN_ATTACK) then
		releaseGrip(self)

		return
	end

	if not self.dragging then return end
	if SERVER then
		self:DragEntity()
	elseif owner:GetGroundEntity() == self.dragging.ent then
		self.dragging = nil
		self.ppWaitForRelease = true
	end
end

function SWEP:TraceEntity()
    if (not self.ownerPos or not self.ownerAng) then
        return {}
    end

	if CLIENT then
		-- L’arme peut être créée avant la synchronisation des paramètres de la carte.
		self.interactionRange = math.Clamp(tonumber(P.Get("phands.interactionDistance", 100)) or 100, 16, 512)
	end
    local tr = util.TraceLine({
        start = self.ownerPos,
        endpos = self.ownerPos + self.ownerAng * self.interactionRange,
        filter = self:GetOwner()
    })

    return tr
end

function SWEP:IsDragVehicle(ent)

    local seen={}
    while IsValid(ent) and not seen[ent] do
        seen[ent]=true
        if ent:IsVehicle() or ent.LVS or ent.LFS
            or scripted_ents.IsBasedOn(ent:GetClass(),"lvs_base")
            or scripted_ents.IsBasedOn(ent:GetClass(),"lunasflightschool_basescript") then return true end
        ent=ent:GetParent()
    end
    return false
end

local function otherWeldedPart(link, part)
	if not IsValid(link) or link.Type ~= "Weld" then return end
	if link.Ent1 == part then return link.Ent2 end
	if link.Ent2 == part then return link.Ent1 end
end

local function weldedToSupport(ent, support)
	-- The constraint module stores live links here. Avoid copying all
	-- constraint tables or treating ropes and no-collide pairs as rigid.
	if not ent.Constraints or not support.Constraints then return false end
	local queue, seen = {ent}, {[ent] = true}
	local index = 1
	while index <= #queue do
		local part = queue[index]
		index = index + 1
		for _, link in pairs(part.Constraints) do
			local other = otherWeldedPart(link, part)
			if other == support then return true end
			if not seen[other] and IsValid(other) and other.Constraints then
				seen[other] = true
				queue[#queue + 1] = other
			end
		end
	end

	return false
end

local FOOT_MARGIN = Vector(0, 0, 2)
local FLOOR_NORMAL = 0.7
local function supportsOwner(owner, ent)
	local ground = owner:GetGroundEntity()
	if ground == ent then return true end
	if CLIENT then return false end

	-- Just before landing, the physics mesh can reach the feet before
	-- Source assigns the ground entity. Sweep only an airborne player's soles.
	if not IsValid(ground) then
		if owner:OnGround() or owner:GetMoveType() ~= MOVETYPE_WALK then return false end
		local origin = owner:GetPos()
		local mins, maxs = owner:GetCollisionBounds()
		maxs.z = mins.z + 1
		local tr = util.TraceHull({
			start = origin + FOOT_MARGIN,
			endpos = origin - FOOT_MARGIN,
			mins = mins,
			maxs = maxs,
			filter = owner,
			mask = MASK_PLAYERSOLID,
			collisiongroup = COLLISION_GROUP_PLAYER_MOVEMENT,
		})
		if not IsValid(tr.Entity) or not tr.StartSolid and tr.HitNormal.z < FLOOR_NORMAL then return false end
		ground = tr.Entity
	end

	return ground == ent or ground:GetParent() == ent or weldedToSupport(ent, ground)
end

function SWEP:CanDragEntity(ent)
    local canDrag = (IsValid(ent)) and
            (not ent:IsPlayer()) and
            (not ent:IsNPC()) and
            (not ent:IsWeapon()) and
            (not self:IsDragVehicle(ent)) and
            (ent:GetClass() ~= "ldt_decals_decal") and
            (not scripted_ents.IsBasedOn(ent:GetClass(), "ldt_decals_decal")) and
            (ent.CanDrag ~= false) and
            (ent:GetMoveType() == MOVETYPE_VPHYSICS)

    if not canDrag then return false end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return false end
	if supportsOwner(owner, ent) then return false, "support" end
	if CLIENT then return true end
    local phys=ent:GetPhysicsObject()
    if not IsValid(phys) or not phys:IsMotionEnabled() then return false end

    for i=0,ent:GetPhysicsObjectCount()-1 do
        local part=ent:GetPhysicsObjectNum(i)
        if IsValid(part) and not part:IsMotionEnabled() then return false end
    end

    if isfunction(ent.CPPICanPickup) then

        local ok, allowed = pcall(ent.CPPICanPickup, ent, owner)
        if not ok or allowed == false then return false end
    end

    if ent.PermaProps and PermaProps and PermaProps.HasPermission
        and not PermaProps.HasPermission(owner, "Physgun") then return false end
    return hook.Run("mvp.phands.CanDragEntity", owner, ent, self) ~= false
end

function SWEP:IsEntRagdoll(ent)
    return ent:GetClass() == "prop_ragdoll" or scripted_ents.IsBasedOn(ent:GetClass(), "prop_ragdoll")
end

local function canGrab(hands, ent)
	local allowed, reason = hands:CanDragEntity(ent)
	-- Automatic primary fire would otherwise grab again as soon as the
	-- player's feet separate from the falling prop.
	if reason == "support" then hands.ppWaitForRelease = true end

	return allowed
end

local maxVolume = math.pow(10, 5.85)
function SWEP:DragEntity()
    if (not self.dragging) then
        return
    end

    if (not IsValid(self.dragging.ent)) then
        self.dragging = nil

        return
    end

    if not canGrab(self, self.dragging.ent) then
        self.dragging = nil
        return
    end

    local maximumDistance = self.interactionRange * 3
    if self.ownerPos:DistToSqr(self.dragging.ent:GetPos()) > maximumDistance * maximumDistance then
        self.dragging = nil
        return
    end

    local physObject = self.dragging.ent:GetPhysicsObject()
    if (not IsValid(physObject)) then
        self.dragging = nil

        return
    end

    if (tonumber(physObject:GetVolume()) or math.huge) > maxVolume then
        self.dragging = nil

        return
    end

    physObject:Wake()

    local holdDistance = math.Clamp(tonumber(self.dragging.distance) or (self.dragging.fraction * self.interactionRange), 16, self.interactionRange)
    local pos = self.ownerPos + self.ownerAng * holdDistance
    local offset = self.dragging.ent:LocalToWorld(self.dragging.offset)

    local applyPos = pos - offset
	local weightMultiplier = math.max(0.01, tonumber(P.Get("phands.interactionWeightMultiplier", 1)) or 1)
    local applyForce = (applyPos:GetNormal() * math.min(1, applyPos:Length() / 100) * 500 - physObject:GetVelocity()) * (physObject:GetMass() / weightMultiplier)

    if (self:IsEntRagdoll(self.dragging.ent)) then
        physObject:ApplyForceCenter(applyForce)

    else
        physObject:ApplyForceOffset(applyForce, offset)
        physObject:AddAngleVelocity( -physObject:GetAngleVelocity() * 0.25)
    end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.02)

	if (not P.Get("phands.useInteractions", true)) then
        self.dragging = nil
        return
    end

    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return end
    self.ownerPos = owner:GetShootPos()
    self.ownerAng = owner:GetAimVector()

	if self.ppWaitForRelease then return end
    if (not self.dragging) then
        local tr = self:TraceEntity()

        if (IsValid(tr.Entity) and canGrab(self, tr.Entity)) then
            local physObject = tr.Entity:GetPhysicsObject()
            if IsValid(physObject) and (tonumber(physObject:GetVolume()) or math.huge) <= maxVolume then
                if SERVER then
                    physObject:Wake()
                end
                self.dragging = {
                    ent = tr.Entity,
                    offset = self:IsEntRagdoll(tr.Entity) and tr.Entity:OBBCenter() or tr.Entity:WorldToLocal(tr.HitPos),
                    fraction = tr.Fraction,
                    distance = math.Clamp(self.ownerPos:Distance(tr.HitPos), 16, self.interactionRange)
                }
            end
        end
    end

    if (CLIENT) then
        return
    end

    if (self.dragging) then
        self:DragEntity()
    end
end

local animationPreviews = setmetatable({}, {__mode = "k"})

local function syncPreviewMaterialProxies(ent, owner, model)
    local uniform=PPChar and PPChar.Uniform
    if not uniform or not uniform.Supported(model) then return end
    uniform.ApplySnapshot(ent,uniform.Snapshot(owner))
end

local function updateAnimationPreview(ent, owner, animation)
	if not IsValid(owner) then return end
	local model = owner:GetModel()
	if not model or model == "" then return end
	local entityModel = ent:GetModel()
	local modelChanged = entityModel ~= model
	local state = animationPreviews[ent]
	local appearanceChanged = modelChanged or (state and state.model ~= model)
	local copied = state and not appearanceChanged and state.copied or {}
	if state and (appearanceChanged or state.animation ~= animation) then
		for bone, angles in pairs(state.angles) do
			if bone < ent:GetBoneCount() and ent:GetManipulateBoneAngles(bone) == angles.applied then
				ent:ManipulateBoneAngles(bone, state.model == entityModel and angles.previous or angle_zero)
			end
		end
		if state.model == entityModel and state.sequence and ent:GetSequence() == state.animate then
			ent:SetSequence(state.sequence)
		end
		state = nil
	end
	if appearanceChanged then ent:SetSubMaterial() end
	if modelChanged then ent:SetModel(model) end
	if not state then
		local pose = P.animations.GetForModel(animation, model) or {}
		state = {model = model, animation = animation, angles = {}, pose = pose, copied = copied}
		animationPreviews[ent] = state
		local activity = pose["Animation.Activity"]
		if activity then
			local sequence = ent:SelectWeightedSequence(activity)
			if sequence >= 0 then
				state.sequence = ent:GetSequence()
				state.animate = sequence
			end
		end
	end
	ent:SetSkin(owner:GetSkin())
	ent:SetMaterial(owner:GetMaterial())
	for group = 0, math.min(ent:GetNumBodyGroups(), owner:GetNumBodyGroups()) - 1 do
		local value = owner:GetBodygroup(group)
		if ent:GetBodygroup(group) ~= value then ent:SetBodygroup(group, value) end
	end
	if not state.materialCount or state.materialCount == 0 then state.materialCount = math.min(#ent:GetMaterials(), 32) end
	syncPreviewMaterialProxies(ent, owner, model)
	for slot = 0, state.materialCount - 1 do
		local material = owner:GetSubMaterial(slot)
		if material and material ~= "" then
			if ent:GetSubMaterial(slot) ~= material then ent:SetSubMaterial(slot, material) end
			copied[slot] = material
		elseif copied[slot] then
			if ent:GetSubMaterial(slot) == copied[slot] then ent:SetSubMaterial(slot, nil) end
			copied[slot] = nil
		end
	end
	for bone, angle in pairs(state.pose) do
		local index = not string.StartWith(bone, "Animation.") and ent:LookupBone(bone)
		if index then
			if not state.angles[index] then
				state.angles[index] = {previous = ent:GetManipulateBoneAngles(index), applied = angle}
			end
			ent:ManipulateBoneAngles(index, angle)
		end
	end
	if state.animate then
		local duration = math.max(ent:SequenceDuration(state.animate), 0.1)
		ent:SetSequence(state.animate)
		ent:SetCycle((RealTime() % duration) / duration)
	end
end

local function canine(owner)
	return PPChar and PPChar.PlayerIsK9 and PPChar.PlayerIsK9(owner) or owner:GetNWBool("PPChar_IsK9", false)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)

    if (SERVER) then
        local owner = self:GetOwner()
        if IsValid(owner) and P.animations and isfunction(P.animations.StopPlayer) then
            P.animations.StopPlayer(owner)
        end

        return
    end

	if (not P.Get("phands.useAnimations", true)) then
        return
    end

    if (not IsFirstTimePredicted()) then
        return
    end

	local owner = self:GetOwner()
	if not IsValid(owner) or not owner:IsPlayer() then return end

    if canine(owner) or owner.mvp_phands_animation_playing then
        return
    end

    local ui = PP and PP.UI
    if not ui or not ui.OpenRadial or owner ~= LocalPlayer() then return end
    local entries = {}
	local icons = P.Get("phands.useIcons", true)
	local models = P.Get("phands.useModels", true)
	local custom = icons and P.themes.Get(P.Get("phands.iconsTheme"))
    for _, id in ipairs(P.animations.listSeq) do
        local allowed, _, overlay = hook.Run("mvp.phands.CanUseAnimation", owner, id)
        local key = "phands.animation." .. id
        entries[#entries + 1] = {
            id = id, action = id, enabled = allowed ~= false,
			label = P.Lang(key), description = P.Lang(key .. ".description"),
            icon = "gesture_" .. id, texture = custom and custom[id] or nil,
            textOnly = not icons and not models, overlay = allowed == false and overlay or nil,
        }
    end

    local function active()
        return IsValid(self) and IsValid(owner) and owner:Alive() and owner:GetActiveWeapon() == self
			and not canine(owner) and not owner.mvp_phands_animation_playing and P.Get("phands.useAnimations", true)
    end
    local function preview(parent, entry, x, y, side)
        local avatar = parent.PPGesturePreview
        if not entry or entry.enabled == false then
            if IsValid(avatar) then avatar:SetVisible(false) end
            return false
        end
        -- Une seule vue de modèle par menu, réutilisée en parcourant les gestes.
        if not IsValid(avatar) then
            avatar = vgui.Create("DModelPanel", parent)
            if PPChar and PPChar.Uniform and PPChar.Uniform.BindPanel then PPChar.Uniform.BindPanel(avatar) end
            parent.PPGesturePreview = avatar
            avatar:SetMouseInputEnabled(false)
            avatar:SetKeyboardInputEnabled(false)
            avatar:SetModel(owner:GetModel())
            avatar:SetFOV(35)
            avatar:SetCamPos(Vector(93, 8, 47))
            avatar:SetLookAt(Vector(0, 0, 45))
            avatar.LayoutEntity = function(view, ent)
                if not IsValid(owner) or not view.AnimationID then return end
                ent:SetAngles(angle_zero)
                updateAnimationPreview(ent, owner, view.AnimationID)
            end
        end
        if avatar.AnimationID ~= entry.id then
            avatar.AnimationID = entry.id
            local full = entry.id == "kneel" or entry.id == "dance" or entry.id == "robot"
            avatar:SetCamPos(full and Vector(139, 12, 41) or Vector(93, 8, 50))
            avatar:SetLookAt(Vector(0, 0, full and 35 or 49))
        end
        if avatar.PPSide ~= side or avatar.PPX ~= x or avatar.PPY ~= y then
            avatar.PPSide, avatar.PPX, avatar.PPY = side, x, y
            avatar:SetSize(side, side)
            avatar:SetPos(x, y)
        end
        avatar:SetVisible(true)
        return true
    end
    ui.OpenRadial(entries, "Gestes", {
        subtitle = "Clic gauche pour choisir    ·    Clic droit pour annuler",
        prompt = "Choisir un geste",
        preview = models and preview or nil,
        update = function()
            if not active() then ui.CloseRadial(true) end
        end,
        onAction = function(id)
            if not active() or hook.Run("mvp.phands.CanUseAnimation", owner, id) == false then return end
            net.Start("mvp.phands.requestAnimation")
            net.WriteString(id)
            net.SendToServer()
        end,
    })
end

function SWEP:StopCurrentAnimation()
    if not SERVER then return end

    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return end

    if P.animations and isfunction(P.animations.StopPlayer) then
        P.animations.StopPlayer(owner)
    end
end

function SWEP:Holster()
	releaseGrip(self)
    self:StopCurrentAnimation()
    return true
end

function SWEP:OnDrop()
	releaseGrip(self)
    self:StopCurrentAnimation()
end

function SWEP:OnRemove()
	releaseGrip(self)
    self:StopCurrentAnimation()
end

if (CLIENT) then
    language.Add("mvp_perfecthands", "Mains")

    local function forceFrenchWeaponName()
        local stored = weapons.GetStored("mvp_perfecthands")
        if stored then stored.PrintName = "Mains" end
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local weapon = ply:GetWeapon("mvp_perfecthands")
        if IsValid(weapon) then weapon.PrintName = "Mains" end
    end

    hook.Add("InitPostEntity", "PerfectHands.ForceFrenchName", function()
        timer.Simple(0, forceFrenchWeaponName)
    end)
    hook.Add("OnReloaded", "PerfectHands.ForceFrenchName", forceFrenchWeaponName)
    hook.Add("PlayerSwitchWeapon", "PerfectHands.ForceFrenchName", function(_, _, weapon)
        if IsValid(weapon) and weapon:GetClass() == "mvp_perfecthands" then
            weapon.PrintName = "Mains"
        end
    end)

    local w, h = ScrW, ScrH
    local dragIcon = Material("mvp/perfecthands/drag.png", "smooth")
    local function displayButtons(text)
        return (text:gsub("{{btn:(.-)}}", "%1"))
    end

    function SWEP:DrawHUD()
		if self.HideHUDHints then return end
		local owner = self:GetOwner()
		if not IsValid(owner) or not owner:IsPlayer() then return end

        if (IsValid(owner:GetVehicle())) then
            return
        end
        local hud = PP and PP.UI and PP.UI.HUD

		if (P.Get("phands.useAnimations", true)) then
            local hintPosX = w() * .5
			local hintPosY = h() - P.Get("phands.hintMargin", 100)

            local pulseFactor = math.abs(math.sin(CurTime() * 0.5))
			local textColor = ColorAlpha(P.Text, 255 * pulseFactor)

            local rmbMouse = string.upper(input.LookupBinding("+attack2") or "RMB")
			local rmbMouseTranslation = P.LangFallback("phands.mouse_buttons." .. rmbMouse, rmbMouse)
			local text = P.Lang("phands.hint.rmb", rmbMouseTranslation)

            if canine(owner) or owner.mvp_phands_animation_playing then
                local useButton = string.upper(input.LookupBinding("+use") or "E")
				text = P.Lang("phands.hint.rmb.stop", rmbMouseTranslation, useButton)
            end

            local freelook

			if (owner.mvp_phands_animation_playing and P.Get("phands.animationAllowFreelook", true)) then
                local reloadButton = string.upper(input.LookupBinding("+reload") or "R")

				freelook = P.Lang("phands.hint.freelook", reloadButton)
            end
            if hud and hud.EquipmentHint then
                local hint = displayButtons(text)
                if freelook then hint = hint .. "\n" .. displayButtons(freelook) end
                hud.EquipmentHint("mains", hint, nil, "hands", "Mains")
            else
				local font = P.Font(24, 500)
				local _, textH = P.DrawTextWithButtons(text, font,
                    hintPosX, hintPosY, textColor, TEXT_ALIGN_CENTER)
                if freelook then
					P.DrawTextWithButtons(freelook, font,
                        hintPosX, hintPosY + textH + 2, textColor, TEXT_ALIGN_CENTER)
                end
            end
        end

		if (P.Get("phands.useInteractions", true)) then
            local tr = self:TraceEntity()

            if ((IsValid(tr.Entity) and self:CanDragEntity(tr.Entity)) or (istable(self.dragging) and IsValid(self.dragging.ent))) then
                local lmbMouse = string.upper(input.LookupBinding("+attack") or "LMB")
				local lmbMouseTranslation = P.LangFallback("phands.mouse_buttons." .. lmbMouse, lmbMouse)
				local text = P.Lang("phands.hint.drag", lmbMouseTranslation)

                if hud and hud.Hint then
                    hud.Hint("mains_objet", displayButtons(text), nil, "hands", .56)
                else
                    local originW, originH = w() * .5, h() * .5
					local iconSize = P.Scale(48)
					surface.SetDrawColor(P.Text)
                    surface.SetMaterial(dragIcon)
                    surface.DrawTexturedRect(originW - iconSize * .5, originH - iconSize * .5, iconSize, iconSize)
					P.DrawTextWithButtons(text, P.Font(24, 500), originW, originH + iconSize * .5 + 15,
						P.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end

            if (istable(self.dragging) and IsValid(self.dragging.ent)) then
                local offset = self.dragging.ent:LocalToWorld(self.dragging.offset):ToScreen()

				surface.SetDrawColor(P.Text)
                surface.DrawLine(offset.x, offset.y, w() * .5, h() * .5)

				draw.RoundedBox(4, offset.x - 4, offset.y - 4, 8, 8, P.Text)
            end
        end
    end
end

