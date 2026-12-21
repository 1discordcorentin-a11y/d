-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/angry_baby.lua
fishingmod.AddCatch{
friendly="Angry Baby",
type="fishing_mod_catch_angry_baby",
rareness=2000,
yank=0,
mindepth=200,
maxdepth=20000,
expgain=50,
levelrequired=3,
remove_on_release=false,
value=150,
scalable="box",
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







































































































scripted_ents.Register(ENT,"fishing_mod_catch_angry_baby",true)
