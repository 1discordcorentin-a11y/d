-- oink.industries
-- lua source: addons/m9k_monorepo/lua/weapons/m9k_gun_base/sh_view.lua
AddCSLuaFile()


local function simpleSplineRemapValClamped(value,a,b,c,d)
if a==b then return value>=b&&d||c end

 value=math.Clamp((value - a)/(b - a),0,1)
local valueSquared=value*value

 return c+(d - c)*(3*valueSquared - 2*valueSquared*value)
end

function SWEP:GetZoom()
local zoom=self.Secondary.ScopeZoom

 if zoom==0 then

 zoom=90/ self.Secondary.IronFOV
 end

 local state=self:GetAimState()

return simpleSplineRemapValClamped(state,0,1,1,zoom)
end

function SWEP:TranslateFOV(fov)
local ply=self:GetOwner()

if ply:InVehicle()||ply:GetViewEntity()~=ply then
 return
 end

 local target=fov/ self:GetZoom()

do
 self.ViewModelFOV=self.BaseViewModelFOV+(fov - target)*self.ViewModelCorrection
 end

 return target
end





function SWEP:GetViewModelPosition(pos,ang)
local aim=self:GetAimState()
local run=self:GetRunState()


local idle=1 - math.min(aim+run,1)

self:AddViewModelOffset(aim,pos,ang,self.SightsPos,self.SightsAng)
self:AddViewModelOffset(run,pos,ang,self.RunSightsPos,self.RunSightsAng)
self:AddViewModelOffset(idle,pos,ang,self.CustomIdlePos,self.CustomIdleAng)

local state=Lerp(aim,1,0.25)

self.SwayScale=state
 self.BobScale=state

 return pos,ang
end

function SWEP:DoDrawCrosshair()
if self:IsReloading()||(self:GetRunning()&&!self.CanShootWhileRunning)then
 return true
 end
end
