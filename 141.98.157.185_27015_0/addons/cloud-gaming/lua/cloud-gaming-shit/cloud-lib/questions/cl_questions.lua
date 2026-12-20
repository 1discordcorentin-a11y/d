-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/questions/cl_questions.lua
local current_questions = {}

local btnH = 30

local function PrepareQuestion(question)
    local text = question.text
    local args = {}
    for i=1, question.arg_count do
        table.insert(args, net.ReadString())
    end
    return string.format(text, unpack(args)), args
end

local start_time
net.Receive("Questions.New", function()
    start_time = CurTime()
	local id = net.ReadString()
	local question = Cloud.Questions.Get(id)
    local frame = vgui.Create("dank_ui.frame")
    frame.btnClose:SetVisible(false)
    local time_left = math.Round(question.expire_time - (CurTime() - start_time))
    frame:SetTitle(question.title .. " (" .. time_left .. "s)")
    frame:SetSize(280, 100)
    frame:SetPos(0, (#current_questions * 100) - 1)
    frame.NoPopUp = true
    table.insert(current_questions, frame)
    frame.OnClose = function(self)
        local key = table.RemoveByValue(current_questions, self)
        if !key then print("No key") return end
        for i=key, #current_questions do
            local qFrame = current_questions[i]
            if IsValid(qFrame) then
                qFrame:SetPos(0, ((i - 1) * 100) - 1)
            end
        end
    end

    local q, args = PrepareQuestion(question)
    local questionText = DankUI.CreateLabel(frame, q, "dank_ui.small")
    questionText:SetPos(5, 30)

    local join = vgui.Create("DButton", frame)
    join:SetSize((question.can_vote_no and frame:GetWide() / 2) or frame:GetWide(), btnH)
    join:SetPos(0, frame:GetTall() - join:GetTall())
    join:SetText("Yes")
    join.DoClick = function()
        RunConsoleCommand(id, unpack(args))
        frame:Close()
    end

    if question.can_vote_no then
        local decline = vgui.Create("DButton", frame)
        decline:SetSize(frame:GetWide() / 2 + 1, btnH)
        decline:SetPos(join.x + join:GetWide() - 1, join.y)
        decline:SetText("No")
        decline.DoClick = function()
            frame:Close()
        end
    end
    timer.Simple(question.expire_time, function()
        if IsValid(frame) then
            frame:Close()
        end
    end)

    timer.Create("Cloud.Question." .. id, 1, 0, function()
        if IsValid(frame) then
            local time_left = math.Round(question.expire_time - (CurTime() - start_time))
            frame:SetTitle(question.title .. " (" .. time_left .. "s)")
        else
            timer.Remove("Cloud.Question." .. id)
        end
    end)
end)
