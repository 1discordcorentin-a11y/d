-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/heavy.lua
local heavy_enabled=CreateConVar("fish_heavy","1",FCVAR_ARCHIVE)
if util.IsValidRagdoll("models/player/heavy.mdl")&&heavy_enabled:GetBool()then
 fishingmod.AddCatch{
friendly="Stoned Heavy",
type="fishing_mod_catch_heavy",
size=8,
rareness=3500,
yank=100000,
mindepth=100,
maxdepth=20000,
expgain=70,
value=300,
levelrequired=8,
remove_on_release=false,
bait={
"models/weapons/c_models/c_sandwich/c_sandwich.mdl",
},
}
end

local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"

function ENT:SetupDataTables()
self:DTVar("Entity",0,"Heavy")
self:DTVar("Bool",0,"dead")
end












































































































































































do
 function ENT:Initialize()
self.emitter=ParticleEmitter(self.dt.Heavy:GetPos())
end

 local bones={
"bip_foot_r",
"bip_foot_l",
}

function ENT:Think()
if self.dt.dead then return end

 local heavy=self.dt.Heavy

 for key,bone in pairs(bones)do
 local bone=heavy:LookupBone(bone)
if bone then
 local position=heavy:GetBonePosition(bone)

local particle=self.emitter:Add("effects/yellowflare",position)
particle:SetVelocity(VectorRand()*10)
particle:SetDieTime(5)
particle:SetStartAlpha(255)
particle:SetEndAlpha(0)
particle:SetStartSize(4)
particle:SetEndSize(0)
particle:SetRoll(math.Rand(-360,360))
particle:SetRollDelta(math.Rand(-30,30))
particle:SetBounce(1.0)
end
 end
 end
end

scripted_ents.Register(ENT,"fishing_mod_catch_heavy",true)
