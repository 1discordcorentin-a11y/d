-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/dumb_fish.lua
fishingmod.AddCatch{
friendly="Dumb Fish",
type="fishing_mod_catch_fish",
rareness=4000,
yank=0,
mindepth=50,
maxdepth=700,
expgain=300,
levelrequired=10,
remove_on_release=false,
scalable="box",
value=700,
bait={
"models/weapons/w_bugbait.mdl",
},
}

local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"


































































































































































































scripted_ents.Register(ENT,"fishing_mod_catch_fish",true)
