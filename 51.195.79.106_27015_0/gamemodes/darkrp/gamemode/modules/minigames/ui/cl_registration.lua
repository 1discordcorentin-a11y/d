-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/ui/cl_registration.lua
local PANEL = {}

function PANEL:Init()
	self:SetZPos(-100)
	self.nextStateRequest = 0

	self.title = self:Add("DLabel")
	self.title:SetFont("DermaNotLarge")
	self.title:SetText("")
	self.title:Dock(TOP)
	self.title:DockMargin(0, 0, 0, MediumMargin)

	self.description = self:Add("NxLabel")
	self.description:SetText("")
	self.description:Dock(TOP)
	self.description:DockMargin(0, 0, 0, MediumMargin)

	self.playerCount = self:Add("NxLabel")
	self.playerCount:SetText("")
	self.playerCount:Dock(TOP)
	self.playerCount:DockMargin(0, 0, 0, MediumMargin)

	local buttons = self:Add("EditablePanel")
	buttons:Dock(TOP)
	buttons:SetTall(yscale(32))

	self.actionButton = buttons:Add("NxButton")
	self.actionButton:Dock(LEFT)
	self.actionButton.DoClick = function()
		self:Request(self.snapshot and self.snapshot.joined and 2 or 1)
	end
	self:Refresh()
end

function PANEL:Refresh()
	local state = DarkRP.Minigames.registration
	self.snapshot = state
	self.pending = false
	local available = state and state.id > 0 and RealTime() - state.receivedAt < 3
	self.actionButton:SetEnabled(available or false)
	local actionPhrase = "match_widget_join"
	if available and state.joined then actionPhrase = state.running and "match_admin_leave" or "cancel" end

	self.actionButton:SetText(DarkRP.getPhrase(actionPhrase))
	self.actionButton:AutoSize()

	if available then
		local name = DarkRP.getPhrase("match_scenario_" .. state.scenario) or state.scenario
		self.title:SetText(DarkRP.getPhrase("match_widget_title", name))
		self.description:SetText(DarkRP.getPhrase("match_description_" .. state.scenario)
			or DarkRP.getPhrase("match_description_default"))
		self.playerCount:SetText(state.limit > 0
			and DarkRP.getPhrase("match_widget_players", state.count, state.limit)
			or DarkRP.getPhrase("match_widget_players_unlimited", state.count))
		self.title:SizeToContents()
		self.description:SizeToContents()
		self.playerCount:SizeToContents()
	end

	self:InvalidateLayout(true)
	self:SizeToChildren(false, true)
end

function PANEL:Request(action)
	local state = DarkRP.Minigames.registration
	if action ~= 0 then
		if self.pending or not state or state ~= self.snapshot or state.id == 0 or RealTime() - state.receivedAt >= 3 then return end
		if action == 1 and (state.joined or state.running) then return end
		if action == 2 and not state.joined then return end

		self.pending = true
		self.actionButton:SetEnabled(false)
	end

	net.Start("DarkRP.Minigames.Registration")
	net.WriteUInt(action, 2)
	net.WriteUInt(state and state.id or 0, 32)
	net.SendToServer()
	self.nextStateRequest = RealTime() + 1
end

function PANEL:ShouldBeVisible()
	if not IsValid(cmenuspawnedframe) or not cmenuspawnedframe:IsVisible() then return false end

	if RealTime() >= self.nextStateRequest then self:Request(0) end
	if self.snapshot ~= DarkRP.Minigames.registration then self:Refresh() end

	local state = DarkRP.Minigames.registration
	return state ~= nil and state.id > 0 and RealTime() - state.receivedAt < 3
end

derma.DefineControl("NxCWidget_Match", "", PANEL, "EditablePanel")

net.Receive("DarkRP.Minigames.Registration", function()
	DarkRP.Minigames.registration = {
		scenario = net.ReadString(),
		id = net.ReadUInt(32),
		joined = net.ReadBool(),
		count = net.ReadUInt(16),
		limit = net.ReadUInt(16),
		running = net.ReadBool(),
		receivedAt = RealTime(),
	}
end)

