-- oink.industries
-- lua source: addons/pp_equipment/lua/weapons/weapon_coral_shield.lua
AddCSLuaFile()
if SERVER then AddCSLuaFile("pp/equipment/modules/shield_generator/hexa_core_model.lua") end
if CLIENT and not CORAL_HEXA_CORE then
    include("pp/equipment/modules/shield_generator/hexa_core_model.lua")
end

SWEP.PrintName      = "Générateur de Bouclier"
SWEP.Author         = "Noblesse Oblige & ALLMIND-Aux"
SWEP.Instructions   = "Clic gauche : activer et lancer\nClic droit : activer et faire rouler"
SWEP.Category       = "Projet Patate"

SWEP.IconOverride   = "entities/weapon_coral_shield.png"

SWEP.Spawnable      = true
SWEP.AdminSpawnable = true
SWEP.Slot           = 4
SWEP.SlotPos        = 1
SWEP.DrawCrosshair  = true
SWEP.DrawAmmo       = true

SWEP.ViewModel    = "models/weapons/c_slam.mdl"
SWEP.WorldModel   = "models/hunter/plates/plate025x025.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands     = true
SWEP.HoldType     = "slam"

SWEP.CHARGES_MAX = 5
SWEP.Primary   = { ClipSize = SWEP.CHARGES_MAX, DefaultClip = SWEP.CHARGES_MAX, Automatic = false, Ammo = "" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "" }

local TRIGGER_SFX = "coral/shield_interface_trigger.wav"

local ARM_DELAY             = 0.18
local THROW_SEQUENCE_DELAY  = 0.20
local SLAM_RELEASE_TIME     = 0.58
local THROW_RELEASE         = THROW_SEQUENCE_DELAY + SLAM_RELEASE_TIME
local GRIP_RELEASE_DURATION = 0.12
local GRIP_RELEASE_START    = THROW_RELEASE - GRIP_RELEASE_DURATION
local ACTION_END            = THROW_SEQUENCE_DELAY + 0.92

function SWEP:CanThrow()
    local ply = self:GetOwner()
    if not IsValid(ply) then return false end
    if self:Clip1() <= 0 then return false end
    if IsValid(ply:GetNW2Entity("CoralShieldActive")) then return false end
    return true
end

function SWEP:GetGeneratorActionStart()
    if self.CoralActionStart then return self.CoralActionStart end
    local networked = self:GetNW2Float("CoralGeneratorActionStart", 0)
    if networked > 0 then return networked end
    return nil
end

if CLIENT then
    local HIDDEN_VIEWMODEL_MATERIAL = "models/coral_shield/generator_hidden"

    local SELECTOR_ICON_PATH = "vgui/hud/weapon_coral_shield"
    SWEP.WepSelectIcon = surface.GetTextureID(SELECTOR_ICON_PATH)
    SWEP.BounceWeaponIcon = false

    if CORAL_SHIELD_INSTALL_SELECTOR then
        CORAL_SHIELD_INSTALL_SELECTOR(SWEP)
    end

    local function selectActivitySequence(vm, activityNames, fallbackActivity)
        for _, name in ipairs(activityNames) do
            local activity = rawget(_G, name)
            if activity then
                local sequence = vm:SelectWeightedSequence(activity)
                if sequence and sequence >= 0 then return sequence end
            end
        end

        if fallbackActivity then
            local sequence = vm:SelectWeightedSequence(fallbackActivity)
            if sequence and sequence >= 0 then return sequence end
        end
        return nil
    end

    function SWEP:PlaySlamSequence(kind)
        local owner = self:GetOwner()
        local vm = IsValid(owner) and owner:GetViewModel() or nil
        if not IsValid(vm) then return false end

        local sequence
        if kind == "draw" then
            sequence = selectActivitySequence(vm, {
                "ACT_SLAM_THROW_ND_DRAW",
                "ACT_SLAM_THROW_DRAW",
            }, ACT_VM_DRAW)
        elseif kind == "throw" then
            sequence = selectActivitySequence(vm, {
                "ACT_SLAM_THROW_THROW_ND",
                "ACT_SLAM_THROW_THROW",
            }, ACT_VM_THROW)
        else
            sequence = selectActivitySequence(vm, {
                "ACT_SLAM_THROW_ND_IDLE",
                "ACT_SLAM_THROW_IDLE",
            }, ACT_VM_IDLE)
        end

        if not sequence then return false end
        vm:SendViewModelMatchingSequence(sequence)
        vm:SetPlaybackRate(1)
        vm:SetCycle(0)
        self.CoralSlamSequence = sequence
        return true
    end

    function SWEP:RestoreSlamViewModel()
        local vm = self.CoralHiddenViewModel
        if IsValid(vm) then
            vm:SetMaterial(self.CoralPreviousViewMaterial or "")
        end
        self.CoralHiddenViewModel = nil
        self.CoralPreviousViewMaterial = nil
    end

    local function collectHandBranch(hands, rootName, boneCount)
        local root = hands:LookupBone(rootName)
        if not root then return {} end

        local result = {}
        for bone = 0, boneCount - 1 do
            local current = bone
            local depth = 0
            while current and current >= 0 and depth < 128 do
                if current == root then
                    result[#result + 1] = bone
                    break
                end

                local parent = hands:GetBoneParent(current)
                if not parent or parent == current then break end
                current = parent
                depth = depth + 1
            end
        end
        return result
    end

    local function collectNamedBones(hands, names, boneCount)
        local result = {}
        for _, name in ipairs(names) do
            local bone = hands:LookupBone(name)
            if not bone or bone < 0 or bone >= boneCount then return {} end
            result[#result + 1] = bone
        end
        return result
    end

    local function straightenRightPinky(ent, pinky, ring, strength)
        if strength <= 0.0001 or #pinky ~= 3 or #ring ~= 3 then return end

        local pinkyMatrices = {}
        local ringMatrices = {}
        for index = 1, 3 do
            pinkyMatrices[index] = ent:GetBoneMatrix(pinky[index])
            ringMatrices[index] = ent:GetBoneMatrix(ring[index])
            if not pinkyMatrices[index] or not ringMatrices[index] then return end
        end

        local targets = { pinkyMatrices[1]:GetTranslation() }
        for index = 1, 2 do
            local reference = ringMatrices[index + 1]:GetTranslation()
                - ringMatrices[index]:GetTranslation()
            local current = pinkyMatrices[index + 1]:GetTranslation()
                - pinkyMatrices[index]:GetTranslation()
            local length = current:Length()
            if reference:LengthSqr() <= 0.0001 or length <= 0.0001 then return end
            reference:Normalize()
            targets[index + 1] = targets[index] + reference * length
        end

        for index = 1, 3 do
            local matrix = pinkyMatrices[index]
            matrix:SetTranslation(LerpVector(
                strength, matrix:GetTranslation(), targets[index]
            ))
            matrix:SetAngles(LerpAngle(
                strength, matrix:GetAngles(), ringMatrices[index]:GetAngles()
            ))
            ent:SetBoneMatrix(pinky[index], matrix)
        end
    end

    local function ensureVisibleHandsCallback(hands)
        if hands.CoralGripCallbackInstalled then return end
        hands.CoralGripCallbackInstalled = true

        hands:AddCallback("BuildBonePositions", function(ent, boneCount)
            local grip = ent.CoralShieldGripState
            if not grip then return end
            if not IsValid(grip.weapon)
                or grip.weapon:GetClass() ~= "weapon_coral_shield" then
                ent.CoralShieldGripState = nil
                return
            end

            local model = ent:GetModel() or ""
            local cache = ent.CoralShieldGripBoneCache
            if not cache or cache.model ~= model or cache.boneCount ~= boneCount then
                cache = {
                    model = model,
                    boneCount = boneCount,
                    right = collectHandBranch(
                        ent, "ValveBiped.Bip01_R_Hand", boneCount
                    ),
                    left = collectHandBranch(
                        ent, "ValveBiped.Bip01_L_Hand", boneCount
                    ),
                    rightPinky = collectNamedBones(ent, {
                        "ValveBiped.Bip01_R_Finger4",
                        "ValveBiped.Bip01_R_Finger41",
                        "ValveBiped.Bip01_R_Finger42",
                    }, boneCount),
                    rightRing = collectNamedBones(ent, {
                        "ValveBiped.Bip01_R_Finger3",
                        "ValveBiped.Bip01_R_Finger31",
                        "ValveBiped.Bip01_R_Finger32",
                    }, boneCount),
                }
                ent.CoralShieldGripBoneCache = cache
            end

            local function translateBranch(branch, delta)
                for _, bone in ipairs(branch) do
                    if bone < boneCount
                        and ent:GetBoneName(bone) ~= "__INVALIDBONE__" then
                        local matrix = ent:GetBoneMatrix(bone)
                        if matrix then
                            matrix:SetTranslation(matrix:GetTranslation() + delta)
                            ent:SetBoneMatrix(bone, matrix)
                        end
                    end
                end
            end

            translateBranch(cache.right, grip.rightDelta)
            translateBranch(cache.left, grip.leftDelta)
            straightenRightPinky(
                ent, cache.rightPinky, cache.rightRing, grip.pinkyWeight or 0
            )
        end)
    end

    function SWEP:RestoreCoralGripBones()
        local hands = self.CoralGripHands
        if IsValid(hands) then
            local state = hands.CoralShieldGripState
            if state and state.weapon == self then
                hands.CoralShieldGripState = nil
                hands:InvalidateBoneCache()
            end
        end
        self.CoralGripHands = nil
    end

    function SWEP:ApplyCoralGripBones(hands, vm)
        self:RestoreCoralGripBones()
        if not IsValid(hands) or not IsValid(vm)
            or not CORAL_HEXA_CORE
            or not CORAL_HEXA_CORE.GetViewHandInset then return end

        local gripAxis, rightInset, leftInset =
            CORAL_HEXA_CORE.GetViewHandInset(vm)
        if not gripAxis or not rightInset or not leftInset then return end

        local started = self:GetGeneratorActionStart()
        local elapsed = started and (CurTime() - started) or -1
        local weight = 1
        if elapsed >= GRIP_RELEASE_START then
            weight = math.Clamp(
                (THROW_RELEASE - elapsed) / GRIP_RELEASE_DURATION,
                0,
                1
            )
        end
        rightInset = rightInset * weight
        leftInset = leftInset * weight
        if rightInset <= 0.0001 and leftInset <= 0.0001 then return end

        ensureVisibleHandsCallback(hands)
        hands.CoralShieldGripState = {
            weapon = self,
            rightDelta = gripAxis * rightInset,
            leftDelta = -gripAxis * leftInset,
            pinkyWeight = 0.88 * weight,
        }
        self.CoralGripHands = hands
        hands:InvalidateBoneCache()
    end

    hook.Add("PreDrawPlayerHands", "CoralShieldHexaCoreCloseGrip", function(hands, vm, _, weapon)
        if not IsValid(weapon) or weapon:GetClass() ~= "weapon_coral_shield" then return end
        weapon:ApplyCoralGripBones(hands, vm)
    end)

    hook.Add("PostDrawPlayerHands", "CoralShieldHexaCoreRestoreGrip", function(_, _, _, weapon)
        if not IsValid(weapon) or weapon:GetClass() ~= "weapon_coral_shield" then return end
        weapon:RestoreCoralGripBones()
    end)

    function SWEP:PreDrawViewModel(vm)
        self:RestoreSlamViewModel()
        self:RestoreCoralGripBones()
        if not IsValid(vm) then return end
        self.CoralHiddenViewModel = vm
        self.CoralPreviousViewMaterial = vm:GetMaterial()
        vm:SetMaterial(HIDDEN_VIEWMODEL_MATERIAL)
    end

    function SWEP:PostDrawViewModel(vm)

        self:RestoreSlamViewModel()

        self:RestoreCoralGripBones()

        if not CORAL_HEXA_CORE or not CORAL_HEXA_CORE.DrawViewModel then return end
        local started = self:GetGeneratorActionStart()
        local elapsed = started and (CurTime() - started) or -1
        if elapsed >= THROW_RELEASE then return end

        local active = self:GetNW2Bool("CoralGeneratorArmed", false)
            or (elapsed >= ARM_DELAY and elapsed >= 0)
        CORAL_HEXA_CORE.DrawViewModel(vm, active, self, elapsed)
    end

    function SWEP:DrawWorldModel()
        self:DrawShadow(false)
        if CORAL_HEXA_CORE and CORAL_HEXA_CORE.DrawWorldWeapon then
            CORAL_HEXA_CORE.DrawWorldWeapon(self)
        end
    end

    function SWEP:Think()

        self:RestoreSlamViewModel()
        self:RestoreCoralGripBones()

        if self.CoralThrowSequenceAt
            and CurTime() >= self.CoralThrowSequenceAt then
            self.CoralThrowSequenceAt = nil
            if self.hasThrown then
                self:PlaySlamSequence("throw")
            end
        end

        if self.hasThrown then return end
        if self.CoralNextIdle and CurTime() >= self.CoralNextIdle then
            self.CoralNextIdle = nil
            self:PlaySlamSequence("idle")
        end
    end
end

function SWEP:DoThrow(throwSpeed)
    if PPGM.EMP.Active(self:GetOwner()) then return end
    if CLIENT and not IsFirstTimePredicted() then return end
    if self.hasThrown then return end

    if CLIENT then
        if vgui.CursorVisible() then return end
    elseif HexaShieldContextOpen and HexaShieldContextOpen(self:GetOwner()) then
        return
    end

    if not self:CanThrow() then
        self:SetNextPrimaryFire(CurTime() + 0.3)
        self:SetNextSecondaryFire(CurTime() + 0.3)
        return
    end

    local owner = self:GetOwner()
    local started = CurTime()
    local isRoll = throwSpeed <= 250

    self.hasThrown = true
    self.CoralActionStart = started

    if SERVER then
        self:SetNW2Float("CoralGeneratorActionStart", started)
        self:SetNW2Bool("CoralGeneratorRoll", isRoll)
        self:SetNW2Bool("CoralGeneratorArmed", false)
    elseif CLIENT then
        self.CoralThrowSequenceAt = started + THROW_SEQUENCE_DELAY
    end

    self:SetNextPrimaryFire(started + ACTION_END + 0.2)
    self:SetNextSecondaryFire(started + ACTION_END + 0.2)

    timer.Simple(ACTION_END + 0.25, function()
        if not IsValid(self) then return end
        if not IsValid(self:GetOwner()) then return end
        self:Deploy()
    end)

    if SERVER then
        timer.Simple(ARM_DELAY, function()
            if not IsValid(self) or not IsValid(owner) or not owner:Alive() then return end
            self:SetNW2Bool("CoralGeneratorArmed", true)
            self:EmitSound(TRIGGER_SFX, 76, 100, 0.92, CHAN_ITEM)
        end)

        timer.Simple(THROW_RELEASE - 0.10, function()
            if not IsValid(self) or not IsValid(owner) or not owner:Alive() then return end
            owner:SetAnimation(PLAYER_ATTACK1)
        end)

        timer.Simple(THROW_RELEASE, function()
            if not IsValid(self) or not IsValid(owner) or not owner:Alive() then return end
            self:SpawnShieldGenerator(owner, throwSpeed)
        end)
    end
end

function SWEP:PrimaryAttack()
    self:DoThrow(700)
end

function SWEP:SecondaryAttack()
    self:DoThrow(250)
end

if SERVER then
    function SWEP:SpawnShieldGenerator(owner, throwSpeed)
        if self:GetOwner() ~= owner or PPGM.EMP.Active(owner) then return end
        local eyePos = owner:EyePos()
        local eyeAng = owner:EyeAngles()
        local forward = eyeAng:Forward()

        local shield = ents.Create("ent_coral_shield")
        if not IsValid(shield) then return end
        shield:SetPos(eyePos + forward * 24 + Vector(0, 0, -14))
        shield:SetAngles(Angle(eyeAng.p, eyeAng.y, 0))
        shield:Spawn()
        shield:Activate()
        shield:SetNW2Bool("CoralGeneratorArmed", true)
        shield:SetShieldOwner(owner)

        shield.stickyMode = (throwSpeed <= 250)

        local rec = self.chargeStack and table.remove(self.chargeStack) or nil
        if rec then
            shield:SetShieldHP(math.Clamp(rec.hp or 1, 0, 1) * shield:GetShieldCapacityValue())
            shield.StoredRuntime = math.Clamp(
                tonumber(rec.runtime) or shield.DEPLOY_DURATION,
                0,
                shield.DEPLOY_DURATION
            )
        end

        local phys = shield:GetPhysicsObject()
        if IsValid(phys) then
            local downSpeed = throwSpeed <= 250 and 215 or 155
            phys:SetVelocity(forward * throwSpeed + owner:GetVelocity() + Vector(0, 0, -downSpeed))
            phys:SetAngleVelocity(VectorRand() * 125)
        end

        self:SetClip1(math.max(0, self:Clip1() - 1))
    end
end

function SWEP:CustomAmmoDisplay()
    return {
        Draw        = true,
        PrimaryClip = self:Clip1(),
    }
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if SERVER then
        self:SetNW2Bool("CoralGeneratorArmed", false)
        self:SetNW2Float("CoralGeneratorActionStart", 0)
        self:SetNW2Bool("CoralGeneratorRoll", false)
    end
    if CLIENT then
        self:DrawShadow(false)
        if CORAL_SHIELD_INSTALL_SELECTOR then
            CORAL_SHIELD_INSTALL_SELECTOR(self)
        end
    end
end

function SWEP:Deploy()
    if CLIENT then self:RestoreCoralGripBones() end
    self.hasThrown = false
    self.CoralActionStart = nil
    self.CoralSlamSequence = nil
    self.CoralThrowSequenceAt = nil
    self.CoralViewGripLocalPos = nil
    self.CoralViewGripLocalAng = nil
    self.CoralViewGripScale = nil

    if SERVER then
        self:SetNW2Bool("CoralGeneratorArmed", false)
        self:SetNW2Float("CoralGeneratorActionStart", 0)
        self:SetNW2Bool("CoralGeneratorRoll", false)
    elseif CLIENT then
        self:RestoreSlamViewModel()
        self:PlaySlamSequence("draw")
        self.CoralNextIdle = CurTime() + 0.55
    end
    return true
end

function SWEP:Holster()
    if self.hasThrown then return false end
    self.CoralViewGripLocalPos = nil
    self.CoralViewGripLocalAng = nil
    self.CoralViewGripScale = nil
    if CLIENT then
        self:RestoreSlamViewModel()
        self:RestoreCoralGripBones()
        self.CoralNextIdle = nil
        self.CoralThrowSequenceAt = nil
    end
    return true
end

function SWEP:OnRemove()
    self.CoralViewGripLocalPos = nil
    self.CoralViewGripLocalAng = nil
    self.CoralViewGripScale = nil
    if CLIENT then
        self:RestoreSlamViewModel()
        self:RestoreCoralGripBones()
        self.CoralThrowSequenceAt = nil
    end
end

function SWEP:Reload()
end

