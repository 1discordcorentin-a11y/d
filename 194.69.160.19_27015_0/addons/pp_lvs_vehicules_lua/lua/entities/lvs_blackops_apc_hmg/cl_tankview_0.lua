-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_blackops_apc_hmg/cl_tankview.lua
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")

function ENT:TankViewOverride( ply, pos, angles, fov, pod, ent )
	if ply == self:GetDriver() and not pod:GetThirdPersonMode() then
		
		local ID_Muzzle = self:LookupAttachment( "view" )
		local Muzzle = self:GetAttachment( ID_Muzzle )

		if Muzzle then
			pos =  Muzzle.Pos - Muzzle.Ang:Up() * 0 + Muzzle.Ang:Forward() * 0 - Muzzle.Ang:Right() * 0
		end
	end
	
	if pod == self:GetGunnerSeat() and not pod:GetThirdPersonMode() then	

			local ID = self:LookupAttachment( "mg_view" )
			local Muzzle = self:GetAttachment( ID )

			if Muzzle then
				pos =  Muzzle.Pos - Muzzle.Ang:Up() * 0 + Muzzle.Ang:Forward() * 0 - Muzzle.Ang:Right() * 0
			end
	end

	return pos, angles, fov
end

function ENT:CalcViewPassenger( ply, pos, angles, fov, pod )
	return self:CalcTankView( ply, pos, angles, fov, pod )
end

