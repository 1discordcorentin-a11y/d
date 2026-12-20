-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/vgui/entry.lua
local PANEL = {}

function PANEL:Init()
	self.startTime = SysTime()
	self.btnMaxim:SetVisible(false)
	self.btnMinim:SetVisible(false)
	self.Question = vgui.Create("DLabel", self)
	self.Question:SetFont("dank_ui.small")
	self.Entry = vgui.Create("DTextEntry", self)
	self.Entry:SetUpdateOnType(true)
	self.Yes = vgui.Create("DButton", self)
	self.Yes.DoClick = function()
		local value = (self.InputValue and self.InputValue) or self.Entry:GetValue()
		if value == "" then return end
		self:OnYes(value)	
		if !self.ManageClose then
			self:Close()
		end
	end
	self.Yes:SetText("Confirm")
	self:SetSkin("material_dark")
	self:MakePopup()
	self:Center()
	self:SetTitle("")
end

function PANEL:PlayerAutoComplete(players)
	self.Entry.OnValueChange = function()
		if self.JustClicked then
			self.JustClicked = false
			return
		end
		local text = self.Entry:GetText()
		self.InputValue = text
		local plys = Cloud.FindPlayers(text, nil, players or player.GetAll()) or {}
		self.Entry:RequestFocus()
		if #plys == 0 then return end

		local x, y = self:LocalToScreen(0, self:GetTall())
		if IsValid(self.suggestions) then
			self.suggestions:Remove()
		end
		self.suggestions = vgui.Create("dank_ui.scroll")
		self.suggestions:SetSize(self:GetWide(), 200)
		self.suggestions:SetPos(x, y)
		for k, v in pairs(plys) do
			if v == LocalPlayer() then return end
			local btn = vgui.Create("DButton", self.suggestions)
			btn:SetSkin("material_dark")
			btn:SetText(v:Nick())
			btn.DoClick = function()
				self.suggestions:Remove()
				self.InputValue = v
				self.JustClicked = true
				self.Entry:SetText(v:Nick())
				self.Entry:SetCaretPos(v:Nick():len())
				self.Entry:RequestFocus()
			end
			self.suggestions:AddItem(btn)
		end
	end
end

function PANEL:SetNumeric(bool)
	self.Entry:SetNumeric(bool)
end

function PANEL:SetManageClose(bool)
	self.ManageClose = bool
end

function PANEL:Close()
	self:AlphaTo(0, 0.25, 0, function()
		if IsValid(self.suggestions) then
			self.suggestions:Remove()
		end
		self:OnClose()
		self:Remove()
	end)
end

function PANEL:OnYes()
	-- overwrite
end

function PANEL:SetQuestion(question)
	self._question = question
	self.Question:SetText(question)
	self:InvalidateLayout(true)
end

function PANEL:PerformLayout()
	local pad = 10
	local titleBarH = 24
	local btnW = 90
	local gap = 8
	local fieldH = 28
	local labelW = 150
	local panelW = math.max(400, labelW + gap + 120 + gap + btnW + pad * 2)

	local question = self._question or self.Question:GetText() or ""
	local wrap = DankUI.WordWrap("dank_ui.small", question, labelW)
	self.Question:SetText(table.concat(wrap, "\n"))
	self.Question:SetFont("dank_ui.small")
	self.Question:SetWide(labelW)
	self.Question:SizeToContents()

	local rowH = math.max(fieldH, self.Question:GetTall())
	local rowY = titleBarH + pad

	self.Question:SetPos(pad, rowY + (rowH - self.Question:GetTall()) / 2)

	local entryX = pad + labelW + gap
	local entryW = panelW - entryX - gap - btnW - pad
	self.Entry:SetSize(math.max(80, entryW), fieldH)
	self.Entry:SetPos(entryX, rowY + (rowH - fieldH) / 2)

	self.Yes:SetSize(btnW, fieldH)
	self.Yes:SetPos(panelW - pad - btnW, rowY + (rowH - fieldH) / 2)

	self:SetSize(panelW, rowY + rowH + pad)
	self.btnClose:SetPos(self:GetWide() - 30, 0)
	self.btnClose:SetSize(30, 30)
end
vgui.Register("dank_ui.entry", PANEL, "DFrame")
