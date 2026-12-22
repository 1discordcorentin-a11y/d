-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/core/cl_hud.lua
local function scale(value)
    return value * math.min(ScrW() / 1920, ScrH() / 1080)
end

local BACK = Color(29, 28, 26, 150)
local BORDER = Color(250, 197, 103, 26)
local GOLD = Color(250, 197, 103)
local BADGE = Color(250, 197, 103, 24)
local MAT_DOWN = WebMaterial('battlepass/arrow_down.png', 'smooth nomips')

local function createMinimize()
    local previous = BATTLEPASS.Minimize
    local extended = cookie.GetNumber('gmodrp_pass_expanded', 1) == 1
    if IsValid(previous) then extended = previous.Extended end
    local fraction = IsValid(previous) and previous.Fraction or (extended and 1 or 0)
    if IsValid(previous) then previous:Remove() end

    local button = vgui.Create('DButton')
    button:SetText('')
    button:SetSize(scale(28), scale(28))
    button:SetPos(scale(26), scale(30))
    button.Extended = extended
    button.Fraction = fraction
    button.Paint = function(self, w, h)
        RNDX.Draw(scale(6), 0, 0, w, h, self:IsHovered() and Color(250, 197, 103, 48) or BADGE, RNDX.SHAPE_FIGMA)
        surface.SetDrawColor(GOLD)
        surface.SetMaterial(MAT_DOWN)
        surface.DrawTexturedRectRotated(w / 2, h / 2, scale(14), scale(9), (1 - self.Fraction) * 180)
    end
    button.DoClick = function(self)
        self.Extended = not self.Extended
        cookie.Set('gmodrp_pass_expanded', self.Extended and 1 or 0)
    end
    BATTLEPASS.Minimize = button
end

hook.Add('InitPostEntity', 'BATTLEPASS', createMinimize)
hook.Add('OnScreenSizeChanged', 'BATTLEPASS_HUD', function()
    local button = BATTLEPASS.Minimize
    if not IsValid(button) then return end
    button:SetSize(scale(28), scale(28))
    button:SetPos(scale(26), scale(30))
end)
if IsValid(LocalPlayer()) then createMinimize() end

hook.Add('HUDPaint', 'BATTLEPASS', function()
    local button = BATTLEPASS.Minimize
    local client = LocalPlayer()
    if not IsValid(button) or not IsValid(client) then return end

    local level = client.GetBPLevel and client:GetBPLevel() or 0
    local visible = level < #BATTLEPASS.Rewards.Stored
    button:SetVisible(visible)
    BATTLEPASS_HUD_Y = scale(16)
    if not visible then return end

    button.Fraction = math.Approach(button.Fraction, button.Extended and 1 or 0, FrameTime() * 5)
    if button.Fraction <= 0 then
        BATTLEPASS_HUD_Y = scale(58)
        return
    end

    local x, y, width, header = scale(20), scale(24), scale(450), scale(44)
    RNDX.Draw(scale(8), x, y, width, header, BACK, RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(scale(8), x, y, width, header, BORDER, scale(1), RNDX.SHAPE_FIGMA)
    draw.SimpleText('Задания GMod Pass (открыть F7)', vg.font('Montserrat', 'SemiBold', 16), x + scale(46), y + header / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    RNDX.Draw(scale(6), x + width - scale(54), y + (header - scale(24)) / 2, scale(46), scale(24), BADGE, RNDX.SHAPE_FIGMA)
    draw.SimpleText(level .. ' lvl', vg.font('Montserrat', 'Bold', 16), x + width - scale(31), y + header / 2, GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    y = y + header
    BATTLEPASS_HUD_Y = y
    local data = BATTLEPASS.ClientData
    local fraction = button.Fraction * button.Fraction * (3 - 2 * button.Fraction)
    if not data or not data.quests_daily or not data.quests_stored then return end

    local tasks = {}
    for id, goal in pairs(data.quests_daily) do
        local quest = data.quests_stored[id]
        if quest and not (data.quests_completed or {})[id] then
            local progress = (data.quests_progress or {})[id] or 0
            if istable(progress) then progress = table.Count(progress) end
            tasks[#tasks + 1] = {id = id, goal = goal, quest = quest, percent = math.Clamp(math.Round(progress / goal * 100), 0, 100)}
        end
    end
    table.sort(tasks, function(a, b)
        if a.percent == b.percent then return tostring(a.id) < tostring(b.id) end
        return a.percent > b.percent
    end)

    local font = vg.font('Montserrat', 'Medium', 18)
    local bodyHeight = 0
    for index = 1, math.min(3, #tasks) do
        local task = tasks[index]
        local text = string.format(task.quest.Description, string.Comma(task.goal))
        text = text:gsub('//', '\n'):gsub('\\n', '\n')
        text = BATTLEPASS.TextWrap(BATTLEPASS.SafeText(text), font, width - scale(86))
        surface.SetFont(font)
        local _, lineHeight = surface.GetTextSize('А')
        local _, breaks = text:gsub('\n', '')
        task.text = text
        task.lines = breaks + 1
        task.height = math.max(scale(48), lineHeight * task.lines + scale(20))
        bodyHeight = bodyHeight + scale(6) + task.height
    end
    BATTLEPASS_HUD_Y = y + bodyHeight * fraction
    if fraction <= 0 then return end

    local alpha = surface.GetAlphaMultiplier()
    surface.SetAlphaMultiplier(alpha * fraction)
    render.SetScissorRect(x, y, x + width, BATTLEPASS_HUD_Y, true)
    for index = 1, math.min(3, #tasks) do
        local task = tasks[index]
        local height = task.height
        y = y + scale(6)

        RNDX.Draw(scale(8), x, y, width, height, BACK, RNDX.SHAPE_FIGMA)
        if task.lines == 1 then
            draw.SimpleText(task.text, font, x + scale(12), y + height / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        else
            draw.DrawText(task.text, font, x + scale(12), y + scale(8), color_white, TEXT_ALIGN_LEFT)
        end
        RNDX.Draw(scale(6), x + width - scale(56), y + height / 2 - scale(12), scale(44), scale(24), BADGE, RNDX.SHAPE_FIGMA)
        draw.SimpleText(task.percent .. '%', vg.font('Montserrat', 'Bold', 16), x + width - scale(34), y + height / 2, GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        RNDX.Draw(scale(1), x + scale(12), y + height - scale(4), width - scale(24), scale(2), Color(255, 255, 255, 12), RNDX.SHAPE_FIGMA)
        if task.percent > 0 then
            RNDX.Draw(scale(1), x + scale(12), y + height - scale(4), (width - scale(24)) * task.percent / 100, scale(2), GOLD, RNDX.SHAPE_FIGMA)
        end
        y = y + height
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    surface.SetAlphaMultiplier(alpha)
end)

