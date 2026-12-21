-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/figurines.lua
fishingmod.AddCatch{
friendly="Tribal Figurine",
type="fishing_mod_catch_figurine",
rareness=2000,
yank=0,
mindepth=300,
maxdepth=30000,
expgain=100,
levelrequired=18,
remove_on_release=false,
value=300,
bait="none",
scalable="sphere",
bait={
"models/props_lab/huladoll.mdl"
}
}

local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"





































































scripted_ents.Register(ENT,"fishing_mod_catch_figurine",true)
