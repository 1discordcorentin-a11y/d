-- oink.industries
-- lua source: addons/pp_events/lua/pp/events/modules/events/cl_fire_oxygen.lua
-- Le serveur conserve la suffocation et la récupération sans jauge dédiée.
-- Retirer aussi le dessin d'une version précédente lors d'une recharge Lua.
hook.Remove("HUDPaint", "PPMiniEvents_OxygenHUD")

