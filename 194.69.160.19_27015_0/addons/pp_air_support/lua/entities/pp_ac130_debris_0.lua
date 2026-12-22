-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_ac130_debris.lua
if SERVER then AddCSLuaFile() end
ENT.Type="anim"
ENT.Base="base_anim"
ENT.PrintName="Débris AC-130"
ENT.Spawnable=false
ENT.RenderGroup=RENDERGROUP_TRANSLUCENT
function ENT:SetupDataTables() self:NetworkVar("Float",0,"FadeAt") end
if SERVER then
 function ENT:Initialize()
  self:SetModel("models/gibs/helicopter_brokenpiece_0"..math.random(1,3)..".mdl")
  self:PhysicsInit(SOLID_VPHYSICS) self:SetMoveType(MOVETYPE_VPHYSICS)
  self:SetSolid(SOLID_VPHYSICS) self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
  self:SetRenderMode(RENDERMODE_TRANSALPHA) self:SetFadeAt(CurTime()+30)
  local phys=self:GetPhysicsObject()
  if IsValid(phys) then phys:Wake() phys:SetMass(40) end
  self:Ignite(30)
  SafeRemoveEntityDelayed(self,33)
 end
 function ENT:Think()
  if CurTime()>=self:GetFadeAt() then self:Extinguish() self:DrawShadow(false) end
  self:NextThink(CurTime()+.25) return true
 end
else
 function ENT:DrawTranslucent()
  local old=render.GetBlend()
  render.SetBlend(old*math.Clamp((self:GetFadeAt()+3-CurTime())/3,0,1))
  self:DrawModel() render.SetBlend(old)
 end
end

