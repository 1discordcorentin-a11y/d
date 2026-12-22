-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/util/medialib/lua/autorun/medialib_loader.lua
-- This file loads required modules in the correct order.
-- For development version: this file is automatically called after autorun/medialib.lua
-- For distributable:       this file is loaded after packed modules have been added to medialib

medialib.load("mediabase")
medialib.load("media")
medialib.load("serviceloader")
