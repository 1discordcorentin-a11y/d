-- oink.industries
-- lua source: lua/includes/modules/draw.lua

local string=string
local surface=surface
local math=math
local Color=Color
local tostring=tostring
local color_white=color_white

module("draw")





TEXT_ALIGN_LEFT=0
TEXT_ALIGN_CENTER=1
TEXT_ALIGN_RIGHT=2
TEXT_ALIGN_TOP=3
TEXT_ALIGN_BOTTOM=4




local tex_corner8=surface.GetTextureID("gui/corner8")
local tex_corner16=surface.GetTextureID("gui/corner16")
local tex_corner32=surface.GetTextureID("gui/corner32")
local tex_corner64=surface.GetTextureID("gui/corner64")
local tex_corner512=surface.GetTextureID("gui/corner512")
local tex_white=surface.GetTextureID("vgui/white")

local CachedFontHeights={}





function GetFontHeight(font)

if CachedFontHeights[ font]!=nil then
 return CachedFontHeights[ font]
end

 surface.SetFont(font)
local w,h=surface.GetTextSize("W")
CachedFontHeights[ font]=h

 return h

end






function SimpleText(text,font,x,y,colour,xalign,yalign)

text=tostring(text)
font=font||"DermaDefault"
x=x||0
 y=y||0
 xalign=xalign||TEXT_ALIGN_LEFT
 yalign=yalign||TEXT_ALIGN_TOP

 surface.SetFont(font)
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

 surface.SetTextPos(math.ceil(x),math.ceil(y))

if colour!=nil then
 surface.SetTextColor(colour.r,colour.g,colour.b,colour.a)
else
 surface.SetTextColor(255,255,255,255)
end

 surface.DrawText(text)

return w,h

end






function SimpleTextOutlined(text,font,x,y,colour,xalign,yalign,outlinewidth,outlinecolour)

local steps=(outlinewidth*2)/ 3
 if steps<1 then steps=1 end

 for _x=-outlinewidth,outlinewidth,steps do
 for _y=-outlinewidth,outlinewidth,steps do
 SimpleText(text,font,x+_x,y+_y,outlinecolour,xalign,yalign)
end
 end

 return SimpleText(text,font,x,y,colour,xalign,yalign)

end






local gmatch=string.gmatch
local find=string.find
local ceil=math.ceil
local GetTextSize=surface.GetTextSize
local max=math.max
function DrawText(text,font,x,y,colour,xalign)

if font==nil then font="DermaDefault"end
 if text!=nil then text=tostring(text)end
 if x==nil then x=0 end
 if y==nil then y=0 end

 local curX=x
 local curY=y

 surface.SetFont(font)
local sizeX,lineHeight=GetTextSize("\n")
local tabWidth=50

 for str in gmatch(text,"[^\n]*")do
 if#str>0 then
 if find(str,"\t")then
 for tabs,str2 in gmatch(str,"(\t*)([^\t]*)")do
 curX=ceil((curX+tabWidth*max(#tabs - 1,0))/ tabWidth)*tabWidth

 if#str2>0 then
 SimpleText(str2,font,curX,curY,colour,xalign)

local w,_=GetTextSize(str2)
curX=curX+w
 end
 end
 else
 SimpleText(str,font,curX,curY,colour,xalign)
end
 else
 curX=x
 curY=curY+(lineHeight/ 2)
end
 end
end






function RoundedBox(bordersize,x,y,w,h,color)

return RoundedBoxEx(bordersize,x,y,w,h,color,true,true,true,true)

end






function RoundedBoxEx(bordersize,x,y,w,h,color,tl,tr,bl,br)

surface.SetDrawColor(color.r,color.g,color.b,color.a)


if bordersize<=0 then
 surface.DrawRect(x,y,w,h)
return
 end

 x=math.Round(x)
y=math.Round(y)
w=math.Round(w)
h=math.Round(h)
bordersize=math.min(math.Round(bordersize),math.floor(w/ 2),math.floor(h/ 2))


surface.DrawRect(x+bordersize,y,w - bordersize*2,h)
surface.DrawRect(x,y+bordersize,bordersize,h - bordersize*2)
surface.DrawRect(x+w - bordersize,y+bordersize,bordersize,h - bordersize*2)

local tex=tex_corner8
 if bordersize>8 then tex=tex_corner16 end
 if bordersize>16 then tex=tex_corner32 end
 if bordersize>32 then tex=tex_corner64 end
 if bordersize>64 then tex=tex_corner512 end

 surface.SetTexture(tex)

if tl then
 surface.DrawTexturedRectUV(x,y,bordersize,bordersize,0,0,1,1)
else
 surface.DrawRect(x,y,bordersize,bordersize)
end

 if tr then
 surface.DrawTexturedRectUV(x+w - bordersize,y,bordersize,bordersize,1,0,0,1)
else
 surface.DrawRect(x+w - bordersize,y,bordersize,bordersize)
end

 if bl then
 surface.DrawTexturedRectUV(x,y+h -bordersize,bordersize,bordersize,0,1,1,0)
else
 surface.DrawRect(x,y+h - bordersize,bordersize,bordersize)
end

 if br then
 surface.DrawTexturedRectUV(x+w - bordersize,y+h - bordersize,bordersize,bordersize,1,1,0,0)
else
 surface.DrawRect(x+w - bordersize,y+h - bordersize,bordersize,bordersize)
end

end






function WordBox(bordersize,x,y,text,font,color,fontcolor,xalign,yalign)

surface.SetFont(font)
local w,h=surface.GetTextSize(text)

if xalign==TEXT_ALIGN_CENTER then
 x=x -(bordersize+w/ 2)
elseif xalign==TEXT_ALIGN_RIGHT then
 x=x -(bordersize*2+w)
end

 if yalign==TEXT_ALIGN_CENTER then
 y=y -(bordersize+h/ 2)
elseif yalign==TEXT_ALIGN_BOTTOM then
 y=y -(bordersize*2+h)
end

 RoundedBox(bordersize,x,y,w+bordersize*2,h+bordersize*2,color)

surface.SetTextColor(fontcolor.r,fontcolor.g,fontcolor.b,fontcolor.a)
surface.SetTextPos(x+bordersize,y+bordersize)
surface.DrawText(text)

return w+bordersize*2,h+bordersize*2

end





function Text(tab)

return SimpleText(tab.text,tab.font,tab.pos[ 1],tab.pos[ 2],tab.color,tab.xalign,tab.yalign)

end




function TextShadow(tab,distance,alpha)

alpha=alpha||200

 local color=tab.color
 local pos=tab.pos
 tab.color=Color(0,0,0,alpha)
tab.pos={pos[ 1]+distance,pos[ 2]+distance}

Text(tab)

tab.color=color
 tab.pos=pos

 return Text(tab)

end





function TexturedQuad(tab)

local color=tab.color||color_white

 surface.SetTexture(tab.texture)
surface.SetDrawColor(color.r,color.g,color.b,color.a)
surface.DrawTexturedRect(tab.x,tab.y,tab.w,tab.h)

end

function NoTexture()
surface.SetTexture(tex_white)
end
