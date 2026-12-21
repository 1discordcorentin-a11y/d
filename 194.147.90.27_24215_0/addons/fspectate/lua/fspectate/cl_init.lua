-- oink.industries
-- lua source: addons/fspectate/lua/fspectate/cl_init.lua
FSpectate={}

local stopSpectating,startFreeRoam
local isSpectating=false
local specEnt
local thirdperson=true
local isRoaming=false
local roamPos
local roamVelocity=Vector(0)
local thirdPersonDistance=100




function FSpectate.getSpecEnt()
if isSpectating&&!isRoaming then
 return IsValid(specEnt)&&specEnt||nil
 else
 return nil
 end
end





hook.Add("Initialize","FSpectate",function()
surface.CreateFont("UiBold",{
size=16,
weight=800,
antialias=true,
shadow=false,
font="Verdana"})

if!FAdmin then return end
 FAdmin.StartHooks["zzSpectate"]=function()
FAdmin.Commands.AddCommand("Spectate",nil,"<Player>")


FAdmin.ScoreBoard.Main.AddPlayerRightClick("Spectate",function(ply)
if!IsValid(ply)then return end
 RunConsoleCommand("FSpectate",ply:UserID())
end)

local canSpectate=false
 local function calcAccess()
CAMI.PlayerHasAccess(LocalPlayer(),"FSpectate",function(b,_)
canSpectate=b
 end)
end


 FAdmin.ScoreBoard.Player:AddActionButton("Spectate","fadmin/icons/spectate",Color(0,200,0,255),function(ply)calcAccess()return canSpectate&&ply~=LocalPlayer()end,function(ply)
if!IsValid(ply)then return end
 RunConsoleCommand("FSpectate",ply:UserID())
end)
end
end)




local function getThirdPersonPos(ent)
local aimvector=LocalPlayer():GetAimVector()
local startPos=ent:IsPlayer()&&ent:GetShootPos()||ent:LocalToWorld(ent:OBBCenter())
local endpos=startPos - aimvector*thirdPersonDistance

 local tracer={
start=startPos,
endpos=endpos,
filter=specEnt
}

local trace=util.TraceLine(tracer)

return trace.HitPos+trace.HitNormal*10
end




local view={}
local function getCalcView()
if!isRoaming then
 if thirdperson then
 view.origin=getThirdPersonPos(specEnt)
view.angles=LocalPlayer():EyeAngles()
else
 view.origin=specEnt:IsPlayer()&&specEnt:GetShootPos()||specEnt:LocalToWorld(specEnt:OBBCenter())
view.angles=specEnt:IsPlayer()&&specEnt:EyeAngles()||specEnt:GetAngles()
end

 roamPos=view.origin
 view.drawviewer=false

 return view
 end

 view.origin=roamPos
 view.angles=LocalPlayer():EyeAngles()
view.drawviewer=true

 return view
end





local function specCalcView(ply,origin,angles,fov)
if!IsValid(specEnt)&&!isRoaming then
 startFreeRoam()
return
 end

 view=getCalcView()

if IsValid(specEnt)then
 specEnt:SetNoDraw(!thirdperson)
end

 return view
end




local function findNearestObject()
local aimvec=LocalPlayer():GetAimVector()

local fromPos=!isRoaming&&IsValid(specEnt)&&specEnt:EyePos()||roamPos

 local lookingAt=util.QuickTrace(fromPos,aimvec*5000,LocalPlayer())
local ent=lookingAt.Entity

 if IsValid(ent)then return ent end

 local foundPly,foundDot=nil,0

 for _,ply in ipairs(player.GetAll())do
 if!IsValid(ply)||ply==LocalPlayer()then continue end

 local pos=ply:GetShootPos()
local dot=(pos - fromPos):GetNormalized():Dot(aimvec)


if dot<0.97 then continue end

 if dot<foundDot then continue end

 local trace=util.QuickTrace(fromPos,pos - fromPos,ply)

if trace.Hit then continue end

 foundPly,foundDot=ply,dot
 end

 return foundPly
end




local function spectateLookingAt()
local obj=findNearestObject()

if!IsValid(obj)then return end

 isRoaming=false
 specEnt=obj

 net.Start("FSpectateTarget")
net.WriteEntity(obj)
net.SendToServer()
end






local keysDown={}
local function specBinds(ply,bind,pressed)
local key=input.LookupBinding(bind)

if bind=="+jump"then
 stopSpectating()
return true
 elseif bind=="+reload"&&pressed then
 local pos=getCalcView().origin - Vector(0,0,64)
RunConsoleCommand("FTPToPos",string.format("%d, %d, %d",pos.x,pos.y,pos.z),
string.format("%d, %d, %d",roamVelocity.x,roamVelocity.y,roamVelocity.z))
stopSpectating()
elseif bind=="+attack"&&pressed then
 if!isRoaming then
 startFreeRoam()
else
 spectateLookingAt()
end
 return true
 elseif bind=="+attack2"&&pressed then
 if isRoaming then
 roamPos=roamPos+LocalPlayer():GetAimVector()*500
 return true
 end
 thirdperson=!thirdperson

 return true
 elseif isRoaming&&!LocalPlayer():KeyDown(IN_USE)then
 local keybind=string.upper(string.match(bind,"+([a-z A-Z 0-9]+)")||"")
if!keybind||keybind=="USE"||keybind=="SHOWSCORES"||string.find(bind,"messagemode")then return end

 keysDown[keybind]=pressed

 return true
 elseif!isRoaming&&thirdperson&&(key=="MWHEELDOWN"||key=="MWHEELUP")then
 thirdPersonDistance=thirdPersonDistance+10*(key=="MWHEELDOWN"&&1||-1)
end

end





local function fadminmenushow()
if isRoaming then
 FAdmin.ScoreBoard.ChangeView("Main")
elseif IsValid(specEnt)&&specEnt:IsPlayer()then
 FAdmin.ScoreBoard.ChangeView("Main")
FAdmin.ScoreBoard.ChangeView("Player",specEnt)
end
end






local LineMat=Material("cable/new_cable_lit")
local linesToDraw={}
local function lookingLines()
if!linesToDraw[0]then return end

 render.SetMaterial(LineMat)

cam.Start3D(view.origin,view.angles)
for i=0,#linesToDraw,3 do
 render.DrawBeam(linesToDraw[i],linesToDraw[i+1],4,0.01,10,linesToDraw[i+2])
end
 cam.End3D()
end





local function gunpos(ply)
local wep=ply:GetActiveWeapon()
if!IsValid(wep)then return ply:EyePos()end
 local att=wep:GetAttachment(1)
if!att then return ply:EyePos()end
 return att.Pos
end





local function specThink()
local ply=LocalPlayer()


local pls=player.GetAll()
local lastPly=0
 local skip=0
 for i=0,#pls - 1 do
 local p=pls[i+1]
if!IsValid(p)then continue end
 if!isRoaming&&p==specEnt&&!thirdperson then skip=skip+3 continue end

 local tr=p:GetEyeTrace()
local sp=gunpos(p)

local pos=i*3 - skip

 linesToDraw[pos]=tr.HitPos
 linesToDraw[pos+1]=sp
 linesToDraw[pos+2]=team.GetColor(p:Team())
lastPly=i
 end


 for i=#linesToDraw,lastPly*3+3,-1 do linesToDraw[i]=nil end

 if!isRoaming||keysDown["USE"]then return end

 local roamSpeed=1000
 local aimVec=ply:GetAimVector()
local direction
 local frametime=RealFrameTime()

if keysDown["FORWARD"]then
 direction=aimVec
 elseif keysDown["BACK"]then
 direction=-aimVec
 end

 if keysDown["MOVELEFT"]then
 local right=aimVec:Angle():Right()
direction=direction&&(direction - right):GetNormalized()||-right
 elseif keysDown["MOVERIGHT"]then
 local right=aimVec:Angle():Right()
direction=direction&&(direction+right):GetNormalized()||right
 end

 if keysDown["SPEED"]then
 roamSpeed=2500
 elseif keysDown["WALK"]||keysDown["DUCK"]then
 roamSpeed=300
 end

 roamVelocity=(direction||Vector(0,0,0))*roamSpeed

 roamPos=roamPos+roamVelocity*frametime
end




local uiForeground,uiBackground=Color(240,240,255,255),Color(20,20,20,150)
local red=Color(255,0,0,255)
local function drawHelp()
local scrHalfH=math.floor(ScrH()/ 2)
draw.WordBox(2,10,scrHalfH,"Left click: (Un)select player to spectate","UiBold",uiBackground,uiForeground)
draw.WordBox(2,10,scrHalfH+20,isRoaming&&"Right click: quickly move forwards"||"Right click: toggle thirdperson","UiBold",uiBackground,uiForeground)
draw.WordBox(2,10,scrHalfH+40,"Jump: Stop spectating","UiBold",uiBackground,uiForeground)
draw.WordBox(2,10,scrHalfH+60,"Reload: Stop spectating and teleport","UiBold",uiBackground,uiForeground)

if FAdmin then
 draw.WordBox(2,10,scrHalfH+80,"Opening FAdmin's menu while spectating a player","UiBold",uiBackground,uiForeground)
draw.WordBox(2,10,scrHalfH+100,"\twill open their page!","UiBold",uiBackground,uiForeground)
end


 local target=findNearestObject()
local pls=player.GetAll()
for i=1,#pls do
 local ply=pls[i]
if!IsValid(ply)then continue end
 if!isRoaming&&ply==specEnt then continue end

 local pos=ply:GetShootPos():ToScreen()
if!pos.visible then continue end

 local x,y=pos.x,pos.y

 draw.RoundedBox(2,x,y - 6,12,12,team.GetColor(ply:Team()))
draw.WordBox(2,x,y - 66,ply:Nick(),"UiBold",uiBackground,uiForeground)

if ply.HasBuildMode then
 draw.WordBox(2,x,y - 46,"Health: ".. ply:Health()..(ply:HasBuildMode()&&" (BUILD)"||" (PVP)"),"UiBold",uiBackground,uiForeground)
else
 draw.WordBox(2,x,y - 46,"Health: ".. ply:Health(),"UiBold",uiBackground,uiForeground)
end

 draw.WordBox(2,x,y - 26,ply:GetUserGroup(),"UiBold",uiBackground,uiForeground)
end

 if!isRoaming then return end

 if!IsValid(target)then return end

 local center=target:LocalToWorld(target:OBBCenter()):ToScreen()

draw.RoundedBox(4,center.x,center.y,16,16,red)
draw.WordBox(2,center.x+16,center.y,"Left click to spectate!","UiBold",uiBackground,uiForeground)
end




startFreeRoam=function()
roamPos=isSpectating&&roamPos||LocalPlayer():GetShootPos()

if IsValid(specEnt)then
 if specEnt:IsPlayer()then
 roamPos=thirdperson&&getThirdPersonPos(specEnt)||specEnt:GetShootPos()
end
 specEnt:SetNoDraw(false)
end

 specEnt=nil
 isRoaming=true
 keysDown={}
end





local function startSpectate(um)
isRoaming=net.ReadBool()
specEnt=net.ReadEntity()
specEnt=IsValid(specEnt)&&specEnt||nil

 if isRoaming then
 startFreeRoam()
end

 isSpectating=true
 keysDown={}

hook.Add("CalcView","FSpectate",specCalcView)
hook.Add("PlayerBindPress","FSpectate",specBinds)
hook.Add("ShouldDrawLocalPlayer","FSpectate",function()return isRoaming||thirdperson end)
hook.Add("Think","FSpectate",specThink)
hook.Add("HUDPaint","FSpectate",drawHelp)
hook.Add("FAdmin_ShowFAdminMenu","FSpectate",fadminmenushow)
hook.Add("RenderScreenspaceEffects","FSpectate",lookingLines)

timer.Create("FSpectatePosUpdate",0.5,0,function()
if!isRoaming then return end

 RunConsoleCommand("_FSpectatePosUpdate",roamPos.x,roamPos.y,roamPos.z)
end)
end
net.Receive("FSpectate",startSpectate)





stopSpectating=function()
hook.Remove("CalcView","FSpectate")
hook.Remove("PlayerBindPress","FSpectate")
hook.Remove("ShouldDrawLocalPlayer","FSpectate")
hook.Remove("Think","FSpectate")
hook.Remove("HUDPaint","FSpectate")
hook.Remove("FAdmin_ShowFAdminMenu","FSpectate")
hook.Remove("RenderScreenspaceEffects","FSpectate")

timer.Remove("FSpectatePosUpdate")

if IsValid(specEnt)then
 specEnt:SetNoDraw(false)
end

 RunConsoleCommand("FSpectate_StopSpectating")
isSpectating=false
end
