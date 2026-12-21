-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/randomradio.lua
fishingmod.AddCatch{
friendly="Random Radio",
type="fishing_mod_catch_radio",
rareness=2000,
yank=100,
mindepth=100,
maxdepth=20000,
expgain=50,
levelrequired=2,
remove_on_release=false,
value=50,
bait={
"models/props_lab/tpplug.mdl",

},
}
local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"





































































































scripted_ents.Register(ENT,"fishing_mod_catch_radio",true)
