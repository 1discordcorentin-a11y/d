-- oink.industries
-- lua source: addons/rp_bar/lua/weapons/weapon_rp_bar_drink.lua
AddCSLuaFile()
SWEP.Base = "weapon_base"
SWEP.PrintName = "Напиток"
SWEP.Author = "Micvol’s alco"
SWEP.Spawnable = false
SWEP.UseHands = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/gmodrp/bar/beer_cup.mdl"
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 4
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:SetupDataTables()
    self:NetworkVar("String", 0, "DrinkKind")
    self:NetworkVar("Float", 0, "Portion")
end

function SWEP:Initialize()
    self:SetHoldType("slam")
end

function SWEP:PrimaryAttack()
    if CLIENT or self.BarUsed then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:Alive() then return end
    self.BarUsed = true
    RPBar.Drink(ply, self:GetDrinkKind(), self:GetPortion())
    self:Remove()
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime()+.5)
    if CLIENT or self.BarUsed then return end
    local ply = self:GetOwner()
    if not IsValid(ply) or not ply:Alive() then return end
    local tr = util.TraceLine({start = ply:EyePos(), endpos = ply:EyePos()+ply:GetAimVector()*85, filter = ply})
    local target = tr.Entity
    if IsValid(target) and target:IsPlayer() and target:Alive() and not target:HasWeapon(self:GetClass()) then
        local weapon = target:Give(self:GetClass())
        if not IsValid(weapon) then return end
        weapon:SetDrinkKind(self:GetDrinkKind())
        weapon:SetPortion(self:GetPortion())
        target:ChatPrint(ply:Nick() .. " передал вам напиток.")
    else
        local pos = tr.HitPos + tr.HitNormal*5
        local hull = util.TraceHull({start = pos, endpos = pos, mins = Vector(-3,-3,0), maxs = Vector(3,3,8), filter = ply})
        if hull.Hit then return end
        local ent = ents.Create("rp_bar_drink")
        if not IsValid(ent) then return end
        ent:SetDrinkKind(self:GetDrinkKind())
        ent:SetPortion(self:GetPortion())
        ent:SetPos(pos)
        ent:Spawn()
    end
    self.BarUsed = true
    self:Remove()
end

if CLIENT then
    function SWEP:PreDrawViewModel() return true end

    function SWEP:DrawWorldModel()
        RPBar.DrawHeldDrink(self, false)
    end

    function SWEP:DrawHUD()
        local data = RPBar.Types[self:GetDrinkKind()]
        RPBar.DrawDrinkHint(data and data.name or "Напиток")
    end

    function SWEP:OnRemove()
        RPBar.RemoveParts(self)
    end
end

