-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/core/modules/livechat.lua
if CLIENT then

local function on(bg)
    local richtext_orig = echat:GetRichtext()
    local bottom_panel = echat:GetBottomPanel()
    if not IsValid(richtext_orig) or not IsValid(bottom_panel) then return end

    local messages = {}

    local chatbox = echat:GetChatbox()
    local px, py, pw, ph = chatbox:GetDockPadding()
    local rich_mar_x, _, _, _ = richtext_orig:GetDockMargin()

    local base_panel = chatbox:Add("DPanel")

    base_panel:SetSize(chatbox:GetWide()-px-pw, chatbox:GetTall())
    base_panel:SetX(px + rich_mar_x)
    base_panel:SetMouseInputEnabled(false)
    base_panel:NoClipping(true)
    base_panel.Paint = nil

	local function messageWidth()
		local width = richtext_orig:GetWide()
		if width > 32 then return width end
		-- Un message réseau peut arriver avant la première mise en page de Derma.
		return math.max(32, base_panel:GetWide() - rich_mar_x)
	end

	local queued
    local function UpdatePositions()
		queued = false
        if not IsValid(base_panel) or not IsValid(bottom_panel) then return end
        local totaly = base_panel:GetTall()-bottom_panel:GetTall()-ph
		for i = #messages, 1, -1 do
			if not IsValid(messages[i]) then table.remove(messages, i) end
		end
		for _, pnl in ipairs(messages) do

            local tall = pnl:GetTall()

            pnl:MoveTo(pnl:GetX(), totaly-tall, 0.1, 0, 0.5)

            totaly = totaly - tall
        end
    end

	hook.Add("echat.InvalidateLayout", "echat.livechat_updatesize", function()
		if not IsValid(base_panel) or not IsValid(richtext_orig) then
			hook.Remove("echat.InvalidateLayout", "echat.livechat_updatesize")
			return
		end
		px, py, pw, ph = chatbox:GetDockPadding()
		base_panel:SetSize(chatbox:GetWide() - px - pw, chatbox:GetTall())
		local width = messageWidth()
		for _, line in ipairs(messages) do
			if not IsValid(line) or line:GetWide() == width then continue end
			line:SetW(width)
			line:Reflow()
			line:SetTall(line.pnlCanvas.CalculateMaxTall())
		end
		UpdatePositions()
	end)

    local function NewMessage(parsed)
        if not echat:IsValid() then return end
        if not IsValid(base_panel) or not IsValid(richtext_orig) then return end

        local messages_len = #messages
        if messages_len >= 10 then
			local pnl = table.remove(messages)
            if IsValid(pnl) then
                pnl:Remove()
            end
        end

        local richtext = vgui.Create("echat.richtext", base_panel)
        richtext:SetVerticalScrollbarEnabled(true)
        richtext:SetW(messageWidth())
        richtext:GetVBar():SetColor(Color(255,255,255,0))

		local success, reason = pcall(function()
			richtext:BeginBatch()
            echat:ConvertParsedToRichtext(richtext, parsed)
			richtext:EndBatch()
            richtext:NoClipping(true)
            richtext:SetTall(richtext.pnlCanvas.CalculateMaxTall())
        end)

        if not success then
			ErrorNoHalt("[PP Chat] " .. tostring(reason) .. "\n")
            richtext:Remove()
            return
        end

        richtext:SetY(base_panel:GetTall()-py-ph-4)

        function richtext:Close()
            richtext:AlphaTo(0, 0.6, 0, function()
                if not IsValid(richtext) then return end
                richtext:Remove()
            end)
        end

        table.insert(messages, 1, richtext)

		timer.Simple(echat.addon:GetVar("msg_time") or 6, function()
			if IsValid(richtext) then richtext:Close() end
		end)
		if not queued then
			queued = true
			timer.Simple(0, UpdatePositions)
		end
    end

    hook.Add("echat.OnParsedRetrieved", "echat.LiveChatHandler", function(parsed)
        if not echat:IsValid() then return end

        NewMessage(parsed)

    end)

    hook.Add("StartChat", "echat.LiveChatOnOpenChat", function(is_team)
        if not IsValid(base_panel) then return end
        base_panel:Hide()
    end)

    hook.Add("FinishChat", "echat.LiveChatOnCloseChat", function()
        if not IsValid(base_panel) then return end
        base_panel:Show()
    end)
end

local function off(bg)
	hook.Remove("echat.OnParsedRetrieved", "echat.LiveChatHandler")
    hook.Remove("StartChat", "echat.LiveChatOnOpenChat")
    hook.Remove("FinishChat", "echat.LiveChatOnCloseChat")
    hook.Remove("echat.InvalidateLayout", "echat.livechat_updatesize")
end

local function custom_check(bg)
    return true
end

echat:Module("LiveChat", on, off, custom_check)

end

