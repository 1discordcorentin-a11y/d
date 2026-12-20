-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_dodgeball/cl_init.lua
include("shared.lua")

function SWEP:DrawWorldModel()
end

function SWEP:GetViewModelPosition(pos, ang)
	return pos, ang
end

function SWEP:DrawHUD()
	if !Dodgeball.Active then return end

	local ply = LocalPlayer()
	if !IsValid(ply) or !ply:InDodgeball() then return end

	local missile = Dodgeball.ClientMissile
	if !IsValid(missile) then return end

	local target = missile:GetHomingTarget()
	if target == ply then
		draw.SimpleText("YOU ARE TARGETED - Right click to send it where you aim", "dank_ui.small", ScrW() * 0.5, ScrH() * 0.78, Color(255, 120, 60), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

