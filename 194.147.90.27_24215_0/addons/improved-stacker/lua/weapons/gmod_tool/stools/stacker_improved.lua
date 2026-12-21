-- oink.industries
-- lua source: addons/improved-stacker/lua/weapons/gmod_tool/stools/stacker_improved.lua
local mode=TOOL.Mode


include("improvedstacker/improvedstacker.lua")
improvedstacker.Initialize(mode)



local bit=bit
local cam=cam
local net=net
local util=util
local math=math
local undo=undo
local halo=halo
local game=game
local ents=ents
local draw=draw
local hook=hook
local list=list
local pairs=pairs
local table=table
local Angle=Angle
local Color=Color
local render=render
local Vector=Vector
local tobool=tobool
local CurTime=CurTime
local surface=surface
local IsValid=IsValid
local tonumber=tonumber
local GetConVar=GetConVar
local construct=construct
local duplicator=duplicator
local constraint=constraint
local concommand=concommand
local LocalPlayer=LocalPlayer
local CreateConVar=CreateConVar
local improvedstacker=improvedstacker
local RunConsoleCommand=RunConsoleCommand

local IN_USE=IN_USE
local NOTIFY_ERROR=NOTIFY_ERROR||1
local RENDERMODE_TRANSALPHA=RENDERMODE_TRANSALPHA

local TRANSPARENT=Color(255,255,255,150)

local MIN_NOTIFY_BITS=3
local NOTIFY_DURATION=5

local MAX_ANGLE=180

local showSettings=false





TOOL.Category="Construction"
TOOL.Name="Stacker - Improved"

TOOL.Information={
"left",
"right",
{
name="shift_left",
icon2="gui/e.png",
icon="gui/lmb.png",

},
{
name="shift_right",
icon2="gui/e.png",
icon="gui/rmb.png",
},
"reload",
}

do

 TOOL.ClientConVar[ "mode"]=improvedstacker.MODE_PROP
 TOOL.ClientConVar[ "direction"]=improvedstacker.DIRECTION_UP
 TOOL.ClientConVar[ "count"]="1"
TOOL.ClientConVar[ "freeze"]="1"
TOOL.ClientConVar[ "shouldweld"]="0"
TOOL.ClientConVar[ "shouldnocollide"]="0"
TOOL.ClientConVar[ "ghostall"]="1"
TOOL.ClientConVar[ "material"]="1"
TOOL.ClientConVar[ "physprop"]="1"
TOOL.ClientConVar[ "color"]="1"
TOOL.ClientConVar[ "offsetx"]="0"
TOOL.ClientConVar[ "offsety"]="0"
TOOL.ClientConVar[ "offsetz"]="0"
TOOL.ClientConVar[ "pitch"]="0"
TOOL.ClientConVar[ "yaw"]="0"
TOOL.ClientConVar[ "roll"]="0"
TOOL.ClientConVar[ "relative"]="1"
TOOL.ClientConVar[ "draw_halos"]="0"
TOOL.ClientConVar[ "halo_r"]="255"
TOOL.ClientConVar[ "halo_g"]="0"
TOOL.ClientConVar[ "halo_b"]="0"
TOOL.ClientConVar[ "halo_a"]="255"
TOOL.ClientConVar[ "draw_axis"]="1"
TOOL.ClientConVar[ "axis_labels"]="1"
TOOL.ClientConVar[ "axis_angles"]="0"
TOOL.ClientConVar[ "opacity"]="100"
TOOL.ClientConVar[ "use_shift_key"]="0"





language.Add("tool."..mode..".name","Stacker - Improved")
language.Add("tool."..mode..".desc","Easily stack duplicated props in any direction")
language.Add("tool."..mode..".left","Create a stack")
language.Add("tool."..mode..".shift_left","Increase stack size")
language.Add("tool."..mode..".right","Create a single prop")
language.Add("tool."..mode..".shift_right","Decrease stack size")
language.Add("tool."..mode..".reload","Change stack direction")
language.Add("Undone_"..mode,"Undone stacked prop(s)")








net.Receive(mode.."_error",function(bytes)
surface.PlaySound("buttons/button10.wav")
notification.AddLegacy(net.ReadString(),net.ReadUInt(MIN_NOTIFY_BITS),NOTIFY_DURATION)
end)

end



















local cvarFlags,cvarFlagsNotif




 do
 cvarFlags=bit.bor(FCVAR_REPLICATED,FCVAR_SERVER_CAN_EXECUTE,FCVAR_ARCHIVE)
cvarFlagsNotif=bit.bor(cvarFlags,FCVAR_NOTIFY)
end

local oldMaxTotal=CreateConVar("stacker_max_total",-1,cvarFlagsNotif,"Defines the max amount of props that a player can have spawned from stacker")
local oldMaxCount=CreateConVar("stacker_max_count",15,cvarFlagsNotif,"Defines the max amount of props that can be stacked at a time")
local oldDelay=CreateConVar("stacker_delay",0.5,cvarFlagsNotif,"Determines the amount of time that must pass before a player can use stacker again")
local oldMaxOffX=CreateConVar("stacker_max_offsetx",200,cvarFlagsNotif,"Defines the max distance on the x plane that stacked props can be offset (for individual control)")
local oldMaxOffY=CreateConVar("stacker_max_offsety",200,cvarFlagsNotif,"Defines the max distance on the y plane that stacked props can be offset (for individual control)")
local oldMaxOffZ=CreateConVar("stacker_max_offsetz",200,cvarFlagsNotif,"Defines the max distance on the z plane that stacked props can be offset (for individual control)")
local oldFreeze=CreateConVar("stacker_force_freeze",0,cvarFlagsNotif,"Determines whether props should be forced to spawn frozen or not")
local oldWeld=CreateConVar("stacker_force_weld",0,cvarFlagsNotif,"Determines whether props should be forced to spawn welded or not")
local oldNoCollide=CreateConVar("stacker_force_nocollide",0,cvarFlagsNotif,"Determines whether props should be forced to spawn nocollided or not")
local oldStayInWorld=CreateConVar("stacker_stayinworld",1,cvarFlagsNotif,"Determines whether props should be restricted to spawning inside the world or not (addresses possible crashes)")

local cvarMaxPerPlayer=CreateConVar(mode.."_max_per_player",oldMaxTotal:GetInt(),cvarFlags,"Defines the max amount of props that a player can have spawned from stacker")
local cvarMaxPerStack=CreateConVar(mode.."_max_per_stack",oldMaxCount:GetInt(),cvarFlags,"Defines the max amount of props that can be stacked at a time")
local cvarDelay=CreateConVar(mode.."_delay",oldDelay:GetFloat(),cvarFlags,"Determines the amount of time that must pass before a player can use stacker again")
local cvarMaxOffX=CreateConVar(mode.."_max_offsetx",oldMaxOffX:GetFloat(),cvarFlags,"Defines the max distance on the x plane that stacked props can be offset (for individual control)")
local cvarMaxOffY=CreateConVar(mode.."_max_offsety",oldMaxOffY:GetFloat(),cvarFlags,"Defines the max distance on the y plane that stacked props can be offset (for individual control)")
local cvarMaxOffZ=CreateConVar(mode.."_max_offsetz",oldMaxOffZ:GetFloat(),cvarFlags,"Defines the max distance on the z plane that stacked props can be offset (for individual control)")
local cvarFreeze=CreateConVar(mode.."_force_freeze",oldFreeze:GetInt(),cvarFlagsNotif,"Determines whether props should be forced to spawn frozen or not")
local cvarWeld=CreateConVar(mode.."_force_weld",oldWeld:GetInt(),cvarFlagsNotif,"Determines whether props should be forced to spawn welded or not")
local cvarNoCollide=CreateConVar(mode.."_force_nocollide",oldNoCollide:GetInt(),cvarFlagsNotif,"Determines whether props should be forced to spawn nocollided or not")
local cvarNoCollideAll=CreateConVar(mode.."_force_nocollide_all",0,cvarFlags,"(EXPERIMENTAL, DISABLED) Determines whether props should be nocollide with everything except players, vehicles, and npcs")
local cvarStayInWorld=CreateConVar(mode.."_force_stayinworld",oldStayInWorld:GetInt(),cvarFlagsNotif,"Determines whether props should be restricted to spawning inside the world or not (addresses possible crashes)")





do

 concommand.Add(mode.."_reset_offsets",function(ply,cmd,args)

RunConsoleCommand(mode.."_offsetx","0.00")
RunConsoleCommand(mode.."_offsety","0.00")
RunConsoleCommand(mode.."_offsetz","0.00")
end)

concommand.Add(mode.."_reset_angles",function(ply,cmd,args)

RunConsoleCommand(mode.."_pitch","0.00")
RunConsoleCommand(mode.."_yaw","0.00")
RunConsoleCommand(mode.."_roll","0.00")
end)

concommand.Add(mode.."_reset_admin",function(ply,cmd,args)
for cmd,val in pairs(improvedstacker.SETTINGS_DEFAULT)do
 RunConsoleCommand(cmd,val)
end
 end)













































































































end
























function TOOL:GetMaxPerPlayer()return cvarMaxPerPlayer:GetInt()end
function TOOL:GetNumberPlayerEnts()return improvedstacker.GetEntCount(self:GetOwner(),0)end





function TOOL:GetStackSize()return self:GetClientNumber("count")end





function TOOL:GetMaxPerStack()return cvarMaxPerStack:GetInt()end





function TOOL:GetDirection()
local direction=self:GetClientNumber("direction")
return improvedstacker.Directions[ direction]&&direction||improvedstacker.DIRECTION_FRONT
end





function TOOL:GetStackerMode()
local stackMode=self:GetClientNumber("mode")
return improvedstacker.Modes[ stackMode]&&stackMode||improvedstacker.MODE_PROP
end







function TOOL:GetOffsetX()return math.Clamp(self:GetClientNumber("offsetx"),-cvarMaxOffX:GetFloat(),cvarMaxOffX:GetFloat())end
function TOOL:GetOffsetY()return math.Clamp(self:GetClientNumber("offsety"),-cvarMaxOffY:GetFloat(),cvarMaxOffY:GetFloat())end
function TOOL:GetOffsetZ()return math.Clamp(self:GetClientNumber("offsetz"),-cvarMaxOffZ:GetFloat(),cvarMaxOffZ:GetFloat())end
function TOOL:GetOffsetVector()return Vector(self:GetOffsetX(),self:GetOffsetY(),self:GetOffsetZ())end







function TOOL:GetRotateP()return math.Clamp(self:GetClientNumber("pitch"),-MAX_ANGLE,MAX_ANGLE)end
function TOOL:GetRotateY()return math.Clamp(self:GetClientNumber("yaw"),-MAX_ANGLE,MAX_ANGLE)end
function TOOL:GetRotateR()return math.Clamp(self:GetClientNumber("roll"),-MAX_ANGLE,MAX_ANGLE)end
function TOOL:GetRotationAngle()return Angle(self:GetRotateP(),self:GetRotateY(),self:GetRotateR())end





function TOOL:ShouldApplyFreeze()return self:GetClientNumber("freeze")==1 end
function TOOL:ShouldForceFreeze()return cvarFreeze:GetBool()end




function TOOL:ShouldApplyWeld()return self:GetClientNumber("shouldweld")==1 end
function TOOL:ShouldForceWeld()return cvarWeld:GetBool()end




function TOOL:ShouldApplyNoCollide()return self:GetClientNumber("shouldnocollide")==1 end
function TOOL:ShouldForceNoCollide()return cvarNoCollide:GetBool()end





function TOOL:ShouldStackRelative()return self:GetClientNumber("relative")==1 end





function TOOL:ShouldGhostAll()return self:GetClientNumber("ghostall")==1 end






function TOOL:ShouldAddHalos()return self:GetClientNumber("draw_halos")==1 end
function TOOL:GetHaloR()return math.Clamp(self:GetClientNumber("halo_r"),0,255)end
function TOOL:GetHaloG()return math.Clamp(self:GetClientNumber("halo_g"),0,255)end
function TOOL:GetHaloB()return math.Clamp(self:GetClientNumber("halo_b"),0,255)end
function TOOL:GetHaloA()return math.Clamp(self:GetClientNumber("halo_a"),0,255)end
function TOOL:GetHaloColor()return Color(self:GetHaloR(),self:GetHaloG(),self:GetHaloB(),self:GetHaloA())end





function TOOL:ShouldApplyMaterial()return self:GetClientNumber("material")==1 end





function TOOL:ShouldApplyColor()return self:GetClientNumber("color")==1 end






function TOOL:ShouldApplyPhysicalProperties()return self:GetClientNumber("physprop")==1 end







function TOOL:GetDelay()return cvarDelay:GetFloat()end






function TOOL:GetOpacity()return self:GetClientNumber("opacity")end







function TOOL:GetUseShiftKey()return self:GetClientNumber("use_shift_key")==1 end










function TOOL:LeftClick(tr,isRightClick)
local ply=self:GetOwner()


if ply:KeyDown(IN_USE)||(self:GetUseShiftKey()&&ply:KeyDown(IN_SPEED))then
 do return false end




 end

 if!IsValid(tr.Entity)||tr.Entity:GetClass()~="prop_physics"then return false end
 do return true end
































































































































































end









function TOOL:RightClick(tr)
local ply=self:GetOwner()


if ply:KeyDown(IN_USE)||(self:GetUseShiftKey()&&ply:KeyDown(IN_SPEED))then
 do return false end





 else

 return self:LeftClick(tr,true)
end

end







function TOOL:Reload()
do return false end
















end







function TOOL:ApplyMaterial(ent,material)
if!self:ShouldApplyMaterial()then ent:SetMaterial("")return end



 if!game.SinglePlayer()&&!list.Contains("OverrideMaterials",material)&&material~=""then return end

 ent:SetMaterial(material)
duplicator.StoreEntityModifier(ent,"material",{MaterialOverride=material})
end







function TOOL:ApplyColor(ent,data)
if!self:ShouldApplyColor()then return end

 ent:SetColor(data.Color)
ent:SetRenderMode(data.RenderMode)
ent:SetRenderFX(data.RenderFX)

duplicator.StoreEntityModifier(ent,"colour",table.Copy(data))
end







function TOOL:ApplyFreeze(newEnt,ent)
if self:ShouldForceFreeze()||self:ShouldApplyFreeze()then
 newEnt:GetPhysicsObject():EnableMotion(false)
ent:GetPhysicsObject():EnableMotion(false)
else
 newEnt:GetPhysicsObject():Wake()
end
end







function TOOL:ApplyWeld(lastEnt,newEnt)
if!self:ShouldForceWeld()&&!self:ShouldApplyWeld()then return true end

 local ply=self:GetOwner()
if!ply:CheckLimit("constraints")then return false end

 local forceLimit=0
 local isNocollided=self:ShouldForceNoCollide()||self:ShouldApplyNoCollide()
local deleteOnBreak=false

 local weld=constraint.Weld(lastEnt,newEnt,0,0,forceLimit,isNocollided,deleteOnBreak)
ply:AddCount("constraints",weld)

return true
end







function TOOL:ApplyNoCollide(lastEnt,newEnt)
if!self:ShouldForceNoCollide()&&!self:ShouldApplyNoCollide()then return true end


 if self:ShouldForceWeld()||self:ShouldApplyWeld()then return true end

 local ply=self:GetOwner()
if!ply:CheckLimit("constraints")then return false end

 local nocol=constraint.NoCollide(lastEnt,newEnt,0,0)
ply:AddCount("constraints",nocol)

return true
end









function TOOL:ApplyPhysicalProperties(original,newEnt,boneID,properties)
if!self:ShouldApplyPhysicalProperties()then return end

 if boneID then construct.SetPhysProp(nil,newEnt,boneID,nil,properties)end
 newEnt:GetPhysicsObject():SetMass(original:GetPhysicsObject():GetMass())
end

 do




 local cvarTool=GetConVar("gmod_toolmode")
local cvarCount=GetConVar(mode.."_count")
local cvarMode=GetConVar(mode.."_mode")
local cvarDirection=GetConVar(mode.."_direction")
local cvarOffsetX=GetConVar(mode.."_offsetx")
local cvarOffsetY=GetConVar(mode.."_offsety")
local cvarOffsetZ=GetConVar(mode.."_offsetz")
local cvarPitch=GetConVar(mode.."_pitch")
local cvarYaw=GetConVar(mode.."_yaw")
local cvarRoll=GetConVar(mode.."_roll")
local cvarRelative=GetConVar(mode.."_relative")
local cvarMaterial=GetConVar(mode.."_material")
local cvarColor=GetConVar(mode.."_color")
local cvarGhostAll=GetConVar(mode.."_ghostall")
local cvarOpacity=GetConVar(mode.."_opacity")
local cvarHalo=GetConVar(mode.."_draw_halos")
local cvarHaloR=GetConVar(mode.."_halo_r")
local cvarHaloG=GetConVar(mode.."_halo_g")
local cvarHaloB=GetConVar(mode.."_halo_b")
local cvarHaloA=GetConVar(mode.."_halo_a")
local cvarHalo=GetConVar(mode.."_draw_halos")
local cvarAxis=GetConVar(mode.."_draw_axis")
local cvarAxisLbl=GetConVar(mode.."_axis_labels")
local cvarAxisAng=GetConVar(mode.."_axis_angles")


local o1=Vector(0,0,0.05)
local o2=Vector(0,0,-0.05)
local o3=Vector(0.05,0,0)
local o4=Vector(-0.05,0,0)
local ao=2.5


 local RED=Color(255,50,50)
local GREEN=Color(0,255,0)
local BLUE=Color(50,150,255)
local BLACK=Color(0,0,0)

surface.CreateFont(mode.."_direction",{
font="Arial",
size=24,
weight=700,
antialias=true
})





local function getStackSize()return cvarCount:GetInt()end
 local function getMaxPerStack()return cvarMaxPerStack:GetInt()end
 local function getStackerMode()return cvarMode:GetInt()end
 local function getDirection()return cvarDirection:GetInt()end
 local function getOpacity()return cvarOpacity:GetInt()end
 local function shouldGhostAll()return cvarGhostAll:GetBool()end
 local function shouldStackRelative()return cvarRelative:GetBool()end
 local function shouldApplyMaterial()return cvarMaterial:GetBool()end
 local function shouldApplyColor()return cvarColor:GetBool()end
 local function shouldAddHalos()return cvarHalo:GetBool()end

 local function getOffsetVector()
return Vector(math.Clamp(cvarOffsetX:GetFloat(),-cvarMaxOffX:GetFloat(),cvarMaxOffX:GetFloat()),
math.Clamp(cvarOffsetY:GetFloat(),-cvarMaxOffY:GetFloat(),cvarMaxOffY:GetFloat()),
math.Clamp(cvarOffsetZ:GetFloat(),-cvarMaxOffZ:GetFloat(),cvarMaxOffZ:GetFloat()))
end

 local function getRotationAngle()
return Angle(math.Clamp(cvarPitch:GetFloat(),-MAX_ANGLE,MAX_ANGLE),
math.Clamp(cvarYaw:GetFloat(),-MAX_ANGLE,MAX_ANGLE),
math.Clamp(cvarRoll:GetFloat(),-MAX_ANGLE,MAX_ANGLE))
end

 local function getHaloColor()
return Color(cvarHaloR:GetInt(),
cvarHaloG:GetInt(),
cvarHaloB:GetInt(),
cvarHaloA:GetInt())
end






 function TOOL:Init()

cvarTool=GetConVar("gmod_toolmode")
cvarCount=GetConVar(mode.."_count")
cvarMode=GetConVar(mode.."_mode")
cvarDirection=GetConVar(mode.."_direction")
cvarOffsetX=GetConVar(mode.."_offsetx")
cvarOffsetY=GetConVar(mode.."_offsety")
cvarOffsetZ=GetConVar(mode.."_offsetz")
cvarPitch=GetConVar(mode.."_pitch")
cvarYaw=GetConVar(mode.."_yaw")
cvarRoll=GetConVar(mode.."_roll")
cvarRelative=GetConVar(mode.."_relative")
cvarMaterial=GetConVar(mode.."_material")
cvarColor=GetConVar(mode.."_color")
cvarGhostAll=GetConVar(mode.."_ghostall")
cvarOpacity=GetConVar(mode.."_opacity")
cvarHalo=GetConVar(mode.."_draw_halos")
cvarHaloR=GetConVar(mode.."_halo_r")
cvarHaloG=GetConVar(mode.."_halo_g")
cvarHaloB=GetConVar(mode.."_halo_b")
cvarHaloA=GetConVar(mode.."_halo_a")
cvarHalo=GetConVar(mode.."_draw_halos")
cvarAxis=GetConVar(mode.."_draw_axis")
cvarAxisLbl=GetConVar(mode.."_axis_labels")
cvarAxisAng=GetConVar(mode.."_axis_angles")
end










 local function createGhostStack(ent)
if improvedstacker.GetGhosts()then improvedstacker.ReleaseGhosts()end


 local count=getStackSize()
local maxCount=getMaxPerStack()
if!shouldGhostAll()&&count~=0 then count=1 end
 if maxCount>=0&&count>maxCount then count=maxCount end

 local entMod=ent:GetModel()
local entSkin=ent:GetSkin()

local ghosts={}
local ghost


 for i=1,count do
 ghost=ClientsideModel(entMod)

if!IsValid(ghost)then continue end

 ghost:SetModel(entMod)
ghost:SetSkin(entSkin)
ghost:Spawn()

ghost:SetRenderMode(RENDERMODE_TRANSALPHA)

table.insert(ghosts,ghost)
end


 improvedstacker.SetGhosts(ghosts)

return true
 end









 local function validateGhostStack()

local ghosts=improvedstacker.GetGhosts()
if!ghosts then return false end


 for i=1,#ghosts do
 if!IsValid(ghosts[ i])then return false end
 end


 local count=getStackSize()
local maxCount=getMaxPerStack()
if maxCount>=0&&count>maxCount then count=maxCount end


 if#ghosts~=count&&shouldGhostAll()then return false

 elseif#ghosts~=1&&!shouldGhostAll()then return false end

 return true
 end







 local function updateGhostStack(ent)
local stackMode=getStackerMode()
local stackDirection=getDirection()
local stackOffset=getOffsetVector()
local stackRotation=getRotationAngle()
local stackRelative=shouldStackRelative()

local applyMat=shouldApplyMaterial()
local applyCol=shouldApplyColor()

local lastEnt=ent
 local entPos=ent:GetPos()
local entAng=ent:GetAngles()
local entMat=ent:GetMaterial()
local entCol=ent:GetColor()
entCol.a=getOpacity()

local direction,offset

 local distance=improvedstacker.GetDistance(stackMode,stackDirection,ent)

local ghost
 local ghosts=improvedstacker.GetGhosts()

for i=1,#ghosts do


 if i==1||(stackMode==improvedstacker.MODE_PROP&&stackRelative)then
 direction=improvedstacker.GetDirection(stackMode,stackDirection,entAng)
offset=improvedstacker.GetOffset(stackMode,stackDirection,entAng,stackOffset)
end


 entPos=entPos+(direction*distance)+offset

 improvedstacker.RotateAngle(stackMode,stackDirection,entAng,stackRotation)

local ghost=ghosts[ i]
ghost:SetPos(entPos)
ghost:SetAngles(entAng)
ghost:SetMaterial((applyMat&&entMat)||"")
ghost:SetColor((applyCol&&entCol)||TRANSPARENT)
ghost:SetNoDraw(false)

lastEnt=ghost
 end
 end











 hook.Add("PreDrawHalos",mode.."_predrawhalos",function()

local ply=LocalPlayer()
if!IsValid(ply)then return end


 local wep=ply:GetActiveWeapon()
if!(IsValid(wep)&&wep:GetClass()=="gmod_tool"&&cvarTool&&cvarTool:GetString()==mode)then
 improvedstacker.ReleaseGhosts()
improvedstacker.SetLookedAt(nil)
return
 end


 local lookingAt=ply:GetEyeTrace().Entity
 if!(IsValid(lookingAt)&&lookingAt:GetClass()=="prop_physics")then
 improvedstacker.ReleaseGhosts()
improvedstacker.SetLookedAt(nil)
return
 end










 improvedstacker.SetLookingAt(lookingAt)

local lookedAt=improvedstacker.GetLookedAt()


if lookingAt==lookedAt then

 if validateGhostStack()then

 updateGhostStack(lookingAt)
else

 improvedstacker.ReleaseGhosts()
improvedstacker.SetLookedAt(nil)
return
 end

 else

 if createGhostStack(lookingAt)then

 improvedstacker.SetLookedAt(lookingAt)
end
 end


 if!shouldAddHalos()then return end


 local ghosts=improvedstacker.GetGhosts()
if!ghosts||#ghosts<=0 then return end

 halo.Add(ghosts,getHaloColor())
end)








hook.Add("PostDrawTranslucentRenderables",mode.."_directions",function(drawingDepth,drawingSky)
if drawingSky then return end


 local ply=LocalPlayer()
if!IsValid(ply)then return end


 if!(cvarAxis&&cvarAxis:GetBool())then return end


 local wep=ply:GetActiveWeapon()
if!(IsValid(wep)&&wep:GetClass()=="gmod_tool"&&cvarTool&&cvarTool:GetString()==mode)then
 return
 end


 local ent=ply:GetEyeTrace().Entity
 if!IsValid(ent)then
 return
 end

 local pos=ent:GetPos()

local f=ent:GetForward()
local r=ent:GetRight()
local u=ent:GetUp()


render.DrawLine(pos,pos+(f*50),RED,false)
render.DrawLine(pos+(f*50)- f*ao+Vector(0,0,ao),pos+(f*50),RED,false)
render.DrawLine(pos+(f*50)- f*ao - Vector(0,0,ao),pos+(f*50),RED,false)
render.DrawLine(pos+o1,pos+(f*50)+o1,RED,false)
render.DrawLine(pos+o2,pos+(f*50)+o2,RED,false)


render.DrawLine(pos,pos+(r*50),GREEN,false)
render.DrawLine(pos+(r*50)- r*ao+f*ao,pos+(r*50),GREEN,false)
render.DrawLine(pos+(r*50)- r*ao - f*ao,pos+(r*50),GREEN,false)
render.DrawLine(pos+o1,pos+(r*50)+o1,GREEN,false)
render.DrawLine(pos+o2,pos+(r*50)+o2,GREEN,false)


render.DrawLine(pos,pos+(u*50),BLUE,false)
render.DrawLine(pos+(u*50)- u*ao+r*ao,pos+(u*50),BLUE,false)
render.DrawLine(pos+(u*50)- u*ao - r*ao,pos+(u*50),BLUE,false)
render.DrawLine(pos+o3,pos+(u*50)+o3,BLUE,false)
render.DrawLine(pos+o4,pos+(u*50)+o4,BLUE,false)


if!(cvarAxisLbl&&cvarAxisAng)then return end
 if!(cvarAxisLbl:GetBool()||cvarAxisAng:GetBool())then return end

 local fs=(pos+f*50 - u*5):ToScreen()
local rs=(pos+r*50 - u*5):ToScreen()
local us=(pos+u*55):ToScreen()

local ang=ent:GetAngles()

local front=("%s%s"):format(cvarAxisLbl:GetBool()&&"Front "||"",cvarAxisAng:GetBool()&&"("..ang.x..")"||"")
local right=("%s%s"):format(cvarAxisLbl:GetBool()&&"Right "||"",cvarAxisAng:GetBool()&&"("..ang.y..")"||"")
local upwrd=("%s%s"):format(cvarAxisLbl:GetBool()&&"Up "||"",cvarAxisAng:GetBool()&&"("..ang.z..")"||"")

cam.Start2D()
draw.SimpleTextOutlined(front,mode.."_direction",fs.x,fs.y,RED,0,0,1,BLACK)
draw.SimpleTextOutlined(right,mode.."_direction",rs.x,rs.y,GREEN,0,0,1,BLACK)
draw.SimpleTextOutlined(upwrd,mode.."_direction",us.x,us.y,BLUE,1,0,1,BLACK)
cam.End2D()

end)

end

 do







 local function buildCPanel(cpanel)

local presets={
Label="Presets",
MenuButton=1,
Folder=mode,
Options={
["Default"]={
[mode.."_mode"]=tostring(improvedstacker.MODE_PROP),
[mode.."_direction"]=tostring(improvedstacker.DIRECTION_UP),
[mode.."_count"]="1",
[mode.."_freeze"]="1",
[mode.."_shouldweld"]="0",
[mode.."_shouldnocollide"]="0",
[mode.."_ghostall"]="1",
[mode.."_material"]="1",
[mode.."_physprop"]="1",
[mode.."_color"]="1",
[mode.."_offsetx"]="0",
[mode.."_offsety"]="0",
[mode.."_offsetz"]="0",
[mode.."_pitch"]="0",
[mode.."_yaw"]="0",
[mode.."_roll"]="0",
[mode.."_relative"]="1",
[mode.."_draw_halos"]="0",
[mode.."_halo_r"]="255",
[mode.."_halo_g"]="0",
[mode.."_halo_b"]="0",
[mode.."_halo_a"]="255",
[mode.."_draw_axis"]="1",
[mode.."_axis_labels"]="1",
[mode.."_axis_angles"]="0",
},
},
CVars={
mode.."_mode",
mode.."_direction",
mode.."_count",
mode.."_freeze",
mode.."_shouldweld",
mode.."_shouldnocollide",
mode.."_ghostall",
mode.."_material",
mode.."_physprop",
mode.."_color",
mode.."_offsetx",
mode.."_offsety",
mode.."_offsetz",
mode.."_pitch",
mode.."_yaw",
mode.."_roll",
mode.."_relative",
mode.."_draw_halos",
mode.."_halo_r",
mode.."_halo_g",
mode.."_halo_b",
mode.."_halo_a",
mode.."_draw_axis",
mode.."_axis_labels",
mode.."_axis_angles",
}
}

local relativeOptions={
["World"]={[mode.."_mode"]=improvedstacker.MODE_WORLD},
["Prop"]={[mode.."_mode"]=improvedstacker.MODE_PROP},
}

local relative={Label="Stack relative to: ",MenuButton="0",Options=relativeOptions}

local directionOptions={
["1 - Front"]={[mode.."_direction"]=improvedstacker.DIRECTION_FRONT},
["2 - Back"]={[mode.."_direction"]=improvedstacker.DIRECTION_BACK},
["3 - Right"]={[mode.."_direction"]=improvedstacker.DIRECTION_RIGHT},
["4 - Left"]={[mode.."_direction"]=improvedstacker.DIRECTION_LEFT},
["5 - Up"]={[mode.."_direction"]=improvedstacker.DIRECTION_UP},
["6 - Down"]={[mode.."_direction"]=improvedstacker.DIRECTION_DOWN},
}

local directions={Label="Stack direction: ",MenuButton="0",Options=directionOptions}

cpanel:ControlHelp("")
cpanel:AddControl("Label",{Text="Stacker Presets: "})
cpanel:AddControl("ComboBox",presets)
cpanel:AddControl("Checkbox",{Label="Freeze stacked props",Command=mode.."_freeze"})
cpanel:AddControl("Checkbox",{Label="Weld stacked props",Command=mode.."_shouldweld"})
cpanel:AddControl("Checkbox",{Label="No-Collide stacked props with each other",Command=mode.."_shouldnocollide"})
cpanel:AddControl("ComboBox",relative)
cpanel:AddControl("ComboBox",directions)
cpanel:AddControl("Slider",{Label="Stack size",Min=1,Max=cvarMaxPerStack:GetInt(),Command=mode.."_count",Description="How many props to create in each stack"})
cpanel:AddControl("Button",{Label="Reset offsets",Command=mode.."_reset_offsets"})
cpanel:AddControl("Slider",{Label="X  (-back, +front)",Type="Float",Min=- cvarMaxOffX:GetInt(),Max=cvarMaxOffX:GetInt(),Value=0,Command=mode.."_offsetx"})
cpanel:AddControl("Slider",{Label="Y  (-left, +right)",Type="Float",Min=- cvarMaxOffY:GetInt(),Max=cvarMaxOffY:GetInt(),Value=0,Command=mode.."_offsety"})
cpanel:AddControl("Slider",{Label="Z  (-down, +up)",Type="Float",Min=- cvarMaxOffZ:GetInt(),Max=cvarMaxOffZ:GetInt(),Value=0,Command=mode.."_offsetz"})
cpanel:AddControl("Button",{Label="Reset angles",Command=mode.."_reset_angles"})
cpanel:AddControl("Slider",{Label="Pitch  (-down, +up)",Type="Float",Min=-MAX_ANGLE,Max=MAX_ANGLE,Value=0,Command=mode.."_pitch"})
cpanel:AddControl("Slider",{Label="Yaw   (-left, +right)",Type="Float",Min=-MAX_ANGLE,Max=MAX_ANGLE,Value=0,Command=mode.."_yaw"})
cpanel:AddControl("Slider",{Label="Roll    (-left, +right)",Type="Float",Min=-MAX_ANGLE,Max=MAX_ANGLE,Value=0,Command=mode.."_roll"})

cpanel:AddControl("Button",{Label=(showSettings&&"Click to hide settings"||"Click to show settings"),Command=mode.."_show_settings"})

if showSettings then
 cpanel:AddControl("Checkbox",{Label="Change stack size with SHIFT + left/right-click",Command=mode.."_use_shift_key",Description="Toggles the ability to hold SHIFT and click the left and right mouse buttons to change stack size"})
cpanel:AddControl("Checkbox",{Label="Stack relative to new rotation",Command=mode.."_relative",Description="Stacks each prop relative to the prop right before it. This allows you to create curved stacks"})
cpanel:AddControl("Checkbox",{Label="Apply material",Command=mode.."_material",Description="Applies the material of the original prop to all stacked props"})
cpanel:AddControl("Checkbox",{Label="Apply color",Command=mode.."_color",Description="Applies the color of the original prop to all stacked props"})
cpanel:AddControl("Checkbox",{Label="Apply physical properties",Command=mode.."_physprop",Description="Applies the physical properties of the original prop to all stacked props"})
cpanel:AddControl("Checkbox",{Label="Ghost all props in the stack",Command=mode.."_ghostall",Description="Creates every ghost prop in the stack instead of just the first ghost prop"})
cpanel:AddControl("Checkbox",{Label="Draw XYZ axis",Command=mode.."_draw_axis",})
cpanel:AddControl("Checkbox",{Label="Draw XYZ axis labels",Command=mode.."_axis_labels",})
cpanel:AddControl("Checkbox",{Label="Draw XYZ axis angles",Command=mode.."_axis_angles",})
cpanel:AddControl("Checkbox",{Label="Add halos to ghosted props",Command=mode.."_draw_halos",Description="Gives halos to all of the props in to ghosted stack"})
cpanel:AddControl("Slider",{Label="Opacity",Type="Integer",Min=0,Max=255,Command=mode.."_opacity"})
cpanel:AddControl("Color",{Label="Halo color",Red=mode.."_halo_r",Green=mode.."_halo_g",Blue=mode.."_halo_b",Alpha=mode.."_halo_a"})
end
 end

 concommand.Add(mode.."_show_settings",function(ply,cmd,args)
local cpanel=controlpanel.Get(mode)
if!IsValid(cpanel)then return end
 showSettings=!showSettings
 cpanel:ClearControls()
buildCPanel(cpanel)
end)

TOOL.BuildCPanel=buildCPanel








 hook.Add("PopulateToolMenu",mode.."AdminUtilities",function()
spawnmenu.AddToolMenuOption("Utilities","Admin",mode.."_utils","Stacker - Improved","","",function(cpanel)


local presets={
label="Presets",
menubutton=1,
folder=mode.."_admin",
options={
["Default"]=improvedstacker.SETTINGS_DEFAULT,
["Sandbox"]=improvedstacker.SETTINGS_SANDBOX,
["DarkRP"]=improvedstacker.SETTINGS_DARKRP,
["Singleplayer"]=improvedstacker.SETTINGS_SINGLEPLAYER,
},
cvars={
{CVar=mode.."_max_per_player",CCmd=mode.."_set_max_per_player"},
{CVar=mode.."_max_per_stack",CCmd=mode.."_set_max_per_stack"},
{CVar=mode.."_delay",CCmd=mode.."_set_delay"},
{CVar=mode.."_max_offsetx",CCmd=mode.."_set_max_offsetx"},
{CVar=mode.."_max_offsety",CCmd=mode.."_set_max_offsety"},
{CVar=mode.."_max_offsetz",CCmd=mode.."_set_max_offsetz"},
{CVar=mode.."_force_freeze",CCmd=mode.."_set_force_freeze"},
{CVar=mode.."_force_weld",CCmd=mode.."_set_force_weld"},
{CVar=mode.."_force_nocollide",CCmd=mode.."_set_force_nocollide"},
{CVar=mode.."_force_stayinworld",CCmd=mode.."_set_force_stayinworld"},
},
}

local ctrl=vgui.Create("StackerControlPresets",cpanel)
ctrl:SetPreset(presets.folder)
for k,v in pairs(presets.options)do
 ctrl:AddOption(k,v)
end
 for k,v in pairs(presets.cvars)do
 ctrl:AddConVar(v)
end
 cpanel:AddItem(ctrl)



local bg=Color(210,210,210)||Color(179,216,255)
local fg=Color(240,240,240)||Color(229,242,255)

local sliders={
{String="max_per_player",Min=-1,Max=2048,Decimals=0},
{String="max_per_stack",Min=1,Max=100,Decimals=0},
{String="delay",Min=0,Max=5,},
{String="max_offsetx",Min=0,Max=10000,},
{String="max_offsety",Min=0,Max=10000,},
{String="max_offsetz",Min=0,Max=10000,},
}

local sliderlist=vgui.Create("DListLayout",cpanel)
sliderlist:DockPadding(3,1,3,3)
sliderlist:SetPaintBackground(true)
function sliderlist:Paint(w,h)
draw.RoundedBox(0,0,0,w,h,bg)
end
 cpanel:AddItem(sliderlist)

for k,data in pairs(sliders)do
 local list=vgui.Create("DListLayout",sliderlist)
list:DockPadding(5,0,5,5)
list:DockMargin(0,2,0,0)
list:SetPaintBackground(true)
function list:Paint(w,h)
draw.RoundedBox(0,0,0,w,h,fg)
end

 local decimals=data.Decimals||2


 local labelMap={
max_per_player="Props per player",
max_per_stack="Stack size",
delay="Delay",
max_offsetx="Maximum X offset",
max_offsety="Maximum Y offset",
max_offsetz="Maximum Z offset",
}

local slider=vgui.Create("StackerDNumSlider",list)
slider:SetText(labelMap[data.String]||data.String)
slider.Label:SetFont("DermaDefaultBold")
slider:SetMinMax(data.Min,data.Max)
slider:SetDark(true)
slider:SizeToContents()
slider:SetDecimals(decimals)
slider:SetValue(decimals==0&&GetConVar(mode.."_"..data.String):GetInt()||GetConVar(mode.."_"..data.String):GetFloat(),true)

local cmd=mode.."_set_"..data.String

 function slider:OnValueChanged(value)
value=math.Round(value,decimals)
RunConsoleCommand(cmd,value)
end


 local helpMap={
max_per_player="Maximum stacked props each player is limited to.",
max_per_stack="Maximum props per stack (left-click).",
delay="Delay (in seconds) between each Stacker use (left/right-click)",
max_offsetx="Maximum distance between stacked props (X-axis).",
max_offsety="Maximum distance between stacked props (Y-axis).",
max_offsetz="Maximum distance between stacked props (Z-axis).",
}

if helpMap[data.String]then
 local help=vgui.Create("DLabel",list)
help:SetText(helpMap[data.String])
help:DockMargin(10,0,5,0)
help:SetWrap(true)
help:SetDark(true)
help:SetAutoStretchVertical(true)
help:SetFont("DermaDefault")
end


 local warningMap={
max_per_player="Primarily for Roleplay gamemodes. For Sandbox gamemodes, this should generally be unlimited (-1).",
max_offsetx="Primarily for Roleplay gamemodes. Don't modify unless you know what you're doing.",
max_offsety="Primarily for Roleplay gamemodes. Don't modify unless you know what you're doing.",
max_offsetz="Primarily for Roleplay gamemodes. Don't modify unless you know what you're doing.",
}

if warningMap[data.String]then
 local help=vgui.Create("DLabel",list)
help:SetText(warningMap[data.String])
help:DockMargin(10,0,5,0)
help:SetWrap(true)
help:SetDark(true)
help:SetAutoStretchVertical(true)
help:SetFont("DermaDefault")
help:SetTextColor(Color(200,0,0))
end

 cvars.AddChangeCallback(mode.."_"..data.String,function(name,old,new)
if!IsValid(slider)then return end
 slider:SetValue(GetConVar(mode.."_"..data.String):GetFloat(),true)
end,mode.."_"..data.String.."_utilities")
end



 local checkboxes={
"freeze",
"weld",
"nocollide",
"nocollide_all",
"stayinworld",
}

local cblist=vgui.Create("DListLayout",cpanel)
cblist:DockPadding(3,1,3,3)
cblist:SetPaintBackground(true)
function cblist:Paint(w,h)
draw.RoundedBox(0,0,0,w,h,bg)
end
 cpanel:AddItem(cblist)

for k,data in pairs(checkboxes)do
 local list=vgui.Create("DListLayout",cblist)
list:DockPadding(5,5,5,5)
list:DockMargin(0,2,0,0)
list:SetPaintBackground(true)
function list:Paint(w,h)
draw.RoundedBox(0,0,0,w,h,fg)
end


 local checkboxMap={
freeze="Freeze stacked props",
weld="Weld stacked props",
nocollide="No-Collide stacked props with each other",
nocollide_all="No-Collide stacked props with EVERYTHING",
stayinworld="Stay in world",
}

local cb=vgui.Create("DCheckBoxLabel",list)
cb:SetText(checkboxMap[data]||data)
cb:SetChecked(GetConVar(mode.."_force_"..data):GetBool())
cb.Label:SetFont("DermaDefaultBold")
cb:SizeToContents()
cb:SetDark(true)

if data=="nocollide_all"then
 cb:SetDisabled(true)
end

 function cb:OnChange(bool)RunConsoleCommand(mode.."_set_force_"..data,bool&&"1"||"0")end

 cvars.AddChangeCallback(mode.."_force_"..data,function(name,old,new)
if!IsValid(cb)then return end
 cb:SetChecked(tobool(new))
end,mode.."_"..data.."_utilities")


local helpMap={
freeze="Stacked props are frozen when spawned.",
shouldweld="Stacked props are welded to each other when spawned.",
shouldnocollide="Stacked props won't collide with other stacked props.",
nocollide_all="Stacked props won't collide with anything except players, NPCs, vehicles, and the world.",
stayinworld="Prevents stacked props from being created outside of the map.",
}

if helpMap[data]then
 local help=vgui.Create("DLabel",list)
help:SetText(helpMap[data])
help:DockMargin(25,5,5,0)
help:SetWrap(true)
help:SetDark(true)
help:SetAutoStretchVertical(true)
help:SetFont("DermaDefault")
end


 local warningMap={
freeze="For DarkRP.",
shouldweld="For DarkRP.",
shouldnocollide="For DarkRP.",
nocollide_all="DO NOT CHANGE WHILE THE SERVER IS RUNNING. This uses the GM.ShouldCollide hook and is experimental. It works and is guaranteed to stop crashes from Stacker, but needs more testing.",
}

if warningMap[data]then
 local help=vgui.Create("DLabel",list)
help:SetText(warningMap[data])
help:DockMargin(25,5,5,0)
help:SetWrap(true)
help:SetDark(true)
help:SetAutoStretchVertical(true)
help:SetFont("DermaDefault")
help:SetTextColor(Color(200,0,0))
end
 end
 end)
end)
end
