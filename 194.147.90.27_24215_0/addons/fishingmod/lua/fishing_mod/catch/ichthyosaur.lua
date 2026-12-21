-- oink.industries
-- lua source: addons/fishingmod/lua/fishing_mod/catch/ichthyosaur.lua
fishingmod.AddCatch{
friendly="Ichthyosaur",
type="fishing_mod_catch_ichthyosaur",
rareness=10000,
yank=100,
mindepth=700,
maxdepth=20000,
expgain=1000,
levelrequired=52,
remove_on_release=false,
value=1600,
bait={
"models/Gibs/Antlion_gib_Large_1.mdl",
"models/Gibs/Antlion_gib_Large_2.mdl",
"models/Gibs/Antlion_gib_Large_3.mdl",
"models/Gibs/Strider_Gib1.mdl",
"models/Gibs/Strider_Gib2.mdl"
},
}

local ENT={}

ENT.Type="anim"
ENT.Base="fishing_mod_base"







































































































































































































































do

 function ENT:Draw()
self:DrawShadow(false)
return false
 end

end

scripted_ents.Register(ENT,"fishing_mod_catch_ichthyosaur",true)
