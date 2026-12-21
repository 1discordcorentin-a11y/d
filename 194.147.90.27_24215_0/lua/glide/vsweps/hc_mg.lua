-- oink.industries
-- lua source: lua/glide/vsweps/hc_mg.lua




VSWEP.Base="base"































































do
 local DrawWeaponCrosshair=Glide.DrawWeaponCrosshair

 function VSWEP:DrawCrosshair()
if self.CrosshairImage==""then return end

 DrawWeaponCrosshair(ScrW()/ 2,ScrH()/ 2,self.CrosshairImage,self.CrosshairSize,color_white)
end
end
