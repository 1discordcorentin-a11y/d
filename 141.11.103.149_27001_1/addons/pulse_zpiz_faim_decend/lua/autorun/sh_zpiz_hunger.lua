-- oink.industries
-- lua source: addons/pulse_zpiz_faim_decend/lua/autorun/sh_zpiz_hunger.lua
-- Enregistre la variable "Energy" aupres de DarkRP (supprime le warning)
if SERVER then AddCSLuaFile() end

hook.Add("DarkRPFinishedLoading", "ZPIZ_RegisterEnergy", function()
    DarkRP.registerDarkRPVar("Energy", net.WriteFloat, net.ReadFloat)
end)

