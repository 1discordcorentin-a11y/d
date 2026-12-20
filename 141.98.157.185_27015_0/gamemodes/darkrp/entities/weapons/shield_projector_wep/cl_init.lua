-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/shield_projector_wep/cl_init.lua
include("shared.lua")

SWEP.DrawWeaponInfoBox = false
SWEP.BounceWeaponIcon = false

function SWEP:PreDrawViewModel(viewModel)
	viewModel:SetSkin(self:DarkSlots())
end

function SWEP:PostDrawViewModel(viewModel)
	viewModel:SetSkin(0)
end

function SWEP:CheckReadyChime()
	if self:GetOwner() != LocalPlayer() || !IsFirstTimePredicted() then return end
	local cooling = self:DarkSlots() > 0
	if self.WasCooling && !cooling then
		surface.PlaySound("cg/medic/sp_ready.wav")
	end
	self.WasCooling = cooling
end

function SWEP:HintText()
	if self:IsShieldUp() then
		local shield = self:GetShield()
		return "Shield up: " .. string.FormattedTime(math.ceil(math.max(shield:GetStartTime() + shield:GetDuration() - CurTime(), 0)), "%i:%02i") .. " left"
	end
	if self:CooldownLeft() > 0 then
		return "Shield Projector ready in " .. string.FormattedTime(math.ceil(self:CooldownLeft()), "%i:%02i")
	end
end

function SWEP:DrawHUD()
	local text = self:HintText()
	if !text then return end
	draw.SimpleTextOutlined(text, "dank_ui.medium", ScrW() / 2, ScrH() * 0.78, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
end

