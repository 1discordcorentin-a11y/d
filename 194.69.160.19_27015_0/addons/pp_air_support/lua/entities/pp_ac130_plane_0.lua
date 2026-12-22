-- oink.industries
-- lua source: addons/pp_air_support/lua/entities/pp_ac130_plane.lua
if SERVER then AddCSLuaFile() end
ENT.Type="anim" ENT.Base="base_anim" ENT.PrintName="AC-130 / FIMNet"
ENT.Spawnable=false
ENT.RenderGroup=RENDERGROUP_TRANSLUCENT
function ENT:SetupDataTables()
 self:NetworkVar("Float",0,"FlightStart")
 self:NetworkVar("Float",1,"FadeOutStart")
 self:NetworkVar("Float",2,"FlightFadeInSeconds")
 self:NetworkVar("Float",3,"FlightExitSeconds")
 self:NetworkVar("Int",0,"HullHP")
end

function ENT:GetMissileOffset() return self:OBBCenter() end
function ENT:TestCollision(start,delta,isbox,extents)
 if SERVER then return true end

 local mins,maxs=self:OBBMins(),self:OBBMaxs()
 if isbox then
  local a=self:GetAngles()
  local function extent(axis) return math.abs(axis.x)*extents.x+math.abs(axis.y)*extents.y+math.abs(axis.z)*extents.z end
  local expand=Vector(extent(a:Forward()),extent(a:Right()),extent(a:Up()))
  mins,maxs=mins-expand,maxs+expand
 end
 local pos,normal,fraction=util.IntersectRayWithOBB(start,delta,self:GetPos(),self:GetAngles(),mins,maxs)
 if pos then return {HitPos=pos,Normal=normal,Fraction=fraction} end
 return false
end
if SERVER then
 function ENT:Initialize()
  self:SetModel((AAS_CONFIG and AAS_CONFIG.PlaneModel) or "models/custom/c17_static_closed.mdl")
  self:SetModelScale((AAS_CONFIG and AAS_CONFIG.PlaneScale) or 1,0)
  self:DrawShadow(false)
  local mins,maxs=self:GetModelBounds()
  local scale=self:GetModelScale()

  self:PhysicsInitBox(mins*scale,maxs*scale)

  self:SetCollisionBounds(mins,maxs)
  self:SetSolid(SOLID_VPHYSICS) self:SetMoveType(MOVETYPE_VPHYSICS)
  self:EnableCustomCollisions()
  self:SetCollisionGroup(COLLISION_GROUP_VEHICLE)
  local phys=self:GetPhysicsObject()
  if IsValid(phys) then phys:EnableMotion(false) phys:EnableGravity(false) end
  self:SetSaveValue("m_vecViewOffset",self:WorldSpaceCenter()-self:GetPos())
  local hp=PPAC130.Config.HullHealth
  self:SetMaxHealth(hp) self:SetHealth(hp) self:SetHullHP(hp)

  self.ARC9TrackingScore=15
  self.PPAirSupportAerialEntity=true
  self.EZlowFragPlease=true
 end
 function ENT:MoveFlight(pos,ang)
  self:SetPos(pos) self:SetAngles(ang)
  local phys=self:GetPhysicsObject()
  if IsValid(phys) then phys:SetPos(pos) phys:SetAngles(ang) end

  self:SetSaveValue("m_vecViewOffset",self:WorldSpaceCenter()-pos)
 end
 function ENT:OnTakeDamage(dmg)
  if self.PPACDestroyed or dmg:GetDamage()<=0 then return end
  local amount=PPAC130.HullDamage(self,dmg)
  if amount<=0 then return end
  local hp=math.max(0,self:Health()-amount)
  self:SetHealth(hp) self:SetHullHP(math.ceil(hp))
  if hp>0 then return end
  self.PPACDestroyed=true
  local effect=EffectData() effect:SetOrigin(self:WorldSpaceCenter()) effect:SetScale(8)
  util.Effect("Explosion",effect,true,true)
  self:EmitSound("ambient/explosions/explode_8.wav",140,85,1)
  if PPAC130.WorldParticle then PPAC130.WorldParticle("full_explode",self:WorldSpaceCenter(),angle_zero) end

  for i=1,6 do
   local debris=ents.Create("pp_ac130_debris")
   if IsValid(debris) then
    local offset,axis=PPAC130.DefenseMount(self,i)
    debris:SetPos(self:LocalToWorld(offset*.65)) debris:SetAngles(AngleRand()) debris:Spawn()
    local phys=debris:GetPhysicsObject()
    if IsValid(phys) then
     phys:SetVelocity(self:LocalToWorldAngles(axis:Angle()):Forward()*math.Rand(150,400)+Vector(0,0,100))
     phys:AddAngleVelocity(VectorRand()*120)
    end
   end
  end
  if PPAC130.Active and PPAC130.Active.plane==self then
   PPAC130.Stop("SIGNAL PERDU : AC-130 détruit.",true)
  else self:Remove() end
 end
 function ENT:UpdateTransmitState() return TRANSMIT_ALWAYS end
else
 function ENT:Health() return self:GetHullHP() end
 function ENT:Initialize()
  self:EnableCustomCollisions()
  self:SetRenderBounds(Vector(-16000,-16000,-16000),Vector(16000,16000,16000))
  if PPAC130 then PPAC130.WorldPlane=self end
 end
 function ENT:GetFlightBlend(now)
  return PPAC130.FlightBlend(self:GetFlightStart(), self:GetFadeOutStart(), now,
   self:GetFlightFadeInSeconds(), self:GetFlightExitSeconds())
 end
 function ENT:DrawTranslucent()
  local A=PPAC130
  if not A then return end
  self:SetRenderOrigin() self:SetRenderAngles()
  local pos,modelAng=self:GetPos(),self:GetAngles()
  local old=render.GetBlend()
  render.SetBlend(old*self:GetFlightBlend(CurTime()))
  local ok,err=pcall(function()
   self:DrawModel()
   self.PPAATurrets=self.PPAATurrets or {}
   for index=1,#A.DefenseAxes do
    local gun=self.PPAATurrets[index]
    if not IsValid(gun) then
     gun=ClientsideModel("models/props_combine/bunker_gun01.mdl",RENDERGROUP_TRANSLUCENT)
     if IsValid(gun) then gun:SetNoDraw(true) gun:SetModelScale(.6,0) self.PPAATurrets[index]=gun end
    end
    if IsValid(gun) then
     local offset,axis=A.DefenseMount(self,index)
     local gunPos,gunAng=LocalToWorld(offset,axis:Angle(),pos,modelAng)
     gun:SetPos(gunPos) gun:SetAngles(gunAng) gun:SetupBones() gun:DrawModel()
    end
   end
  end)
  render.SetBlend(old)
  if not ok then ErrorNoHalt("[AC-130] Avion : "..tostring(err).."\n") end
 end
 function ENT:OnRemove()
  if PPAC130 and PPAC130.WorldPlane==self then
   PPAC130.WorldPlane=nil
   if PPAC130.StopFlightAudio then PPAC130.StopFlightAudio() end
  end
  for _,gun in pairs(self.PPAATurrets or {}) do if IsValid(gun) then gun:Remove() end end
 end
end

