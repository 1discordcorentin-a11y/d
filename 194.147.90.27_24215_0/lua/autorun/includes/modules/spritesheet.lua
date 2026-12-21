-- oink.industries
-- lua source: lua/autorun/includes/modules/spritesheet.lua
















local surface=surface
local table=table

_G.spritesheet={}

local icons={}













local function registerIcon(icon)
local name=icon.name
 if!name then
 MsgN("Icon has no name")
return false
 end

 local mat=icon.mat
 if!mat||mat:IsError()then
 MsgN("Icon '".. name .. "' uses an invalid material '".. mat:GetName().. "'")
return false
 end


 local mw,mh=mat:Width(),mat:Height()
local xoffset,yoffset=icon.xoffset||0,icon.yoffset||0
 local umin,vmin=xoffset/ mw,yoffset/ mh
 local umax,vmax=umin+(icon.w/ mw),vmin+(icon.h/ mh)

icon.umin=umin
 icon.umax=umax
 icon.vmin=vmin
 icon.vmax=vmax


 icon.xoffset=nil
 icon.yoffset=nil

 return true
end




function spritesheet.Register(iconTbl)
iconTbl=table.Copy(iconTbl||{})


if#iconTbl==0 then
 iconTbl={iconTbl}
end


 for _,icon in ipairs(iconTbl)do
 local valid=registerIcon(icon)
if valid then
 icons[icon.name]=icon
 end
 end

 return true
end




function spritesheet.GetIconSize(name)
local icon=icons[name]
if!icon then
 MsgN("Invalid icon '".. tostring(name).. "' passed into spritesheet.GetIconSize!")
return
 end

 return icon.w,icon.h
end

function spritesheet.DrawIcon(name,x,y,w,h,color)
local icon=icons[name]
if!icon then
 MsgN("Invalid icon '".. tostring(name).. "' passed into spritesheet.DrawIcon!")
return
 end

 if color then surface.SetDrawColor(color)end
 surface.SetMaterial(icon.mat)
surface.DrawTexturedRectUV(x,y,w,h,
icon.umin,icon.vmin,icon.umax,icon.vmax)
end
