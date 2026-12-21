-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/gnome.lua
fishingmod.AddCatch{
friendly="Gnome",
type="fishing_mod_catch_gnome",
rareness=4000,
yank=0,
mindepth=400,
maxdepth=800,
expgain=80,
levelrequired=15,
remove_on_release=false,
value=500,
scalable="box",
bait={
"models/weapons/w_bugbait.mdl",
"models/props_junk/garbage_glassbottle001a.mdl",
"models/props_junk/garbage_glassbottle002a.mdl",
"models/props_junk/GlassBottle01a.mdl",
"models/props_junk/glassjug01.mdl",
"models/props_junk/garbage_glassbottle003a.mdl",
},
}

local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"

















































































































scripted_ents.Register(ENT,"fishing_mod_catch_gnome",true)
