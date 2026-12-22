-- oink.industries
-- lua source: addons/pp_air_support/lua/weapons/weapon_aas_tablet.lua
if SERVER then AddCSLuaFile() end

SWEP.PrintName          = "Tablette"
SWEP.Category           = "Projet Patate"
SWEP.Author             = "Projet Patate"

SWEP.Spawnable          = true
SWEP.AdminOnly          = false
SWEP.HoldType           = "camera"

SWEP.Primary.ClipSize   = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic  = false
SWEP.Primary.Ammo       = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo     = "none"

SWEP.ViewModel          = (AAS_CONFIG and AAS_CONFIG.TabletModel) or "models/tablet_uav/c_tablet_uav.mdl"
SWEP.WorldModel         = (AAS_CONFIG and AAS_CONFIG.TabletWorldModel) or "models/tablet_uav/w_tablet_uav.mdl"
SWEP.IconOverride       = "entities/weapon_aas_tablet.png"
SWEP.UseHands           = true
SWEP.SwayScale          = 0.4
SWEP.BobScale           = 0.4
SWEP.PPTabletScreen     = true

SWEP.MainUseTimeout     = 0
local NETWORK_OPEN = "pp/air-support/open-tablet"

local function canUseTablet(ply)
    if not IsValid(ply) then return false end
    if SERVER and PPAirSupport and PPAirSupport.HasOperationalAccess then
        local ok, reason = PPAirSupport.HasOperationalAccess(ply, "Tablet")
        if not ok then
            PPAirSupport.SafeNotify(ply, reason or "Accès tablette refusé.", "error")
            return false
        end
    end
    return true
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

local function ensureTabletHands(owner)
    if not SERVER or not IsValid(owner) or not owner:IsPlayer() then return end
    local vm = owner:GetViewModel(0)
    if not IsValid(vm) then return end
    local hands = owner:GetHands()
    if not IsValid(hands) then
        owner:SetupHands()
    elseif hands:GetClass() == "gmod_hands" and hands:GetParent() ~= vm then
        hands:AttachToViewmodel(vm)
    end
end

function SWEP:Deploy()
    self:SetHoldType(self.HoldType)
    ensureTabletHands(self:GetOwner())
    timer.Simple(0.2, function()
        if not IsValid(self) then return end
        local ply = self:GetOwner()
        if not IsValid(ply) or ply:GetActiveWeapon() ~= self then return end
        local vm = ply:GetViewModel(0)
        if IsValid(vm) and string.lower(vm:GetModel() or "") == string.lower(self.ViewModel or "") then
            local seq = vm:LookupSequence("idle")
            if seq and seq >= 0 then vm:SendViewModelMatchingSequence(seq) end
        end
    end)
    return true
end

function SWEP:Holster()
    if CLIENT and PPAirSupport and PPAirSupport.TabletScreen then PPAirSupport.TabletScreen.Release(self) end
    return true
end

function SWEP:OnRemove()
    if CLIENT then
        local screen = PPAirSupport and PPAirSupport.TabletScreen
        if screen then screen.Reset(self) end
        return
    end
end

if CLIENT then
    function SWEP:CalcViewModelView(_, oldPos, oldAng, pos, ang)
        local screen = PPAirSupport and PPAirSupport.TabletScreen
        if screen then return screen.ViewModelPose(self, oldPos, oldAng, pos, ang) end
    end

    function SWEP:PreDrawViewModel(vm)
        if PPAirSupport and PPAirSupport.TabletScreen then PPAirSupport.TabletScreen.Attach(self, vm) end
    end

    function SWEP:ViewModelDrawn(vm)
        if PPAirSupport and PPAirSupport.TabletScreen then PPAirSupport.TabletScreen.FinishDraw(self, vm) end
    end

    function SWEP:PostDrawViewModel(vm)
        if PPAirSupport and PPAirSupport.TabletScreen then PPAirSupport.TabletScreen.FinishDraw(self, vm) end
    end
end

function SWEP:PrimaryAttack()
    if self.MainUseTimeout > CurTime() then return end
    if not IsFirstTimePredicted() then return end
    self.MainUseTimeout = CurTime() + 0.65

    local ply = self:GetOwner()
    if not IsValid(ply) then return end

    if SERVER then
        if not canUseTablet(ply) then return end
        net.Start(NETWORK_OPEN)
        net.Send(ply)
    end
end

function SWEP:SecondaryAttack()
    -- The client tablet owns zoom and cursor input; no world camera is opened.
end

function SWEP:Reload()
end

