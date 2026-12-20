-- oink.industries
-- lua source: lua/tfa/external/l4d2mw_golfclub.lua
if CLIENT then
	killicon.Add( "tfa_l4d2mw_golfclub", "vgui/killicons/l4d2mw_golfclub", Color( 255, 255, 255, 255 ) )
end

TFA.AddFireSound( "L4D2_MW.GolfClub.HitFlesh", { "weapons/l4d2mw_golfclub/impactflesh.wav", "weapons/l4d2mw_golfclub/impactflesh2.wav" }, false, "^" )
TFA.AddFireSound( "L4D2_MW.GolfClub.HitWorld", { "weapons/l4d2mw_golfclub/impactworld.wav", "weapons/l4d2mw_golfclub/impactworld2.wav" }, false, "^" )
TFA.AddWeaponSound( "L4D2_MW.GolfClub.Swing", { "weapons/l4d2mw_golfclub/swing.wav", "weapons/l4d2mw_golfclub/swing2.wav" } )
TFA.AddWeaponSound( "L4D2_MW.GolfClub.Deploy", { "weapons/l4d2mw_golfclub/deploy.wav" } )
