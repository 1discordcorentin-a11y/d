-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_egp_hud/huddraw.lua

do
 local EGP_HUD_FirstPrint=true
 local tbl={}

local cvarHudPrint=CreateClientConVar("wire_egp_hud_print","1",true,false,"Controls whether you are notified when you connect to an EGP HUD")




local makeArray=EGP.ParentingFuncs.makeArray
 local makeTable=EGP.ParentingFuncs.makeTable

 local function scaleObject(bool,v)
local xMin,xMax,yMin,yMax,_xMul,_yMul
 if bool then
 xMin=0
 xMax=512
 yMin=0
 yMax=512
 _xMul=ScrW()
_yMul=ScrH()
else
 xMin=0
 xMax=ScrW()
yMin=0
 yMax=ScrH()
_xMul=512
 _yMul=512
 end

 local xMul=_xMul/(xMax-xMin)
local yMul=_yMul/(yMax-yMin)

if v.verticesindex then
 local r=makeArray(v,true)
for i=1,#r,2 do
 r[i]=(r[i]- xMin)*xMul
 r[i+1]=(r[i+1]- yMin)*yMul
 end
 local settings={}
if isstring(v.verticesindex)then settings={[v.verticesindex]=makeTable(v,r)}else v.vertices=makeTable(v,r)end
 v:EditObject(settings)
else
 if v.x then
 v.x=(v.x - xMin)*xMul
 end
 if v.y then
 v.y=(v.y - yMin)*yMul
 end
 if v.w then
 v.w=v.w*xMul
 end
 if v.h then
 v.h=v.h*yMul
 end
 end
 v.res=bool
 end

 local egpDraw=EGP.Draw

 local function hudPaint()
for ent in pairs(tbl)do
 if!ent||!ent:IsValid()then
 tbl[ent]=nil
 else
 if ent.RenderTable then
 if ent.gmod_wire_egp_hud then
 local resolution=ent:GetResolution(false)
local rt=ent.RenderTable

 for _,v in ipairs(rt)do
 if(v.res||false)~=resolution then
 scaleObject(!v.res,v)
end
 end

 egpDraw(ent)
else
 if!ent.NeedsUpdate then
 local mat=ent:GetEGPMatrix()
for _,obj in ipairs(ent.RenderTable)do
 local oldtex=EGP:SetMaterial(obj.material)
obj:Draw(ent,mat)
EGP:FixMaterial(oldtex)
end
 else
 egpDraw(ent)
end
 end
 end
 end
 end
 end





 local function EGP_Use()
local ent=net.ReadEntity()
if!ent||!ent:IsValid()then return end

 if net.ReadBool()then
 tbl[ent]=true

 if ent.gmod_wire_egp_hud then ent:EGP_Update()end
 hook.Add("HUDPaint","EGP_HUDPaint",hudPaint)
else
 tbl[ent]=nil

 if next(tbl)==nil then
 hook.Remove("HUDPaint","EGP_HUDPaint")
end
 end

 if cvarHudPrint:GetBool()then
 if tbl[ent]then
 if EGP_HUD_FirstPrint then
 LocalPlayer():ChatPrint("[EGP] EGP HUD Connected. NOTE: Type 'wire_egp_hud_unlink' in console to disconnect yourself from all EGP HUDs.")
EGP_HUD_FirstPrint=nil
 else
 LocalPlayer():ChatPrint("[EGP] EGP HUD Connected.")
end
 else
 LocalPlayer():ChatPrint("[EGP] EGP HUD Disconnected.")
end
 end
 end
 net.Receive("EGP_HUD_Use",EGP_Use)




concommand.Add("wire_egp_hud_unlink",function()
LocalPlayer():ChatPrint("[EGP] Disconnected from all EGP HUDs.")
tbl={}
hook.Remove("HUDPaint","EGP_HUDPaint")
net.Start("EGP_HUD_Unlink")
net.SendToServer()
end)































































































































end
