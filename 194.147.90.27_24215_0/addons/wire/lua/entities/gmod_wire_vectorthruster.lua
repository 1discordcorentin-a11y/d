-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_vectorthruster.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Vector Thruster"
ENT.WantsTranslucency=true
ENT.WireDebugName="Vector Thruster"

function ENT:SetEffect(name)
self:SetNWString("Effect",name)
self.neteffect=WireLib.ThrusterNetEffects[ name]
end
function ENT:GetEffect()
return self:GetNWString("Effect")
end

function ENT:SetOn(boolon)
if self:IsOn()~=boolon then
 if boolon then
 if self.soundname then
 self:StopSound(self.soundname)
self:EmitSound(self.soundname)
end
 else
 if self.soundname then
 self:StopSound(self.soundname)
end
 end
 self:SetNWBool("vecon",boolon,true)
end
end
function ENT:IsOn()
return self:GetNWBool("vecon")
end

function ENT:SetMode(v)
self:SetNWInt("vecmode",v,true)
end
function ENT:GetMode()
return self:GetNWInt("vecmode")
end

function ENT:SetOffset(v)
self:SetNWVector("Offset",v,true)
end
function ENT:GetOffset(name)
return self:GetNWVector("Offset")
end

function ENT:SetNormal(v)
self:SetNWVector("vec",v)
end
function ENT:GetNormal()
return self:GetNWVector("vec")
end

 do
 function ENT:Initialize()
self.ShouldDraw=1
 self.EffectAvg=0

 local mx,mn=self:GetRenderBounds()
self:SetRenderBounds(mn+Vector(0,0,128),mx,0)
end

 function ENT:DrawTranslucent(flags)
BaseClass.DrawTranslucent(self,flags)
if self.ShouldDraw==0||!self:IsOn()then return end

 local EffectDraw=WireLib.ThrusterEffectDraw[self:GetEffect()]
if EffectDraw then EffectDraw(self)end
 end

 function ENT:Think()
BaseClass.Think(self)

self.ShouldDraw=GetConVarNumber("cl_drawthrusterseffects")

if self.ShouldDraw==0||!self:IsOn()then return end

 local EffectThink=WireLib.ThrusterEffectThink[self:GetEffect()]
if EffectThink then EffectThink(self)end
 end

 function ENT:CalcNormal()
return self:GetNormal()
end

 return
end
