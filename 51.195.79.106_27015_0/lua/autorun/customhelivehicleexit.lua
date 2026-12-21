-- oink.industries
-- lua source: lua/autorun/customhelivehicleexit.lua
hook.Add("PlayerLeaveVehicle", "CustomHeliVehicleExitsTOYBOXss", function(ply, veh)
	if veh.IsHeliSeat and IsValid(veh.SeatOwner) and ply.SwapDel < CurTime() then
		local sN = veh.SeatNum
		ply:SetVelocity(veh.SeatOwner:GetPhysicsObject():GetVelocity() * 0.9)
		local pos = veh.SeatOwner:LocalToWorld(veh.SeatOwner.SeatExitPos[sN])
		local np = ray.FindGoodPos(ply, pos)
		ply:SetPos(np or pos)
		ply:SetEyeAngles(veh.SeatOwner:LocalToWorld(veh.SeatOwner.SeatExitPos[sN] - ply:GetPos()):Angle())
	end
end)
