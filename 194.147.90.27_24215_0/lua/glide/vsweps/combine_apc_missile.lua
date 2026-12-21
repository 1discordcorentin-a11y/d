-- oink.industries
-- lua source: lua/glide/vsweps/combine_apc_missile.lua
VSWEP.Base="base"
VSWEP.Name="#glide.weapons.missiles"
VSWEP.Icon="glide/icons/rocket.png"









do
 VSWEP.CrosshairImage="glide/aim_dot.png"

local DrawWeaponCrosshair=Glide.DrawWeaponCrosshair

 function VSWEP:DrawCrosshair()
if self.CrosshairImage==""then return end

 DrawWeaponCrosshair(ScrW()/ 2,ScrH()/ 2,self.CrosshairImage,self.CrosshairSize,color_white)
end
end
