-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/vgui/rcard.lua
local PANEL = {}

local COLOR_PLACEHOLDER_PREMIUM = Color(145, 105, 30, 220)
local COLOR_PLACEHOLDER_SIMPLE = Color(75, 57, 28, 220)

local COLOR_PREMIUM_ODD = Color(111, 79, 24, 100)
local COLOR_PREMIUM_EVEN = Color(153, 111, 34, 100)
local COLOR_PREMIUM_ACTIVE = Color(255, 212, 42)

local COLOR_SIMPLE_ODD = Color(65, 51, 28, 140)
local COLOR_SIMPLE_EVEN = Color(53, 43, 26, 140)
local COLOR_SIMPLE_BUTTON = Color(69, 51, 23)

local COLOR_BUY = Color(255, 212, 42)
local COLOR_BUY_HOVER = Color(255, 227, 133)
local COLOR_BUY_DOWN = Color(194, 144, 37)
local COLOR_BUY_TEXT = Color(36, 8, 0)

local COLOR_INPROGRESS = Color(160, 112, 28)
local COLOR_LVL_CLAIMED_A = Color(255, 153, 0)
local COLOR_LVL_CLAIMED_B = Color(255, 102, 0)
local COLOR_LVL_BACKGROUND = Color(42, 38, 26)

local MAT_BUY = WebMaterial("mrp_donate/buy.png", "smooth mips noclamp")
local MAT_PREMIUM_EFFECT = WebMaterial("battlepass/premium_effect.png")
local MAT_CIRCLE = WebMaterial("battlepass/circle.png", "smooth mips noclamp")
local MAT_CLAIMED = WebMaterial("battlepass/claimed.png", "smooth mips noclamp")
local MAT_INPROGRESS = WebMaterial("battlepass/inprogress.png", "smooth mips noclamp")
local MAT_LOCKED = WebMaterial("battlepass/locked.png", "smooth mips noclamp")

local MAT_SIMPLE_PASS = WebMaterial("battlepass/simple_pass-v2.png", "smooth noclamp")
local MAT_PREMIUM_PASS = WebMaterial("battlepass/premium_pass-v2.png", "smooth noclamp")

local SIZE_BUTTON, SIZE_PASS_W, SIZE_PASS_H, SIZE_ITEM_PREMIUM, SIZE_ITEM_SIMPLE, SIZE_CIRCLE, SIZE_LINE, SIZE_STATUS, SIZE_LOCKED_H
local DOCK_PASS, DOCK_CARD

AccessorFunc(PANEL, "m_iLevel", "Level", FORCE_NUMBER)

function PANEL:Init()
	SIZE_BUTTON = BATTLEPASS.ScreenScale(64)

	SIZE_PASS_W = BATTLEPASS.ScreenScale(228)
	SIZE_PASS_H = BATTLEPASS.ScreenScale(170)

	SIZE_ITEM_PREMIUM = BATTLEPASS.ScreenScale(164)
	SIZE_ITEM_SIMPLE = BATTLEPASS.ScreenScale(128)

	SIZE_CIRCLE = BATTLEPASS.ScreenScale(45)
	SIZE_LINE = BATTLEPASS.ScreenScale(15)

	SIZE_STATUS = BATTLEPASS.ScreenScale(18)
	SIZE_LOCKED_H = BATTLEPASS.ScreenScale(22)

	DOCK_PASS = BATTLEPASS.ScreenScale(16)
	DOCK_CARD = BATTLEPASS.ScreenScale(32)
end

function PANEL:SetPlaceholder()
	-- add premium button
	do
		local isPremium = LocalPlayer():GetBPPremium()

		local btn = vgui.Create("DButton", self)
		btn:SetText(isPremium and "Активно" or "Активировать")
		btn:SetFont("BATTLEPASS_Card_Buy")
		btn:SetColor(COLOR_BUY_TEXT)
		btn:SetTall(SIZE_BUTTON + 1)
		btn:Dock(TOP)

		if isPremium then
			btn:SetMouseInputEnabled(false)
		end

		btn.Color = COLOR_BUY

		btn.Paint = function(s, w, h)
			do
				s.Color = BATTLEPASS.LerpColor(FrameTime() * 5, s.Color, COLOR_BUY)

				if s:IsHovered() then
					s.Color = BATTLEPASS.LerpColor(FrameTime() * 5, s.Color, COLOR_BUY_HOVER)
				end

				if s:IsDown() then
					s.Color = BATTLEPASS.LerpColor(FrameTime() * 5, s.Color, COLOR_BUY_DOWN)
				end
			end

			if isPremium then
				surface.SetDrawColor(COLOR_PREMIUM_ACTIVE)
				surface.DrawRect(0, 0, w, h)
			else
				local offset = -CurTime() / 5

				surface.SetDrawColor(s.Color)
				surface.SetMaterial(MAT_BUY)
				surface.DrawTexturedRectUV(0, 0, w, h, offset, 0, offset + 1, 1)
			end
		end

		btn.DoClick = function()
			if not isPremium then
				BATTLEPASS.BuyPremium()
			end
		end

		self.PremiumButton = btn
	end

	-- add simple button
	do
		local btn = vgui.Create("DButton", self)
		btn:SetText("Бесплатно")
		btn:SetFont("BATTLEPASS_Card_Buy")
		btn:SetColor(color_white)
		btn:SetTall(SIZE_BUTTON)
		btn:Dock(BOTTOM)
		btn:SetMouseInputEnabled(false)

		btn.Paint = function(s, w, h)
			surface.SetDrawColor(COLOR_SIMPLE_BUTTON)
			surface.DrawRect(0, 0, w, h)
		end

		self.SimpleButton = btn
	end

	self.Placeholder = true
end

function PANEL:SetRewards(tbl)
	self.Rewards = tbl

	self.Icons = {}
	self.Titles = {}
	self.Sizes = {}

	for i, reward in ipairs(tbl) do
		local source = reward.source
		local value = reward.value

		local stored = BATTLEPASS.Types.Stored[source]
		if not stored then
			continue
		end

		local title = stored:Format(value)
		local icon = WebMaterial(stored:GetIcon(), "smooth noclamp")

		self.Titles[i] = title
		self.Icons[i] = icon
		self.Sizes[i] = (i == 1) and SIZE_ITEM_SIMPLE or SIZE_ITEM_PREMIUM
	end
end

function PANEL:PerformLayout(w, h)
	local premium = self.PremiumButton
	if IsValid(premium) then
		premium:DockMargin(0, (h / 2) - SIZE_BUTTON + DOCK_CARD, 0, 0)
	end
end

local pl
function PANEL:Paint(w, h)
	pl = LocalPlayer()

	local itemLevel = self:GetLevel()
	local playerLevel = pl:GetBPLevel()
	local isPremium = pl:GetBPPremium()

	local isPlaceholder = self.Placeholder

	-- backgrounds
	do
		surface.SetDrawColor(isPlaceholder and COLOR_PLACEHOLDER_PREMIUM or ((itemLevel % 2 == 0) and COLOR_PREMIUM_EVEN or COLOR_PREMIUM_ODD))
		surface.DrawRect(0, 0, w, (h / 2) + DOCK_CARD)

		surface.SetDrawColor(isPlaceholder and COLOR_PLACEHOLDER_SIMPLE or ((itemLevel % 2 == 0) and COLOR_SIMPLE_EVEN or COLOR_SIMPLE_ODD))
		surface.DrawRect(0, (h / 2) + DOCK_CARD, w, h / 2)
	end

	local titles = self.Titles
	local icons = self.Icons
	local sizes = self.Sizes

	if titles and icons and sizes then
		-- progress
		do
			if playerLevel >= itemLevel then
				surface.SetDrawColor(COLOR_LVL_CLAIMED_A)
				surface.DrawRect(0, (h / 2) + DOCK_CARD - SIZE_LINE, w, (SIZE_LINE + 1) / 2)

				surface.SetDrawColor(COLOR_LVL_CLAIMED_B)
				surface.DrawRect(0, (h / 2) + DOCK_CARD - SIZE_LINE + SIZE_LINE / 2, w, (SIZE_LINE + 3) / 2)
			else
				surface.SetDrawColor(COLOR_LVL_BACKGROUND)
				surface.DrawRect(0, (h / 2) + DOCK_CARD - SIZE_LINE, w, SIZE_LINE + 1)
			end

			surface.SetDrawColor(COLOR_BUY)
			surface.SetMaterial(MAT_CIRCLE)
			surface.DrawTexturedRect((w / 2) - (SIZE_CIRCLE / 2), (h / 2) + DOCK_CARD - (SIZE_CIRCLE / 2) - (SIZE_LINE / 2), SIZE_CIRCLE, SIZE_CIRCLE)

			draw.SimpleText(itemLevel, "BATTLEPASS_Card_Level", (w / 2) - 1, (h / 2) + DOCK_CARD - (SIZE_LINE / 2), COLOR_BUY_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-- titles
		do
			-- simple item
			do
				local title = titles[1]
				if title then
					title = string.gsub(string.gsub(title, "//", "\n"), "\\n", "\n")
					title = BATTLEPASS.TextWrap(title, "BATTLEPASS_Card_Title", w - DOCK_PASS)

					draw.DrawText(BATTLEPASS.SafeText(title), "BATTLEPASS_Card_Title", w / 2, (h / 2) + SIZE_BUTTON, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end

			-- premium item
			do
				local title = titles[2]
				if title then
					title = string.gsub(string.gsub(title, "//", "\n"), "\\n", "\n")
					title = BATTLEPASS.TextWrap(title, "BATTLEPASS_Card_Title", w - DOCK_PASS)

					draw.DrawText(BATTLEPASS.SafeText(title), "BATTLEPASS_Card_Title", w / 2, DOCK_CARD, COLOR_BUY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end
		end

		-- icons
		do
			-- simple item
			do
				local size = sizes[1]
				local icon = icons[1]

				if size and icon then
					surface.SetDrawColor(color_white)
					surface.SetMaterial(icon)
					surface.DrawTexturedRect((w / 2) - (size / 2), h - size - DOCK_PASS * 3, size, size)
				end

				local status = (playerLevel >= itemLevel) and
					MAT_CLAIMED or MAT_INPROGRESS

				local color = (playerLevel >= itemLevel) and
					color_white or COLOR_INPROGRESS

				surface.SetDrawColor(color)
				surface.SetMaterial(status)
				surface.DrawTexturedRect((w / 2) - (SIZE_STATUS / 2), h - SIZE_STATUS - DOCK_PASS, SIZE_STATUS, SIZE_STATUS)
			end

			-- premium item
			do
				local size = sizes[2]
				local icon = icons[2]

				if size and icon then
					surface.SetDrawColor(color_white)
					surface.SetMaterial(icon)
					surface.DrawTexturedRect((w / 2) - (size / 2), (h / 4) - (size / 2) + DOCK_PASS, size, size)
				end

				if isPremium then
					local status = (playerLevel >= itemLevel) and
						MAT_CLAIMED or MAT_INPROGRESS

					local color = (playerLevel >= itemLevel) and
						color_white or COLOR_PREMIUM_ACTIVE

					surface.SetDrawColor(color)
					surface.SetMaterial(status)
					surface.DrawTexturedRect((w / 2) - (SIZE_STATUS / 2), (h / 2) - SIZE_STATUS - DOCK_PASS, SIZE_STATUS, SIZE_STATUS)
				else
					surface.SetDrawColor(color_white)
					surface.SetMaterial(MAT_LOCKED)
					surface.DrawTexturedRect((w / 2) - (SIZE_STATUS / 2), (h / 2) - SIZE_LOCKED_H - DOCK_PASS, SIZE_STATUS, SIZE_LOCKED_H)
				end
			end
		end
	else
		-- premium pass effect and title
		do
			surface.SetDrawColor(color_white)
			surface.SetMaterial(MAT_PREMIUM_EFFECT)
			surface.DrawTexturedRect(0, 0, w, (h / 2) + DOCK_CARD)

			draw.SimpleText("GMod Pass", "BATTLEPASS_Card_Pass", w / 2, DOCK_CARD, COLOR_BUY, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		-- icons
		do
			-- simple
			do
				surface.SetDrawColor(color_white)
				surface.SetMaterial(MAT_SIMPLE_PASS)
				surface.DrawTexturedRect(-(DOCK_PASS / 2), h - (h / 4) - (SIZE_PASS_H / 2), SIZE_PASS_W, SIZE_PASS_H)
			end

			-- premium
			do
				local width = SIZE_PASS_W + (DOCK_PASS / 2)
				local height = SIZE_PASS_H + (DOCK_PASS / 2)

				surface.SetDrawColor(color_white)
				surface.SetMaterial(MAT_PREMIUM_PASS)
				surface.DrawTexturedRect(w / 2 - (width / 2), (h / 4) - (height / 2) + DOCK_PASS, SIZE_PASS_W + (DOCK_PASS / 2), height)
			end
		end
	end
end

vgui.Register("BATTLEPASS_RewardCard", PANEL, "EditablePanel")
