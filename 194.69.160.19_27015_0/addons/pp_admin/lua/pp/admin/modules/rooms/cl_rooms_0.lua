-- oink.industries
-- lua source: addons/pp_admin/lua/pp/admin/modules/rooms/cl_rooms.lua
return function(context)
local R = context.R

net.Receive("PPAdminRooms.Points",function()
    R.Points={}
    for i=1,net.ReadUInt(8) do R.Points[i]={pos=net.ReadVector(),ang=net.ReadAngle(),busy=net.ReadBool()} end
end)
hook.Add("HUDPaint","PPAdminRooms.Markers",function()
    local ply=LocalPlayer()
    if not R.HoldingTool(ply) or not R.CanManage(ply) or not ply:GetNWBool("PP_CoreStaffNoClipActive") then return end
    for id,p in ipairs(R.Points) do
        PP.UI.Tools.Marker(p.pos+Vector(0,0,35),"Salle admin "..id,p.busy and "Occupée" or "Libre",p.busy and "amber" or "secondary","door")
    end
end)

return context
end

