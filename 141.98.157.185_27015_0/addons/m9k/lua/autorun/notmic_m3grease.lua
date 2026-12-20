-- oink.industries
-- lua source: addons/m9k/lua/autorun/notmic_m3grease.lua
/*------------------------------------------------------

If you're reading this, then that mean's you've extracted this addon, probably with intentions 
of editing it for your own needs, or that you're using a legacy addon.

I have no problem with that, but you must understand that I cannot offer support for legacy addons.
If you've extracted this addon, I cannot offer any help fixing problems that come up. It's impossible
to know what you've changed, and thus impossible to know what to fix.

"But Bob!" you might say. "I only changed one thing!" 

Well, that's a shame. Everybody is going to say this, and I know that some of those people will be
lying to me. The only thing I can do is to refuse support to everyone using legacy addons.

So, by using a legacy addon, you accept the fact that I cannot help fix anything that might be broken.

I know it's tough love, but that's the way it's got to be.

------------------------------------------------------*/
local icol = Color( 255, 255, 255, 255 ) 
if CLIENT then
	-- killicon.Add( "notmic_m3grease", "vgui/hud/notmic_m3grease", icol  )
	killicon.Add( "notmic_m3grease", "vgui/hud/tfa_doim3greasegun", Color( 0, 0, 0, 255 ) )
end

sound.Add(
{
    name = "Weapon_greasegun.Magrelease",
    channel = CHAN_ITEM,
    volume = 1.0,
    soundlevel = 75,
    sound = "weapons/greasegun/handling/m3_magrelease.wav"
})
sound.Add(
{
    name = "Weapon_greasegun.Magin",
    channel = CHAN_ITEM,
    volume = 1.0,
    soundlevel = 75,
    sound = "weapons/greasegun/handling/m3_magin.wav"
})
sound.Add(
{
    name = "Weapon_greasegun.Maghit",
    channel = CHAN_ITEM,
    volume = 1.0,
    soundlevel = 75,
    sound = "weapons/greasegun/handling/m3_maghit.wav"
})
sound.Add(
{
    name = "Weapon_greasegun.Magout",
    channel = CHAN_ITEM,
    volume = 1.0,
    soundlevel = 75,
    sound = "weapons/greasegun/handling/m3_magout.wav"
})
sound.Add(
{
    name = "Weapon_greasegun.Boltback",
    channel = CHAN_ITEM,
    volume = 1.0,
    soundlevel = 75,
    sound = "weapons/greasegun/handling/m3_boltback.wav"
})
