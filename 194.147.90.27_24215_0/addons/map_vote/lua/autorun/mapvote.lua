-- oink.industries
-- lua source: addons/map_vote/lua/autorun/mapvote.lua
MapVote={}
MapVote.config={}

local function runOnDir(dir,action)
local files=file.Find(dir .. "/*.lua","LUA")
for _,filename in pairs(files)do
 action(dir .. "/".. filename)
end
end















do

 runOnDir("mapvote/shared/modules",include)
runOnDir("mapvote/client/modules",include)
runOnDir("mapvote/client/vgui",include)
end

hook.Run("MapVote_Loaded")
