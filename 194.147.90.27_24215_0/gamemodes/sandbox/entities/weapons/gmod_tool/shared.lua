-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/shared.lua



SWEP.PrintName="#gmod_tool"
SWEP.Author="Facepunch"
SWEP.Contact=""
SWEP.Purpose=""
SWEP.Instructions=""

SWEP.ViewModel="models/weapons/c_toolgun.mdl"
SWEP.WorldModel="models/weapons/w_toolgun.mdl"

SWEP.UseHands=true
SWEP.Spawnable=true


util.PrecacheModel(SWEP.ViewModel)
util.PrecacheModel(SWEP.WorldModel)

SWEP.ShootSound=Sound("Toolgun.Single")

SWEP.Tool={}

SWEP.Primary.ClipSize=-1
SWEP.Primary.DefaultClip=-1
SWEP.Primary.Automatic=false
SWEP.Primary.Ammo="none"

SWEP.Secondary.ClipSize=-1
SWEP.Secondary.DefaultClip=-1
SWEP.Secondary.Automatic=false
SWEP.Secondary.Ammo="none"

SWEP.CanHolster=true
SWEP.CanDeploy=true

function SWEP:InitializeTools()

local owner=self:GetOwner()

local temp={}
for k,v in pairs(self.Tool)do


 if!v.Init then continue end

 temp[k]=table.Copy(v)
temp[k].SWEP=self
 temp[k].Owner=owner
 temp[k].Weapon=self
 temp[k]:Init()

end

 self.Tool=temp

end

function SWEP:SetupDataTables()

self:NetworkVar("Entity",0,"TargetEntity1")
self:NetworkVar("Entity",1,"TargetEntity2")
self:NetworkVar("Entity",2,"TargetEntity3")
self:NetworkVar("Entity",3,"TargetEntity4")

end


function SWEP:CheckLimit(str)
return self:GetOwner():CheckLimit(str)
end

function SWEP:Initialize()

self:SetHoldType("revolver")

self:InitializeTools()







self.Primary={
ClipSize=-1,
DefaultClip=-1,
Automatic=false,
Ammo="none"
}

self.Secondary={
ClipSize=-1,
DefaultClip=-1,
Automatic=false,
Ammo="none"
}

end

function SWEP:OnRestore()

self:InitializeTools()

end

function SWEP:Precache()

util.PrecacheSound(self.ShootSound)

end


function SWEP:GetMode()

return self.Mode

end


function SWEP:Think()



if CLIENT&&self.m_uHolsterFrame==FrameNumber()then return end

 local owner=self:GetOwner()
if!owner:IsPlayer()then return end

 local curmode=owner:GetInfo("gmod_toolmode")
self.Mode=curmode

 local tool=self:GetToolObject(curmode)
if!tool then return end

 tool:CheckObjects()

local lastmode=self.current_mode
 self.last_mode=lastmode
 self.current_mode=curmode


 if!tool:Allowed()then
 if lastmode then
 local lastmode_obj=self:GetToolObject(lastmode)

if lastmode_obj then
 lastmode_obj:ReleaseGhostEntity()
lastmode_obj:Holster(true)
end
 end

 return
 end

 if lastmode&&lastmode~=curmode then
 local lastmode_obj=self:GetToolObject(lastmode)

if lastmode_obj then

 lastmode_obj:ReleaseGhostEntity()
lastmode_obj:Holster(true)
end


 tool:Deploy(true)
end

 self.Primary.Automatic=tool.LeftClickAutomatic||false
 self.Secondary.Automatic=tool.RightClickAutomatic||false
 self.RequiresTraceHit=tool.RequiresTraceHit||true

 tool:Think()

end


function SWEP:DoShootEffect(hitpos,hitnormal,entity,physbone,bFirstTimePredicted)

local owner=self:GetOwner()

self:EmitSound(self.ShootSound)
self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)



owner:SetAnimation(PLAYER_ATTACK1)

if!bFirstTimePredicted then return end
 if GetConVarNumber("gmod_drawtooleffects")==0 then return end

 local effectdata=EffectData()
effectdata:SetOrigin(hitpos)
effectdata:SetNormal(hitnormal)
effectdata:SetEntity(entity)
effectdata:SetAttachment(physbone)
util.Effect("selection_indicator",effectdata)

local effect_tr=EffectData()
effect_tr:SetOrigin(hitpos)
effect_tr:SetStart(owner:GetShootPos())
effect_tr:SetAttachment(1)
effect_tr:SetEntity(self)
util.Effect("ToolTracer",effect_tr)

end

local toolMask=bit.bor(CONTENTS_SOLID,CONTENTS_MOVEABLE,CONTENTS_MONSTER,CONTENTS_WINDOW,CONTENTS_DEBRIS,CONTENTS_GRATE,CONTENTS_AUX)
function SWEP:DoToolTrace()
local owner=self:GetOwner()

local tr=util.GetPlayerTrace(owner)
tr.mask=toolMask
 tr.mins=vector_origin
 tr.maxs=tr.mins
 tr.filter={owner,owner:GetVehicle()}

local trace=util.TraceLine(tr)
if!trace.Hit||!IsValid(trace.Entity)then
 local hulltrace=util.TraceHull(tr)

if IsValid(hulltrace.Entity)then
 trace=hulltrace
 trace.HullTrace=true
 end
 end
 if!trace.Hit then return end

 return trace
end


function SWEP:PrimaryAttack()

local trace=self:DoToolTrace()
if!trace then return end

 local tool=self:GetToolObject()
if!tool then return end

 tool:CheckObjects()


if!tool:Allowed()then return end


 local mode=self:GetMode()
if!gamemode.Call("CanTool",self:GetOwner(),trace,mode,tool,1)then return end

 if!tool:LeftClick(trace)then return end

 self:DoShootEffect(trace.HitPos,trace.HitNormal,trace.Entity,trace.PhysicsBone,IsFirstTimePredicted())

end

function SWEP:SecondaryAttack()

local trace=self:DoToolTrace()
if!trace then return end

 local tool=self:GetToolObject()
if!tool then return end

 tool:CheckObjects()


if!tool:Allowed()then return end


 local mode=self:GetMode()
if!gamemode.Call("CanTool",self:GetOwner(),trace,mode,tool,2)then return end

 if!tool:RightClick(trace)then return end

 self:DoShootEffect(trace.HitPos,trace.HitNormal,trace.Entity,trace.PhysicsBone,IsFirstTimePredicted())

end

function SWEP:Reload()

local owner=self:GetOwner()


if!owner:KeyPressed(IN_RELOAD)then return end

 local trace=self:DoToolTrace()
if!trace then return end

 local tool=self:GetToolObject()
if!tool then return end

 tool:CheckObjects()


if!tool:Allowed()then return end


 local mode=self:GetMode()
if!gamemode.Call("CanTool",owner,trace,mode,tool,3)then return end

 if!tool:Reload(trace)then return end

 self:DoShootEffect(trace.HitPos,trace.HitNormal,trace.Entity,trace.PhysicsBone,IsFirstTimePredicted())

end

function SWEP:Holster()

local toolobj=self:GetToolObject()
local CanHolster

 if toolobj then
 CanHolster=toolobj:Holster()
if CanHolster==nil then CanHolster=self.CanHolster end
 else

 CanHolster=self.CanHolster
 end



 if CLIENT&&CanHolster==true then self.m_uHolsterFrame=FrameNumber()end

 if CanHolster==true&&toolobj then toolobj:ReleaseGhostEntity()end

 return CanHolster

end


function SWEP:OnRemove()

if!self:GetToolObject()then return end

 self:GetToolObject():ReleaseGhostEntity()

end



function SWEP:OwnerChanged()

if!self:GetToolObject()then return end

 self:GetToolObject():ReleaseGhostEntity()

end


function SWEP:Deploy()


if!self:GetToolObject()then return self.CanDeploy end

 self:GetToolObject():UpdateData()

local CanDeploy=self:GetToolObject():Deploy()
if CanDeploy~=nil then return CanDeploy end

 return self.CanDeploy

end

function SWEP:GetToolObject(tool)

local mode=tool||self:GetMode()

if!mode then
 local owner=self:GetOwner()
if IsValid(owner)&&owner:IsPlayer()&&(SERVER||owner==LocalPlayer())then
 mode=owner:GetInfo("gmod_toolmode")
end
 end

 if!self.Tool[ mode]then return false end

 return self.Tool[ mode]

end

function SWEP:FireAnimationEvent(pos,ang,event,options)


if event==21 then return true end

 if event==5003 then return true end

end

include("stool.lua")
