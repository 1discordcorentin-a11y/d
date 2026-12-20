-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_hack_phone/cl_init.lua
include('shared.lua')

SWEP.PrintName = "Hack Phone"
SWEP.Slot = 4
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true


surface.CreateFont("KeypadCrack", {
	font = "Roboto",
	size = 30,
	weight = 1000,
})

local nextCrack = nil

net.Receive("HackPhone", function()
	nextCrack = CurTime() + (net.ReadUInt(6) - 0.5)
end)

function SWEP:DrawHUD()
	local tr = self.Owner:GetEyeTrace()
	local ent = tr.Entity
	
	if nextCrack and nextCrack > CurTime() then
		self.NextCrack = nextCrack
		if IsValid(ent) and tr.HitPos:Distance(self.Owner:GetShootPos()) <= 50 and ent.IsKeypad then
			draw.SimpleTextOutlined("Cooldown: " .. math.Round(nextCrack - CurTime()), "KeypadCrack", ScrW() * 0.5, ScrH() * 0.5, Color(150, 50, 50), 1, 1, 1, color_black)
		end
	end
end

function SWEP:Initialize()
	nextCrack = nil
end	
