-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/money.lua
fishingmod.AddCatch{
friendly="Small Money",
type="fishing_mod_catch_money",
rareness=2000,
yank=100,
mindepth=0,
maxdepth=20000,
expgain=50,
levelrequired=0,
remove_on_release=false,
cant_sell=true,
bait={
"models/props_c17/cashregister01a.mdl",
}
}

local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"
















scripted_ents.Register(ENT,"fishing_mod_catch_money",true)

fishingmod.AddCatch{
cant_sell=true,
friendly="Big Money",
type="fishing_mod_catch_money_big",
rareness=20000,
yank=100,
force=0,
mindepth=0,
maxdepth=20000,
expgain=50,
levelrequired=0,
remove_on_release=false,
bait={
"models/props_c17/cashregister01a.mdl",

}
}


local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"



















scripted_ents.Register(ENT,"fishing_mod_catch_money_big",true)
