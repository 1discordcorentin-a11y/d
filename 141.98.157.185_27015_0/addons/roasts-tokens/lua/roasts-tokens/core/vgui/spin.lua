-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/vgui/spin.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("dank_ui")
	self.Items = {}
	self.ShouldSpin = false
	self.TotalItems = 75
end

function PANEL:SetRarities(rarities)
	self.Rarities = rarities
end

local rarity = {
	["yellow"] = Color(255, 223, 0, 255),
	["red"] = Color(255, 0, 0, 200),
	["pink"] = Color(255, 20, 147, 200),
	["purple"] = Color(139, 0, 139, 200),
	["blue"] = Color(0, 100, 255, 200)
}

function PANEL:GetRarityColor(item_id)
	for k, v in pairs(self.Rarities) do
		if table.HasValue(v, item_id) then
			return rarity[k]
		end
	end
end

function PANEL:PickRandomItem(rarity)
	local contents = self.Rarities[rarity]
	return contents[math.random(#contents)]
end

local function GetItem(items, item_id)
	for k, v in pairs(items) do
		if v:GetID() == item_id then 
			return v 
		end
	end
end

local odds = {
    ["blue"] = 66,
    ["purple"] = 20,
    ["pink"] = 8,
    ["red"] = 4,
    ["yellow"] = 2
}

function PANEL:GetItemBasedOnRarity(items)
	local rand = math.Round(math.Rand(0, 100), 3)
	local item
	if rand <= odds["yellow"] then
		item = self:PickRandomItem("yellow")
	elseif rand <= odds["red"] then
		item = self:PickRandomItem("red")
	elseif rand <= odds["pink"] then
		item = self:PickRandomItem("pink")
	elseif rand <= odds["purple"] then
		item = self:PickRandomItem("purple")
	else
		item = self:PickRandomItem("blue")
	end
	return GetItem(items, item)
end

function PANEL:IsWinningPos(pos)
    local start_x, end_x = self.EndPoint, self.EndPoint + self.ItemSize
    return pos >= start_x and pos <= end_x
end

function PANEL:SetContents(contents)
	self.ItemSize = self:GetWide() / 5
	self:PerformLayout()
	self.Contents = contents
end

function PANEL:AddItems(winning_item_id)
	self.Rand = math.random(5, self.ItemSize - 5)
	local num_items = math.random(math.Round(self.TotalItems * 0.7), self.TotalItems - 5)
	self.EndPoint = num_items * (self.ItemSize - 1)
	self.WinningItem = GetItem(self.Contents, winning_item_id)
	self.ItemSize = self:GetWide() / 5
	self:PerformLayout()
	for i=0, self.TotalItems do
		local x = (self.ItemSize - 1) * i
		local v = self:IsWinningPos(x) and self.WinningItem or self:GetItemBasedOnRarity(self.Contents) 
		self.Items[i] = {}
		self.Items[i].x = x
		self.Items[i].panel = vgui.Create("tokens_itempanel", self)
		self.Items[i].panel:SetItem(v)
		self.Items[i].panel:SetDrawPrice(false)
		self.Items[i].panel:SetPos(x, 0)
		self.Items[i].panel:SetBackgroundColor(self:GetRarityColor(v:GetID()))
	end
end

function PANEL:Spin()
	self.StartPoint = 0
	self.NewPos = 0
	self.TotalDistance = self.EndPoint - self.StartPoint
	self.ShouldSpin = true
end

function PANEL:PaintOver(w, h)
    draw.RoundedBox(0, w/2-1.25, 0, 2.5, h, Color(30, 30, 30))
end

function PANEL:Think()
	if !self.ShouldSpin then return end

	local distanceLeft = 0.00055 * (self.TotalDistance - self.NewPos)
    self.NewPos = Lerp(distanceLeft*FrameTime(), self.NewPos, self.EndPoint)

	if math.floor(self.NewPos/ self.ItemSize) ~= self.prevItemValue then
		surface.PlaySound("buttons/button15.wav")
	end
	self.prevItemValue = math.floor(self.NewPos/ self.ItemSize)

    if self.NewPos >= ((self.EndPoint - self:GetWide() / 2) + self.Rand) then
		surface.PlaySound("buttons/lever6.wav")
		self.ShouldSpin = false
		self:OnEnd(self.WinningItem)
        return
    end
    for k ,v in pairs(self.Items) do
		v.panel:SetPos(v.x - self.NewPos, 0)
    end
end

function PANEL:ClearItems()
	for i, v in pairs(self.Items) do
		v.panel:Remove()
	end
	self.Items = {}
end

function PANEL:OnEnd(winning_item)
	-- overwrite
end

function PANEL:PerformLayout()
	self.ItemSize = self:GetWide() / 5
	self:SetTall(self.ItemSize)
	for i, v in pairs(self.Items) do
		v.panel.DrawnItemInfo = false
		v.panel:SetSize(self.ItemSize, self.ItemSize)
	end
end
vgui.Register("tokens_spin", PANEL, "Panel")
