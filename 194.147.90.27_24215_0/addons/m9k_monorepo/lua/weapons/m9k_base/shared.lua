-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_base/shared.lua
AddCSLuaFile()

SWEP.m_WeaponDeploySpeed=10

AddCSLuaFile("cl_sck.lua")

do
 include("cl_sck.lua")
end

function SWEP:Initialize()
do
 self:InitSCK()
end
end

function SWEP:OnReloaded()
do
 self:RemoveCSEnts()
end

 self:SetWeaponHoldType(self:GetHoldType())
end

function SWEP:OnRemove()
do
 self:RemoveCSEnts()
end
end


local TICK_INTERVAL=engine.TickInterval()
local function TICK_TO_TIME(t)
return t*TICK_INTERVAL
end

local floor=math.floor
local function TIME_TO_TICK(t)
return floor(t/ TICK_INTERVAL)
end

local function TICK_FRACTION()
local ct=CurTime()
local nextTick=TICK_TO_TIME(TIME_TO_TICK(ct)+1)

return(nextTick - ct)/ TICK_INTERVAL
end

function SWEP:InterpolatedNetworkVar(name)

if game.SinglePlayer()then
 self:NetworkVar("Float",name)
return
 end


 self:NetworkVar("Float","NW".. name)


local get=self["GetNW".. name]
local set=self["SetNW".. name]

do

 local last=0

 self["Get".. name]=function()
local fraction=TICK_FRACTION()
local inverse=1 - fraction

 return(last*fraction)+(get(self)*inverse)
end

 self["Set".. name]=function(_,value)
if IsFirstTimePredicted()then
 last=get(self)
end

 set(self,value)
end




 end
end

 do
 function SWEP:AddViewModelOffset(fraction,pos,ang,offsetPos,offsetAng)
local x,y,z=offsetAng:Unpack()

ang:RotateAroundAxis(ang:Right(),x*fraction)
ang:RotateAroundAxis(ang:Up(),y*fraction)
ang:RotateAroundAxis(ang:Forward(),z*fraction)

x,y,z=offsetPos:Unpack()

local right=ang:Right()
right:Mul(fraction)
right:Mul(x)

local forward=ang:Forward()
forward:Mul(fraction)
forward:Mul(y)

local up=ang:Up()
up:Mul(fraction)
up:Mul(z)

pos:Add(right)
pos:Add(forward)
pos:Add(up)
end

















end
