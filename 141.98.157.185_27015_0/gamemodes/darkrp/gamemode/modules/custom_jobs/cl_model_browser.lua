-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/custom_jobs/cl_model_browser.lua
function Jobs.CreateModelBrowser(fr, models, height, on_select, add)
	local items = vgui.Create("dank_ui.item_table", fr)
	items:SetSize(fr:GetWide(), height)
	items:SetPos(0, add || 30)
	items.KeepSquare = true
	local icons = {}
	for name, model in pairs(models) do
		local icon = vgui.Create("SpawnIcon")
		icon:SetModel( model )
		icon:SetSize(64,64)
		icon:SetPos(0, 0)
		icon:SetTooltip( name )
		icon.playermodel = name
		icon.model_path = model
		icon.DoClick = function()
			on_select(model, name)
		end
		table.insert(icons, icon)
	end
	items:AddItems(icons)
	return items
end
