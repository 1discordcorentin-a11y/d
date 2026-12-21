-- oink.industries
-- lua source: lua/autorun/client/cl_restvideo.lua
-- Composition root. The debug host can be omitted without changing the session.
RestVideo = RestVideo or {}
RestVideo.Models = include("restvideo/sh_models.lua")
RestVideo.Models.RegisterSpawnables()
include("restvideo/cl_browser.lua")
include("restvideo/cl_screen.lua")
include("restvideo/cl_screens.lua")
include("restvideo/cl_proximity.lua")
include("restvideo/cl_properties.lua")
include("restvideo/cl_debug.lua")
include("restvideo/cl_menu.lua")
include("restvideo/cl_controls.lua")

