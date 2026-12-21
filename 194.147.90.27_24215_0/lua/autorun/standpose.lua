-- oink.industries
-- lua source: lua/autorun/standpose.lua
if game.SinglePlayer()then






























 do

 net.Receive("StandPoser_Client",function()
local rag=net.ReadEntity()
local ent=net.ReadEntity()
local PhysObjects=net.ReadInt(8)

net.Start("StandPose_Server")
net.WriteEntity(rag)
net.WriteEntity(ent)
for i=0,PhysObjects do
 local phys=rag:GetPhysicsObjectNum(i)
local b=rag:TranslatePhysBoneToBone(i)
local pos,ang=ent:GetBonePosition(b)
if pos==ent:GetPos()then
 local matrix=ent:GetBoneMatrix(b)
if matrix then
 pos=matrix:GetTranslation()
ang=matrix:GetAngles()
end
 end
 net.WriteVector(pos)
net.WriteAngle(ang)
end
 net.SendToServer()
end)

end

end

local propt={}

propt.MenuLabel="Stand Pose"
propt.Order=5000

propt.Filter=function(self,ent,ply)
if!IsValid(ent)then return false end
 if ent:GetClass()!="prop_ragdoll"then return false end
 if!gamemode.Call("CanProperty",ply,"standpose",ent)then return false end
 return true
end

propt.Action=function(self,ent)
self:MsgStart()
net.WriteEntity(ent)
self:MsgEnd()
end

propt.Receive=function(self,length,player)

local rag=net.ReadEntity()

if!IsValid(rag)then return end
 if!IsValid(player)then return end
 if rag:GetClass()!="prop_ragdoll"then return end
 if!properties.CanBeTargeted(rag,player)then return end
 if!self:Filter(rag,player)then return end

 local ragpos=rag:GetPos()
if!rag:IsInWorld()then
 local _,max=rag:WorldSpaceAABB()
ragpos.z=max.z
 end

 local tr=util.TraceLine({start=ragpos,endpos=ragpos - Vector(0,0,3000),filter=rag})
if!util.IsInWorld(tr.HitPos)then
 tr=util.TraceLine({start=player:EyePos(),endpos=ragpos,filter={rag,player}})
end

 local hpos=tr.HitPos
 local ent=ents.Create("prop_dynamic")
ent:SetModel(rag:GetModel())
ent:SetPos(hpos)
local min=ent:WorldSpaceAABB()
local diff=hpos.z - min.z
 local tool=player:GetTool("ragdollstand")
if tool&&tool:GetClientNumber("use_bbox")==1 then
 ent:SetPos(hpos+Vector(0,0,diff))
end
 local angle=(hpos - player:GetPos()):Angle()
ent:SetAngles(Angle(0,angle.y - 180,0))
ent:Spawn()

do return true end






























end

properties.Add("standpose",propt)
