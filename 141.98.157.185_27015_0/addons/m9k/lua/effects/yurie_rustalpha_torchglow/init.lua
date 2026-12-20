-- oink.industries
-- lua source: addons/m9k/lua/effects/yurie_rustalpha_torchglow/init.lua
-- Legacy hook for util.Effect("yurie_rustalpha_torchglow").
-- Torch particles and light now run from rust_torch_perma SWEP:ViewModelDrawn / SWEP:DrawWorldModel.

function EFFECT:Init(data)
	local wep = data:GetEntity()
	if not IsValid(wep) or not wep.GetHasTorchGlowEffect then return end

	if SERVER then
		wep:SetHasTorchGlowEffect(true)
	end
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

