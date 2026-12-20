-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/seasonal/christmas/cl_crate.lua
local FRAME_WIDTH = 0.6
local TITLE_HEIGHT = 29
local RARITY_ORDER = {"blue", "purple", "pink", "red", "yellow"}
local TEXT_COLOR = Color(200, 200, 200)

local function Contents()
	local rarities, items = {}, {}
	for _, rarity in ipairs(RARITY_ORDER) do
		rarities[rarity] = {}
		for _, id in ipairs(Christmas.Crate.contents[rarity]) do
			local item = Tokens.GetItem(id)
			if item then
				table.insert(rarities[rarity], id)
				table.insert(items, item)
			end
		end
		if #rarities[rarity] < 1 then return end
	end
	return rarities, items
end

local function Say(message)
	local season = Cloud.Seasons[Cloud.Season]
	chat.AddText(season.color, season.tag .. " | ", TEXT_COLOR, message)
end

local function Result(item, duplicate)
	if duplicate then
		Say("You already own " .. item:GetName() .. ", so you got " .. Christmas.Crate.refund .. " Gift Shop points back.")
	else
		Say("You unboxed " .. item:GetName() .. "!")
	end
end

net.Receive("Christmas.Crate", function()
	local item_id, duplicate = net.ReadString(), net.ReadBool()
	local won = Tokens.GetItem(item_id)
	if !won then return end

	local rarities, items = Contents()
	if !rarities then
		Result(won, duplicate)
		return
	end

	local frame = vgui.Create("dank_ui.frame")
	frame:SetSize(ScrW() * FRAME_WIDTH, ScrH() * 0.3)
	frame:Center()
	frame:SetTitle("Christmas Crate")

	local spin = vgui.Create("tokens_spin", frame)
	spin:SetWide(frame:GetWide())
	spin:SetPos(0, TITLE_HEIGHT)
	spin:SetRarities(rarities)
	spin:SetContents(items)
	spin.OnEnd = function()
		Result(won, duplicate)
	end

	frame:SetTall(spin:GetTall() + TITLE_HEIGHT)
	frame:Center()
	spin:AddItems(item_id)
	spin:Spin()
end)

