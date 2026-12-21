-- oink.industries
-- lua source: addons/fprofiler/lua/autorun/fprofiler.lua

















do
 concommand.Add("FProfiler",function()
FProfiler=FProfiler||{Internal={},UI={}}

include("fprofiler/prettyprint.lua")
include("fprofiler/util.lua")
include("fprofiler/gather.lua")
include("fprofiler/report.lua")

include("fprofiler/ui/model.lua")
include("fprofiler/ui/frame.lua")
include("fprofiler/ui/clientcontrol.lua")
include("fprofiler/ui/servercontrol.lua")
RunConsoleCommand("FProfiler")
end)
end
