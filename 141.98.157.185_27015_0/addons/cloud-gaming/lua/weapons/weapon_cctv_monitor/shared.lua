-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_cctv_monitor/shared.lua
SWEP.PrintName = "CCTV Monitor"
SWEP.Author = "CG"
SWEP.Category = "Government"
SWEP.Slot = 1
SWEP.SlotPos = 7
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.Weight = 1
SWEP.HoldType = "slam"
SWEP.ViewModelFOV = 70
SWEP.ViewModel = "models/vondaram/c_tablet.mdl"
SWEP.WorldModel = "models/vondaram/w_tablet.mdl"
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DetectRange = 5000

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Viewing")
	self:NetworkVar("Int", 0, "CameraIndex")
end

local CAMERA_CLASSES = {
	["ent_cctv_camera"] = true,
	["ent_cctv_camera_360"] = true,
}

function SWEP:GetAllCameras()
	local cams = {}
	for class in pairs(CAMERA_CLASSES) do
		for _, ent in ipairs(ents.FindByClass(class)) do
			if IsValid(ent) then
				table.insert(cams, ent)
			end
		end
	end
	table.sort(cams, function(a, b) return a:EntIndex() < b:EntIndex() end)
	return cams
end

function SWEP:GetSelectedCamera()
	local cam = Entity(self:GetCameraIndex())
	if IsValid(cam) and CAMERA_CLASSES[cam:GetClass()] then
		return cam
	end
end

