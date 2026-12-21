-- oink.industries
-- lua source: addons/wire/lua/weapons/gmod_tool/stools/wire_debugger.lua
TOOL.Category="Tools"
TOOL.Name="Debugger"
TOOL.Command=nil
TOOL.ConfigName=""
TOOL.Tab="Wire"

do
 language.Add("Tool.wire_debugger.name","Debugging Tool")
language.Add("Tool.wire_debugger.desc","Shows selected components info on the HUD.")
language.Add("Tool.wire_debugger.left","Add component to HUD")
language.Add("Tool.wire_debugger.right","Remove component from HUD")
language.Add("Tool.wire_debugger.reload","Clear HUD")
language.Add("Tool_wire_debugger_showports","Show overlay of ports in HUD")
language.Add("Tool_wire_debugger_orientvertical","Orient the Inputs/Outputs Vertically")
TOOL.Information={"left","right","reload"}

WireToolSetup.setToolMenuIcon("icon16/script_code.png")
end





TOOL.ClientConVar[ "showports"]="1"
TOOL.ClientConVar[ "orientvertical"]="1"

local Components={}
local UpdateLineCount
local dbg_line_cache

local function IsWire(entity)
if WireLib.HasPorts(entity)then return true end


 return false
end

local function stopDebuggingEntity(ply,ent)
for k,cmp in ipairs(Components[ply])do
 if cmp==ent then
 table.remove(Components[ply],k)



return true
 end
 end
 if!next(Components[ply])then



 Components[ply]=nil
 end
end

properties.Add("wire_debugger_start",{
MenuLabel="Debug",
MenuIcon="icon16/bug.png",
Order=500,

Filter=function(self,ent,ply)
if!IsValid(ent)then return false end
 if!IsWire(ent)then return false end
 if Components[ply]then
 for _,cmp in ipairs(Components[ply])do
 if cmp==ent then return false end
 end
 end
 return true
 end,

Action=function(self,ent)
self:MsgStart()
net.WriteEntity(ent)
self:MsgEnd()
local ply=LocalPlayer()
Components[ply]=Components[ply]||{}
table.insert(Components[ply],ent)
end,

Receive=function(self,len,ply)
local ent=net.ReadEntity()
if!self:Filter(ent,ply)then return end

 Components[ply]=Components[ply]||{}
table.insert(Components[ply],ent)
end,
})
properties.Add("wire_debugger_stop",{
MenuLabel="Stop Debugging",
MenuIcon="icon16/bug.png",
Order=500,

Filter=function(self,ent,ply)
if!IsValid(ent)then return false end
 if!IsWire(ent)then return false end
 if Components[ply]then
 for _,cmp in ipairs(Components[ply])do
 if cmp==ent then return true end
 end
 end
 return false
 end,

Action=function(self,ent)
self:MsgStart()
net.WriteEntity(ent)
self:MsgEnd()
local ply=LocalPlayer()
stopDebuggingEntity(ply,ent)
end,

Receive=function(self,len,ply)
local ent=net.ReadEntity()
if!self:Filter(ent,ply)then return end

 stopDebuggingEntity(ply,ent)
end,
})

function TOOL:LeftClick(trace)
if!trace.Entity:IsValid()then return end
 if!IsWire(trace.Entity)then return end

 local ply=self:GetOwner()
Components[ply]=Components[ply]||{}

for _,cmp in ipairs(Components[ply])do
 if cmp==trace.Entity then return end
 end

 table.insert(Components[ply],trace.Entity)

return true
end












function TOOL:RightClick(trace)
if!trace.Entity:IsValid()then return end
 if!IsWire(trace.Entity)then return end

 local ply=self:GetOwner()
if!Components[ply]then return end

 return stopDebuggingEntity(ply,trace.Entity)
end

 do
 function TOOL:DrawHUD()
if self:GetClientNumber("showports")==0 then return end
 local ent=LocalPlayer():GetEyeTraceNoCursor().Entity
 if!ent:IsValid()then return end

 local inputs,outputs=WireLib.GetPorts(ent)

if inputs&&#inputs~=0 then
 surface.SetFont("Trebuchet24")
local boxh,boxw=0,0
 for _,port in ipairs(inputs)do
 local name,tp=unpack(port)
local text=tp=="NORMAL"&&name||string.format("%s [%s]",name,tp)
port.text=text
 port.y=boxh
 local textw,texth=surface.GetTextSize(text)
if textw>boxw then boxw=textw end
 boxh=boxh+texth
 end

 local boxx,boxy=ScrW()/2-boxw-32,ScrH()/2-boxh/2
 draw.RoundedBox(8,
boxx-8,boxy-8,
boxw+16,boxh+16,
Color(109,146,129,192)
)

for _,port in ipairs(inputs)do
 surface.SetTextPos(boxx,boxy+port.y)
if port[4]then
 surface.SetTextColor(255,0,0)
else
 surface.SetTextColor(255,255,255)
end
 surface.DrawText(port.text)
port.text=nil
 port.y=nil
 end
 end

 if outputs&&#outputs~=0 then
 surface.SetFont("Trebuchet24")
local boxh,boxw=0,0
 for _,port in ipairs(outputs)do
 local name,tp=unpack(port)
local text=tp=="NORMAL"&&name||string.format("%s [%s]",name,tp)
port.text=text
 port.y=boxh
 local textw,texth=surface.GetTextSize(text)
if textw>boxw then boxw=textw end
 boxh=boxh+texth
 end

 local boxx,boxy=ScrW()/2+32,ScrH()/2-boxh/2
 draw.RoundedBox(8,
boxx-8,boxy-8,
boxw+16,boxh+16,
Color(109,146,129,192)
)

for _,port in ipairs(outputs)do
 surface.SetTextPos(boxx,boxy+port.y)
surface.SetTextColor(255,255,255)
surface.DrawText(port.text)
port.text=nil
 port.y=nil
 end
 end
 end
end

function TOOL:Reload(trace)
Components[self:GetOwner()]=nil
 do return end


end








































































































 do

 local dbg_lines={}
local dgb_orient_vert=false
 local BoxWidth=300
 local LastBoxUpdate=0

 local function DebuggerDrawHUD()
if!next(dbg_lines)then return end


 surface.SetFont("Default")


local Line_Count=0
 local ColorType=0
 local Entries={}
for _,Line in pairs(dbg_lines)do
 local CurEntry={}
CurEntry.Lines={}

local ExplodeLines=string.Explode("\n",Line)

for Index,ExplodeLine in ipairs(ExplodeLines)do
 if WireLib.Trim(ExplodeLine)~=""then

 local XPos=0
 if Index>1 then
 if dgb_orient_vert then
 if WireLib.Trim(ExplodeLine)=="OUT:"||WireLib.Trim(ExplodeLine)=="IN:"then
 XPos=17
 else
 XPos=42
 end
 else
 if CurEntry.Lines[1].LineText&&string.find(CurEntry.Lines[1].LineText,"IN:")then
 local TextPos=string.find(CurEntry.Lines[1].LineText,"IN:")-1
 XPos=surface.GetTextSize(string.Left(CurEntry.Lines[1].LineText,TextPos))
end
 end

 end

 local TrimLine={
LineText=WireLib.Trim(ExplodeLine),
OffsetPos={XPos,Line_Count*14}
}
table.insert(CurEntry.Lines,TrimLine)
Line_Count=Line_Count+1

 end
 end


 if ColorType==0 then
 CurEntry.TextColor=Color(255,255,255)
else
 CurEntry.TextColor=Color(130,255,158)
end


 table.insert(Entries,CurEntry)


ColorType=1-ColorType
 end




 if LastBoxUpdate<CurTime()then
 local LongestWidth=0
 local TextWidth
 for _,Entry in ipairs(Entries)do
 for _,Line in ipairs(Entry.Lines)do
 TextWidth=surface.GetTextSize(WireLib.Trim(Line.LineText))
TextWidth=TextWidth+Line.OffsetPos[1]

if TextWidth>LongestWidth then
 LongestWidth=TextWidth
 end
 end
 end
 BoxWidth=LongestWidth+16
 LastBoxUpdate=CurTime()+1
 end



 local MoveBox=0
 if LocalPlayer():IsValid()&&LocalPlayer():IsPlayer()then
 if IsValid(LocalPlayer():GetActiveWeapon())&&LocalPlayer():GetActiveWeapon():GetClass()=="gmod_tool"then
 MoveBox=1
 end
 else
 return
 end




 draw.RoundedBox(8,2,2+250*MoveBox,BoxWidth,Line_Count*14+16,Color(50,50,50,128))


for _,Entry in ipairs(Entries)do
 for _,Line in ipairs(Entry.Lines)do
 draw.Text({
text=WireLib.Trim(Line.LineText)||"",
font="Default",
pos={Line.OffsetPos[1]+10,250*MoveBox+10+Line.OffsetPos[2]},
color=Entry.TextColor
})

end
 end

 end
 hook.Add("HUDPaint","DebuggerDrawHUD",DebuggerDrawHUD)

net.Receive("WireDbgCount",function(netlen)
for k=net.ReadUInt(16)+1,#dbg_lines do
 dbg_lines[k]=nil
 end
 end)
net.Receive("WireDbg",function(netlen)
dgb_orient_vert=net.ReadBit()~=0
 dbg_lines[net.ReadUInt(16)]=net.ReadString()
end)

end

function TOOL.BuildCPanel(panel)
panel:Help("#Tool.wire_debugger.desc")
panel:CheckBox("#Tool_wire_debugger_showports","wire_debugger_showports")
panel:CheckBox("#Tool_wire_debugger_orientvertical","wire_debugger_orientvertical")
end
