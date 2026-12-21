-- oink.industries
-- lua source: addons/wire/lua/entities/gmod_wire_thruster.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_wire_entity")
ENT.PrintName="Wire Thruster"
ENT.WantsTranslucency=true
ENT.WireDebugName="Thruster"

WireLib.ThrusterNetEffects={
["fire_smoke"]=true
}

function ENT:SetEffect(name)
self:SetNWString("Effect",name)
self.neteffect=WireLib.ThrusterNetEffects[ name]
end
function ENT:GetEffect(name)
return self:GetNWString("Effect")
end

function ENT:SetOn(boolon)
self:SetNWBool("On",boolon,true)
end
function ENT:IsOn(name)
return self:GetNWBool("On")
end

function ENT:SetOffset(v)
self:SetNWVector("Offset",v,true)
end
function ENT:GetOffset(name)
return self:GetNWVector("Offset")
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
return(self:LocalToWorld(self:GetOffset())- self:GetPos()):GetNormalized()
end

 return
end
