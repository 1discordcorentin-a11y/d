-- oink.industries
-- lua source: lua/derma/derma.lua

local table=table
local vgui=vgui
local Msg=Msg
local setmetatable=setmetatable
local _G=_G
local gamemode=gamemode
local pairs=pairs
local isfunction=isfunction

module("derma")

Controls={}
SkinList={}

local DefaultSkin={}
local SkinMetaTable={}
local iSkinChangeIndex=1

SkinMetaTable.__index=function(self,key)

return DefaultSkin[ key]

end

local function FindPanelsByClass(SeekingClass)

local outtbl={}






local tbl=vgui.GetAll()
for k,v in pairs(tbl)do

 if v.ClassName&&v.ClassName==SeekingClass then

 table.insert(outtbl,v)

end

 end

 return outtbl

end





local function ReloadClass(classname)

local ctrl=vgui.GetControlTable(classname)
if!ctrl then return end

 local tbl=FindPanelsByClass(classname)

for k,v in pairs(tbl)do

 if!v.AllowAutoRefresh then continue end

 if v.PreAutoRefresh then
 v:PreAutoRefresh()
end

 for name,func in pairs(ctrl)do

 if!isfunction(func)then continue end

 v[ name]=func

 end

 if v.PostAutoRefresh then
 v:PostAutoRefresh()
end

 end

end




function GetControlList()

return Controls

end




function DefineControl(strName,strDescription,strTable,strBase)

local bReloading=Controls[ strName]!=nil


 strTable.Derma={
ClassName=strName,
Description=strDescription,
BaseClass=strBase
}


vgui.Register(strName,strTable,strBase)


Controls[ strName]=strTable.Derma



 _G[ strName]=strTable

 if bReloading then
 Msg("Reloaded Control: ",strName,"\n")
ReloadClass(strName)
end

 return strTable

end




function DefineSkin(strName,strDescription,strTable)

strTable.Name=strName
 strTable.Description=strDescription
 strTable.Base=strTable.Base||"Default"

if strName!="Default"then
 setmetatable(strTable,SkinMetaTable)
else
 DefaultSkin=strTable
 end

 SkinList[ strName]=strTable


 RefreshSkins()

end




function GetSkinTable()

return table.Copy(SkinList)

end




function GetDefaultSkin()

local skin=nil


 if gamemode then
 local skinname=gamemode.Call("ForceDermaSkin")
if skinname then skin=GetNamedSkin(skinname)end
 end


 if!skin then skin=DefaultSkin end

 return skin

end




function GetNamedSkin(name)

return SkinList[ name]

end




function SkinHook(strType,strName,panel,w,h)

local Skin=panel:GetSkin()
if!Skin then return end

 local func=Skin[ strType .. strName]
if!func then return end

 return func(Skin,panel,w,h)

end




function SkinTexture(strName,panel,default)

local Skin=panel:GetSkin()
if!Skin then return default end

 local Textures=Skin.tex
 if!Textures then return default end

 return Textures[ strName]||default

end




function Color(strName,panel,default)

local Skin=panel:GetSkin()
if!Skin then return default end

 return Skin[ strName]||default

end




function SkinChangeIndex()

return iSkinChangeIndex

end




function RefreshSkins()

iSkinChangeIndex=iSkinChangeIndex+1

end
