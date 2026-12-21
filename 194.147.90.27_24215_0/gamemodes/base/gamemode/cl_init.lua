-- oink.industries
-- lua source: gamemodes/base/gamemode/cl_init.lua

include("shared.lua")
include("cl_scoreboard.lua")
include("cl_targetid.lua")
include("cl_hudpickup.lua")
include("cl_spawnmenu.lua")
include("cl_deathnotice.lua")
include("cl_pickteam.lua")
include("cl_voice.lua")





function GM:Initialize()

GAMEMODE.ShowScoreboard=false

end





function GM:InitPostEntity()
end





function GM:Think()
end





function GM:PlayerBindPress(pl,bind,down)

return false

end





function GM:HUDShouldDraw(name)


local ply=LocalPlayer()
if IsValid(ply)then

 local wep=ply:GetActiveWeapon()

if IsValid(wep)then

 local fShouldDraw=wep.HUDShouldDraw

 if isfunction(fShouldDraw)then

 local ret=fShouldDraw(wep,name)
if ret!=nil then return ret end

 end

 end

 end

 return true

end





function GM:HUDPaint()

hook.Run("HUDDrawTargetID")
hook.Run("HUDDrawPickupHistory")
hook.Run("DrawDeathNotice",0.85,0.04)

end





function GM:HUDPaintBackground()
end





function GM:GUIMouseDoublePressed(mousecode,AimVector)


GAMEMODE:GUIMousePressed(mousecode,AimVector)
end





function GM:ShutDown()
end





function GM:RenderScreenspaceEffects()
end






function GM:GetTeamColor(ent)

local team=TEAM_UNASSIGNED
 if ent.Team then team=ent:Team()end
 return GAMEMODE:GetTeamNumColor(team)

end





function GM:GetTeamNumColor(num)

return team.GetColor(num)

end





function GM:OnPlayerChat(player,strText,bTeamOnly,bPlayerIsDead)







local tab={}

if bPlayerIsDead then
 table.insert(tab,Color(255,30,40))
table.insert(tab,language.GetPhrase("chat.dead").. " ")
end

 if bTeamOnly then
 table.insert(tab,Color(30,160,40))
table.insert(tab,language.GetPhrase("chat.team").. " ")
end

 if IsValid(player)then
 table.insert(tab,player)
else
 table.insert(tab,language.GetPhrase("chat.console"))
end

 local filter_context=TEXT_FILTER_GAME_CONTENT
 if bit.band(GetConVarNumber("cl_chatfilters"),64)!=0 then filter_context=TEXT_FILTER_CHAT end

 table.insert(tab,color_white)
table.insert(tab,": ".. util.FilterText(strText,filter_context,IsValid(player)&&player||nil))

chat.AddText(unpack(tab))

return true

end





function GM:OnChatTab(str)

str=string.TrimRight(str)

local LastWord
 for word in string.gmatch(str,"[^ ]+")do
 LastWord=word
 end

 if LastWord==nil then return str end

 for k,v in player.Iterator()do

 local nickname=v:Nick()

if string.len(LastWord)<string.len(nickname)&&string.find(string.lower(nickname),string.lower(LastWord),0,true)==1 then

 str=string.sub(str,1,(string.len(LastWord)*-1)- 1)
str=str .. nickname
 return str

 end

 end

 return str

end












function GM:StartChat(teamsay)

return false

end




function GM:FinishChat()
end




function GM:ChatTextChanged(text)
end





function GM:ChatText(playerindex,playername,text,filter)

if filter=="chat"then
 Msg(playername,": ",text,"\n")
else
 Msg(text,"\n")
end

 return false

end





function GM:PostProcessPermitted(str)

return true

end





function GM:PostRenderVGUI()
end






function GM:PreRender()
return false
end





function GM:PostRender()
end





function GM:RenderScene(origin,angle,fov)
end




function GM:CalcVehicleView(Vehicle,ply,view)

if Vehicle.GetThirdPersonMode==nil||ply:GetViewEntity()!=ply then

 return
 end




 if!Vehicle:GetThirdPersonMode()then return view end




 local mn,mx=Vehicle:GetRenderBounds()
local radius=(mn - mx):Length()
local radius=radius+radius*Vehicle:GetCameraDistance()


local TargetOrigin=view.origin+(view.angles:Forward()*-radius)
local WallOffset=4

 local tr=util.TraceHull({
start=view.origin,
endpos=TargetOrigin,
filter=function(e)
local c=e:GetClass()
return!c:StartsWith("prop_physics")&&!c:StartsWith("prop_dynamic")&&!c:StartsWith("phys_bone_follower")&&!c:StartsWith("prop_ragdoll")&&!e:IsVehicle()&&!c:StartsWith("gmod_")
end,
mins=Vector(-WallOffset,-WallOffset,-WallOffset),
maxs=Vector(WallOffset,WallOffset,WallOffset),
})

view.origin=tr.HitPos
 view.drawviewer=true




 if tr.Hit&&!tr.StartSolid then
 view.origin=view.origin+tr.HitNormal*WallOffset
 end

 return view

end





function GM:CalcView(ply,origin,angles,fov,znear,zfar)

local Vehicle=ply:GetVehicle()
local Weapon=ply:GetActiveWeapon()

local view={
["origin"]=origin,
["angles"]=angles,
["fov"]=fov,
["znear"]=znear,
["zfar"]=zfar,
["drawviewer"]=false,
}




if IsValid(Vehicle)then return hook.Run("CalcVehicleView",Vehicle,ply,view)end




 if drive.CalcView(ply,view)then return view end




 player_manager.RunClass(ply,"CalcView",view)


if IsValid(Weapon)then

 local func=Weapon.CalcView
 if func then
 local origin,angles,fov=func(Weapon,ply,Vector(view.origin),Angle(view.angles),view.fov)
view.origin,view.angles,view.fov=origin||view.origin,angles||view.angles,fov||view.fov
 end

 end

 return view

end






function GM:ShouldDrawLocalPlayer(ply)

return player_manager.RunClass(ply,"ShouldDrawLocal")

end







function GM:AdjustMouseSensitivity(fDefault,fLocalFOV,fDefaultFOV)

local ply=LocalPlayer()
if!IsValid(ply)then return -1 end

 local wep=ply:GetActiveWeapon()
if wep&&wep.AdjustMouseSensitivity then
 return wep:AdjustMouseSensitivity(fDefault,fLocalFOV,fDefaultFOV)
end

 return -1

end






function GM:ForceDermaSkin()


return nil

end





function GM:PostPlayerDraw(ply)
end





function GM:PrePlayerDraw(ply)
end





function GM:GetMotionBlurValues(x,y,fwd,spin)



return x,y,fwd,spin

end





function GM:InputMouseApply(cmd,x,y,angle)





end




function GM:OnAchievementAchieved(ply,achid)

chat.AddText(ply,Color(230,230,230)," earned the achievement ",Color(255,200,0),achievements.GetName(achid))

end





function GM:PreDrawSkyBox()



end





function GM:PostDrawSkyBox()
end







function GM:PostDraw2DSkyBox()
end





function GM:PreDrawOpaqueRenderables(bDrawingDepth,bDrawingSkybox)



end





function GM:PostDrawOpaqueRenderables(bDrawingDepth,bDrawingSkybox)
end





function GM:PreDrawTranslucentRenderables(bDrawingDepth,bDrawingSkybox)



end





function GM:PostDrawTranslucentRenderables(bDrawingDepth,bDrawingSkybox)
end





function GM:CalcViewModelView(wep,vm,oldEyePos,oldEyeAng,eyePos,eyeAng)

if!IsValid(wep)then return end

 local vm_origin,vm_angles=eyePos,eyeAng


 local func=wep.GetViewModelPosition
 if func then
 local pos,ang=func(wep,eyePos*1,eyeAng*1)
vm_origin=pos||vm_origin
 vm_angles=ang||vm_angles
 end


 func=wep.CalcViewModelView
 if func then
 local pos,ang=func(wep,vm,oldEyePos*1,oldEyeAng*1,eyePos*1,eyeAng*1)
vm_origin=pos||vm_origin
 vm_angles=ang||vm_angles
 end

 return vm_origin,vm_angles

end





function GM:PreDrawViewModel(vm,ply,wep,flags)

if!IsValid(wep)then return false end

 player_manager.RunClass(ply,"PreDrawViewModel",vm,wep,flags)

if wep.PreDrawViewModel==nil then return false end
 return wep:PreDrawViewModel(vm,wep,ply,flags)

end





function GM:PostDrawViewModel(vm,ply,wep,flags)

if!IsValid(wep)then return false end

 if wep.UseHands||!wep:IsScripted()then

 local hands=ply:GetHands()
if IsValid(hands)&&IsValid(hands:GetParent())then

 if!hook.Call("PreDrawPlayerHands",self,hands,vm,ply,wep,flags)then

 if wep.ViewModelFlip then render.CullMode(MATERIAL_CULLMODE_CW)end
 hands:DrawModel(flags)
render.CullMode(MATERIAL_CULLMODE_CCW)

end

 hook.Call("PostDrawPlayerHands",self,hands,vm,ply,wep,flags)

end

 end

 player_manager.RunClass(ply,"PostDrawViewModel",vm,wep,flags)

if wep.PostDrawViewModel==nil then return false end
 return wep:PostDrawViewModel(vm,wep,ply,flags)

end





function GM:DrawPhysgunBeam(ply,weapon,bOn,target,boneid,pos)


return true

end





function GM:NetworkEntityCreated(ent)
end






function GM:CreateMove(cmd)

if drive.CreateMove(cmd)then return true end

 if player_manager.RunClass(LocalPlayer(),"CreateMove",cmd)then return true end

end





function GM:PreventScreenClicks(cmd)







return false

end





function GM:GUIMousePressed(mousecode,AimVector)
end





function GM:GUIMouseReleased(mousecode,AimVector)
end




function GM:PlayerClassChanged(ply,newID)


if newID<1 then return end


 local classname=util.NetworkIDToString(newID)
if!classname then return end


 player_manager.SetPlayerClass(ply,classname)

end

function GM:PreDrawHUD()
end

function GM:PostDrawHUD()
end

function GM:DrawOverlay()
end

function GM:DrawMonitors()
end

function GM:PreDrawEffects()
end

function GM:PostDrawEffects()
end

function GM:PreDrawHalos()
end

function GM:CloseDermaMenus()
end

function GM:CreateClientsideRagdoll(entity,ragdoll)
end

function GM:VehicleMove(ply,vehicle,mv)
end
