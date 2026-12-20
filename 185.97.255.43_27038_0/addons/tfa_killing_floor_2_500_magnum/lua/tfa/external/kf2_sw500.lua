-- oink.industries
-- lua source: addons/tfa_killing_floor_2_500_magnum/lua/tfa/external/kf2_sw500.lua
if CLIENT then
	killicon.Add( "tfa_kf2_sw500", "vgui/killicons/kf2_sw500", Color( 255, 255, 255, 255 ) )
    killicon.Add( "tfa_kf2_sw500_dual", "vgui/killicons/kf2_sw500_dual", Color( 255, 255, 255, 255 ) )
end

//TFA.AddFireSound( "KILLING_FLOOR2.SW500.Fire", "weapons/kf2_sw500/fire.wav", false, "^" )
//TFA.AddWeaponSound( "KILLING_FLOOR2.SW500.DeployHolster", "weapons/kf2_sw500/deployholster.wav" )
TFA.AddWeaponSound( "KILLING_FLOOR2.SW500.OpenCylinder", "weapons/kf2_sw500/open_cylinder.wav" )
TFA.AddWeaponSound( "KILLING_FLOOR2.SW500.CloseCylinder", "weapons/kf2_sw500/close_cylinder.wav" )
TFA.AddWeaponSound( "KILLING_FLOOR2.SW500.BulletsIn", "weapons/kf2_sw500/bullets_in.wav" )
TFA.AddWeaponSound( "KILLING_FLOOR2.SW500.BulletsOut", "weapons/kf2_sw500/bullets_out.wav" )
TFA.AddWeaponSound( "KILLING_FLOOR2.SW500.Empty", "weapons/kf2_sw500/empty.wav" )
TFA.AddWeaponSound( "KILLING_FLOOR2.SW500.Empty2", "weapons/kf2_sw500/empty2.wav" )

sound.Add( {
    name = "KILLING_FLOOR2.SW500.Fire",
    channel = CHAN_STATIC,
    volume = 1,
    level = 125,
    pitch = { 95, 105 },
    sound =  { "weapons/kf2_sw500/fire.wav", "weapons/kf2_sw500/fire2.wav", "weapons/kf2_sw500/fire3.wav", "weapons/kf2_sw500/fire4.wav", "weapons/kf2_sw500/fire4.wav", "weapons/kf2_sw500/fire6.wav" }
} )

sound.Add( {
    name = "KILLING_FLOOR2.SW500.Movement",
    channel = CHAN_STATIC,
    volume = 1,
    level = 125,
    pitch = { 95, 105 },
    sound =  { "weapons/kf2_sw500/movement.wav", "weapons/kf2_sw500/movement2.wav", "weapons/kf2_sw500/movement3.wav", "weapons/kf2_sw500/movement4.wav" }
} )

sound.Add( {
    name = "KILLING_FLOOR2.SW500.InspectMovement",
    channel = CHAN_STATIC,
    volume = 1,
    level = 125,
    pitch = { 95, 105 },
    sound =  { "weapons/kf2_sw500/inspect_movement.wav", "weapons/kf2_sw500/inspect_movement2.wav", "weapons/kf2_sw500/inspect_movement3.wav", "weapons/kf2_sw500/inspect_movement4.wav", "weapons/kf2_sw500/inspect_movement5.wav", "weapons/kf2_sw500/inspect_movement6.wav" }
} )

sound.Add( {
    name = "KILLING_FLOOR2.SW500.Hammer",
    channel = CHAN_STATIC,
    volume = 1,
    level = 125,
    pitch = { 95, 105 },
    sound =  { "weapons/kf2_sw500/hammer.wav", "weapons/kf2_sw500/hammer2.wav" }
} )
