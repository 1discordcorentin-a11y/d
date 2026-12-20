-- oink.industries
-- lua source: lua/tfa/external/l4d2mw_pitchfork.lua
if CLIENT then
	killicon.Add( "tfa_l4d2mw_pitchfork", "vgui/killicons/l4d2mw_pitchfork", Color( 255, 255, 255, 255 ) )
end

TFA.AddFireSound( "L4D2_MW.Pitchfork.HitFlesh", { "weapons/l4d2mw_pitchfork/impactflesh.wav", "weapons/l4d2mw_pitchfork/impactflesh2.wav", "weapons/l4d2mw_pitchfork/impactflesh3.wav", "weapons/l4d2mw_pitchfork/impactflesh4.wav" }, false, "^" )
TFA.AddFireSound( "L4D2_MW.Pitchfork.HitWorld", { "weapons/l4d2mw_pitchfork/impactworld.wav", "weapons/l4d2mw_pitchfork/impactworld2.wav", "weapons/l4d2mw_pitchfork/impactworld3.wav", "weapons/l4d2mw_pitchfork/impactworld4.wav" }, false, "^" )
TFA.AddWeaponSound( "L4D2_MW.Pitchfork.Swing", { "weapons/l4d2mw_pitchfork/swing.wav", "weapons/l4d2mw_pitchfork/swing2.wav" } )
TFA.AddWeaponSound( "L4D2_MW.Pitchfork.Deploy", { "weapons/l4d2mw_pitchfork/deploy.wav" } )
