-- oink.industries
-- lua source: addons/tanktracktool/lua/entities/base_tanktracktool.lua




AddCSLuaFile()

ENT.Type="anim"
ENT.Spawnable=false
ENT.AdminOnly=true
ENT.Category="Tank Track Tool"

local tanktracktool=tanktracktool

function ENT:Initialize()
self:netvar_install()

self:SetMoveType(MOVETYPE_VPHYSICS)
self:SetSolid(SOLID_VPHYSICS)









end

function ENT:Think()
self:netvar_transmit()
end














































































































function ENT:netvar_setup()
return tanktracktool.netvar.new()
end

function ENT:netvar_install(restore)
local install,default=self:netvar_setup()
tanktracktool.netvar.install(self,install,default,restore)
end

function ENT:netvar_copy(ply,ent)
tanktracktool.netvar.copy(self,ent,ply)
end

function ENT:netvar_set(name,index,newval,forceUpdate)
return tanktracktool.netvar.setVar(self,name,index,newval,forceUpdate)
end

function ENT:netvar_get(name,index)
return tanktracktool.netvar.getVar(self,name,index)
end

function ENT:netvar_getValues()
return self.netvar.values
end

function ENT:netvar_callback(id,...)
end

function ENT:netvar_wireInputs()
end






















do




 function ENT:netvar_transmit()
if!self.netvar_syncData then
 tanktracktool.netvar.transmitData(self)
self.netvar_syncData=true
 end

 if!self.netvar_syncLink then
 tanktracktool.netvar.transmitLink(self)
self.netvar_syncLink=true
 end
 end





 function ENT:netvar_edit(name,index,newval)
local name,index,newval,diff=self:netvar_set(name,index,newval)
if!name||!diff then
 return false
 end

 tanktracktool.netvar.transmitEdit(self,name,index,newval)

return true
 end

end
