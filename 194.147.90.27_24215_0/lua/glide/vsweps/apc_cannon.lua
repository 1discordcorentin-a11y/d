-- oink.industries
-- lua source: lua/glide/vsweps/apc_cannon.lua




VSWEP.Base="base"
VSWEP.Name="#glide.weapons.cannon"

























































do
 local DrawWeaponCrosshair=Glide.DrawWeaponCrosshair

 VSWEP.CrosshairImage="glide/aim_tank.png"
VSWEP.CrosshairSize=0.14

 function VSWEP:DrawCrosshair()
if self.CrosshairImage==""then return end

 DrawWeaponCrosshair(ScrW()/ 2,ScrH()/ 2,self.CrosshairImage,self.CrosshairSize,color_white)
end
end
