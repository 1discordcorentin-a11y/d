-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_fnd_m3a5_plas/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod, ent )
	if ply == self:GetDriver() and not pod:GetThirdPersonMode() then
		
		local ID_Muzzle = self:LookupAttachment( "turret_view" )
		local Muzzle = self:GetAttachment( ID_Muzzle )

		if Muzzle then
			pos =  Muzzle.Pos - Muzzle.Ang:Up() * 0 + Muzzle.Ang:Forward() * 0 - Muzzle.Ang:Right() * 0
		end
	end
	
	if pod == self:GetGunnerSeat() and not pod:GetThirdPersonMode() then	

			local ID = self:LookupAttachment( "turret_mg" )

			local Muzzle = self:GetAttachment( ID )

			if Muzzle then
				pos =  Muzzle.Pos - Muzzle.Ang:Up() * -30 + Muzzle.Ang:Forward() * 0 - Muzzle.Ang:Right() * 0
			end
	end
	
	if pod == self:GetGunnerSeatL() and not pod:GetThirdPersonMode() then	

			local ID = self:LookupAttachment( "weapon_left" )

			local Muzzle = self:GetAttachment( ID )

			if Muzzle then
				pos =  Muzzle.Pos - Muzzle.Ang:Up() * -6 + Muzzle.Ang:Forward() * 8 - Muzzle.Ang:Right() * -12
			end
	end
	
	if pod == self:GetGunnerSeatR() and not pod:GetThirdPersonMode() then	

			local ID = self:LookupAttachment( "weapon_right" )

			local Muzzle = self:GetAttachment( ID )

			if Muzzle then
				pos =  Muzzle.Pos - Muzzle.Ang:Up() * -6 + Muzzle.Ang:Forward() * 8 - Muzzle.Ang:Right() * 12
			end
	end

	return pos, angles, fov
end

function ENT:CalcViewPassenger( ply, pos, angles, fov, pod )
	return self:CalcTankView( ply, pos, angles, fov, pod )
end

