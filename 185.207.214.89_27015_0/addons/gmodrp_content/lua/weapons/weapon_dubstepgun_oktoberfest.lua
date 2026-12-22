-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_dubstepgun_oktoberfest.lua
/*============================================================================================

    DubstepGun Addon-recoded: Created By Auzlex

    Under the copyright (C) protection of DMCA.

    My Terms are simply are:

    You can edit and learn the code freely however you shall not claim or be proud for any
    additional modificaitons to the current script, doing so i will have to take serious action of
    punching your face in or simply hunting you and your scripted modified version of this mod like a raccoon in the woods.

    Anyways you will not learn anything from just looking and copying bits of code, I suggest you
    attemp to make a addon/mod that is 100% made by you and that you can be proud of it without the
    shame of using someone else code, in other words learn by building up your skill.

    You shall not:

        - Re-upload to another site or workshop even spamming the description of who oringally made it and a link to the orignal addon.
        - Claim that you made any bit of this script.

    Final and last statement JUST DONT STEAL ANYTHING, and thank you for your great time for reading all
    of this.

============================================================================================*/

if SERVER then

    AddCSLuaFile "weapon_dubstepgun_oktoberfest.lua"

end

SWEP.Weight = 10
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.FiresUnderwater = false
SWEP.Base = "weapon_dubstepgun_base"
SWEP.BounceWeaponIcon = false
SWEP.Spawnable = true

SWEP.SkinType = 6
SWEP.MusicString = "sound/weapons/dubstepgun/songs/oktoberfest.mp3"
SWEP.MusicDullString = "weapons/dubstepgun/songs/dullsounds/oktoberfest_loop.wav"
SWEP.MaterialString = ""

if ( CLIENT ) then

    SWEP.PrintName = "Dubstepgun oktoberfest"
    SWEP.Author = "Auzlex"
    SWEP.Instructions = "Left Click to play, Right Click to stop playing."
    SWEP.Contact = "bluevortexdev@gmail.com"
    SWEP.Purpose = "To cause destruction with music of magical power."
    SWEP.Icon = "noicon"
    SWEP.Category = "Other"
    SWEP.Slot = 4
    SWEP.SlotPos = 4
    SWEP.DrawAmmo = false
    SWEP.DrawCrosshair = true

end

SWEP.WElements = {
["dubstepgun"] = { type = "Model", model = "models/mark2580/sr4/dubstepgun.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(0.842, -3.415, 1.97), angle = Angle(-164.805, 176.494, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = SWEP.SkinType}
}
SWEP.VElements = {
["firstperson_dubstepgun"] = { type = "Model", model = "models/mark2580/sr4/dubstepgun.mdl", bone = "base", rel = "", pos = Vector(-4.561, 7.835, -2.845), angle = Angle(90, -90, 0), size = Vector(1, 1, 1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = SWEP.SkinType}
}

