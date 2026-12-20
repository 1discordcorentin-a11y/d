-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/util/cl_settings.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

if not CLIENT then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

hook.Add("AddToolMenuCategories", "zpn_CreateCategories", function()
	spawnmenu.AddToolCategory("Options", "zpn_options", "PumpkinNight")
end)

hook.Add("PopulateToolMenu", "zpn_PopulateMenus", function()
	spawnmenu.AddToolMenuOption("Options", "zpn_options", "zpn_Client_Settings", "Client Settings", "", "", function(CPanel)
		zclib.Settings.OptionPanel("VFX", nil, Color(92, 82, 130, 255), Color(71, 63, 100, 255), CPanel, {
			[1] = {
				name = "Show Anti Ghost Sign Radius",
				class = "DCheckBoxLabel",
				cmd = "zpn_cl_draw_antighost"
			},
			[2] = {
				name = "Display Mask Overlay",
				class = "DCheckBoxLabel",
				cmd = "zpn_cl_mask_enabled"
			},
		})
	end)

	spawnmenu.AddToolMenuOption("Options", "zpn_options", "zpn_Admin_Settings", "Admin Settings", "", "", function(CPanel)

		zclib.Settings.OptionPanel("Ghost", nil, Color(92, 82, 130, 255), Color(71, 63, 100, 255), CPanel, {
			[1] = {
				name = "Remove All",
				class = "DButton",
				cmd = "zpn_ghost_removeall"
			}
		})
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5
	end)
end)

