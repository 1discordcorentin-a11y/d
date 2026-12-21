-- oink.industries
-- lua source: addons/wire/lua/entities/base_wire_entity.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")
ENT.Type="anim"
ENT.PrintName="Wire Unnamed Ent"
ENT.Purpose="Base for all wired SEnts"
ENT.Spawnable=false
ENT.AdminOnly=false

ENT.IsWire=true

 do
 local EntityMeta=FindMetaTable("Entity")

local wire_drawoutline=CreateClientConVar("wire_drawoutline",1,true,false)

function ENT:Initialize()
self.NextRBUpdate=CurTime()+0.25
 self.PlayerWasLookingAtMe=false
 end

 function ENT:Draw(flags)
local entsTbl=EntityMeta.GetTable(self)
entsTbl.DoNormalDraw(self,nil,nil,flags)
Wire_Render(self)
if entsTbl.GetBeamLength&&(!entsTbl.GetShowBeam||entsTbl.GetShowBeam(self))then

 Wire_DrawTracerBeam(self,1,entsTbl.GetBeamHighlight&&entsTbl.GetBeamHighlight(self)||false)
end
 end

 local WorldTip={dietime=0}
function ENT:AddWorldTip(txt)
WorldTip.dietime=SysTime()+RealFrameTime()*4
 WorldTip.ent=self
 end

 local edgesize=18


 function ENT:GetWorldTipPositions(w,h,w_body,h_body,w_footer,h_footer)
local localPly=LocalPlayer()
local pos=localPly:GetEyeTrace().HitPos
 local spos=localPly:GetShootPos()
if pos==spos then
 pos=spos+localPly:GetAimVector()*5
 end

 pos=pos:ToScreen()

pos.x=math.Round(pos.x)
pos.y=math.Round(pos.y)

w=math.min(w,ScrW()- 64)
h=math.min(h,ScrH()- 64)

local maxx=pos.x - 32
 local maxy=pos.y - 32

 if WireLib.WiringToolRenderAvoid then

 local avoidMinX=WireLib.WiringToolRenderAvoid[1]
local avoidMinY=WireLib.WiringToolRenderAvoid[2]
local avoidMaxX=WireLib.WiringToolRenderAvoid[3]
local avoidMaxY=WireLib.WiringToolRenderAvoid[4]- 8

 if maxx - w<avoidMaxX&&
maxx>avoidMinX&&
maxy - h<avoidMaxY&&
maxy>avoidMinY then


 maxx=avoidMinX - 8
 maxy=avoidMaxY -(avoidMaxY - avoidMinY)/ 2+h/ 2

 if w>ScrW()*0.4 then

 maxy=avoidMinY - 8
 end
 end
 end

 local minx=maxx - w
 local miny=maxy - h

 if minx<32 then
 maxx=32+w
 minx=32
 end

 if miny<32 then
 maxy=32+h
 miny=32
 end

 local centerx=(maxx+minx)/ 2
 local centery=(maxy+miny)/ 2

 return{min={x=minx,y=miny},
max={x=maxx,y=maxy},
center={x=centerx,y=centery},
size={w=w,h=h},
bodysize={w=w_body,h=h_body},
footersize={w=w_footer,h=h_footer},
edgesize=edgesize
}
end


 function ENT:DrawWorldTipOutline(pos)
draw.NoTexture()
surface.SetDrawColor(25,25,25,200)

local poly={
{x=pos.min.x+edgesize,y=pos.min.y,u=0,v=0},
{x=pos.max.x,y=pos.min.y,u=0,v=0},
{x=pos.max.x,y=pos.max.y - edgesize+0.5,u=0,v=0},
{x=pos.max.x - edgesize+0.5,y=pos.max.y,u=0,v=0},
{x=pos.min.x,y=pos.max.y,u=0,v=0},
{x=pos.min.x,y=pos.min.y+edgesize,u=0,v=0},
}

render.CullMode(MATERIAL_CULLMODE_CCW)
surface.DrawPoly(poly)

surface.SetDrawColor(0,0,0,255)

for i=1,5 do
 surface.DrawLine(poly[i].x,poly[i].y,poly[i+1].x,poly[i+1].y)
end
 surface.DrawLine(poly[6].x,poly[6].y,poly[1].x,poly[1].y)
end

 local function getWireName(ent)
local name=ent:GetNW2String("WireName")
if!name||name==""then return ent.PrintName else return name end
 end


 function ENT:GetWorldTipBodySize()
local data=self:GetOverlayData()
if!(istable(data)&&isstring(data.txt))then return 0,0 end
 return surface.GetTextSize(data.txt)
end


 function ENT:DrawWorldTipBody(pos)
local data=self:GetOverlayData()
if!(istable(data)&&isstring(data.txt)&&data.txt~="")then return end
 draw.DrawText(data.txt,"GModWorldtip",pos.center.x,pos.min.y+edgesize/2,color_white,TEXT_ALIGN_CENTER)
end


 function ENT:DrawWorldTip()
surface.SetFont("GModWorldtip")

local class=getWireName(self).. " [".. self:EntIndex().. "]"

local name
 if CPPI then
 local owner=self:CPPIGetOwner()
name=string.format("(%s)",isentity(owner)&&IsValid(owner)&&owner:Nick()||"World")
else
 name="(".. self:GetPlayerName().. ")"
end

 local w_body,h_body=self:GetWorldTipBodySize()
local w_class,h_class=surface.GetTextSize(class)
local w_name,h_name=surface.GetTextSize(name)

local w_total=w_body
 local h_total=h_body

 local w_footer,h_footer=0,0

 local info_requires_multiline=false
 if w_total<w_class+w_name - edgesize then
 info_requires_multiline=true

 w_footer=math.max(w_total,w_class,w_name)
h_footer=h_class+h_name+edgesize+8

 w_total=w_footer
 h_total=h_total+h_footer
 else
 w_footer=math.max(w_total,w_class+8+w_name)
h_footer=math.max(h_class,h_name)+edgesize+8

 w_total=w_footer
 h_total=h_total+h_footer
 end

 if h_body==0 then h_total=h_total - h_body - edgesize end

 local pos=self:GetWorldTipPositions(w_total+edgesize*2,h_total+edgesize,
w_body,h_body,
w_footer,h_footer)

self:DrawWorldTipOutline(pos)

local offset=pos.min.y
 if h_body>0 then
 self:DrawWorldTipBody(pos)
offset=offset+h_body+edgesize

 surface.SetDrawColor(0,0,0,255)
surface.DrawLine(pos.min.x,offset,pos.max.x,offset)
end

 if info_requires_multiline then
 draw.DrawText(class,"GModWorldtip",pos.center.x,offset+8,color_white,TEXT_ALIGN_CENTER)
draw.DrawText(name,"GModWorldtip",pos.center.x,offset+h_class+16,color_white,TEXT_ALIGN_CENTER)
else
 draw.DrawText(class,"GModWorldtip",pos.min.x+edgesize,offset+16,color_white)
draw.DrawText(name,"GModWorldtip",pos.min.x+pos.size.w - w_name - edgesize,offset+16,color_white)
end
 end

 local cl_drawworldtooltips=CreateConVar("cl_drawworldtooltips","1",{FCVAR_ARCHIVE})
hook.Add("HUDPaint","wire_draw_world_tips",function()
if!cl_drawworldtooltips:GetBool()then return end
 if SysTime()>WorldTip.dietime then return end

 local ent=WorldTip.ent
 if!IsValid(ent)then return end

 ent:DrawWorldTip()
end)


function ENT:BeingLookedAtByLocalPlayer()
local trbool=BaseClass.BeingLookedAtByLocalPlayer(self)
local self_table=self:GetTable()

if self_table.PlayerWasLookingAtMe~=trbool then
 net.Start("wire_overlay_request")
if trbool then
 net.WriteBool(true)
net.WriteEntity(self)
net.WriteFloat(self_table.OverlayData&&self_table.OverlayData.__time||0)
else
 net.WriteBool(false)
end
 net.SendToServer()
self_table.PlayerWasLookingAtMe=trbool
 end

 return trbool
 end

 local looked_at


 hook.Add("Think","wire_base_lookedatbylocalplayer",function()
local ply=LocalPlayer()
if!IsValid(ply)then
 looked_at=nil
 return
 end

 local cur_ent=ply:GetEyeTrace().Entity

 if cur_ent~=looked_at&&IsValid(looked_at)&&looked_at.IsWire then
 looked_at:BeingLookedAtByLocalPlayer()
end

 if IsValid(cur_ent)&&cur_ent.IsWire&&cur_ent:BeingLookedAtByLocalPlayer()then
 looked_at=cur_ent
 else
 looked_at=nil
 end
 end)

function ENT:DoNormalDraw(nohalo,notip,flags)
self:DrawModel(flags)

if looked_at==self then
 if!nohalo&&wire_drawoutline:GetBool()then
 self:DrawEntityOutline()
end

 if!notip then
 self:AddWorldTip()
end
 end
 end

 function ENT:Think()
if!EntityMeta.IsDormant(self)then
 local tab=EntityMeta.GetTable(self)

if CurTime()>=(tab.NextRBUpdate||0)then

 tab.NextRBUpdate=CurTime()+10
 Wire_UpdateRenderBounds(self)
end
 end
 end

 local halos={}
local halos_inv={}

function ENT:DrawEntityOutline()
if halos_inv[self]then return end
 halos[#halos+1]=self
 halos_inv[self]=true
 end

 local color_halo=Color(100,100,255)

hook.Add("PreDrawHalos","Wiremod_overlay_halos",function()
if halos[1]==nil then return end
 halo.Add(halos,color_halo,3,3,1,true,true)
halos={}
halos_inv={}
end)






function ENT:GetOverlayText()
local name=self:GetNW2String("WireName")
if name==""then name=self.PrintName end
 local header="- ".. name .. " -"

local data=self:GetOverlayData()
if data&&data.txt then
 return header .. "\n".. data.txt
 else
 return header
 end
 end




 net.Receive("wire_overlay_data",function(len)
local ent=net.ReadEntity()
if IsValid(ent)then
 ent.OverlayData=net.ReadTable()
end
 end)
end










function ENT:SetOverlayText(txt)
local overlayData=self.OverlayData

 if!overlayData then
 overlayData={}
self.OverlayData=overlayData
 end

 if txt&&#txt>12000 then
 txt=string.sub(txt,1,12000)
end

 if txt==overlayData.txt then return end

 overlayData.txt=txt
 overlayData.__time=CurTime()
end

function ENT:SetOverlayData(data)
if data&&data.txt&&#data.txt>12000 then
 data.txt=string.sub(data.txt,1,12000)
end
 self.OverlayData=data
 self.OverlayData.__time=CurTime()
end

function ENT:GetOverlayData()
return self.OverlayData
end

 do return end
