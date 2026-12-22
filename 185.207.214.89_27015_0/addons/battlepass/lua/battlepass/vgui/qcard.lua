-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/vgui/qcard.lua
local PANEL = {}

local COLOR_BACKGROUND = Color(96, 73, 32, 90)
local COLOR_PROGRESS = Color(21, 16, 8, 130)
local COLOR_ACTIVE = Color(160, 112, 28)
local COLOR_EXPERIENCE = Color(129, 94, 32)

local MAT_LOGO = WebMaterial("battlepass/star.png", "smooth mips noclamp")

local SIZE_PROGRESS, SIZE_EXP

local DOCK_CARD, DOCK_EXP

AccessorFunc(PANEL, "m_iGoal", "Goal", FORCE_NUMBER)
AccessorFunc(PANEL, "m_sIndex", "Index", FORCE_STRING)
AccessorFunc(PANEL, "m_sDescription", "Description", FORCE_STRING)

function PANEL:Init()
	SIZE_PROGRESS = BATTLEPASS.ScreenScale(40)
	SIZE_EXP = BATTLEPASS.ScreenScale(100)
	DOCK_CARD = BATTLEPASS.ScreenScale(16)
	DOCK_EXP = BATTLEPASS.ScreenScale(4)
end

function PANEL:PerformLayout()
	local x, y = self:GetPos()

	self.PosX = x
	self.PosY = y
end

function PANEL:Paint(w, h)
	local goal = self:GetGoal()
	local goalComma = string.Comma(goal)

	local questId = self:GetIndex()
	local progress = BATTLEPASS.ClientData["quests_progress"][questId] or 0
	local completed = BATTLEPASS.ClientData["quests_completed"][questId] or false
	local experience = BATTLEPASS.ClientData["quests_stored"][questId].Experience or 50

	surface.SetDrawColor(COLOR_BACKGROUND)
	surface.DrawRect(0, 0, w, h)

	surface.SetDrawColor(COLOR_PROGRESS)
	surface.DrawRect(0, h - SIZE_PROGRESS, w, SIZE_PROGRESS)

	do
		surface.SetDrawColor(COLOR_EXPERIENCE)
		surface.DrawRect(w - SIZE_EXP, h - SIZE_PROGRESS, w, SIZE_EXP)

		surface.SetDrawColor(color_white)
		surface.SetMaterial(MAT_LOGO)
		surface.DrawTexturedRect(w - SIZE_EXP + DOCK_EXP, h - (SIZE_PROGRESS / 2) - ((SIZE_PROGRESS - DOCK_EXP) / 2), SIZE_PROGRESS - (DOCK_EXP * 2), SIZE_PROGRESS - DOCK_EXP)

		draw.SimpleText(experience, "BATTLEPASS_Card_Buy", w - DOCK_CARD, h - (SIZE_PROGRESS / 2), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	do
		local text = string.format(self:GetDescription(), goalComma)
		text = string.gsub(string.gsub(text, "//", "\n"), "\\n", "\n")
		text = BATTLEPASS.TextWrap(text, "BATTLEPASS_Card_Description", w - (DOCK_CARD * 2))

		draw.DrawText(BATTLEPASS.SafeText(text), "BATTLEPASS_Card_Description", w / 2, (h / 2) - (DOCK_CARD * 3), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	if completed then
		surface.SetDrawColor(COLOR_ACTIVE)
		surface.DrawRect(0, h - SIZE_PROGRESS, w, SIZE_PROGRESS)

		draw.SimpleText("Готово", "BATTLEPASS_Card_Buy", DOCK_CARD * 2, h - (SIZE_PROGRESS / 2), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	elseif progress then
		local safeProgress = istable(progress) and
			table.Count(progress) or
			progress

		surface.SetDrawColor(COLOR_ACTIVE)
		surface.DrawRect(0, h - SIZE_PROGRESS, w * math.min(safeProgress / goal, 1), SIZE_PROGRESS)

		draw.SimpleText(string.format("%s из %s", string.Comma(math.Round(safeProgress)), goalComma), "BATTLEPASS_Card_Goal", DOCK_CARD * 2, h - (SIZE_PROGRESS / 2), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

vgui.Register("BATTLEPASS_QuestCard", PANEL, "EditablePanel")
