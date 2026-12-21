-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_expression2/core/cl_hologram.lua

local holoDisplayCVar=CreateConVar("wire_holograms_display_owners_maxdist","-1",{FCVAR_REPLICATED})
local holoDisplayCVarCL=CreateClientConVar("wire_holograms_display_owners_maxdist_cl","-1",true,false,
"The maximum distance that wire_holograms_display_owners will allow names to be seen. -1 for original function.",-1,32768)

local function WireHologramsShowOwners()
local finalCVar=0

 local cva=holoDisplayCVar:GetInt()
local cvb=holoDisplayCVarCL:GetInt()

if cva==-1 then
 finalCVar=cvb
 else
 if cvb>=0 then
 finalCVar=math.min(cva,cvb)
else
 finalCVar=cva
 end
 end

 local entList={}

if finalCVar>0 then
 local holoDisplayDist=finalCVar^2
 local eyePos=EyePos()

for _,ent in ipairs(ents.FindByClass("gmod_wire_hologram"))do
 if eyePos:DistToSqr(ent:GetPos())<holoDisplayDist then entList[#entList+1]=ent end
 end
 elseif finalCVar==-1 then


 entList=ents.FindByClass("gmod_wire_hologram")
end

 local names=setmetatable({},{__index=function(t,ply)
local name=ply:IsValid()&&ply:Nick()||"(disconnected)"
t[ply]=name

 return name
 end})

surface.SetFont("DebugOverlay")

for _,ent in ipairs(entList)do
 local vec=ent:GetPos():ToScreen()

if vec.visible then
 local text=names[ent:GetPlayer()]
local w,h=surface.GetTextSize(text)

surface.SetTextColor(255,0,0)
surface.SetTextPos(vec.x - w/ 2,vec.y - h/ 2)
surface.DrawText(text)

local text2=ent.steamid
 local w2,h2=surface.GetTextSize(text2)

surface.SetTextColor(255,0,0)
surface.SetTextPos(vec.x - w2/ 2,vec.y+h/ 2)
surface.DrawText(text2)
end
 end
end

local display_owners=false

concommand.Add("wire_holograms_display_owners",function()
display_owners=!display_owners

 if display_owners then
 hook.Add("HUDPaint","wire_holograms_showowners",WireHologramsShowOwners)
else
 hook.Remove("HUDPaint","wire_holograms_showowners")
end
end)
