-- oink.industries
-- lua source: addons/badmin/lua/ba/core/ui/main_sh.lua
local cmd = ba.cmd.Create('Menu')
cmd:RunOnClient(function(args)
	ba.ui.OpenMenu()
end)
cmd:SetHelp('Открыть меню с командами')
