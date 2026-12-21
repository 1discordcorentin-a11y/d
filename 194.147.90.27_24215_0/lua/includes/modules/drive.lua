-- oink.industries
-- lua source: lua/includes/modules/drive.lua

local IsValid=IsValid
local setmetatable=setmetatable
local SERVER=SERVER
local util=util
local ErrorNoHalt=ErrorNoHalt
local baseclass=baseclass
local LocalPlayer=LocalPlayer

module("drive")

local Type={}

function Register(name,table,base)

Type[ name]=table





 if base then
 Type[ base]=Type[ base]||baseclass.Get(base)
setmetatable(Type[ name],{__index=Type[ base]})
end









 baseclass.Set(name,Type[ name])

end

function PlayerStartDriving(ply,ent,mode)

local method=Type[mode]
if!method then ErrorNoHalt("Unknown drive type ".. mode .. "!\n")return end

 local id=util.NetworkStringToID(mode)

ply:SetDrivingEntity(ent,id)

end

function PlayerStopDriving(ply)

ply:SetDrivingEntity(nil)

end

function GetMethod(ply)




if!ply:IsDrivingEntity()then return end

 local ent=ply:GetDrivingEntity()
local modeid=ply:GetDrivingMode()




if!IsValid(ent)||modeid==0 then return end




 local method=ply.m_CurrentDriverMethod
 if method&&method.Entity==ent&&method.ModeID==modeid then return method end




 local modename=util.NetworkIDToString(modeid)
if!modename then return end




 local type=Type[ modename]
if!type then return end

 local method={}
method.Entity=ent
 method.Player=ply
 method.ModeID=modeid

 setmetatable(method,{__index=type})

ply.m_CurrentDriverMethod=method

 method:Init()
return method

end

function DestroyMethod(pl)

if!IsValid(pl)then return end

 pl.m_CurrentDriverMethod=nil

end




function Start(ply,ent)



















end






function CreateMove(cmd)

local method=GetMethod(LocalPlayer())
if!method then return end

 method:SetupControls(cmd)
return true

end




function CalcView(ply,view)

local method=GetMethod(ply)
if!method then return end

 method:CalcView(view)
return true

end






function StartMove(ply,mv,cmd)

local method=GetMethod(ply)
if!method then return end

 method:StartMove(mv,cmd)
return true

end





function Move(ply,mv)

local method=GetMethod(ply)
if!method then return end

 method:Move(mv)
return true

end




function FinishMove(ply,mv)

local method=GetMethod(ply)
if!method then return end

 method:FinishMove(mv)

if method.StopDriving then
 PlayerStopDriving(ply)
end

 return true

end




function End(ply,ent)























DestroyMethod(ply)

end
