-- oink.industries
-- lua source: lua/tfa/external/l4d2mw_sledgehammer.lua
if CLIENT then
	killicon.Add( "tfa_l4d2mw_sledgehammer", "vgui/killicons/l4d2mw_sledgehammer", Color( 255, 255, 255, 255 ) )
end

TFA.AddFireSound( "L4D2_MW.Sledgehammer.HitFlesh", { "weapons/l4d2mw_sledgehammer/impactflesh.wav", "weapons/l4d2mw_sledgehammer/impactflesh2.wav", "weapons/l4d2mw_sledgehammer/impactflesh3.wav", "weapons/l4d2mw_sledgehammer/impactflesh4.wav", "weapons/l4d2mw_sledgehammer/impactflesh5.wav" }, false, "^" )
TFA.AddFireSound( "L4D2_MW.Sledgehammer.HitWorld", { "weapons/l4d2mw_sledgehammer/impactworld.wav", "weapons/l4d2mw_sledgehammer/impactworld2.wav", "weapons/l4d2mw_sledgehammer/impactworld3.wav", "weapons/l4d2mw_sledgehammer/impactworld4.wav", "weapons/l4d2mw_sledgehammer/impactworld5.wav" }, false, "^" )
TFA.AddWeaponSound( "L4D2_MW.Sledgehammer.Swing", { "weapons/l4d2mw_sledgehammer/swing.wav", "weapons/l4d2mw_sledgehammer/swing2.wav" } )
TFA.AddWeaponSound( "L4D2_MW.Sledgehammer.Deploy", { "weapons/l4d2mw_sledgehammer/deploy.wav" } )
