-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/medic_syringe_wep/cl_init.lua
include("shared.lua")

SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false
SWEP.HandBone = "ValveBiped.Bip01_R_Hand"
SWEP.HandOffset = Vector(2.9, -1.9, 0.6)
SWEP.HandAngles = Angle(0, 0, 0)
SWEP.HandScale = 0.6

function SWEP:DrawHUD()
	local left = self:CooldownLeft()
	if left <= 0 then return end
	draw.SimpleTextOutlined("Medic Syringe ready in " .. string.FormattedTime(math.ceil(left), "%i:%02i"), "dank_ui.medium", ScrW() / 2, ScrH() * 0.78, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end

function SWEP:HandMatrix()
	local owner = self:GetOwner()
	if !IsValid(owner) then return end
	local bone = owner:LookupBone(self.HandBone)
	return bone && owner:GetBoneMatrix(bone)
end

function SWEP:DrawWorldModel()
	local matrix = self:HandMatrix()
	if !matrix then
		self:DrawModel()
		return
	end
	if !IsValid(self.HandModel) then
		self.HandModel = ClientsideModel(self.WorldModel)
		self.HandModel:SetNoDraw(true)
		self.HandModel:SetModelScale(self.HandScale)
	end
	local pos, ang = LocalToWorld(self.HandOffset, self.HandAngles, matrix:GetTranslation(), matrix:GetAngles())
	self.HandModel:SetPos(pos)
	self.HandModel:SetAngles(ang)
	self.HandModel:SetupBones()
	self.HandModel:DrawModel()
end

function SWEP:OnRemove()
	if IsValid(self.HandModel) then
		self.HandModel:Remove()
	end
end

