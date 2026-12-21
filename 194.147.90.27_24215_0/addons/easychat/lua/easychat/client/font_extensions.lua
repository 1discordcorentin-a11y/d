-- oink.industries
-- lua source: addons/easychat/lua/easychat/client/font_extensions.lua


if surface.GetLuaFonts then return end


local fonts={}
local created={}
local processed={}
local bad_fonts={}
local crashing_fonts={}
local surface_CreateFont=surface.CreateFont
local surface_SetFont=surface.SetFont

local blacklisted_fonts={
defaultbold=true,
trebuchet18=true,
["clear sans medium"]=true,
hudnumber=true,
tablarge=true,
defaultsmall=true,
debugfixed=true,
tacoma=true,
dermalarge=true,
trebuchet24=true,
trebuchet=true,
consoletext=true,
dermadefault=true,
default=true,
monospace=true
}

function surface.CreateFont(font_name,font_data)
font_name=tostring(font_name)

if font_data.font&&(blacklisted_fonts[string.lower(font_data.font)]||#font_data.font>31)then
 local font=font_data.font
 font_data.font=nil
 bad_fonts[#bad_fonts+1]={font,debug.getinfo(2)}
end

 font_data.extended=true



 local success,result=pcall(surface_CreateFont,font_name,font_data)
if!success then
 crashing_fonts[font_name]=true
 end

 local font_name_lower=string.lower(font_name)
created[font_name_lower]=false
 fonts[font_name_lower]=font_data
 font_data.name=font_name

 for k,_ in pairs(processed)do
 if string.lower(tostring(k))==font_name_lower then
 processed[k]=nil
 end
 end

 return success&&result||nil
end

local function process_font(font_name)
if processed[font_name]==nil then
 processed[font_name]=true

 if!created[string.lower(font_name)]&&fonts[string.lower(font_name)]then
 created[string.lower(font_name)]=true
 end
 end
end

local default_font="DermaDefault"
function surface.SetFont(font_name)
process_font(font_name)

if system.IsLinux()&&crashing_fonts[font_name]then
 surface_SetFont(default_font)
return
 end

 return surface_SetFont(font_name)
end

local META=FindMetaTable("Panel")
local SetFontInternal=META.SetFontInternal
if SetFontInternal then
 META.SetFontInternal=function(self,font_name)
process_font(font_name)
return SetFontInternal(self,font_name)
end
end

function surface.GetLuaFonts()
return fonts
end
