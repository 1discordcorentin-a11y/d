-- oink.industries
-- lua source: gamemodes/sandbox/entities/weapons/gmod_tool/stool_cl.lua


function ToolObj:FreezeMovement()
return false
end


function ToolObj:DrawHUD()
end


function ToolObj:RebuildControlPanel(...)

local cPanel=controlpanel.Get(self.Mode)
if!cPanel then ErrorNoHalt("Couldn't find control panel to rebuild!")return end

 cPanel:Clear()
self.BuildCPanel(cPanel,...)

end
