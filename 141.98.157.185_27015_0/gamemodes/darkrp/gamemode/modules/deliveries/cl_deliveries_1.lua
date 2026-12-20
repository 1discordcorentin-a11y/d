-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/deliveries/cl_deliveries.lua
net.Receive("Delivery", function()
	local ply = net.ReadPlayer()
	DarkRP.NotifyWithID(ply:Nick() .. " was spotted with an illegal item!")
end)

local item_height = 100
local NextDelivery = 0
local run
local RUN_PADDING = 12

local function DrawRun()
	if !run then return end
	local left = math.max(0, run.ends_at - CurTime())
	local label = "SMUGGLING RUN"
	local tag = "DROP " .. run.leg .. "/" .. run.drops
	local banked = "BANKED " .. DarkRP.formatMoney(run.banked)

	surface.SetFont("dank_ui.small")
	local title_width = surface.GetTextSize(label)
	local tag_width = surface.GetTextSize(tag)
	local banked_width = surface.GetTextSize(banked)
	local w = math.max(190, RUN_PADDING + title_width + 14 + tag_width + RUN_PADDING, RUN_PADDING + 70 + banked_width + RUN_PADDING)
	local h = 52
	local x, y = ScrW() - w - 24, ScrH() * 0.5 + h * 0.5 + 10

	draw.RoundedBox(0, x, y, w, h, DankUI.FrameBG)
	surface.SetDrawColor(DankUI.Outline)
	surface.DrawOutlinedRect(x, y, w, h)
	draw.RoundedBox(0, x, y, 3, h, DankUI.CloudBlue)

	draw.SimpleText(label, "dank_ui.small", x + RUN_PADDING, y + 13, DankUI.TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(tag, "dank_ui.small", x + w - RUN_PADDING, y + 13, DankUI.CloudBlue, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(string.ToMinutesSeconds(math.ceil(left)), "dank_ui.medium", x + RUN_PADDING, y + 34, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(banked, "dank_ui.small", x + w - RUN_PADDING, y + 36, DankUI.TextColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	draw.RoundedBox(0, x, y + h - 2, w, 2, DankUI.CloudBlueFaint)
	draw.RoundedBox(0, x, y + h - 2, w * math.Clamp(left / run.total, 0, 1), 2, DankUI.CloudBlue)
end

net.Receive("Delivery.Run", function()
	if !net.ReadBool() then
		run = nil
		NextDelivery = CurTime() + net.ReadUInt(8)
		hook.Remove("HUDPaint", "Delivery.Run")
		return
	end

	local leg = net.ReadUInt(3)
	local drops = net.ReadUInt(3)
	local left = net.ReadUInt(10)
	local total = net.ReadUInt(10)
	run = {
		leg = leg,
		drops = drops,
		ends_at = CurTime() + left,
		total = math.max(total, 1),
		banked = net.ReadUInt(32),
	}
	hook.Add("HUDPaint", "Delivery.Run", DrawRun)
end)

net.Receive("DeliveryMenu", function()
	local npc = net.ReadEntity()
	local minPly = Cloud.Delivery.MinPlayersOnline or 0
	if minPly > 0 and player.GetCount() < minPly then
		DarkRP.NotifyWithID("There must be atleast " .. minPly .. " players on.")
		return
	end

	if run then
		DarkRP.NotifyWithName("You're already on a delivery run.", "Drugs")
		return
	end

	if NextDelivery > CurTime() then
		DarkRP.NotifyWithID("Please wait a while before making another delivery.")
		return
	end

	if LocalPlayer():isCP() then
		DarkRP.NotifyWithID("Nothing to see here officer...")
		return
	end

	local frame = Cloud.CreateFrame(600, 100, "Deliveries")
	local x = 0
	for k, v in pairs(Cloud.Delivery.Items) do
		local item = vgui.Create("DPanel", frame)
		item:SetSize(151, item_height - 29)
		item:SetPos(x, 29)
		item:SetCursor("hand")
		item.OnMousePressed = function()
			frame:Close()
			local drops = Cloud.Delivery.Drops[k] or 1
			local back = Cloud.Delivery.RunPay(v, drops)
			local confirm = vgui.Create("dank_ui.confirm")
			confirm:SetQuestion("Pay £" .. v .. " for a " .. drops .. "-drop run? You get\n£" .. back .. (drops == 1 and " back when you drop it off." or " back over " .. drops .. " drops."))
			confirm.OnYes = function()
				if LocalPlayer():canAfford(v) then
					net.Start("Deliveries.Start")
						net.WriteEntity(npc)
						net.WriteString(k)
					net.SendToServer()
					NextDelivery = CurTime() + 60
				else
					DarkRP.NotifyWithID("You cannot afford this.")
				end
				confirm:Remove()
			end
		end
		x = x + 150
		local name = vgui.Create("DLabel", item)
		name:SetText(k)
		name:SetFont("tokens_button3")
		name:SizeToContents()
		name:SetPos(item:GetWide() / 2 - name:GetWide() / 2, 10)
		local profit = vgui.Create("DLabel", item)
		profit:SetText("£" .. v)
		profit:SetFont("tokens_button3")
		profit:SizeToContents()
		profit:SetPos(item:GetWide() / 2 - profit:GetWide() / 2, name.y + name:GetTall())
	end
end)
