-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/zpiz/util/cl_settings.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

if not CLIENT then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

hook.Add("AddToolMenuCategories", "zpiz_CreateCategories", function()
	spawnmenu.AddToolCategory("Options", "zpiz_options", "PizzaMaker")
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 75407c47873d760a24d227c5d1c88cdfb27efd503ba9bc878f3eb2e441dc9e53

hook.Add("PopulateToolMenu", "zpiz_PopulateMenus", function()
	spawnmenu.AddToolMenuOption("Options", "zpiz_options", "zpiz_Admin_Settings", "Admin Settings", "", "", function(CPanel)
		zclib.Settings.OptionPanel("Public Setup", nil, Color(179, 135, 84, 255), zclib.colors["ui02"], CPanel, {
			[1] = {
				name = "Save",
				class = "DButton",
				cmd = "zpiz_save"
			},
			[2] = {
				name = "Remove",
				class = "DButton",
				cmd = "zpiz_remove"
			}
		})

		zclib.Settings.OptionPanel("Pizza", nil, Color(179, 135, 84, 255), zclib.colors["ui02"], CPanel, {
			[1] = {
				name = "Spawn All",
				class = "DButton",
				cmd = "zpiz_pizza_all"
			},
		})
	end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 75407c47873d760a24d227c5d1c88cdfb27efd503ba9bc878f3eb2e441dc9e53

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 323606cd4120506fe077e6a4611d666775e3ea121860fcf81ee6e1bd0602d285

end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d

