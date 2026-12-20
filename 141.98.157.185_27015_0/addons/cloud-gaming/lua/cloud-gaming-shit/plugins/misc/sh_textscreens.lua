-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/misc/sh_textscreens.lua
Cloud.Textscreens = Cloud.Textscreens or {}

Cloud.Textscreens.Max = 4

if SERVER then
    CreateConVar("sbox_maxtextscreens", "2", {FCVAR_NOTIFY, FCVAR_REPLICATED})
end
