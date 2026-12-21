-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_colorer.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Colorer"
ENT.WantsTranslucency=true
ENT.WireDebugName="Colorer"

function ENT:SetupDataTables()
self:NetworkVar("Float",0,"BeamLength")
end

 do

 local color_box_size=64
 function ENT:GetWorldTipBodySize()

local w_total,h_total=surface.GetTextSize("Input color:\n255,255,255,255")


w_total=math.max(w_total,color_box_size)


local w,h=surface.GetTextSize("Target color:\n255,255,255,255")
w_total=w_total+18+math.max(w,color_box_size)
h_total=math.max(h_total,h)


h_total=h_total+18+color_box_size+18/2

 return w_total,h_total
 end

 local white=Color(255,255,255,255)
local black=Color(0,0,0,255)

local function drawColorBox(color,x,y)
surface.SetDrawColor(color.r,color.g,color.b,color.a)
surface.DrawRect(x,y,color_box_size,color_box_size)

local size=color_box_size

 surface.SetDrawColor(0,0,0)
surface.DrawLine(x,y,x+size,y)
surface.DrawLine(x+size,y,x+size,y+size)
surface.DrawLine(x+size,y+size,x,y+size)
surface.DrawLine(x,y+size,x,y)
end

 function ENT:DrawWorldTipBody(pos)

local data=self:GetOverlayData()
local inColor=istable(data)&&Color(data.r||255,data.g||255,data.b||255,data.a||255)||Color(255,255,255)

local trace=util.TraceLine({start=self:GetPos(),endpos=self:GetPos()+self:GetUp()*self:GetBeamLength(),filter={self}})

local targetColor=Color(255,255,255,255)
if IsValid(trace.Entity)then
 targetColor=trace.Entity:GetColor()
end


 local color_text=string.format("Input color:\n%d,%d,%d,%d",inColor.r,inColor.g,inColor.b,inColor.a)

local w,h=surface.GetTextSize(color_text)
draw.DrawText(color_text,"GModWorldtip",pos.min.x+pos.edgesize+w/2,pos.min.y+pos.edgesize,white,TEXT_ALIGN_CENTER)


local color_text=string.format("Target color:\n%d,%d,%d,%d",targetColor.r,targetColor.g,targetColor.b,targetColor.a)
local w2,h2=surface.GetTextSize(color_text)
draw.DrawText(color_text,"GModWorldtip",pos.max.x - w/2 - pos.edgesize,pos.min.y+pos.edgesize,white,TEXT_ALIGN_CENTER)

local h=math.max(h,h2)


local x=pos.min.x+pos.edgesize+w/2 - color_box_size/2
 local y=pos.min.y+pos.edgesize*1.5+h
 drawColorBox(inColor,x,y)



local x=pos.max.x - pos.edgesize - w/2 - color_box_size/2
 local y=pos.min.y+pos.edgesize*1.5+h
 drawColorBox(targetColor,x,y)

end


 return
end
