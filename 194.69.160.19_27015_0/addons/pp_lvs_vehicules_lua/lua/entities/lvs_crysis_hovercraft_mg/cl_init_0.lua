-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_crysis_hovercraft_mg/cl_init.lua
include("shared.lua")
include("cl_attached_playermodels.lua")
include("mg_loadouts.lua")

function ENT:OnFrame()
	local FT = RealFrameTime()
end

function ENT:CalcViewOverride( ply, pos, angles, fov, pod )
	if pod == self:GetDriverSeat() then

		if pod:GetThirdPersonMode() then
			pos = pos + self:GetUp() * 0 + self:GetRight() * 25 + self:GetForward() * 0, angles, fov
		end

		return pos, angles, fov
	end
	
	if pod == self:GetGunnerSeat() and not pod:GetThirdPersonMode() then	

			local ID = self:LookupAttachment( "turret" )
			local Muzzle = self:GetAttachment( ID )

			if Muzzle then
				pos =  Muzzle.Pos - Muzzle.Ang:Up() * 0 + Muzzle.Ang:Forward() * 10 - Muzzle.Ang:Right() * 20
			end
	end

	return pos, angles, fov
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

