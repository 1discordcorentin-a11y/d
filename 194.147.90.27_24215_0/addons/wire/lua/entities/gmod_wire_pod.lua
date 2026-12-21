-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_pod.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Pod Controller"
ENT.WireDebugName="Pod Controller"

do
 local hideHUD=0
 local firstTime=true
 local firstTimeCursor=true
 local HUDHidden=false
 local savedHooks=nil
 local toolgunHUDFunc=nil
 local function blank()end

 net.Receive("wire_pod_hud",function()
hideHUD=net.ReadUInt(2)
if hideHUD>0&&!HUDHidden then
 local ply=LocalPlayer()
HUDHidden=true

 if firstTime then
 ply:ChatPrint("The owner of this vehicle has hidden your hud using a pod controller. If it gets stuck this way, use the console command 'wire_pod_hud_show' to forcibly enable it again.")
firstTime=false
 end


 local toolgun=ply:GetWeapon("gmod_tool")
if IsValid(toolgun)then
 toolgunHUDFunc=toolgun.DrawHUD
 toolgun.DrawHUD=blank
 end


 local hooks=hook.GetTable()["HUDPaint"]
savedHooks=table.Copy(hooks)
for k in pairs(hooks)do
 if hideHUD>2||k~="EGP_HUDPaint"then
 hook.Add("HUDPaint",k,blank)
end
 end


 hook.Add("DrawDeathNotice","wire_pod_drawdeathnotice",function()return false end)
hook.Add("HUDDrawTargetID","wire_pod_huddrawtargetid",function()return false end)
hook.Add("HUDShouldDraw","wire_pod_hudshoulddraw",function(name)
local ply=LocalPlayer()

if hideHUD>0 then
 if ply:InVehicle()then

 if name~="CHudCrosshair"&&name~="CHudGMod"&&(hideHUD>1&&name=="CHudChat"||name~="CHudChat")then return false end
 else
 hideHUD=0
 end
 else

 local toolgun=ply:GetWeapon("gmod_tool")

if IsValid(toolgun)&&toolgun.DrawHUD==blank&&toolgunHUDFunc~=nil then
 toolgun.DrawHUD=toolgunHUDFunc
 end
 toolgunHUDFunc=nil


 local hooks=hook.GetTable()["HUDPaint"]
for k,v in pairs(hooks)do
 if v==blank&&savedHooks~=nil&&savedHooks[k]~=nil then
 hook.Add("HUDPaint",k,savedHooks[k])
end
 end
 savedHooks=nil

 hook.Remove("HUDShouldDraw","wire_pod_hudshoulddraw")
hook.Remove("DrawDeathNotice","wire_pod_drawdeathnotice")
hook.Remove("HUDDrawTargetID","wire_pod_huddrawtargetid")
HUDHidden=false
 end
 end)
end
 end)

concommand.Add("wire_pod_hud_show",function(ply,cmd,args)
hideHUD=0
 end)

net.Receive("wire_pod_cursor",function()
local b=net.ReadBool()
local pnl=vgui.GetWorldPanel()
pnl:SetWorldClicker(b)
if b then RestoreCursorPosition()else RememberCursorPosition()end
 gui.EnableScreenClicker(b)

if b&&firstTimeCursor then
 LocalPlayer():ChatPrint("The owner of this vehicle has enabled your cursor using a pod controller. If it gets stuck this way, use the console command 'wire_pod_cursor_disable' to forcibly disable it.")
firstTimeCursor=false
 end
 end)

concommand.Add("wire_pod_cursor_disable",function(ply,cmd,args)
local pnl=vgui.GetWorldPanel()
pnl:SetWorldClicker(false)
gui.EnableScreenClicker(false)
end)

return
end
