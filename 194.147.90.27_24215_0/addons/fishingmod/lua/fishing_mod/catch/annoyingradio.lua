-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/annoyingradio.lua
fishingmod.AddCatch{
friendly="Annoying Country Radio",
type="fishing_mod_catch_aradio",
rareness=1000,
yank=100,
mindepth=100,
maxdepth=20000,
expgain=25,
levelrequired=2,
remove_on_release=false,
value=50,
bait={
"models/props_radiostation/radio_antenna01_stay.mdl",

},
}
local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"


























































scripted_ents.Register(ENT,"fishing_mod_catch_aradio",true)
