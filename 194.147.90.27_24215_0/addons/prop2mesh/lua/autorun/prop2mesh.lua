-- oink.industries
-- lua source: addons/prop2mesh/lua/autorun/prop2mesh.lua
if!prop2mesh then prop2mesh={}end

prop2mesh.defaultmat="hunter/myplastic"

prop2mesh.enablelog=false
function prop2mesh.log(msg)
MsgC(Color(255,255,0),"prop2mesh> ",Color(255,255,255),msg,"\n")
end

prop2mesh.validClasses={["sent_prop2mesh"]=true,["sent_prop2mesh_legacy"]=true}
function prop2mesh.isValid(self)
return IsValid(self)&&prop2mesh.validClasses[self:GetClass()]||false
end

function prop2mesh.getBodygroupMask(ent)
local mask=0
 local offset=1

 for index=0,ent:GetNumBodyGroups()- 1 do
 local bg=ent:GetBodygroup(index)
mask=mask+offset*bg
 offset=offset*ent:GetBodygroupCount(index)
end

 return mask
end























































 do
 CreateClientConVar("prop2mesh_disable",0,true,true)

include("prop2mesh/cl_meshlab.lua")
include("prop2mesh/cl_modelfixer.lua")
include("prop2mesh/cl_editor.lua")
include("prop2mesh/compat/construct.lua")

concommand.Add("prop2mesh_debug_bodygroups",function(ply,cmd,args)
local eid=tonumber(args[1])
local ent=eid&&Entity(eid)||ply:GetEyeTrace().Entity
 if ent&&IsValid(ent)then
 if ent:IsPlayer()then return end
 local mask=prop2mesh.getBodygroupMask(ent)
local submeshes=util.GetModelMeshes(ent:GetModel(),0,mask||0)

chat.AddText(
Color(225,255,155),"model: ",color_white,ent:GetModel().. "\n",
Color(225,255,155),"bodygroup-mask: ",color_white,mask .. "\n",
Color(225,255,155),"submesh-count: ",color_white,(submeshes&&#submeshes||0).. "")
end
 end)

timer.Simple(0.1,function()
if!E2Helper then return end
 local backcompat="Legacy Support - Defaults to index 1"
E2Helper.Descriptions["p2mCreate(va)"]=backcompat
 E2Helper.Descriptions["p2mCreate(van)"]=backcompat
 E2Helper.Descriptions["p2mCreate(vann)"]=backcompat
 E2Helper.Descriptions["p2mHideModel(e:n)"]=backcompat
 E2Helper.Descriptions["p2mPushModel(e:sva)"]=backcompat
 E2Helper.Descriptions["p2mPushModel(e:svann)"]=backcompat
 E2Helper.Descriptions["p2mPushModel(e:svannr)"]=backcompat
 E2Helper.Descriptions["p2mPushModel(e:svanr)"]=backcompat
 E2Helper.Descriptions["p2mPushModel(e:svav)"]=backcompat
 E2Helper.Descriptions["p2mPushModel(e:svavnn)"]=backcompat
 E2Helper.Descriptions["p2mPushModel(e:svavnnr)"]=backcompat
 E2Helper.Descriptions["p2mPushModel(e:svavnr)"]=backcompat
 E2Helper.Descriptions["p2mSetColor(e:v)"]=backcompat
 E2Helper.Descriptions["p2mSetColor(e:xv4)"]=backcompat
 E2Helper.Descriptions["p2mSetMaterial(e:s)"]=backcompat
 E2Helper.Descriptions["p2mSetMeshScale(e:n)"]=backcompat
 end)

language.Add("Cleanup_sent_prop2mesh","Prop2Mesh Controllers")
language.Add("Cleanup_sent_prop2mesh_legacy","Prop2Mesh Legacy Controllers")
end
