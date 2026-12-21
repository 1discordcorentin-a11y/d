-- oink.industries
-- lua source: lua/glide/sh_player.lua
local PlayerMeta=FindMetaTable("Player")
local EntityMeta=FindMetaTable("Entity")

local GetTable=EntityMeta.GetTable
local IsValid=EntityMeta.IsValid

do
 local GetVehicle=PlayerMeta.GetVehicle
 local GetParent=EntityMeta.GetParent

 function PlayerMeta:GlideGetVehicle()
local seat=GetVehicle(self)

if IsValid(seat)then
 local parent=GetParent(seat)
local tab=GetTable(parent)

if tab&&tab.IsGlideVehicle then
 return parent
 end
 end
 end
end

do
 local GetNWInt=EntityMeta.GetNWInt

 function PlayerMeta:GlideGetSeatIndex()
return GetNWInt(self,"GlideSeatIndex")
end
end
