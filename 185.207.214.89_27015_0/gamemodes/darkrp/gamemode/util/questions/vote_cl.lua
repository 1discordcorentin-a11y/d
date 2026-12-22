-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/util/questions/vote_cl.lua
local VoteVGUI = {}
local QuestionVGUI = {}
local LetterWritePanel

rp.Votings = rp.Votings or {}

local function LayoutVotePanels()
	local y = ScrH() - 10
	for _, panels in ipairs({VoteVGUI, QuestionVGUI}) do
		for _, panel in SortedPairs(panels) do
			y = y - panel:GetTall()
			panel:SetPos(ScrW() / 2 - panel:GetWide() / 2, y)
			y = y - 5
		end
	end
end

hook.Add("OnScreenSizeChanged", "rp.VotePanelsLayout", LayoutVotePanels)

local function MsgDoVote(msg)
	if LocalPlayer():IsBanned() then return end
	local question = msg:ReadString()
	local voteid = msg:ReadShort()
	local timeleft = msg:ReadFloat()
	local steamid = msg:ReadString()

	if timeleft == 0 then
		timeleft = 100
	end

	local OldTime = CurTime()
	if not IsValid(LocalPlayer()) then return end -- Sent right before player initialisation
	LocalPlayer():EmitSound("Town.d1_town_02_elevbell1", 100, 100)
	local panel = ui.Create("ui_frame")
	panel:SetTitle("Vote")
	panel:SetSize(180, 140)
	panel:SetSizable(false)
	panel:SetDraggable(false)
	panel:ShowCloseButton(false)

	function panel:Close()
		VoteVGUI[voteid .. "vote"] = nil

		self:Remove()
		LayoutVotePanels()
	end

	function panel:Think()
		self:SetTitle("Время: " .. tostring(math.Clamp(math.ceil(timeleft - (CurTime() - OldTime)), 0, 9999)))

		if timeleft - (CurTime() - OldTime) <= 0 then
			panel:Close()
		end
	end

	panel:SetKeyboardInputEnabled(false)
	panel:SetMouseInputEnabled(true)
	panel:SetVisible(true)

	for i = 20, utf8.len(question), 22 do
		if not string.find(string.sub(question, i - 20, i), "\n", 1, true) then
			question = string.sub(question, 1, i) .. "\n" .. string.sub(question, i + 1, string.len(question))
		end
	end

	local label = ui.Create("DLabel", panel)
	label:SetPos(5, 35)
	label:SetText(question)
	label:SetFont('ui.18')
	label:SizeToContents()
	local nextHeight = label:GetTall() > 78 and label:GetTall() - 78 or 0 -- make panel taller for divider and buttons
	panel:SetTall(panel:GetTall() + nextHeight)
	local ybutton = ui.Create("DButton")
	ybutton:SetParent(panel)
	ybutton:SetPos(5, panel:GetTall() - 30)
	ybutton:SetSize(panel:GetWide() / 2 - 7.5, 25)
	ybutton:SetText("Да")

	ybutton.DoClick = function()
		LocalPlayer():ConCommand("vote " .. voteid .. " yea\n")
		panel:Close()
	end

	local nbutton = ui.Create("DButton")
	nbutton:SetParent(panel)
	nbutton:SetPos(panel:GetWide() / 2 + 2.5, panel:GetTall() - 30)
	nbutton:SetSize(panel:GetWide() / 2 - 7.5, 25)
	nbutton:SetText("Нет")

	nbutton.DoClick = function()
		LocalPlayer():ConCommand("vote " .. voteid .. " nay\n")
		panel:Close()
	end

	if LocalPlayer():IsRoot() then
		local nbutton = ui.Create("DButton", panel)
		nbutton:SetSize(panel:GetWide() / 2 - 15, 28)
		nbutton:SetPos(panel:GetWide() - nbutton:GetWide(), 0)
		nbutton:SetText("Отмена")

		nbutton.DoClick = function()
			RunConsoleCommand('ba', 'denyvote', steamid)
			panel:Close()
		end

		nbutton.Paint = function(self, w, h)
			draw.RoundedBox(5, 0, 0, w, h, (self.Hovered and ui.col.CloseHovered or ui.col.CloseBackground))
		end

		nbutton:SetTextColor(ui.col.Close)
	end

	VoteVGUI[voteid .. "vote"] = panel
	LayoutVotePanels()
end

usermessage.Hook("DoVote", MsgDoVote)

local function KillVoteVGUI(msg)
	local id = msg:ReadShort()

	if VoteVGUI[id .. "vote"] and VoteVGUI[id .. "vote"]:IsValid() then
		VoteVGUI[id .. "vote"]:Close()
	end
end

usermessage.Hook("KillVoteVGUI", KillVoteVGUI)

net("DoQuestion", function()
	local question = net.ReadString()
	local quesid = net.ReadString()
	local timeleft = net.ReadFloat()

	if timeleft == 0 then
		timeleft = 100
	end

	local OldTime = CurTime()
	LocalPlayer():EmitSound("Town.d1_town_02_elevbell1", 100, 100)
	local panel = ui.Create("ui_frame")
	panel:SetSize(340, 140)
	panel:SetSizable(false)
	panel:SetDraggable(false)
	panel:SetScreenLock(true)
	panel:SetKeyboardInputEnabled(false)
	panel:SetMouseInputEnabled(true)
	panel:SetVisible(true)
	panel:ShowCloseButton(false)

	rp.Votings[panel] = true

	function panel:Close()
		rp.Votings[panel] = nil

		QuestionVGUI[quesid .. "ques"] = nil

		self:Remove()
		LayoutVotePanels()
	end
	local q = ui.col.SUP:Copy()
	q.a = 25
	function panel:Think()
		self:SetTitle("Время: " .. tostring(math.Clamp(math.ceil(timeleft - (CurTime() - OldTime)), 0, 9999)))

		if timeleft - (CurTime() - OldTime) <= 0 then
			panel:Close()
		end
	end


	local label = ui.Create("DLabel")
	label:SetParent(panel)
	label:SetPos(5, 35)
	label:SetText(question)
	label:SetFont('ui.18')
	label:SetSize(panel:GetWide() - 10, panel:GetTall() - 70)
	label:SetContentAlignment(7)
	label:SetWrap(true)

	local ybutton = ui.Create("DButton")
	ybutton:SetParent(panel)
	ybutton:SetPos(5, panel:GetTall() - 30)
	ybutton:SetSize(panel:GetWide() / 2 - 7.5, 25)
	ybutton:SetText("Да(F7)")
	ybutton:SetVisible(true)

	ybutton.DoClick = function()
		LocalPlayer():ConCommand("ans " .. quesid .. " 1\n")
		panel:Close()
	end
	ybutton.Think = function()
		if input.IsKeyDown(KEY_F7) then
		LocalPlayer():ConCommand("ans " .. quesid .. " 1\n")
		panel:Close()
		end
	end
	local nbutton = ui.Create("DButton")
	nbutton:SetParent(panel)
	nbutton:SetPos(panel:GetWide() / 2 + 2.5, panel:GetTall() - 30)
	nbutton:SetSize(panel:GetWide() / 2 - 7.5, 25)
	nbutton:SetText("Нет(F8)")
	nbutton:SetVisible(true)

	nbutton.DoClick = function()
		LocalPlayer():ConCommand("ans " .. quesid .. " 2\n")
		panel:Close()
	end
	nbutton.Think = function()
		if input.IsKeyDown(KEY_F8) then
		LocalPlayer():ConCommand("ans " .. quesid .. " 2\n")
		panel:Close()
		end
	end
	QuestionVGUI[quesid .. "ques"] = panel
	LayoutVotePanels()
end)

net("KillQuestionVGUI", function()
	local id = net.ReadString()

	if QuestionVGUI[id .. "ques"] and QuestionVGUI[id .. "ques"]:IsValid() then
		QuestionVGUI[id .. "ques"]:Close()
	end
end)

local function DoVoteAnswerQuestion(ply, cmd, args)
	if not args[1] then return end
	local vote = 0

	if tonumber(args[1]) == 1 or string.lower(args[1]) == "yes" or string.lower(args[1]) == "true" then
		vote = 1
	end

	for k, v in pairs(VoteVGUI) do
		if Valiui_panel(v) then
			local ID = string.sub(k, 1, -5)
			VoteVGUI[k]:Close()
			RunConsoleCommand("vote", ID, vote)

			return
		end
	end

	for k, v in pairs(QuestionVGUI) do
		if Valiui_panel(v) then
			local ID = string.sub(k, 1, -5)
			QuestionVGUI[k]:Close()
			RunConsoleCommand("ans", ID, vote)

			return
		end
	end
end

concommand.Add("rp_vote", DoVoteAnswerQuestion)

