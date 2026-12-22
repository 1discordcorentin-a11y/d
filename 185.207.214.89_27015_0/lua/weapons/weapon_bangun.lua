-- oink.industries
-- lua source: lua/weapons/weapon_bangun.lua
if SERVER then AddCSLuaFile() end

SWEP.PrintName = "Ban Gun"
SWEP.Author = "GmodRP"
SWEP.Instructions = "ЛКМ — бан за помеху ютуберу. ПКМ — выбрать срок."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Category = "GmodRP"
SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Durations = {
    {"5 минут", 300},
    {"15 минут", 900},
    {"30 минут", 1800},
    {"1 час", 3600},
    {"3 часа", 10800},
    {"12 часов", 43200},
    {"1 день", 86400},
    {"7 дней", 604800}
}

function SWEP:CanUse(ply)
    return IsValid(ply) and ply:IsPlayer()
        and (ply:IsServerStaff() or ply:HasConfigAccess("bangun"))
        and not ply:IsBanned() and not ply:IsJailed()
end

function SWEP:SetupDataTables()
    self:NetworkVar("Int", 0, "DurationIndex")
end

function SWEP:Initialize()
    self:SetHoldType("pistol")
    if SERVER then self:SetDurationIndex(2) end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)
    if CLIENT then return end
    local owner = self:GetOwner()
    if not self:CanUse(owner) or self.BanPending then return end
    local target = owner:GetEyeTrace().Entity
    if not IsValid(target) or not target:IsPlayer() or target == owner or target:IsBot() then return end
    if target:IsBanned() then return end
    local duration = self.Durations[self:GetDurationIndex()] or self.Durations[2]
    self.BanPending = true
    ba.Ban(target:SteamID(), "Помеха ютуберу", duration[2], nil, function()
        if IsValid(self) then self.BanPending = nil end
        if IsValid(target) then
            target:Kick("Вы забанены за помеху ютуберу. Срок: " .. duration[1])
        end
    end)
    timer.Simple(10, function()
        if IsValid(self) then self.BanPending = nil end
    end)
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)
    if SERVER or not IsFirstTimePredicted() or not self:CanUse(self:GetOwner()) then return end
    local menu = DermaMenu()
    for index, duration in ipairs(self.Durations) do
        menu:AddOption(duration[1], function()
            if not IsValid(self) then return end
            net.Start("GmodRP.BanGun.Duration")
                net.WriteEntity(self)
                net.WriteUInt(index, 4)
            net.SendToServer()
        end)
    end
    menu:Open()
end

function SWEP:Reload() end

if CLIENT then
    function SWEP:DrawHUD()
        local duration = self.Durations[self:GetDurationIndex()] or self.Durations[2]
        draw.SimpleText("Ban Gun · " .. duration[1] .. " · ПКМ: выбрать срок", "DermaDefaultBold",
            ScrW() / 2, ScrH() - 110, color_white, TEXT_ALIGN_CENTER)
    end
end

