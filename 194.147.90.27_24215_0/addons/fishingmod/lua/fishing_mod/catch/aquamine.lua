-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/aquamine.lua
fishingmod.AddCatch{
friendly="Aquamine",
type="fishing_mod_catch_aquamine",
rareness=3000,
yank=0,
mindepth=640,
maxdepth=20000,
expgain=30,
levelrequired=3,
remove_on_release=false,
scalable="sphere",
scalable_extra=1.7,
value=250,
bait={
"models/props_junk/watermelon01.mdl",
"models/props_junk/watermelon01_chunk01a.mdl",
"models/props_junk/watermelon01_chunk01b.mdl",
"models/props_junk/watermelon01_chunk01c.mdl",
},
bait
}
local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"









































































































































scripted_ents.Register(ENT,"fishing_mod_catch_aquamine",true)
