-- oink.industries
-- lua source: lua/ragdollmover/view.lua
do




 local updateCVar=CreateConVar("ragdollmover_view_updateinterval",'0.01',{FCVAR_ARCHIVE,FCVAR_CHEAT},"The window in seconds which a client equipped with Ragdoll Mover shall send its view",0,1)

local EPSILON=1e-3
 local lastCheck=CurTime()


local function getTool(pl,mode)
local wep=pl:GetWeapon("gmod_tool")
if!IsValid(wep)||!wep.GetToolObject then return nil end

 local tool=wep:GetToolObject(mode)
if!tool then return nil end

 return tool
 end

 local lastCursorState=false
 local function calcView()
local pl=LocalPlayer()


if!IsValid(pl)then return end

 local now=CurTime()
if now - lastCheck<updateCVar:GetFloat()then return end
 lastCheck=now



 local weap=pl.GetActiveWeapon&&pl:GetActiveWeapon()
local tool=getTool(pl)
local equipped=IsValid(weap)&&weap:GetClass()=="gmod_tool"&&tool&&tool:GetMode()=="ragdollmover"
if!equipped then return end

 local angles=MainEyeAngles()
local mainEyePos=MainEyePos()
local plEyePos=pl:EyePos()
local offset=plEyePos - mainEyePos
 local cursorVisible=vgui.CursorVisible()
local cursorStateChanged=lastCursorState~=cursorVisible
 local offsetDiffers=offset:LengthSqr()>=EPSILON

 net.Start("rgmSendView",true)
net.WriteDouble(mainEyePos[1])
net.WriteDouble(mainEyePos[2])
net.WriteDouble(mainEyePos[3])
net.WriteAngle(angles)
net.WriteBool(cursorVisible)
net.WriteBool(offsetDiffers||cursorStateChanged)
net.SendToServer()
lastCursorState=cursorVisible
 end



 hook.Remove("Tick","rgmSendView")
hook.Add("Tick","rgmSendView",calcView)


























end
