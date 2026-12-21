-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/sawray.lua
fishingmod.AddCatch{
friendly="Sawray",
type="fishing_mod_catch_sawray",
rareness=3500,
yank=0,
mindepth=640,
maxdepth=20000,
expgain=60,
levelrequired=8,
remove_on_release=false,
value=300,
scalable="sphere",
bait={
"models/props_junk/watermelon01.mdl",
"models/props_junk/watermelon01_chunk01a.mdl",
"models/props_junk/watermelon01_chunk01b.mdl",
"models/props_junk/watermelon01_chunk01c.mdl",
},
}

local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"






































































































scripted_ents.Register(ENT,"fishing_mod_catch_sawray",true)
