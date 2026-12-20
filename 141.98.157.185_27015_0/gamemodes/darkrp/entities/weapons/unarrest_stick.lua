-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/unarrest_stick.lua
AddCSLuaFile()

if CLIENT then
    SWEP.PrintName = "Unarrest Baton"
    SWEP.Slot = 1
    SWEP.SlotPos = 3
end

DEFINE_BASECLASS("stick_base")

SWEP.Instructions = "Left click to unarrest\nRight click to switch batons"
SWEP.IsDarkRPUnarrestStick = true

SWEP.Spawnable = true
SWEP.WorldModel = Model("models/weapons/w_stunbaton.mdl")
SWEP.Category = "DarkRP (Utility)"
SWEP.Primary.Delay = 0.5
SWEP.Secondary.Delay = 0.1
SWEP.HoldType = "melee"

SWEP.StickColor = Color(0, 255, 0)

-- Default for canUnarrest hook
local hookCanUnarrest = {canUnarrest = fp{fn.Id, true}}

function SWEP:PrimaryAttack()
    BaseClass.PrimaryAttack(self)
    if CLIENT then return end

    self:GetOwner():LagCompensation(true)
	local trace = util.TraceLine( {
		start = self.Owner:EyePos(),
		endpos = self.Owner:EyePos() + self.Owner:EyeAngles():Forward() * 92,
		filter = function( ent ) return ent != self.Owner end
	} )
	self:GetOwner():LagCompensation(false)
    if IsValid(trace.Entity) and trace.Entity.onUnArrestStickUsed then
        trace.Entity:onUnArrestStickUsed(self:GetOwner())
        return
    end

    local ent = trace.Entity
	if !IsValid(ent) || !ent:IsPlayer() then return end
	if !ent:Alive() || !ent:isArrested() then return end

    local canUnarrest, message = hook.Call("canUnarrest", hookCanUnarrest, self:GetOwner(), ent)
    if not canUnarrest then
        if message then DarkRP.notify(self:GetOwner(), 1, 5, message) end
        return
    end

    ent:unArrest(self:GetOwner())
    DarkRP.notify(ent, 0, 4, DarkRP.getPhrase("youre_unarrested_by", self:GetOwner():Nick()))

    if self:GetOwner().SteamName then
        DarkRP.log(self:GetOwner():Nick() .. " (" .. self:GetOwner():SteamID() .. ") unarrested " .. ent:Nick(), Color(0, 255, 255))
    end
end

function SWEP:SecondaryAttack()
	BaseClass.SecondaryAttack(self)
	if CLIENT then
		local wep = LocalPlayer():GetWeapon("arrest_stick")
		if wep && IsValid(wep) then
			input.SelectWeapon(wep)
		end
	end
end
