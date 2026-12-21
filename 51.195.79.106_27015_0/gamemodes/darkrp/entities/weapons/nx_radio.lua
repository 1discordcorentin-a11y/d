-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nx_radio.lua
if SERVER then
	AddCSLuaFile()
end

if CLIENT then
	SWEP.PrintName = DarkRP.getPhrase("nx_radio")
	SWEP.Slot = 5
	SWEP.SlotPos = 99
end

SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Category = "Blue (Utility)"

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/dean/sh5/radio.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
	self:SetHoldType("normal")
end

function SWEP:Deploy()
	return true
end

function SWEP:Holster()
	return true
end

if SERVER then
	function SWEP:OwnerChanged()
		if self.Owner:IsValid() then
			self.owner = self.Owner
		end
	end
	util.AddNetworkString("dropradio")
	function SWEP:OnRemove()
		if self.owner and self.owner:IsValid() then
			self.owner:SetNWInt("radiochannel", 0)
			net.Start("dropradio")
			net.Send(self.owner)
		end
	end
end

if CLIENT then
	net.Receive("dropradio", function()
		RunConsoleCommand("-voicegroup")
		if LocalPlayer():GetNWBool("Radio") then
			DarkRP.VoiceRecord(false)
		end
	end)

	SWEP.HUDControls = {{"noclip", "radio_instructions1"}}
	SWEP.HUDControlNotes = {"radio_instructions2", "radio_instructions3"}

	function SWEP:DrawHUD()
		DarkRP.drawWeaponControls(self)
	end

	function SWEP:PreDrawViewModel()
		return true
	end

	function SWEP:DrawWorldModel(flags)
	end
end

