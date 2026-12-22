-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_dubstepgun_base/cl_init.lua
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

include("shared.lua");

if file.Exists( SWEP.Icon, "GAME" ) then

       SWEP.WepSelectIcon = surface.GetTextureID( SWEP.Icon );

end

