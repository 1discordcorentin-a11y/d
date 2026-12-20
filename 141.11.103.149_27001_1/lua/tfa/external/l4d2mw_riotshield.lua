-- oink.industries
-- lua source: lua/tfa/external/l4d2mw_riotshield.lua
if CLIENT then
	killicon.Add( "tfa_l4d2mw_riotshield", "vgui/killicons/l4d2mw_riotshield", Color( 255, 255, 255, 255 ) )
end


TFA.AddFireSound( "L4D2_MW.RiotShield.Impact", { "weapons/l4d2mw_riotshield/impact_riotshield_01.wav", "weapons/l4d2mw_riotshield/impact_riotshield_02.wav", "weapons/l4d2mw_riotshield/impact_riotshield_03.wav", "weapons/l4d2mw_riotshield/impact_riotshield_04.wav", "weapons/l4d2mw_riotshield/impact_riotshield_05.wav" }, false, "^" )
TFA.AddWeaponSound( "L4D2_MW.RiotShield.Swing", { "weapons/l4d2mw_riotshield/Swing-1.wav", "weapons/l4d2mw_riotshield/Swing-2.wav", "weapons/l4d2mw_riotshield/Swing-3.wav" } )
TFA.AddWeaponSound( "L4D2_MW.RiotShield.Deploy", { "weapons/l4d2mw_riotshield/Deploy-1.wav" } )
