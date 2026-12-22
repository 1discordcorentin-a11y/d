-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/vgui/frame.lua
local PANEL = {}

local COLOR_BACKGROUND = Color(28, 24, 17)

local COLOR_QUEST = Color(255, 153, 0)
local COLOR_DAILY_QUESTS_BACKGROUND = Color(171, 163, 102, 5)
local COLOR_SEASONAL_QUESTS_BACKGROUND = Color(171, 133, 55, 30)

local COLOR_LEVEL = Color(242, 201, 76)
local COLOR_LEVEL_BACKGROUND = Color(58, 43, 20)
local COLOR_EXPERIENCE = Color(160, 112, 28)

local MAT_PATTERN = WebMaterial("battlepass/pattern.png")
local MAT_LOGO = WebMaterial("battlepass/gmodrp-v2.png", "smooth noclamp")
local MAT_STAR = WebMaterial("battlepass/star.png", "smooth mips noclamp")
local MAT_TIME = WebMaterial("battlepass/time.png", "smooth mips noclamp")
local MAT_CLOCK = WebMaterial("battlepass/clock.png", "smooth mips noclamp")

local SIZE_CLOSE
local SIZE_FRAME_W, SIZE_FRAME_H
local SIZE_CATEGORIES, SIZE_CATEGORY
local SIZE_QUEST_W, SIZE_QUEST_H, SIZE_QUESTS_TITLE
local SIZE_LEVEL, SIZE_LEVEL_BORDER, SIZE_EXPERIENCE
local SIZE_CLOCK

local DOCK_CATEGORY, DOCK_LOGO

PANEL.Categories = {
	{
		name = "Награды"
	},
	{
		name = "Задания",
		label = "NEW"
	}
}

function PANEL:Init()
	SIZE_CLOSE = BATTLEPASS.ScreenScale(30)

	SIZE_FRAME_W = BATTLEPASS.ScreenScale(1212)
	SIZE_FRAME_H = BATTLEPASS.ScreenScale(746)

	SIZE_CATEGORIES = BATTLEPASS.ScreenScale(96)
	SIZE_CATEGORY = BATTLEPASS.ScreenScale(212)

	SIZE_QUEST_W = BATTLEPASS.ScreenScale(325)
	SIZE_QUEST_H = BATTLEPASS.ScreenScale(155)
	SIZE_QUESTS_TITLE = BATTLEPASS.ScreenScale(58)

	SIZE_LEVEL = BATTLEPASS.ScreenScale(64)
	SIZE_LEVEL_BORDER = BATTLEPASS.ScreenScale(4)
	SIZE_EXPERIENCE = BATTLEPASS.ScreenScale(212)

	SIZE_CLOCK = BATTLEPASS.ScreenScale(20)

	SIZE_SCROLLBAR = BATTLEPASS.ScreenScale(15)

	DOCK_CATEGORY = BATTLEPASS.ScreenScale(16)
	DOCK_LOGO = BATTLEPASS.ScreenScale(12)

	self:SetAlpha(0)
	self:AlphaTo(255, 0.2)

	self:SetSize(SIZE_FRAME_W, SIZE_FRAME_H)
	self:Center()
	self:MakePopup()

	do
		local pnl = vgui.Create("EditablePanel", self)
		pnl:Dock(TOP)
		pnl:SetTall(SIZE_CLOSE)
		pnl.Paint = function(s, w, h)
			draw.SimpleText("GMod Pass", "BATTLEPASS_Card_Buy", DOCK_CATEGORY, h / 2, COLOR_LEVEL, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		self.ClosePanel = pnl
	end

	do
		local btn = vgui.Create("BATTLEPASS_Close", self.ClosePanel)
		btn:Dock(RIGHT)
		btn:SetWide(self.ClosePanel:GetTall())

		btn.DoClick = function()
			self:Close()
		end

		self.CloseButton = btn
	end

	do
		local pnl = vgui.Create("EditablePanel", self)
		pnl:Dock(TOP)
		pnl:SetTall(SIZE_CATEGORIES)

		local pl
		local x, y
		local sizeRect = SIZE_LEVEL
		local sizeBorder = SIZE_LEVEL_BORDER

		local logoHeight = SIZE_CATEGORIES - DOCK_CATEGORY

		pnl.Paint = function(s, w, h)
			pl = LocalPlayer()

			x = w - SIZE_LEVEL - DOCK_CATEGORY
			y = (h / 2) - (SIZE_LEVEL / 2)

			local exp = pl:GetBPExperience()
			local level = pl:GetBPLevel()
			local need = BATTLEPASS.GetRequiredExperience()

			-- level
			do
				surface.SetDrawColor(COLOR_LEVEL)
				surface.DrawOutlinedRect(x, y, sizeRect, sizeRect, sizeBorder)

				surface.SetDrawColor(COLOR_LEVEL_BACKGROUND)
				surface.DrawRect(x + sizeBorder, y + sizeBorder, sizeRect - (sizeBorder * 2), sizeRect - (sizeBorder * 2))

				draw.SimpleText(level, "BATTLEPASS_Level", x + (sizeRect / 2), h / 2, COLOR_LEVEL, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end

			-- time left
			do
				local dock = (#self.Categories * SIZE_CATEGORY) + (DOCK_CATEGORY * 5)
				local nextSeason = BATTLEPASS.LastToDate(BATTLEPASS.ClientData["next_season"])

				surface.SetDrawColor(color_white)
				surface.SetMaterial(MAT_CLOCK)
				surface.DrawTexturedRect(dock, (h / 2) - (SIZE_CLOCK / 2), SIZE_CLOCK, SIZE_CLOCK)

				if nextSeason then
					surface.SetFont("BATTLEPASS_NextSeason")
					local text = "До конца сезона "
					local textWidth = surface.GetTextSize(text)

					draw.SimpleText(text, "BATTLEPASS_NextSeason", dock + (DOCK_CATEGORY * 2), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(nextSeason, "BATTLEPASS_NextSeason", dock + (DOCK_CATEGORY * 2) + textWidth, h / 2, COLOR_LEVEL, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				else
					draw.SimpleText("Новый сезон уже с утра!", "BATTLEPASS_NextSeason", dock + (DOCK_CATEGORY * 2), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			end

			-- experience
			do
				x = x - (DOCK_CATEGORY * 2) - SIZE_EXPERIENCE

				surface.SetDrawColor(need and COLOR_LEVEL_BACKGROUND or COLOR_EXPERIENCE)
				surface.DrawRect(x, y, SIZE_EXPERIENCE, sizeRect)

				if need then
					surface.SetDrawColor(COLOR_EXPERIENCE)
					surface.DrawRect(x, y, SIZE_EXPERIENCE * math.min(exp / need, 1), sizeRect)

					draw.SimpleText(string.format("%i из %i", exp, need), "BATTLEPASS_Card_Buy", x + SIZE_EXPERIENCE - DOCK_CATEGORY, h / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				else
					draw.SimpleText("Максимум", "BATTLEPASS_Card_Buy", x + SIZE_EXPERIENCE - DOCK_CATEGORY, h / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				end
			end

			-- logo
			do
				x = x - (SIZE_CATEGORIES / 2)

				surface.SetDrawColor(COLOR_LEVEL)
				surface.SetMaterial(MAT_LOGO)
				surface.DrawTexturedRect(x, (h / 2) - (logoHeight / 2), logoHeight - DOCK_LOGO, logoHeight)
			end
		end

		self.CategoriesPanel = pnl
	end

	for i, category in ipairs(self.Categories) do
		local pnl = vgui.Create("BATTLEPASS_HorizontalScroll", self)
		pnl:Dock(FILL)
		pnl:DockMargin(DOCK_CATEGORY, 0, DOCK_CATEGORY, DOCK_CATEGORY)
		pnl:SetAlpha(0)
		pnl:SetVisible(false)

		self.Categories[i].panel = pnl
	end

	self:SetCategories()
end

function PANEL:Close()
	self:SetKeyboardInputEnabled(false)
	self:SetMouseInputEnabled(false)

	self:AlphaTo(0, 0.2, 0, function()
		self:Remove()
	end)
end

function PANEL:SetStored(tbl)
	self.Stored = tbl
end

function PANEL:SetRewards(tbl)
	local scroll = self.Categories[1].panel

	do
		local card = vgui.Create("BATTLEPASS_RewardCard", scroll)
		card:Dock(LEFT)
		card:SetWide(SIZE_CATEGORY)
		card:SetPlaceholder()
	end

	for lvl, reward in ipairs(tbl) do
		local card = vgui.Create("BATTLEPASS_RewardCard", scroll)
		card:Dock(LEFT)
		card:SetWide(SIZE_CATEGORY)
		card:SetRewards(reward)
		card:SetLevel(lvl)
	end

	return self
end

function PANEL:SetDailyQuests(tbl)
	local scroll = self.Categories[2].panel

	local layout = vgui.Create("DIconLayout", scroll)
	layout:Dock(LEFT)
	layout:SetWide((SIZE_QUEST_W * (table.Count(tbl) / 3)) + (DOCK_CATEGORY * 2))
	layout:SetSpaceY(DOCK_CATEGORY)
	layout:SetSpaceX(DOCK_CATEGORY)

	layout.LayoutIcons_LEFT = function(s)
		local x, y = s.m_iBorder, s.m_iBorder
		local rowWidth = 0
		local maxHeight = s:GetTall() - s.m_iBorder

		for _, panel in ipairs(s:GetChildren()) do
			if (not panel:IsVisible()) or (panel:GetClass() == "BATTLEPASS_Label") then
				continue
			end

			local w, h = panel:GetSize()
			if ((y + h) > maxHeight) or (panel.OwnLine and (y > s.m_iBorder)) then
				y = s.m_iBorder
				x = x + rowWidth + s.m_iSpaceX
				rowWidth = 0
			end

			panel:SetPos(x, y)

			y = y + (h + s.m_iSpaceY)
			rowWidth = math.max(RowWidth, w)

			if panel.OwnLine then
				y = maxHeight + 1
			end
		end
	end

	do
		local pnl = vgui.Create("EditablePanel", layout)
		pnl:SetSize((SIZE_QUEST_W * 2) + DOCK_CATEGORY, SIZE_QUESTS_TITLE)
		pnl.OwnLine = true

		local iconSize = SIZE_QUESTS_TITLE - (DOCK_CATEGORY * 2)

		pnl.Paint = function(s, w, h)
			local nextUpdate = BATTLEPASS.LastToTomorrow()

			surface.SetDrawColor(COLOR_DAILY_QUESTS_BACKGROUND)
			surface.DrawRect(0, 0, w, h)

			surface.SetDrawColor(color_white)
			surface.SetMaterial(MAT_TIME)
			surface.DrawTexturedRect(DOCK_CATEGORY, (h / 2) - (iconSize / 2), iconSize, iconSize)

			do
				surface.SetFont("BATTLEPASS_NextSeason")
				local textWidth = surface.GetTextSize(nextUpdate)

				draw.SimpleText("До обновления ", "BATTLEPASS_NextSeason", w - DOCK_CATEGORY - textWidth, h / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				draw.SimpleText(nextUpdate, "BATTLEPASS_NextSeason", w - DOCK_CATEGORY, h / 2, COLOR_QUEST, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end

			draw.SimpleText("Ежедневные задания", "BATTLEPASS_Card_Buy", DOCK_CATEGORY * 4, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	do
		local quests = {}

		for id, goal in pairs(tbl) do
			local quest = vgui.Create("BATTLEPASS_QuestCard", layout)
			quest:SetSize(SIZE_QUEST_W, SIZE_QUEST_H)
			quest:SetGoal(goal)
			quest:SetIndex(id)
			quest:SetDescription(BATTLEPASS.ClientData["quests_stored"][id].Description)

			quests[quest] = true
		end

		for quest in pairs(quests) do
			local lbl = vgui.Create("BATTLEPASS_Label", layout)
			lbl:SetText("NEW")
			lbl.Parent = quest
		end
	end

	return self
end

function PANEL:SetSeasonalQuests(tbl)
	local scroll = self.Categories[2].panel

	local layout = vgui.Create("DIconLayout", scroll)
	layout:Dock(LEFT)
	layout:DockMargin(DOCK_CATEGORY * 3, 0, 0, 0)
	layout:SetWide((SIZE_QUEST_W * (table.Count(tbl) / 3)) + (DOCK_CATEGORY + 1))
	layout:SetSpaceY(DOCK_CATEGORY)
	layout:SetSpaceX(DOCK_CATEGORY)

	do
		local pnl = vgui.Create("EditablePanel", layout)
		pnl:SetSize((SIZE_QUEST_W * 2) + DOCK_CATEGORY, SIZE_QUESTS_TITLE)
		pnl.OwnLine = true

		local iconSize = SIZE_QUESTS_TITLE - (DOCK_CATEGORY * 2)

		pnl.Paint = function(s, w, h)
			surface.SetDrawColor(COLOR_SEASONAL_QUESTS_BACKGROUND)
			surface.DrawRect(0, 0, w, h)

			surface.SetDrawColor(color_white)
			surface.SetMaterial(MAT_STAR)
			surface.DrawTexturedRect(DOCK_CATEGORY, (h / 2) - (iconSize / 2), iconSize, iconSize)

			draw.SimpleText("Сезонные задания", "BATTLEPASS_Card_Buy", DOCK_CATEGORY * 4, h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end

	for id, goal in pairs(tbl) do
		local quest = vgui.Create("BATTLEPASS_QuestCard", layout)
		quest:SetSize(SIZE_QUEST_W, SIZE_QUEST_H)
		quest:SetGoal(goal)
		quest:SetIndex(id)
		quest:SetDescription(BATTLEPASS.ClientData["quests_stored"][id].Description)
	end

	return self
end

function PANEL:SetCategories()
	for i, category in ipairs(self.Categories) do
		local btn = vgui.Create("BATTLEPASS_Category", self.CategoriesPanel)
		btn:SetText(category.name)
		btn:Dock(LEFT)
		btn:DockMargin(DOCK_CATEGORY, DOCK_CATEGORY, 0, DOCK_CATEGORY)
		btn:SetWide(SIZE_CATEGORY)

		btn.DoClick = function(s)
			if s:GetSelected() or (CurTime() < (self.CategoryClickDelay or 0)) then
				return
			end

			self.CategoryClickDelay = CurTime() + 0.2

			for k, cat in ipairs(self.Categories) do
				local catBtn = cat.button
				local catPnl = cat.panel

				if IsValid(catBtn) then
					catBtn:SetSelected(k == i)
				end

				if IsValid(catPnl) then
					if k == i then
						catPnl:SetVisible(true)
						catPnl:AlphaTo(255, 0.1)
					else
						catPnl:AlphaTo(0, 0.1, 0, function()
							catPnl:SetVisible(false)
						end)
					end
				end
			end
		end

		local label = category.label
		if label then
			local lbl = vgui.Create("BATTLEPASS_Label", self.CategoriesPanel)
			lbl:SetText(label)
			lbl.Parent = btn
		end

		self.Categories[i].button = btn
	end

	local rewards = self.Categories[1]
	rewards.button:SetSelected(true)
	rewards.panel:AlphaTo(255, 0.3)
	rewards.panel:SetVisible(true)

	local lvl = LocalPlayer():GetBPLevel()
	if LocalPlayer():GetBPPremium() and (lvl > 0) then
		timer.Simple(0.05, function()
			local scrollBar = rewards.panel.ScrollBar

			if IsValid(scrollBar) then
				scrollBar:OnMouseWheeled(-lvl / 2)
			end
		end)
	end
end

function PANEL:Paint(w, h)
	surface.SetDrawColor(COLOR_BACKGROUND)
	surface.DrawRect(0, SIZE_CLOSE, w, h - SIZE_CLOSE)

	local x, y = self:GetX(), self:GetY()

	render.SetScissorRect(x, y + SIZE_CLOSE, x + w, y + h, true)
		surface.SetDrawColor(ColorAlpha(color_white, 25))
		surface.SetMaterial(MAT_PATTERN)
		surface.DrawTexturedRect(0, 0, w, h)
	render.SetScissorRect(0, 0, 0, 0, false)
end

vgui.Register("BATTLEPASS_Frame", PANEL, "EditablePanel")

