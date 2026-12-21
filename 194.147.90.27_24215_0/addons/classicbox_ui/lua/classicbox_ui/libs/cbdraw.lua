-- oink.industries
-- lua source: addons/classicbox_ui/lua/classicbox_ui/libs/cbdraw.lua
local cbdraw={}

local TEXT_ALIGN_CENTER=TEXT_ALIGN_CENTER
local TEXT_ALIGN_RIGHT=TEXT_ALIGN_RIGHT
local TEXT_ALIGN_BOTTOM=TEXT_ALIGN_BOTTOM

function cbdraw.CreateFont(name,data,shadow_blursize)
surface.CreateFont(name,data)

data.blursize=shadow_blursize
 surface.CreateFont(name .. "_Shadow",data)
end

function cbdraw.SimpleText(text,x,y,color,font,shadow_font,shadow_destiny,xalign,yalign)
font=font||"CBFont"
shadow_font=shadow_font||"CBFont_Shadow"
shadow_destiny=shadow_destiny||3

 surface.SetFont(shadow_font)
local w,h=surface.GetTextSize(text)

if xalign==TEXT_ALIGN_CENTER then
 x=x - w/ 2
 elseif xalign==TEXT_ALIGN_RIGHT then
 x=x - w
 end

 if yalign==TEXT_ALIGN_CENTER then
 y=y - h/ 2
 elseif yalign==TEXT_ALIGN_BOTTOM then
 y=y - h
 end

 surface.SetTextColor(0,0,0)

for i=1,shadow_destiny do
 surface.SetTextPos(x,y)
surface.DrawText(text)
end

 surface.SetFont(font)
surface.SetTextPos(x,y)

if color then
 surface.SetTextColor(color.r,color.g,color.b,color.a)
else
 surface.SetTextColor(255,255,255,255)
end

 surface.DrawText(text)

return w,h
end

function cbdraw.DrawText(text,x,y,...)
local columns=string.Explode("\n",text)

for _,column in ipairs(columns)do
 y=y+select(2,cbdraw.SimpleText(column,x,y,...))
end
end

function cbdraw.ScreenScale(size,resolution)
local width=ScrW()
return math.min(size*math.max(width/(resolution||1920),0.85),width)
end

function cbdraw.ScreenScaleH(size,resolution)
local height=ScrH()
return math.min(size*math.max(height/(resolution||1080),0.85),height)
end

return cbdraw
