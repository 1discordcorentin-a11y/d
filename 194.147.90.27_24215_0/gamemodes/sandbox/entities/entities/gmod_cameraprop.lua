-- oink.industries
-- lua source: gamemodes/sandbox/entities/entities/gmod_cameraprop.lua

AddCSLuaFile()

do
 CreateConVar("cl_drawcameras","1",0,"Should Sandbox cameras be visible?")
end

ENT.Type="anim"
ENT.PrintName="Camera"

local CAMERA_MODEL=Model("models/dav0r/camera.mdl")

function ENT:SetupDataTables()

self:NetworkVar("Int",0,"Key")
self:NetworkVar("Bool",0,"On")
self:NetworkVar("Vector",0,"vecTrack")
self:NetworkVar("Entity",0,"entTrack")
self:NetworkVar("Entity",1,"Player")

end


function ENT:GetEntityDriveMode()

return "drive_noclip"

end

function ENT:Initialize()















end

function ENT:SetTracking(Ent,LPos)

if IsValid(Ent)then

 self:SetMoveType(MOVETYPE_NONE)
self:SetSolid(SOLID_BBOX)

else

 self:SetMoveType(MOVETYPE_VPHYSICS)
self:SetSolid(SOLID_VPHYSICS)

end

 self:NextThink(CurTime())

self:SetvecTrack(LPos)
self:SetentTrack(Ent)

end

function ENT:SetLocked(locked)

if locked==1 then

 self.PhysgunDisabled=true

 self:SetMoveType(MOVETYPE_NONE)
self:SetSolid(SOLID_BBOX)

self:SetCollisionGroup(COLLISION_GROUP_WORLD)

else

 self.PhysgunDisabled=false

 end

 self.locked=locked

end

function ENT:OnTakeDamage(dmginfo)

if self.locked then return end
 self:TakePhysicsDamage(dmginfo)

end

function ENT:OnRemove()

if IsValid(self.UsingPlayer)then

 self.UsingPlayer:SetViewEntity(self.UsingPlayer)

end

end











































































function ENT:Think()

do

 self:TrackEntity(self:GetentTrack(),self:GetvecTrack())

end

end

function ENT:TrackEntity(ent,lpos)

if!IsValid(ent)then return end

 local WPos=ent:LocalToWorld(lpos)

if ent:IsPlayer()then
 WPos=WPos+ent:GetViewOffset()*0.85
 end

 local ang=WPos - self:GetPos()

self:SetAngles(ang:Angle())

end

function ENT:CanTool(ply,trace,mode,tool,click)

if self:GetMoveType()==MOVETYPE_NONE then return false end

 return true

end

function ENT:Draw(flags)

if GetConVarNumber("cl_drawcameras")==0 then return end


 local wep=LocalPlayer():GetActiveWeapon()
if IsValid(wep)&&wep:GetClass()=="gmod_camera"then
 return
 end

 self:DrawModel(flags)

end
