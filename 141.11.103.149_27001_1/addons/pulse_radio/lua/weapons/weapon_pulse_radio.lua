-- oink.industries
-- lua source: addons/pulse_radio/lua/weapons/weapon_pulse_radio.lua
AddCSLuaFile()

SWEP.PrintName      = "Radio"
SWEP.Author         = "Radio Pulse"
SWEP.Category       = "Radio Pulse"
SWEP.Instructions   = "E : allumer / éteindre\nClic gauche : menu des fréquences"
SWEP.Spawnable      = true
SWEP.AdminOnly      = true

SWEP.Slot           = 5
SWEP.SlotPos        = 1
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false

SWEP.ViewModel      = "models/weapons/c_pistol.mdl" -- masqué, remplacé par le talkie-walkie
SWEP.WorldModel     = "models/weapons/w_pistol.mdl" -- non affiché
SWEP.UseHands       = false
SWEP.HoldType       = "slam"

SWEP.Primary.ClipSize     = -1
SWEP.Primary.DefaultClip  = -1
SWEP.Primary.Automatic    = false
SWEP.Primary.Ammo         = "none"
SWEP.Secondary.ClipSize   = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic  = false
SWEP.Secondary.Ammo       = "none"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

local function HideVM(self, hide)
    if not CLIENT then return end
    local owner = self:GetOwner()
    if not IsValid(owner) or owner ~= LocalPlayer() then return end
    local vm = owner:GetViewModel()
    if not IsValid(vm) then return end
    vm:SetMaterial(hide and "engine/occlusionproxy" or "")
end

function SWEP:Deploy()
    self.DeployTime = CurTime()
    HideVM(self, true)
    return true
end

function SWEP:Holster()
    HideVM(self, false)
    return true
end

function SWEP:OnRemove()
    HideVM(self, false)
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.3)
    if CLIENT and IsFirstTimePredicted() then
        PulseRadio.OpenMenu()
    end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

if CLIENT then
    local C = PulseRadio.Config

    -- rend le viewmodel (l'arme) invisible : seul le talkie-walkie est dessiné
    function SWEP:PreDrawViewModel(vm, wep, ply)
        if IsValid(vm) then vm:SetMaterial("engine/occlusionproxy") end
    end

    function SWEP:ViewModelDrawn(vm)
        local ply = self:GetOwner()
        if not IsValid(ply) then return end

        local st = PulseRadio.GetState(ply)
        local V = C.View

        -- animation de sortie + approche du visage quand on parle
        local t = math.Clamp((CurTime() - (self.DeployTime or 0)) / 0.35, 0, 1)
        t = 1 - (1 - t) ^ 3
        local talking = st.tx and (not C.PushToTalk or ply:KeyDown(C.PushToTalkKey))
        self.Raise = Lerp(math.min(FrameTime() * 9, 1), self.Raise or 0, talking and 1 or 0)

        local off = V.Pos
            + Vector(-1.5, 1.2, 2.4) * self.Raise
            + Vector(0, 0, -9 * (1 - t))
            + Vector(0, 0, math.sin(CurTime() * 1.4) * 0.08)

        local ea  = EyeAngles()
        local pos = EyePos() + ea:Forward() * off.x - ea:Right() * off.y + ea:Up() * off.z
        local ang = PulseRadio.Rotate(ea, V.Ang)

        PulseRadio.DrawRadio(pos, ang, st)
    end

    function SWEP:DrawWorldModel()
        local owner = self:GetOwner()

        if IsValid(owner) then
            local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
            if not bone then return end
            local m = owner:GetBoneMatrix(bone)
            if not m then return end

            local hp, ha = m:GetTranslation(), m:GetAngles()
            local W = C.World
            local pos = hp + ha:Forward() * W.Pos.x + ha:Right() * W.Pos.y + ha:Up() * W.Pos.z
            local ang = PulseRadio.Rotate(ha:Up():AngleEx(ha:Forward()), W.Ang)

            PulseRadio.DrawRadio(pos, ang, PulseRadio.GetState(owner))
        else
            -- radio posée au sol
            PulseRadio.DrawRadio(self:GetPos() + Vector(0, 0, 4),
                Angle(0, self:GetAngles().y, 0),
                { on = false, conn = false, tx = false, freq = 0 })
        end
    end
end

