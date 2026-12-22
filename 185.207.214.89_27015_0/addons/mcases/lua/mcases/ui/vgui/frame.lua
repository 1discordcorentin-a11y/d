-- oink.industries
-- lua source: addons/mcases/lua/mcases/ui/vgui/frame.lua
surface.CreateFont("mCases_Buy", {
	font = "VK Sans Display DemiBold",
	size = math.Round(BATTLEPASS.ScreenScale(23)),
	weight = 800,
	extended = true,
	antialias = true
})

surface.CreateFont("mCases_Buy_Large", {
	font = "VK Sans Display DemiBold",
	size = math.Round(BATTLEPASS.ScreenScale(28)),
	weight = 800,
	extended = true,
	antialias = true
})

surface.CreateFont("mCases_Title", {
	font = "VK Sans Display DemiBold",
	size = math.Round(BATTLEPASS.ScreenScale(34)),
	weight = 800,
	extended = true,
	antialias = true
})

surface.CreateFont("mCases_Item", {
	font = "VK Sans Display",
	size = math.Round(BATTLEPASS.ScreenScale(22)),
	weight = 700,
	extended = true,
	antialias = true
})

local PANEL = {}

local PLAYER = FindMetaTable("Player")

local cFrameBackground = Color(21, 6, 32)
local cCaseCardGradient = Color(98, 42, 129, 90)

local cBalanceBackground = Color(36, 8, 0)

local cButtonBase = Color(255, 182, 43)
local cButtonHover = Color(144, 112, 48)
local cButtonDown = Color(49, 26, 32)

local mPattern = WebMaterial("mcases/pattern.png")
local mLight = WebMaterial("mcases/light.png", "smooth mips noclamp")
local mGradientLeft = Material("vgui/gradient-l")
local mGradientRight = Material("vgui/gradient-r")
local mArrowDown = WebMaterial("mcases/arrow_down.png", "smooth noclamp")
local mArrowUp = WebMaterial("mcases/arrow_up.png", "smooth noclamp")
local mClaimed = WebMaterial("battlepass/claimed.png", "smooth mips noclamp")

local iFeedTall
local iCategoryWide
local iSpinBorderTall
local iSpinItemWide
local iCommonScaled
local iCommonDock
local iHistoryLootDock

local tItemsClaimed

local tMatCached do -- cache icons
	tMatCached = {}

	tMatCached.Cases = {}
	for _, tCaseData in ipairs(mCases.Cases.Stored) do
		tMatCached.Cases[tCaseData:GetName()] = WebMaterial(tCaseData:GetIcon(), "smooth noclamp")
	end


	tMatCached.Items = {}
	for _, tItemData in pairs(mCases.Items.Stored) do
		local sIcon = tItemData:GetIcon()
		if sIcon then
			tMatCached.Items[tItemData:GetName()] = WebMaterial(tItemData:GetIcon(), "smooth noclamp")
		end
	end
end

function PANEL:Init()
	iFeedTall = BATTLEPASS.ScreenScale(LocalPlayer():GetLevel() >= 40 and 112 or 96)
	iCategoryWide = BATTLEPASS.ScreenScale(220)
	iSpinBorderTall = BATTLEPASS.ScreenScale(2)
	iCommonScaled = BATTLEPASS.ScreenScale(30)
	iCommonDock = BATTLEPASS.ScreenScale(16)
	iHistoryLootDock = BATTLEPASS.ScreenScale(4)

	tItemsClaimed = LocalPlayer():GetMCasesClaimed()

	self:SetAlpha(0)
	self:AlphaTo(255, 0.2)

	self:SetSize(BATTLEPASS.ScreenScale(1132), BATTLEPASS.ScreenScale(737))
	iSpinItemWide = (self:GetWide() / 3) - (iCommonDock * 2)

	self:Center()
	self:MakePopup()

	self:InitTopPanel()
	self:InitFeedPanel()
	self:InitFillPanel()

	self:InitHomePanel()
	self:InitCasePanel()

	self:FillCases()

	timer.Simple(0, function()
		if IsValid(self) then
			self:FillLastLoot()
		end
	end)
end

function PANEL:InitTopPanel()
	local pTop = vgui.Create("EditablePanel", self)
	pTop:SetTall(iCommonScaled)
	pTop:Dock(TOP)

	-- close button
	do
		local pClose = vgui.Create("BATTLEPASS_Close", pTop)
		pClose:SetWide(pTop:GetTall())
		pClose:Dock(RIGHT)

		pClose.Think = function(pSelf)
			pSelf:SetCursor(
				self.IsSpinning and
				"no" or
				"hand"
			)
		end

		pClose.DoClick = function()
			if self.IsSpinning then
				return
			end

			self:Close()
		end

		self.CloseButton = pClose
	end

	-- balance
	do
		local pBalance = vgui.Create("EditablePanel", pTop)
		pBalance:SetWide(BATTLEPASS.ScreenScale(150))

		pBalance:Dock(RIGHT)
		pBalance:DockMargin(0, 0, iCommonScaled / 2, 0)

		pBalance.Paint = function(pSelf, iWide, iTall)
			surface.SetDrawColor(cBalanceBackground)
			surface.DrawRect(0, 0, iWide, iTall)

			draw.SimpleText(
				string.format("%s RUB", string.Comma(LocalPlayer():IGSFunds(), " ")),
				"BATTLEPASS_Card_Description",
				iCommonScaled / 2,
				iTall / 2,
				cButtonBase,
				TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER
			)
		end

		local pDeposit = vgui.Create("mCases_Deposit", pBalance)
		pDeposit:SetWide(iCommonScaled)
		pDeposit:Dock(RIGHT)

		self.BalancePanel = pBalance
	end

	self.TopPanel = pTop
end

local function freeCaseStatus()
	local pl = LocalPlayer()
	local status = pl.MCasesFreeStatus or -3
	if status > 0 then return math.max(1, math.ceil(status - (RealTime() - pl.MCasesFreeStamp))) end
	return status
end

local function setCasePrice(button, price, isDonate)
	local paidText = string.format(isDonate and "%s RUB" or "%s", string.Comma(price, " "))
	button.Think = function(self)
		local isFree = freeCaseStatus() == 0
		if self.IsFreePrice == isFree then return end
		self.IsFreePrice = isFree
		self:SetText(isFree and "БЕСПЛАТНО" or paidText)
	end
	button:Think()
end

function PANEL:InitFeedPanel()
	local pFeed = vgui.Create("EditablePanel", self)
	pFeed:SetTall(iFeedTall)
	pFeed:Dock(TOP)
	pFeed:DockMargin(iCommonScaled / 2, iCommonScaled, iCommonScaled / 2, 0)
	pFeed:DockPadding(iCommonScaled / 4, iCommonScaled / 4, iCommonScaled / 4, iCommonScaled / 4)

	-- category
	do
		local pCategory = vgui.Create("mCases_Category", pFeed)
		pCategory:SetText("КЕЙСЫ")
		pCategory:SetWide(iCategoryWide)
		pCategory:Dock(LEFT)
		pCategory:SetBlocked(true)

		pCategory.DoClick = function(pSelf)
			if self.IsSpinning then
				return
			end

			if self.CasePanel:IsVisible() then
				self:CloseCase()
			end
		end

		pFeed.CategoryButton = pCategory
	end

	-- category label
	do
		local pLabel = vgui.Create("mCases_Label", pFeed)
		pLabel:SetText("-75%")
		pLabel.Parent = pFeed.CategoryButton

		pFeed.CategoryTooltipPanel = pLabel
	end
	
	-- free case
	if LocalPlayer():GetLevel() >= 40 then 
		local panel = vgui.Create("DPanel", pFeed)
		panel:Dock(FILL)
		panel.Paint = function(self, w, h)
			--surface.SetDrawColor(30, 30, 30, 70)
			--surface.DrawRect(0, 0, w, h)
			
			draw.SimpleText("При 40 уровне можно крутить бесплатно", "mCases_Title", BATTLEPASS.ScreenScale(40), BATTLEPASS.ScreenScale(1), color_white, TEXT_ALIGN_LEFT)
			draw.SimpleText("1 прокрутка после 5 часов подряд на сервере", "BATTLEPASS_HUD_Quest", BATTLEPASS.ScreenScale(40), BATTLEPASS.ScreenScale(45), color_white, TEXT_ALIGN_LEFT)
			local status = freeCaseStatus()
			if status == 0 then
				draw.SimpleText("Бесплатный кейс доступен!", "BATTLEPASS_HUD_Quest", BATTLEPASS.ScreenScale(40), BATTLEPASS.ScreenScale(62), Color(100,255,100), TEXT_ALIGN_LEFT)
			elseif status > 0 then
				draw.SimpleText("Бесплатный кейс будет доступен через "..math.ceil(status/60).." мин", "BATTLEPASS_HUD_Quest", BATTLEPASS.ScreenScale(40), BATTLEPASS.ScreenScale(62), Color(255,100,100), TEXT_ALIGN_LEFT)
			elseif status == -1 then
				draw.SimpleText("Бесплатная прокрутка уже использована", "BATTLEPASS_HUD_Quest", BATTLEPASS.ScreenScale(40), BATTLEPASS.ScreenScale(62), color_white, TEXT_ALIGN_LEFT)
			end
			draw.SimpleText("После выхода или рестарта отсчёт начинается заново.", "BATTLEPASS_HUD_Quest", BATTLEPASS.ScreenScale(40), BATTLEPASS.ScreenScale(80), color_white, TEXT_ALIGN_LEFT)
		end
	end

	-- feed
	do
		local pScroller = vgui.Create("DHorizontalScroller", pFeed)
		pScroller:Dock(FILL)
		pScroller:DockMargin(iCommonDock, 0, 0, 0)

		pScroller.OnMouseWheeled = nil

		pScroller.btnLeft.Paint = nil
		pScroller.btnLeft:SetMouseInputEnabled(false)

		pScroller.btnRight.Paint = nil
		pScroller.btnRight:SetMouseInputEnabled(false)

		pFeed.ScrollPanel = pScroller
	end

	self.FeedPanel = pFeed
end

function PANEL:InitFillPanel()
	local pFill = vgui.Create("EditablePanel", self)
	pFill:Dock(FILL)
	pFill:DockMargin(iCommonScaled / 2, iCommonScaled / 2, iCommonScaled / 2, iCommonScaled / 2)
	pFill:DockPadding(iCommonScaled / 4, iCommonScaled / 4, iCommonScaled / 4, iCommonScaled / 4)

	self.FillPanel = pFill
end

function PANEL:InitHomePanel()
	local pHome = vgui.Create("EditablePanel", self.FillPanel)
	pHome:Dock(FILL)

	local pScroll, pGrid

	-- scroll
	do
		pScroll = vgui.Create("DScrollPanel", pHome)
		pScroll:Dock(FILL)
		pScroll.VBar:SetSize(0, 0)

		pHome.ScrollPanel = pScroll
	end

	-- grid
	do
		pGrid = vgui.Create("DIconLayout", pScroll)
		pGrid:Dock(FILL)
		pGrid:SetSpaceX(iCommonScaled / 2)
		pGrid:SetSpaceY(iCommonScaled / 2)

		pHome.GridPanel = pGrid
	end

	self.HomePanel = pHome
end

function PANEL:InitCasePanel()
	local pCase = vgui.Create("EditablePanel", self.FillPanel)
	pCase:SetVisible(false)
	pCase:Dock(FILL)

	-- card
	do
		local pCard
		local iCardTall = self:GetTall() - iCommonScaled - iFeedTall - (iCommonScaled * 3)

		do
			pCard = vgui.Create("EditablePanel", pCase)
			pCard:SetTall((iCardTall / 2) + iCommonScaled)
			pCard:Dock(TOP)

			pCard.Paint = function(pSelf, iWide, iTall)
				local mIcon = pSelf.Icon
				if mIcon then
					surface.SetDrawColor(color_white)
					surface.SetMaterial(mIcon)
					surface.DrawTexturedRect(
						(pSelf:GetWide() / 2) - iTall,
						(iTall / 2) - (iTall / 2),
						iTall,
						iTall
					)
				end

				local bIsPremium = pSelf.Premium
				if bIsPremium then
					draw.SimpleText(
						"P R E M I U M   C A S E",
						"BATTLEPASS_HUD_Quest",
						(iWide / 2) + (iTall / 2),
						(iTall / 2) - (iCommonDock * 3.5),
						ColorAlpha(cButtonBase, 50),
						TEXT_ALIGN_CENTER,
						TEXT_ALIGN_CENTER
					)
				end

				local sName = pSelf.Name
				if sName then
					draw.SimpleText(
						sName,
						"mCases_Title",
						(iWide / 2) + (iTall / 2),
						(iTall / 2) - (iCommonDock * (
							bIsPremium and
								1.5 or
								2.5
						)),
						cButtonBase,
						TEXT_ALIGN_CENTER,
						TEXT_ALIGN_CENTER
					)
				end
			end

			pCase.CardPanel = pCard
		end

		do
			pSpinner = vgui.Create("DHorizontalScroller", pCard)
			pSpinner:SetVisible(false)
			pSpinner:SetMouseInputEnabled(false)
			pSpinner:Dock(FILL)
			pSpinner:DockMargin(0, iCommonDock - (iSpinBorderTall / 2), 0, iCommonDock / 2)

			pSpinner.LastSpinSound = 0

			pSpinner.OnMouseWheeled = nil

			pSpinner.btnLeft.Paint = nil
			pSpinner.btnLeft:SetMouseInputEnabled(false)

			pSpinner.btnRight.Paint = nil
			pSpinner.btnRight:SetMouseInputEnabled(false)

			local cSideGradient = ColorAlpha(color_black, 220)

			pSpinner.PaintOver = function(pSelf, iWide, iTall)
				local iFakeTall = iTall - (iCommonDock * 2.5) + 1
				local iGradientWide = self:GetWide() / 2

				surface.SetDrawColor(cSideGradient)
				surface.SetMaterial(mGradientLeft)
				surface.DrawTexturedRect(0, 0, iGradientWide, iFakeTall)

				surface.SetDrawColor(cSideGradient)
				surface.SetMaterial(mGradientRight)
				surface.DrawTexturedRect(iWide - iGradientWide + 1, 0, iGradientWide, iFakeTall)
			end

			pSpinner.Think = function(pSelf)
				if not self.IsSpinning then
					return
				end

				local pTarget = pSelf.pnlCanvas:GetChildren()[100]
				local iTargetWide = pTarget:GetWide()
				local iSpinnerWide = pSelf:GetWide()

				local iX = pSelf.pnlCanvas:GetChildPosition(pTarget)
				iX = iX - (iSpinnerWide / 2)
				iX = iX + (iTargetWide / 2)

				pSelf.OffsetX = Lerp(FrameTime() * 0.55, pSelf.OffsetX, iX)
				pSelf:InvalidateLayout(true)

				if CurTime() > pSelf.LastSpinSound then
					surface.PlaySound("mcases/tick_case.mp3")

					pSelf.LastSpinSound = CurTime() + (
						((iX - pSelf.OffsetX) > (iTargetWide * 4)) and
							0.25 or
							0.75
					)
				end
			end

			pCase.SpinPanel = pSpinner
		end
	end

	self.CasePanel = pCase
end

function PANEL:Close()
	self:SetKeyboardInputEnabled(false)
	self:SetMouseInputEnabled(false)

	self:AlphaTo(0, 0.2, 0, function()
		self:Remove()
	end)
end

function PANEL:DonateToIngame(iPrice, bShort)
	if bShort then
		return rp.FormatMoney(iPrice)
	end

	local tSuffixes = {
		"",
		"K",
		"KK",
		"KKK",
		"KKKK"
	}

	local iSuffixIndex = 1

	while iPrice >= 1000 do
		iPrice = iPrice / 1000
		iSuffixIndex = iSuffixIndex + 1
	end

	if (iPrice % 1) ~= 0 then
		return string.format("%.1f %s",
			iPrice,
			tSuffixes[iSuffixIndex]
		)
	end

	return string.format("%d %s",
		iPrice,
		tSuffixes[iSuffixIndex]
	)
end

function PANEL:OpenCase(iCaseId)
	-- if true then return end 
	
	local pCategory = self.FeedPanel.CategoryButton
	pCategory:SetText("НАЗАД")
	pCategory:SetSelected(false)
	pCategory:SetBlocked(false)

	local pTooltip = self.FeedPanel.CategoryTooltipPanel
	pTooltip:AlphaTo(0, 0.05, 0, function()
		pTooltip:SetVisible(true)
	end)

	self.HomePanel:SetVisible(false)
	self.CasePanel:SetVisible(true)

	self:ShowCase(iCaseId)
end

function PANEL:CloseCase()
	local pCategory = self.FeedPanel.CategoryButton
	pCategory:SetText("КЕЙСЫ")
	pCategory:SetSelected(true)
	pCategory:SetBlocked(true)

	local pTooltip = self.FeedPanel.CategoryTooltipPanel
	pTooltip:SetVisible(true)
	pTooltip:AlphaTo(255, 0.05, 0)

	local pCasePanel = self.CasePanel
	pCasePanel:SetVisible(false)
	pCasePanel.ScrollPanel:Remove()

	self.HomePanel:SetVisible(true)
end

function PANEL:GetCaseByID(iCaseId)
	for _, tCaseData in ipairs(mCases.Cases.Stored) do
		if tCaseData:GetID() == iCaseId then
			return tCaseData
		end
	end

	return nil
end

function PANEL:GetCaseByName(sCaseName)
	for _, tCaseData in ipairs(mCases.Cases.Stored) do
		if tCaseData:GetName() == sCaseName then
			return tCaseData
		end
	end

	return nil
end

function PANEL:Spin(iSpinTime, sLootId)
	local tCaseData = self.CurrentCaseData
	if not tCaseData then
		return
	end

	self.IsSpinning = true

	local bFilledIcons = tCaseData:GetFilledIcons()

	local pCasePanel = self.CasePanel
	local pCategoryButton = self.FeedPanel.CategoryButton

	local pCardPanel = pCasePanel.CardPanel
	local pSpinPanel = pCasePanel.SpinPanel
	local pBuyButton = pCardPanel.BuyButton

	local fCardPaint = pCardPanel.Paint

	local iArrowSize = iCommonDock * 2

	pCardPanel.Paint = function(pSelf, iWide, iTall)
		local iFakeTall = iTall - (iCommonDock * 3)

		surface.SetDrawColor(cButtonBase)
		surface.DrawRect(0, iCommonDock - (iSpinBorderTall / 2), iWide, iSpinBorderTall)

		surface.SetDrawColor(cButtonBase)
		surface.DrawRect(0, iFakeTall - (iSpinBorderTall / 2), iWide, iSpinBorderTall)

		surface.SetDrawColor(color_white)
		surface.SetMaterial(mArrowDown)
		surface.DrawTexturedRect((iWide / 2) - (iArrowSize / 2), 0, iArrowSize, iArrowSize)

		surface.SetDrawColor(color_white)
		surface.SetMaterial(mArrowUp)
		surface.DrawTexturedRect((iWide / 2) - (iArrowSize / 2), iFakeTall - iCommonDock, iArrowSize, iArrowSize)
	end

	pBuyButton:SetVisible(false)

	pSpinPanel:SetVisible(true)
	pSpinPanel:Clear()

	pSpinPanel.OffsetX = 0
	pSpinPanel.TargetX = nil
	pSpinPanel:InvalidateLayout(true)

	pCategoryButton:SetBlocked(true)

	local tShuffled = {}

	do
		local tItems = table.Copy(tCaseData:GetItems())
		for sItemId in pairs(tItemsClaimed) do
			if tItems[sItemId] then
				tItems[sItemId] = nil
			end
		end

		local tKeys = table.GetKeys(tItems)

		for i = 1, 103 do
			local iIndex = ((i - 1) % #tKeys) + 1

			table.insert(
				tShuffled,
				math.random(#tShuffled + 1),
				tKeys[iIndex]
			)
		end

		tShuffled[100] = sLootId
	end

	local tItemsStored = mCases.Items.Stored
	local tRarityStored = mCases.Rarity.Stored

	local tItemCards = {}
	for iItemIndex, sItemId in ipairs(tShuffled) do
		local pItem = vgui.Create("EditablePanel", pSpinPanel)
		pItem:SetWide(iSpinItemWide)
		pItem:Dock(LEFT)

		tItemCards[iItemIndex] = pItem

		local tStored = tItemsStored[sItemId]

		local sName = tStored:GetName()

		local iRarity = tStored:GetRarity()
		local cRarity = tRarityStored[iRarity]:GetColor()

		local mIcon, pModel
		local sModel = tStored:GetModel()
		local sIcon = tStored:GetIcon()

		if sModel then
			pModel = vgui.Create("DModelPanel", pItem)
			pModel:Dock(FILL)
			pModel:DockMargin(0, 0, 0, iCommonDock * 3)
			pModel:SetModel(sModel)

			pModel:SetKeyboardInputEnabled(false)
			pModel:SetMouseInputEnabled(false)

			local vMin, vMax = pModel.Entity:GetRenderBounds()
			local iSize = math.abs(vMin.x) + math.abs(vMax.x)
			iSize = math.max(iSize, math.abs(vMin.y) + math.abs(vMax.y))
			iSize = math.max(iSize, math.abs(vMin.z) + math.abs(vMax.z))

			pModel:SetFOV(55)
			pModel:SetCamPos(Vector(iSize, iSize, iSize * 0.5))
			pModel:SetLookAt((vMin + vMax) * 0.5)

			pModel.LayoutEntity = function()
				return
			end
		elseif sIcon then
			mIcon = tMatCached.Items[sName]
		end

		pItem.Paint = function(pSelf, iWide, iTall)
			local iFakeTall = iTall - (iCommonDock * 3)

			surface.SetDrawColor(ColorAlpha(cRarity, 10))
			surface.DrawRect(0, 0, iWide, iFakeTall + (iCommonDock / 2))

			if bFilledIcons then
				goto drawIcon
			end

			surface.SetDrawColor(ColorAlpha(cRarity, 10))

			for i = -4, 4 do
				local iLineWide = BATTLEPASS.ScreenScale(i)

				-- top right
				surface.DrawLine(
					(iWide / 2) + (iCommonDock / 2) + iLineWide,
					0,
					iWide - (iCommonDock * 2) + iLineWide,
					(iFakeTall / 2) + (iCommonDock / 2)
				)

				-- top left
				surface.DrawLine(
					(iWide / 2) - (iCommonDock / 2) + iLineWide,
					0,
					(iCommonDock * 2) + iLineWide,
					(iFakeTall / 2) + (iCommonDock / 2)
				)

				-- bottom right
				surface.DrawLine(
					iWide - (iCommonDock * 2) + iLineWide,
					(iFakeTall / 2) + (iCommonDock / 2),
					(iWide / 2) + (iCommonDock / 2) + iLineWide,
					iFakeTall + (iCommonDock / 2)
				)

				-- bottom left
				surface.DrawLine(
					(iCommonDock * 2) + iLineWide,
					(iFakeTall / 2) + (iCommonDock / 2),
					(iWide / 2) - (iCommonDock / 2) + iLineWide,
					iFakeTall + (iCommonDock / 2)
				)
			end

			::drawIcon::
			if sIcon then
				local iIconSize = iFakeTall - (iCommonDock * 2)

				surface.SetDrawColor(color_white)
				surface.SetMaterial(mIcon)
				surface.DrawTexturedRect(
					(iWide / 2) - (iIconSize / 2),
					(iFakeTall / 2) - (iIconSize / 2),
					iIconSize,
					iIconSize
				)
			end
		end

		pSpinPanel:AddPanel(pItem)
	end

	timer.Simple(iSpinTime, function()
		if not IsValid(self) then
			return
		end

		pSpinPanel.LastSpinSound = CurTime() + 2
		surface.PlaySound("doors/handle_pushbar_open1.wav")
	end)

	timer.Simple(iSpinTime + 2, function()
		if not IsValid(self) then
			return
		end

		self.IsSpinning = false

		pCardPanel.Paint = fCardPaint
		pBuyButton:SetVisible(true)
		pSpinPanel:SetVisible(false)
		pCategoryButton:SetBlocked(false)

		self:CloseCase()
	end)
end

function PANEL:ShowCase(iCaseId)
	local tCaseData = self:GetCaseByID(iCaseId)
	if not tCaseData then
		return
	end

	self.CurrentCaseData = tCaseData

	local pCasePanel = self.CasePanel

	local pScrollPanel = vgui.Create("DScrollPanel", pCasePanel)
	pScrollPanel:Dock(FILL)
	pScrollPanel.VBar:SetSize(0, 0)

	pCasePanel.ScrollPanel = pScrollPanel

	local pGridPanel = vgui.Create("DIconLayout", pScrollPanel)
	pGridPanel:Dock(FILL)
	pGridPanel:SetSpaceY(iCommonScaled)

	-- fill case card
	do
		local pCard = pCasePanel.CardPanel

		local iPrice = tCaseData:GetPrice()
		local bIsDonate = tCaseData:GetDonate()
		local bIsPremium = tCaseData:GetPremium()
		local fCanAfford = tCaseData:GetDonate() and IGS.CanAfford or PLAYER.CanAfford
		local fCustomCheck = tCaseData:GetCustomCheck()

		pCard.Icon = WebMaterial(tCaseData:GetIcon(), "smooth noclamp")
		pCard.Name = tCaseData:GetName()
		pCard.Premium = bIsPremium

		local iTall = BATTLEPASS.ScreenScale(54)

		do
			local pBuy = pCard.BuyButton
			if IsValid(pBuy) then
				pBuy:Remove()
			end

			pBuy = vgui.Create("mCases_Button", pCard)
			pBuy:SetFont("mCases_Buy_Large")
			pBuy:SetText("ОТКРЫТЬ")
			pBuy:SetTooltipPanelOverride("mCases_Tooltip")

			pBuy:SetTall(iTall)
			pBuy:Dock(BOTTOM)
			pBuy:DockMargin(
				(self:GetWide() / 2) + iCommonDock,
				0,
				self:GetWide() / 4,
				(pCard:GetTall() / 2) - (iTall / 2) - (iCommonDock * (bIsPremium and 3 or 1.5))
			)

			pBuy:SetBaseColor(cButtonBase)
			pBuy:SetHoverColor(cButtonHover)
			pBuy:SetDownColor(cButtonDown)

			local sPrice = iPrice
			if not bIsDonate then
				sPrice = self:DonateToIngame(iPrice, true)
			end

			pBuy.DoClick = function(pSelf)
				if pSelf:GetBlocked() or self.IsSpinning then
					return
				end

				if util.NetworkStringToID("mCases_OpenCase") == 0 then return end

				if (pSelf.NextClick or 0) > CurTime() then
					return
				end
				pSelf.NextClick = CurTime() + 2

				net.Start("mCases_OpenCase")
					net.WriteUInt(iCaseId, 6)
					net.WriteBool(pSelf.RequestFree == true)
				net.SendToServer()
			end

			pBuy.Think = function(pSelf)
				local pActivator = LocalPlayer()

				local bFree = freeCaseStatus() == 0
				local bCanAfford = bFree or fCanAfford(pActivator, iPrice)
				local bCustomCheck, sOpenError = fCustomCheck(pActivator)

				if pSelf.RequestFree ~= bFree then
					pSelf.RequestFree = bFree
					pSelf:SetText(bFree and "БЕСПЛАТНО" or "ОТКРЫТЬ")
				end
				pSelf:SetBlocked(not bCanAfford or not bCustomCheck)

				if not bCustomCheck then
					pSelf:SetTooltip(sOpenError)
					return
				end

				if not bCanAfford then
					pSelf:SetTooltip("Пополните счёт")
					return
				end

				if bFree then
					pSelf:SetTooltip("Бесплатно")
					return
				end

				pSelf:SetTooltip(string.format(
					bIsDonate and
						"%s %s" or
						"%s",
					sPrice,
					"RUB"
				))
			end

			pCard.BuyButton = pBuy
		end
	end

	-- fill items
	do
		local tItems = tCaseData:GetItems()
		local bFilledIcons = tCaseData:GetFilledIcons()
		local tRarityStored = mCases.Rarity.Stored

		local iItemSize = BATTLEPASS.ScreenScale(144)

		pGridPanel:SetSpaceX(iCommonScaled * (
			bFilledIcons and
				1.49 or
				1.06
			)
		)

		local tItemsStoredCopy = table.Copy(mCases.Items.Stored)
		tItemsStoredCopy = table.ClearKeys(tItemsStoredCopy)

		table.sort(tItemsStoredCopy, function(tItemA, tItemB)
			if tItemA:GetRarity() == tItemB:GetRarity() then
				return tItemA:GetSortIndex() > tItemB:GetSortIndex()
			end

			return tItemA:GetRarity() > tItemB:GetRarity()
		end)

		for _, tItemData in pairs(tItemsStoredCopy) do
			local sItemId = tItemData:GetID()
			if not tItems[sItemId] then
				continue
			end

			local bIsClaimed = tItemsClaimed[sItemId] or false

			local sName = tItemData:GetName()
			local sDescription = tItemData:GetDescription()

			local iRarity = tItemData:GetRarity()
			local cRarity = tRarityStored[iRarity]:GetColor()

			local pItem = pGridPanel:Add("EditablePanel")

			pItem:SetWide(iItemSize * (
				bFilledIcons and
					1 or
					1.34
				)
			)

			pItem:SetTall(iItemSize + iCommonScaled - (
				bFilledIcons and
					0 or
					iCommonDock
				)
			)

			if sDescription then
				pItem:SetTooltipPanelOverride("mCases_Tooltip")
				pItem:SetTooltip(sDescription)
			end

			local mIcon, pModel
			local sModel = tItemData:GetModel()
			local sIcon = tItemData:GetIcon()

			if sModel then
				pModel = vgui.Create("DModelPanel", pItem)
				pModel:Dock(FILL)
				pModel:DockMargin(0, 0, 0, iCommonScaled)
				pModel:SetModel(sModel)

				pModel:SetKeyboardInputEnabled(false)
				pModel:SetMouseInputEnabled(false)

				local vMin, vMax = pModel.Entity:GetRenderBounds()
				local iSize = math.abs(vMin.x) + math.abs(vMax.x)
				iSize = math.max(iSize, math.abs(vMin.y) + math.abs(vMax.y))
				iSize = math.max(iSize, math.abs(vMin.z) + math.abs(vMax.z))

				pModel:SetFOV(55)
				pModel:SetCamPos(Vector(iSize, iSize, iSize * 0.5))
				pModel:SetLookAt((vMin + vMax) * 0.5)

				pModel.LayoutEntity = function()
					return
				end
			elseif sIcon then
				mIcon = tMatCached.Items[sName]
			end

			pItem.Paint = function(pSelf, iWide, iTall)
				local iFakeTall = iTall - iCommonScaled

				surface.SetDrawColor(ColorAlpha(cRarity, 30))
				surface.DrawRect(0, 0, iWide, iFakeTall)

				if bFilledIcons then
					goto drawIcon
				end

				surface.SetDrawColor(ColorAlpha(cRarity, 10))

				for i = -4, 4 do
					local iLineWide = BATTLEPASS.ScreenScale(i)

					-- top right
					surface.DrawLine(
						(iWide / 2) + (iCommonDock / 2) + iLineWide,
						0,
						iWide - (iCommonDock * 2) + iLineWide,
						iFakeTall / 2
					)

					-- top left
					surface.DrawLine(
						(iWide / 2) - (iCommonDock / 2) + iLineWide,
						0,
						(iCommonDock * 2) + iLineWide,
						iFakeTall / 2
					)

					-- bottom right
					surface.DrawLine(
						iWide - (iCommonDock * 2) + iLineWide,
						iFakeTall / 2,
						(iWide / 2) + (iCommonDock / 2) + iLineWide,
						iFakeTall
					)

					-- bottom left
					surface.DrawLine(
						(iCommonDock * 2) + iLineWide,
						iFakeTall / 2,
						(iWide / 2) - (iCommonDock / 2) + iLineWide,
						iFakeTall
					)
				end

				::drawIcon::
				if sIcon then
					surface.SetDrawColor(ColorAlpha(color_white, bIsClaimed and 40 or 255))
					surface.SetMaterial(mIcon)
					if bFilledIcons then
						surface.DrawTexturedRect(0, 0, iWide, iFakeTall)
					else
						local iSize = iFakeTall - iCommonScaled
						surface.DrawTexturedRect(
							(iWide / 2) - (iSize / 2),
							(iFakeTall / 2) - (iSize / 2),
							iSize,
							iSize
						)
					end
				end

				surface.SetDrawColor(cRarity)
				surface.DrawRect(iWide / 4, iFakeTall - 3, iWide / 2, 3)

				draw.SimpleText(
					sName,
					"mCases_Item",
					iWide / 2,
					iTall - (iCommonScaled / 2),
					cRarity,
					TEXT_ALIGN_CENTER,
					TEXT_ALIGN_CENTER
				)

				if not bIsClaimed then
					return
				end

				surface.SetDrawColor(color_white)
				surface.SetMaterial(mClaimed)
				surface.DrawTexturedRect(
					(iWide / 2) - (iCommonScaled / 2),
					(iFakeTall / 2) - (iCommonScaled / 2),
					iCommonScaled,
					iCommonScaled
				)
			end
		end
	end
end

function PANEL:FillPremium()
	local iCardTall = self:GetTall() - iCommonScaled - iFeedTall - (iCommonScaled * 3)

	local tCases = {}
	for _, tCaseData in ipairs(mCases.Cases.Stored) do
		if tCaseData:GetPremium() then
			tCases[#tCases + 1] = tCaseData
		end
	end

	for i, tCaseData in ipairs(tCases) do
		local sName = tCaseData:GetName()
		local mIcon = tMatCached.Cases[sName]

		local pCard = self.HomePanel.GridPanel:Add("DButton")
		pCard:SetText("")
		pCard:SetSize((self:GetWide() / 2) - iCommonScaled, iCardTall / 2)

		pCard.Paint = function(pSelf, iWide, iTall)
			local iSize = iTall - (iCommonDock / 2)

			if i == 1 then
				surface.SetDrawColor(ColorAlpha(color_white, 25))
				surface.SetMaterial(mLight)
				surface.DrawTexturedRect(-iCommonScaled, 0, iWide, iTall)
			end

			surface.SetDrawColor(cCaseCardGradient)
			surface.SetMaterial(mGradientLeft)
			surface.DrawTexturedRect(0, 0, iWide, iTall)

			surface.SetDrawColor(color_white)
			surface.SetMaterial(mIcon)
			surface.DrawTexturedRect(
				(pSelf:GetWide() / 2) - (iSize / 2) - (iWide / 4),
				iCommonDock / 2,
				iSize,
				iSize
			)

			local cTextColor, iContentAlpha
			if pSelf:IsDown() then
				cTextColor = cButtonDown
				iContentAlpha = 2
			elseif pSelf:IsHovered() then
				cTextColor = cButtonHover
				iContentAlpha = 10
			else
				cTextColor = cButtonBase
				iContentAlpha = 20
			end

			draw.SimpleText(
				"P R E M I U M   C A S E",
				"BATTLEPASS_HUD_Quest",
				(iWide / 2) + (iWide / 4),
				iCommonDock * 2.5,
				ColorAlpha(cTextColor, 50),
				TEXT_ALIGN_CENTER,
				TEXT_ALIGN_TOP
			)

			draw.SimpleText(
				sName,
				"BATTLEPASS_Card_Pass",
				(iWide / 2) + (iWide / 4),
				(iTall / 2) - (iCommonDock * 4),
				cTextColor,
				TEXT_ALIGN_CENTER,
				TEXT_ALIGN_TOP
			)

			draw.SimpleText(
				"С О Д Е Р Ж И М О Е",
				"BATTLEPASS_HUD_Quest",
				(iWide / 2) + (iWide / 4),
				iTall - (iCommonDock * 4),
				ColorAlpha(color_white, iContentAlpha),
				TEXT_ALIGN_CENTER,
				TEXT_ALIGN_TOP
			)
		end

		pCard.DoClick = function(pSelf)
			self:OpenCase(tCaseData:GetID())
		end

		do
			local bIsDonate = tCaseData:GetDonate()
			local iPrice = tCaseData:GetPrice()

			if not bIsDonate then
				iPrice = self:DonateToIngame(iPrice, true)
			end

			local iTall = BATTLEPASS.ScreenScale(64)

			local pBuy = vgui.Create("mCases_Button", pCard)
			pBuy:SetFont("mCases_Buy_Large")
			setCasePrice(pBuy, iPrice, bIsDonate)
			pBuy:SetMouseInputEnabled(false)

			pBuy:SetTall(iTall)
			pBuy:Dock(BOTTOM)
			pBuy:DockMargin(
				pCard:GetWide() / 2 + (iCommonDock * 2),
				0,
				iCommonDock * 2,
				(pCard:GetTall() / 2) - (iTall / 2) - iCommonDock
			)

			pBuy:SetBaseColor(cButtonBase)
			pBuy:SetHoverColor(cButtonHover)
			pBuy:SetDownColor(cButtonDown)

			pBuy.IsDown = function()
				return pCard:IsDown()
			end

			pBuy.IsHovered = function()
				return pCard:IsHovered()
			end
		end
	end
end

function PANEL:FillSimple()
	local iCardTall = self:GetTall() - iCommonScaled - iFeedTall - (iCommonScaled * 3)

	local tCases = {}
	for _, tCaseData in ipairs(mCases.Cases.Stored) do
		if not tCaseData:GetPremium() then
			tCases[#tCases + 1] = tCaseData
		end
	end

	if not mCases.StopDailyShuffle then
		table.Shuffle( tCases )
	end

	for _, tCaseData in ipairs(tCases) do
		local sName = tCaseData:GetName()
		local mIcon = tMatCached.Cases[sName]

		local pCard = self.HomePanel.GridPanel:Add("DButton")
		pCard:SetText("")
		pCard:SetSize(
			(self:GetWide() / 4) - iCommonScaled + BATTLEPASS.ScreenScale(7),
			iCardTall / 2
		)

		pCard.Paint = function(pSelf, iWide, iTall)
			local iSize = iTall - (iCommonDock * 3)

			surface.SetDrawColor(color_white)
			surface.SetMaterial(mIcon)
			surface.DrawTexturedRect(iCommonDock, iCommonDock, iSize, iSize)


			local cTextColor
			if pSelf:IsDown() then
				cTextColor = cButtonDown
			elseif pSelf:IsHovered() then
				cTextColor = cButtonHover
			else
				cTextColor = cButtonBase
			end

			draw.SimpleText(
				sName,
				"BATTLEPASS_Card_Level",
				iWide / 2,
				iCommonScaled / 2,
				cTextColor,
				TEXT_ALIGN_CENTER,
				TEXT_ALIGN_TOP
			)
		end

		pCard.DoClick = function(pSelf)
			self:OpenCase(tCaseData:GetID())
		end

		do
			local iDock = pCard:GetWide() / 5

			local bIsDonate = tCaseData:GetDonate()
			local iPrice = tCaseData:GetPrice()
			if not bIsDonate then
				iPrice = self:DonateToIngame(iPrice, true)
			end
			local pBuy = vgui.Create("mCases_Button", pCard)
			pBuy:SetFont("mCases_Buy")
			pBuy:SetMouseInputEnabled(false)

			setCasePrice(pBuy, iPrice, bIsDonate)

			pBuy:SetTall(BATTLEPASS.ScreenScale(45))
			pBuy:Dock(BOTTOM)
			pBuy:DockMargin(iDock, 0, iDock, 0)

			pBuy:SetBaseColor(cButtonBase)
			pBuy:SetHoverColor(cButtonHover)
			pBuy:SetDownColor(cButtonDown)

			pBuy.IsDown = function()
				return pCard:IsDown()
			end

			pBuy.IsHovered = function()
				return pCard:IsHovered()
			end
		end
	end
end

function PANEL:FillCases()
	self:FillPremium()
	self:FillSimple()
end

function PANEL:FillLastLoot()
	local pScrollPanel = self.FeedPanel.ScrollPanel
	pScrollPanel:Clear()

	timer.Simple(0, function()
		local tItemStored = mCases.Items.Stored
		local tRarirtyStored = mCases.Rarity.Stored

		for _, tLootData in SortedPairs(self.LastLoot, true) do
			local sLootId = tLootData.LootID
			local sLootCase = tLootData.LootCase

			local tStoredData = tItemStored[sLootId]
			local tCaseData = self:GetCaseByName(sLootCase)

			local bFilledIcon = tCaseData:GetFilledIcons()
			local sName = tStoredData:GetName()

			local iRarity = tStoredData:GetRarity()
			local cRarity = tRarirtyStored[iRarity]:GetColor()

			local pLootCard = vgui.Create("EditablePanel", pScrollPanel)
			pLootCard:SetWide(iFeedTall)
			pLootCard:Dock(LEFT)

			pLootCard.Think = function(pSelf)
				pSelf:SetWide(pScrollPanel:GetTall() * 1.16)
			end

			pLootCard:SetTooltipPanelOverride("mCases_Tooltip")

			pLootCard:SetTooltip(
				string.format(
					"%s из кейса %q",
						sName,
						sLootCase
					)
				)

			local mIcon, pModel
			local sModel = tStoredData:GetModel()
			local sIcon = tStoredData:GetIcon()

			if sModel then
				pModel = vgui.Create("DModelPanel", pLootCard)
				pModel:Dock(FILL)
				pModel:SetModel(sModel)

				pModel:SetKeyboardInputEnabled(false)
				pModel:SetMouseInputEnabled(false)

				local vMin, vMax = pModel.Entity:GetRenderBounds()
				local iSize = math.abs(vMin.x) + math.abs(vMax.x)
				iSize = math.max(iSize, math.abs(vMin.y) + math.abs(vMax.y))
				iSize = math.max(iSize, math.abs(vMin.z) + math.abs(vMax.z))

				pModel:SetFOV(55)
				pModel:SetCamPos(Vector(iSize, iSize, iSize * 0.5))
				pModel:SetLookAt((vMin + vMax) * 0.5)

				pModel.LayoutEntity = function()
					return
				end
			elseif sIcon then
				mIcon = tMatCached.Items[sName]
			end

			pLootCard.Paint = function(pSelf, iWide, iTall)
				surface.SetDrawColor(ColorAlpha(cRarity, 10))
				surface.DrawRect(0, 0, iWide, iTall)

				local iIconSize = iTall - (iCommonDock * 2)

				surface.SetDrawColor(ColorAlpha(cRarity, 10))

				if bFilledIcon then
					goto drawIcon
				end

				for i = -2, 2 do
					local iLineWide = BATTLEPASS.ScreenScale(i)

					-- top right
					surface.DrawLine(
						(iWide / 2) + iHistoryLootDock + iLineWide,
						0,
						iWide - iHistoryLootDock + iLineWide,
						iTall / 2
					)

					-- top left
					surface.DrawLine(
						(iWide / 2) - iHistoryLootDock + iLineWide,
						0,
						iHistoryLootDock + iLineWide,
						iTall / 2
					)

					-- bottom right
					surface.DrawLine(
						iWide - iHistoryLootDock + iLineWide,
						iTall / 2,
						(iWide / 2) + iHistoryLootDock + iLineWide,
						iTall
					)

					-- bottom left
					surface.DrawLine(
						iHistoryLootDock + iLineWide,
						iTall / 2,
						(iWide / 2) - iHistoryLootDock + iLineWide,
						iTall
					)
				end

				::drawIcon::
				if sIcon then
					surface.SetDrawColor(color_white)
					surface.SetMaterial(mIcon)

					if bFilledIcon then
						surface.DrawTexturedRect(0, 0, iWide, iTall)
					else
						surface.DrawTexturedRect(
							(iWide / 2) - (iIconSize / 2),
							(iTall / 2) - (iIconSize / 2),
							iIconSize,
							iIconSize
						)
					end
				end

				surface.SetDrawColor(cRarity)
				surface.DrawRect(iWide / 4, iTall - 3, iWide / 2, 3)
			end

			pScrollPanel:AddPanel(pLootCard)
		end

		pScrollPanel:InvalidateLayout()
	end)
end

function PANEL:Paint(iWide, iTall)
	surface.SetDrawColor(cFrameBackground)
	surface.DrawRect(
		0,
		iCommonScaled + (iCommonScaled / 2),
		iWide,
		iTall - iCommonScaled - (iCommonScaled / 2)
	)
end

function PANEL:PaintOver(iWide, iTall)
	local iX, iY = self:GetX(), self:GetY()

	render.SetScissorRect(iX, iY + (iCommonScaled * 2) + iFeedTall, iX + iWide, iY + iTall, true)
		surface.SetDrawColor(ColorAlpha(color_white, 45))
		surface.SetMaterial(mPattern)
		surface.DrawTexturedRect(0, iCommonScaled * 2, iWide, iTall - iCommonScaled)
	render.SetScissorRect(0, 0, 0, 0, false)
end

vgui.Register("mCases_Frame", PANEL, "EditablePanel")


