-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/cl_bail.lua
local bail_cost = 50000

net.Receive("Bail.Menu", function()
	local plys = net.ReadPlayerTable()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(450, 500)
	fr:Center()
	fr:SetTitle("Bail | Cost: " .. DarkRP.formatMoney(bail_cost))
	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
	scroll:SetPos(0, 30)
	for k, v in ipairs(plys) do
		local btn = vgui.Create("DButton", scroll)
		btn:SetHeight(30)
		btn:SetText(v:Nick())
		btn:SetEnabled(LocalPlayer():canAfford(bail_cost))
		scroll:AddItem(btn)
		btn.DoClick = function()
			local confirm = vgui.Create("dank_ui.confirm")
			confirm:SetQuestion("Do you want to bail " .. v:Nick() .. " for " .. DarkRP.formatMoney(bail_cost).. "?")
			confirm.OnYes = function()
				net.Start("Bail")
					net.WritePlayer(v)
				net.SendToServer()
				btn:Remove()
				confirm:Remove()
				Cloud.Notify("You bailed " .. v:Nick() .. ".")
			end
		end
	end
end)
