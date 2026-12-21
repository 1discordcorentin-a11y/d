-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_hudindicator/cl_init.lua
include('shared.lua')

local hudindicators={}

local hudx=22
local hudy=200
local nextupdate=0

local dtextheight=draw.GetFontHeight("Default")

local pbarheight=dtextheight+16

local offsety={32,32,32,92+dtextheight,60+dtextheight}

local fullcircletexid=surface.GetTextureID("hudindicator/hi_fullcircle")
local semicircletexid=surface.GetTextureID("hudindicator/hi_semicircle")




function ENT:ClientCheckRegister()
local ply=LocalPlayer()
local plyuid=ply:UniqueID()
return ply~=self:GetPlayer()&&!self:GetNWBool(plyuid)
end




function HUDIndicator_GetCurrentRegistered()
local registered={}
for eindex,_ in pairs(hudindicators)do
 local ent=ents.GetByIndex(eindex)
if IsValid(ent)then
 if ent:ClientCheckRegister()then
 local entry={}
entry.EIndex=eindex
 entry.Description=hudindicators[eindex].Description
 table.insert(registered,entry)
end
 end
 end

 return registered
end

local function DrawHUDIndicators()
if!IsValid(LocalPlayer())||!LocalPlayer():Alive()then return end

 local currenty=hudy


 for index,indinfo in SortedPairsByMemberValue(hudindicators,"Description")do
 local ent=Entity(index)

if IsValid(ent)then
 if!indinfo.HideHUD&&indinfo.Ready then
 local txt=indinfo.FullText||""

if indinfo.Style==0 then
 draw.WordBox(8,hudx,currenty,txt,"Default",Color(50,50,75,192),Color(255,255,255,255))
elseif indinfo.Style==1 then
 draw.WordBox(8,hudx,currenty,txt,"Default",indinfo.DisplayColor,indinfo.TextColor)
elseif indinfo.Style==2 then



 local startx=hudx


 local pbarwidth=indinfo.BoxWidth
 local w1=indinfo.W1
 local w2=indinfo.W2
 if indinfo.Factor>0 then
 local BColor=indinfo.BColor
 surface.SetDrawColor(BColor.r,BColor.g,BColor.b,160)
surface.DrawRect(startx,currenty,w1,pbarheight)
startx=w1+hudx
 end

 if indinfo.Factor<1 then
 local AColor=indinfo.AColor
 surface.SetDrawColor(AColor.r,AColor.g,AColor.b,160)
surface.DrawRect(startx,currenty,w2,pbarheight)
end


 draw.SimpleText(txt,"Default",hudx+(pbarwidth/ 2),currenty+(pbarheight/ 2),Color(255,255,255,255),1,1)
elseif indinfo.Style==3 then
 draw.RoundedBox(8,hudx,currenty,indinfo.BoxWidth,88+dtextheight,Color(50,50,75,192))

surface.SetTexture(fullcircletexid)
surface.DrawTexturedRect(hudx+8,currenty+8,64,64)

local startx=hudx+40
 local starty=currenty+40
 surface.SetDrawColor(0,0,0,255)
surface.DrawLine(startx,starty,startx+indinfo.LineX,starty+indinfo.LineY)


draw.SimpleText(txt,"Default",hudx+(indinfo.BoxWidth/ 2),currenty+72+(pbarheight/ 2),Color(255,255,255,255),1,1)
elseif indinfo.Style==4 then
 draw.RoundedBox(8,hudx,currenty,indinfo.BoxWidth,56+dtextheight,Color(50,50,75,192))

surface.SetTexture(semicircletexid)
surface.DrawTexturedRect(hudx+8,currenty+8,64,32)

local startx=hudx+40
 local starty=currenty+39
 surface.SetDrawColor(0,0,0,255)
surface.DrawLine(startx,starty,startx+indinfo.LineX,starty+indinfo.LineY)


draw.SimpleText(txt,"Default",hudx+(indinfo.BoxWidth/ 2),currenty+40+(pbarheight/ 2),Color(255,255,255,255),1,1)
end


 currenty=currenty+offsety[indinfo.Style+1]
end
 else

 hudindicators[index]=nil
 end
 end
end
hook.Add("HUDPaint","DrawHUDIndicators",DrawHUDIndicators)

local function HUDFormatDescription(eindex)


local indinfo=hudindicators[eindex]
if indinfo.ShowValue==0 then
 hudindicators[eindex].FullText=indinfo.Description
 elseif indinfo.ShowValue==1 then
 hudindicators[eindex].FullText=indinfo.Description.." ("..string.format("%.1f",((indinfo.Factor||0)*100)).."%)"
elseif indinfo.ShowValue==2 then

 hudindicators[eindex].FullText=indinfo.Description.." ("..string.format("%g",math.Round((indinfo.Value||0)*100)/ 100)..")"
end



 surface.SetFont("Default")
local textwidth,_=surface.GetTextSize(hudindicators[eindex].FullText||"")

if indinfo.Style==1 then
 local ent=ents.GetByIndex(eindex)
if IsValid(ent)then
 local c=ent:GetColor()
c.a=160
 hudindicators[eindex].DisplayColor=c

 local textcolor=Color(255,255,255,255)
if c.r>=192&&c.g>=192&&c.b>=192 then

 textcolor=Color(32,32,32,255)
end

 hudindicators[eindex].TextColor=textcolor
 end
 elseif indinfo.Style==2 then
 local pbarwidth=math.max(textwidth+16,100)
hudindicators[eindex].BoxWidth=pbarwidth
 hudindicators[eindex].W1=math.floor((indinfo.Factor||0)*pbarwidth)
hudindicators[eindex].W2=math.ceil(pbarwidth - hudindicators[eindex].W1)
elseif indinfo.Style==3 then
 local ang=math.rad(math.fmod((indinfo.Factor||0)*360+(indinfo.FullCircleAngle||0),360))
hudindicators[eindex].LineX=math.cos(ang)*32
 hudindicators[eindex].LineY=math.sin(ang)*32
 hudindicators[eindex].BoxWidth=math.max(textwidth+16,80)
elseif indinfo.Style==4 then
 local ang=math.rad((indinfo.Factor||0)*180+180)
hudindicators[eindex].LineX=math.cos(ang)*32
 hudindicators[eindex].LineY=math.sin(ang)*32
 hudindicators[eindex].BoxWidth=math.max(textwidth+16,80)
end
end




local function CheckHITableElement(eindex)
if!hudindicators[eindex]then
 hudindicators[eindex]={}
end
end


local function HUDIndicatorRegister(um)
local eindex=um:ReadShort()
CheckHITableElement(eindex)

hudindicators[eindex].Description=um:ReadString()
hudindicators[eindex].ShowValue=um:ReadShort()
local tempstyle=um:ReadShort()
if hudindicators[eindex].Style~=tempstyle then
 hudindicators[eindex].Ready=false
 end
 hudindicators[eindex].Style=tempstyle

 if!hudindicators[eindex].Factor then
 hudindicators[eindex].Factor=0
 hudindicators[eindex].Value=0
 hudindicators[eindex].HideHUD=false
 hudindicators[eindex].BoxWidth=100
 end
 HUDFormatDescription(eindex)
end
usermessage.Hook("HUDIndicatorRegister",HUDIndicatorRegister)

local function HUDIndicatorUnRegister(um)
local eindex=um:ReadShort()
hudindicators[eindex]=nil
end
usermessage.Hook("HUDIndicatorUnRegister",HUDIndicatorUnRegister)

local function HUDIndicatorFactor(um)
local eindex=um:ReadShort()
CheckHITableElement(eindex)

hudindicators[eindex].Factor=um:ReadFloat()
hudindicators[eindex].Value=um:ReadFloat()
HUDFormatDescription(eindex)
end
usermessage.Hook("HUDIndicatorFactor",HUDIndicatorFactor)

local function HUDIndicatorHideHUD(um)
local eindex=um:ReadShort()
CheckHITableElement(eindex)

hudindicators[eindex].HideHUD=um:ReadBool()
end
usermessage.Hook("HUDIndicatorHideHUD",HUDIndicatorHideHUD)

local function HUDIndicatorStylePercent(um)
local eindex=um:ReadShort()
local ainfo=string.Explode("|",um:ReadString())
local binfo=string.Explode("|",um:ReadString())
CheckHITableElement(eindex)

hudindicators[eindex].AColor={r=ainfo[1],g=ainfo[2],b=ainfo[3]}
hudindicators[eindex].BColor={r=binfo[1],g=binfo[2],b=binfo[3]}
end
usermessage.Hook("HUDIndicatorStylePercent",HUDIndicatorStylePercent)

local function HUDIndicatorStyleFullCircle(um)
local eindex=um:ReadShort()
CheckHITableElement(eindex)

hudindicators[eindex].FullCircleAngle=um:ReadFloat()
HUDFormatDescription(eindex)
end
usermessage.Hook("HUDIndicatorStyleFullCircle",HUDIndicatorStyleFullCircle)


local function HUDIndicatorCheck()
if CurTime()<nextupdate then return end

 nextupdate=CurTime()+0.20

 hudx=math.Clamp(GetConVarNumber("wire_hudindicator_hudx")||22,0,ScrW()- 50)
hudy=math.Clamp(GetConVarNumber("wire_hudindicator_hudy")||200,0,ScrH()- 100)


for eindex,indinfo in pairs(hudindicators)do
 if!indinfo.Ready then
 if indinfo.Style==0 then
 hudindicators[eindex].Ready=true
 elseif indinfo.Style==1 then
 hudindicators[eindex].Ready=(indinfo.DisplayColor&&indinfo.TextColor)
elseif indinfo.Style==2 then
 hudindicators[eindex].Ready=(indinfo.BoxWidth&&indinfo.W1&&indinfo.W2&&indinfo.AColor&&indinfo.BColor)
elseif indinfo.Style==3 then
 hudindicators[eindex].Ready=(indinfo.BoxWidth&&indinfo.LineX&&indinfo.LineY&&indinfo.FullCircleAngle)
elseif indinfo.Style==4 then
 hudindicators[eindex].Ready=(indinfo.BoxWidth&&indinfo.LineX&&indinfo.LineY)
end
 end
 end
end
hook.Add("Think","WireHUDIndicatorCVarCheck",HUDIndicatorCheck)
