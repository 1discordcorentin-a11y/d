-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/polls/cl_polls.lua
local function Menu(poll)
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(math.Clamp(ScrW() * .4, 800, ScrW()), math.Clamp(ScrH() * .7, 500, ScrH()))
	fr:SetTitle("Poll | " .. poll.question)
	fr:Center()

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, 30)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - 80)

	local selected

	local submit = vgui.Create("DButton", fr)
	submit:SetText("Submit")
	submit:SetPos(0, fr:GetTall() - 50)
	submit:SetSize(fr:GetWide(), 50)
	submit.DoClick = function()
		net.Start("Polls.Vote")
			net.WriteUInt(poll.id, 6)
			net.WriteUInt(selected, 6)
		net.SendToServer()
		
		fr:Close()
	end

	for k, v in pairs(poll.options) do
		local btn = vgui.Create("DPanel", scroll)
		btn:SetText("")

		local word_wrap = DankUI.WordWrap("dank_ui.20", v, scroll:GetWide() - 30)
		local lbl = DankUI.CreateLabel(btn, k .. ") " ..table.concat(word_wrap, "\n"), "dank_ui.20") 
		lbl:SetPos(10, 10)

		btn:SetTall(lbl.y + lbl:GetTall() - 10)

		btn:SetCursor("hand")
		btn.OnMousePressed = function()

			if btn.selected then
				btn.selected = nil
				selected = nil
			else
				if selected then return end
				btn.selected = true
				selected = k
			end
		end
		btn.Paint = function(s, w, h)
			draw.RoundedBox(0, 0, 0, w, h, DankUI.Panel)
			if btn.selected then
				draw.RoundedBox(0, 0, 0, w, h, Color(0, 50, 0, 50))
			end
			surface.SetDrawColor(DankUI.Outline)
			surface.DrawOutlinedRect(0, 0, w, h)
			-- draw.SimpleTextOutlined(k .. ") " .. v, "dank_ui.20", w / 2, h / 2, DankUI.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, DankUI.Outline)
		end
		scroll:AddItem(btn)
	end
end

net.Receive("Polls.Menu", function()
	for k, v in pairs(net.ReadTable()) do
		Menu(v)
	end
end)

local function CreatePoll()
	local fr = vgui.Create("dank_ui.frame")
	fr:SetSize(ScrW() *.4, ScrH() * .7)
	fr:Center()
	
	local question_entry = vgui.Create("DTextEntry", fr)
	question_entry:SetPlaceholderText("Question")
	question_entry:SetSize(fr:GetWide(), 30)
	question_entry:SetPos(0, 30)

	local scroll = vgui.Create("dank_ui.scroll", fr)
	scroll:SetPos(0, question_entry:GetTall() + question_entry.y)
	scroll:SetSize(fr:GetWide(), fr:GetTall() - question_entry:GetTall() - 130)

	local options_entries = {}

	local add_option = vgui.Create("DButton", fr)
	add_option:SetText("Add Option")
	add_option:SetPos(0, fr:GetTall() - 100)
	add_option:SetSize(fr:GetWide(), 50)
	add_option.DoClick = function()
		local option_entry = vgui.Create("DTextEntry", scroll)
		option_entry:SetSize(scroll:GetWide(), 30)
		option_entry:SetPlaceholderText("Option " .. (#scroll:GetCanvas():GetChildren() + 1))
		table.insert(options_entries, option_entry)
		scroll:AddItem(option_entry)
	end

	local submit = vgui.Create("DButton", fr)
	submit:SetText("Submit")
	submit:SetPos(0, fr:GetTall() - 50)
	submit:SetSize(fr:GetWide(), 50)
	submit.DoClick = function()
		local question = question_entry:GetValue()
		local options= {}
		for k, v in pairs(options_entries) do
			if v:GetValue() != "" then
				table.insert(options, v:GetValue())
			end
		end

		net.Start("Polls.Create")
			net.WriteString(question)
			net.WriteTable(options)
		net.SendToServer()

		fr:Close()
	end
end

net.Receive("Polls.CreateMenu", CreatePoll)

