-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/shared.lua








include("player_extension.lua")
include("persistence.lua")
include("save_load.lua")
include("player_class/player_sandbox.lua")
include("drive/drive_sandbox.lua")
include("editor_player.lua")




DEFINE_BASECLASS("gamemode_base")

GM.Name="Sandbox"
GM.Author="TEAM GARRY"
GM.Email="teamgarry@garrysmod.com"
GM.Website="www.garrysmod.com"








GM.IsSandboxDerived=true

cleanup.Register("props")
cleanup.Register("ragdolls")
cleanup.Register("effects")
cleanup.Register("npcs")
cleanup.Register("constraints")
cleanup.Register("ropeconstraints")
cleanup.Register("sents")
cleanup.Register("vehicles")


local physgun_limited=CreateConVar("physgun_limited","0",FCVAR_REPLICATED,"Prevent the Physics Gun from picking up certain map entities.")





function GM:CanTool(ply,trace,mode,tool,button)



if mode=="physprop"&&trace.Entity:IsValid()&&(trace.Entity:GetClass()=="prop_vehicle_jeep"||trace.Entity:GetClass()=="prop_vehicle_apc")then
 return false
 end


 if trace.Entity.m_tblToolsAllowed then

 local vFound=false
 for k,v in pairs(trace.Entity.m_tblToolsAllowed)do
 if mode==v then vFound=true end
 end

 if!vFound then return false end

 end


 if trace.Entity.CanTool then
 return trace.Entity:CanTool(ply,trace,mode,tool,button)
end

 return true

end







function GM:GravGunPunt(ply,ent)

if ent:IsValid()&&ent.GravGunPunt then
 return ent:GravGunPunt(ply)
end

 return BaseClass.GravGunPunt(self,ply,ent)

end





function GM:GravGunPickupAllowed(ply,ent)

if ent:IsValid()&&ent.GravGunPickupAllowed then
 return ent:GravGunPickupAllowed(ply)
end

 return BaseClass.GravGunPickupAllowed(self,ply,ent)

end






function GM:PhysgunPickup(ply,ent)


if ent:GetPersistent()&&GetConVarString("sbox_persist"):Trim()!=""then return false end

 if ent:IsValid()&&ent.PhysgunPickup then
 return ent:PhysgunPickup(ply)
end


 if ent.PhysgunDisabled then return false end

 local EntClass=ent:GetClass()


if EntClass=="player"then return false end

 if physgun_limited:GetBool()then

 if string.find(EntClass,"prop_dynamic")then return false end
 if string.find(EntClass,"prop_door")then return false end


 if EntClass=="func_physbox"&&ent:HasSpawnFlags(SF_PHYSBOX_MOTIONDISABLED)then return false end


 if string.find(EntClass,"prop_")&&(ent:HasSpawnFlags(SF_PHYSPROP_MOTIONDISABLED)||ent:HasSpawnFlags(SF_PHYSPROP_PREVENT_PICKUP))then return false end


 if EntClass!="func_physbox"&&string.find(EntClass,"func_")then return false end


 end








 return true

end







function GM:EntityKeyValue(ent,key,value)


if key=="gmod_allowphysgun"&&value=="0"then
 ent.PhysgunDisabled=true
 end


 if key=="gmod_allowtools"then
 ent.m_tblToolsAllowed=string.Explode(" ",value)
end

end






function GM:PlayerNoClip(pl,on)


if!IsValid(pl)||pl:InVehicle()||!pl:Alive()then return false end


 if!on||game.SinglePlayer()then return true end

 return GetConVarNumber("sbox_noclip")>0

end





function GM:CanProperty(pl,property,ent)




if!IsValid(ent)then return false end






 if ent.m_tblToolsAllowed then

 local vFound=false
 for k,v in pairs(ent.m_tblToolsAllowed)do
 if property==v then vFound=true end
 end

 if!vFound then return false end

 end




 if property=="bonemanipulate"then

 if game.SinglePlayer()then return true end

 if ent:IsNPC()then return GetConVarNumber("sbox_bonemanip_npc")!=0 end
 if ent:IsPlayer()then return GetConVarNumber("sbox_bonemanip_player")!=0 end

 return GetConVarNumber("sbox_bonemanip_misc")!=0

 end




 if ent:IsWeapon()&&IsValid(ent:GetOwner())then
 return false
 end


 if ent.CanProperty then
 return ent:CanProperty(pl,property)
end

 return true

end





function GM:CanDrive(pl,ent)

local classname=ent:GetClass()




if ent:IsNPC()then

 if classname=="npc_cscanner"then return true end
 if classname=="npc_clawscanner"then return true end
 if classname=="npc_manhack"then return true end
 if classname=="npc_turret_floor"then return true end
 if classname=="npc_rollermine"then return true end

 return false

 end

 if classname=="prop_dynamic"then return false end
 if classname=="prop_door"then return false end





 return true

end





function GM:PlayerDriveAnimate(ply)

local driving=ply:GetDrivingEntity()
if!IsValid(driving)then return end

 ply:SetPlaybackRate(1)
ply:ResetSequence(ply:SelectWeightedSequence(ACT_HL2MP_IDLE_MAGIC))




local DirToEnt=driving:GetPos()-(ply:GetPos()+Vector(0,0,50))
local AimAng=DirToEnt:Angle()

if AimAng.p>180 then
 AimAng.p=AimAng.p - 360
 end

 ply:SetPoseParameter("aim_yaw",0)
ply:SetPoseParameter("aim_pitch",AimAng.p)
ply:SetPoseParameter("move_x",0)
ply:SetPoseParameter("move_y",0)
ply:SetPoseParameter("move_yaw",0)
ply:SetPoseParameter("move_scale",0)

AimAng.p=0
 AimAng.r=0

 ply:SetRenderAngles(AimAng)
ply:SetEyeTarget(driving:GetPos())

end
