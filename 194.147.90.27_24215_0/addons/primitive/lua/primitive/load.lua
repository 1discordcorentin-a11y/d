-- oink.industries
-- lua source: addons/primitive/lua/primitive/load.lua

local function load(path,realm)
local files,folders=file.Find(path .. "*.lua","LUA")

for _,file in pairs(files)do
 file=path .. file





 if realm then
 include(file)
end
 end
end









include("core/util.lua")
include("core/tool.lua")
include("core/menu.lua")
include("core/construct.lua")
load("primitive/entities/",true)

do
 include("editor/editor.lua")
end

load("primitive/editor/panels/",CLIENT)
