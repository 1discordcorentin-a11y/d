-- oink.industries
-- lua source: addons/classicbox-scripts/lua/autorun/sh_misc.lua
classicbox=classicbox||{}

function classicbox.IsWinter()
return classicbox.WinterAddon~=nil
end

function classicbox.IsHalloween()
return classicbox.HalloweenAddon~=nil
end

hook.Add("StarfallCanCompile","StarfallHours",function(code,mainfile,ply,entity)
if!ply:IsWorld()&&ply:GetUTimeTotalTime()<3600&&!ply:GetCBBool("CB_VIP")then
 return false,"Вы должны наиграть 1+ час для использования Starfall!"
end
end)

hook.Add("pac_CanWearParts","PAC3Hours",function(ply)
local time=ply:GetUTimeTotalTime()
if time==0 then return end

 if time<3600&&!ply:GetCBBool("CB_VIP")then
 return false,"Вы должны наиграть 1+ час для использования PAC3!"
end
end)

hook.Add("CanTool","CBVIPOnly_Duplicator",function(ply,trace,toolname,tool,button)
if toolname=="duplicator"&&!ply:GetCBBool("CB_VIP")then


 do

 if button==4 then
 return
 end
 end

 return false
 end
end)

hook.Add("CanArmDupe","CBVIPOnly_Duplicator",function(ply)
if!ply:GetCBBool("CB_VIP")then
 do
 notification.AddLegacy("Обычный дубликатор доступен только для VIP!",NOTIFY_ERROR,5)
surface.PlaySound("buttons/button10.wav")
end

 return false
 end
end)

hook.Add("Initialize","WhitelistDisabler",function()
if GWAVE then
 GWAVE.Whitelist=nil
 end

 hook.Add("WA_IsWhitelistedURL","WhitelistDisabler",function(url)
return true
 end)

do
 hook.Add("CanAccessUrl","WhitelistDisabler",function(url)
return true
 end)
end
end)



local function MakeAdminOnly(tab,name,vips)



do
 tab[name].AdminOnly=true
 end
end

hook.Add("Initialize","RemoveExploit_NPC",function()
local npc=list.GetForEdit("NPC")
MakeAdminOnly(npc,"npc_antlionguard",true)
MakeAdminOnly(npc,"npc_antlionguardian",true)
MakeAdminOnly(npc,"npc_combinedropship",true)
MakeAdminOnly(npc,"npc_combinegunship",true)
MakeAdminOnly(npc,"npc_helicopter",true)
MakeAdminOnly(npc,"npc_hunter",true)
MakeAdminOnly(npc,"npc_strider",true)

local weapon=list.GetForEdit("Weapon")
MakeAdminOnly(weapon,"weapon_flechettegun",true)
MakeAdminOnly(weapon,"manhack_welder",true)
MakeAdminOnly(weapon,"m9k_davy_crockett",false)
MakeAdminOnly(weapon,"m9k_ex41",false)
MakeAdminOnly(weapon,"m9k_m202",false)
MakeAdminOnly(weapon,"m9k_m79gl",false)
MakeAdminOnly(weapon,"m9k_matador",false)
MakeAdminOnly(weapon,"m9k_milkormgl",false)
MakeAdminOnly(weapon,"m9k_nerve_gas",false)
MakeAdminOnly(weapon,"m9k_orbital_strike",false)
MakeAdminOnly(weapon,"m9k_rpg7",false)
end)


list.GetForEdit("Vehicles")["prop_vehicle_apc"].Health=nil

hook.Add("Initialize","GlidePatcher",function()
do
 function Glide.DestroySkidMarkMeshes()

end

 function Glide.SetupSkidMarkMeshes()

end

 hook.Remove("PreCleanupMap","Glide.RemoveSkidMarkMeshes")
hook.Remove("PostCleanupMap","Glide.RecreateSkidMarkMeshes")
hook.Remove("PreDrawTranslucentRenderables","Glide.RenderSkidMarks")
hook.Remove("HUDDrawTargetID","Glide.HUDDrawTargetID")

list.Set("GlideCategories","GTAV_Helicopters",{
name="Helicopters",
icon="glide/icons/helicopter.png"
})
end

 hook.Remove("InitPostEntity","Glide.CreateSkidMarkMeshes")
hook.Remove("InitPostEntity","GTAVHelicopters.GlideCheck")
timer.Remove("Glide.CheckDeveloperConvar")
end)

do
 hook.Add("PreRegisterSENT","GlidePatcher",function(ent,class)
if class=="glide_wheel"then

 function ent:Initialize()
self.isActive=false
 self.modelCD=0
 self.particleCD=0
 self.sounds={}
self.soundSurface={}
self.soundPitchMult=math.Rand(0.9,1.1)
self.enableParticles=true
 end
 end
 end)
end

hook.Add("PreRegisterSENT","RTCameraPerformance",function(ent,class)

if class=="gmod_wire_rt_screen"then



















 function ent:IsScreenInRange(ply)
local max_distance=math.min(ply:GetInfoNum("wire_rt_screen_renderdistance",512),512)
return ply:EyePos():DistToSqr(self:GetPos())<=max_distance*max_distance
 end
 end
end)

hook.Add("Initialize","GMExpress_NetworkingReplacement",function()

if util.IsBinaryModuleInstalled("reqwest")then
 require("reqwest")
express.HTTP_Override=reqwest
 end






























 do
 function AdvDupe2.SendFile(name,data)
express.Send("AdvDupe2_ReceiveFile",{name,data},function()
AdvDupe2.Uploading=nil
 AdvDupe2.File=nil
 AdvDupe2.RemoveProgressBar()
end)
end

 express.Receive("AdvDupe2_ReceiveFile",function(data)
AdvDupe2.ReceiveFile(data[1],data[2])
end)
end







































































 do
 express.Receive("prop2mesh_download",function(data)
prop2mesh.downloads=prop2mesh.downloads+#data

 for _,part in ipairs(data)do
 prop2mesh.handleDownload(part[1],part[2])
end
 end)

net.Receive("prop2mesh_upload_start",function(len)
local entid=net.ReadUInt(16)

for i=1,net.ReadUInt(8)do
 local crc=net.ReadString()
local filecache=prop2mesh.filecache_keys[crc]

if filecache&&filecache.data then
 express.Send("prop2mesh_upload",{entid,crc,filecache.data})
end
 end
 end)
end

























































































 do
 local parts={}

function pace.SendPartToServer(part,extra)
local allowed,reason=pac.CallHook("CanWearParts",pac.LocalPlayer)

if allowed==false then
 pac.Message(reason||"the server doesn't want you to wear parts for some reason")
return false
 end

 if!pace.IsPartSendable(part)then return false end
 local data={part=part:ToTable()}

if extra then
 table.Merge(data,extra)
end

 data.owner=part:GetPlayerOwner()
data.wear_filter=pace.CreateWearFilter()
pac.Message(string.format("Transmitting outfit %q to server",part.Name||part.ClassName||"<unknown>"))
table.insert(parts,data)

timer.Create("GMExpress_SendPAC3Parts",0,1,function()
express.Send("pac_submit",parts)
parts={}
end)

return true
 end

 function pace.RemovePartOnServer(name,server_only,filter)
if name=="__ALL__"then
 pace.CallHook("RemoveOutfit",pac.LocalPlayer)
end

 local data={part=name,server_only=server_only,filter=filter}
table.insert(parts,data)

timer.Create("GMExpress_SendPAC3Parts",0,1,function()
express.Send("pac_submit",parts)
parts={}
end)

return true
 end

 express.ReceivePreDl("pac_submit",function(name,id,size,needsproof)
if!pac.IsEnabled()then return false end
 end)


local handle_queue={}

express.Receive("pac_submit",function(data)
for _,part in ipairs(data)do
 table.insert(handle_queue,part)
end

 if!timer.Exists("GMExpress_ProcessPAC3Parts")then
 timer.Create("GMExpress_ProcessPAC3Parts",0.25,0,function()
local part=table.remove(handle_queue,1)

if!part then
 timer.Remove("GMExpress_ProcessPAC3Parts")
return
 end

 if type(part.owner)~="Player"||!part.owner:IsValid()then
 pac.Message("received message from server but owner is not valid!? typeof ".. type(part.owner).. " || ",tostring(part.owner))
else
 if pac.IsPacOnUseOnly()&&part.owner~=pac.LocalPlayer then
 pace.HandleOnUseReceivedData(part)
else
 pace.HandleReceiveData(part,true)
end
 end
 end)
end
 end)
end
end)

hook.Add("PreRegisterSENT","GlidePatcher",function(ent,class)
if class=="gtav_rhino"then
 ent.MaxChassisHealth=3000
 end
end)

hook.Add("StartCommand","CrouchFix",function(ply,cmd)
local crouched=cmd:KeyDown(IN_DUCK)

if!ply:OnGround()&&ply:GetMoveType()==MOVETYPE_WALK then
 local crouch_jumps=ply.CrouchJumps||0

 if crouched&&ply.CrouchState~=crouched then
 crouch_jumps=crouch_jumps+1
 ply.CrouchJumps=crouch_jumps
 end

 if crouch_jumps>=2 then
 cmd:RemoveKey(IN_DUCK)
end
 else
 ply.CrouchJumps=nil
 end

 ply.CrouchState=crouched
end)

hook.Add("PreRegisterSWEP","SpawnpadsPatcher",function(swep,class)
if class=="weapon_personal_spawnpad"then
 local primary_attack=swep.PrimaryAttack

 function swep:PrimaryAttack(...)
local owner=self:GetOwner()

if owner:HasBuildMode()then
 self:SetNextPrimaryFire(CurTime()+1)

if CLIENT&&IsFirstTimePredicted()then
 notification.AddLegacy("Спавнпады запрещены в билд-моде!",NOTIFY_ERROR,5)
surface.PlaySound("buttons/button10.wav")
end

 return
 end

 return primary_attack(self,...)
end
 end
end)

hook.Add("Initialize","Properties_Patcher",function()

local biggify=properties.List["npc_bigger"]

function biggify.Receive(self,length,ply)
local ent=net.ReadEntity()
if!properties.CanBeTargeted(ent,ply)then return end
 if!self:Filter(ent,ply)then return end

 ent:SetModelScale(math.min(ent:GetModelScale()*1.25,2),1)
end
end)
