-- oink.industries
-- lua source: lua/includes/modules/gamemode.lua

local gmod=gmod
local Msg=Msg
local hook=hook
local table=table
local baseclass=baseclass





module("gamemode")

local GameList={}





function Register(t,name,derived)

local CurrentGM=gmod.GetGamemode()

if CurrentGM then

 if CurrentGM.FolderName==name then
 table.Merge(CurrentGM,t)
Call("OnReloaded")
end

 if CurrentGM.BaseClass&&CurrentGM.BaseClass.FolderName==name then
 table.Merge(CurrentGM.BaseClass,t)
Call("OnReloaded")
end

 end


 if name!="base"then

 local basetable=Get(derived)
if basetable then
 t=table.Inherit(t,basetable)
else
 Msg("Warning: Couldn't find derived gamemode (",derived,")\n")
end

 end

 GameList[ name]=t







 baseclass.Set("gamemode_".. name,t)

end





function Get(name)
return GameList[ name]
end





local currentGM
function Call(name,...)

if!currentGM then
 currentGM=gmod.GetGamemode()
end


 if currentGM&&currentGM[name]==nil then return false end

 return hook.Call(name,currentGM,...)

end
