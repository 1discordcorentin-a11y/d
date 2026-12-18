-- oink.industries
-- lua source: addons/rp_scoreboard/lua/core/vgui_frame.lua
local ScrW, ScrH = ScrW, ScrH
local draw, vgui, timer = draw, vgui, timer
local initAplha, alpha, speed, batchSize = 0, 220, 2, 5
local buttonColor, buttonHoverColor, searchColor = Color(12, 12, 12, 150), Color(255, 255, 255, 10), Color(25, 25, 25, 220)
local nameS = (GetHostName():match('FastRP #%d+') or 'FastRP'):upper()

local function LerpColor(t, color1, color2)
    return Color(
        Lerp(t, color1.r, color2.r),
        Lerp(t, color1.g, color2.g),
        Lerp(t, color1.b, color2.b),
        Lerp(t, color1.a, color2.a)
    )
end

local PANEL = {}
function PANEL:Init()
    self.w, self.h = 825.6, ScrH() * .8

    self:SetSize(self.w, self.h)
    self:SetPos(0 - self.w, ScrH() / 2 - self.h / 2)
    self:MoveTo(ScrW() / 2 - self.w / 2, ScrH() / 2 - self.h / 2, 0.10, 0, 1)
    self:MakePopup()

    self.backPanel = vgui.Create('DPanel')
    self.backPanel:SetPos(0, 0)
    self.backPanel:SetSize(ScrW(), ScrH())
    self.backPanel.Paint = function(self, w, h)
        initAplha = Lerp(FrameTime() * speed, initAplha, alpha)
        draw.RoundedBox(0, 0, 0, w, h, Color(30, 30, 30, initAplha))
    end

    self.hostnameBack = vgui.Create('DLabel', self)
    self.hostnameBack:SetText(nameS)
    self.hostnameBack:SetTextColor(Color(0, 0, 0))

    self.hostname = vgui.Create('DLabel', self)
    self.hostname:SetText(nameS)
    self.hostname:SetTextColor(Color(255, 255, 255))

	self.closeButton = vgui.Create('DButton', self.backPanel)
	self.closeButton:SetSize(16, 16)
	self.closeButton:SetPos(self.backPanel:GetWide() - 30, self.backPanel:GetTall() / 8 - 100)
	self.closeButton:SetText('')
	self.closeButton.Paint = function(self, w, h)
		draw.RoundedBox(2, 0, 0, w, h, Color(100, 100, 100))
		draw.SimpleText('X', 'ScoreBoardUI1', w / 2, h / 2, Color(220, 220, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	self.closeButton.DoClick = function()
		self:Close()
	end    

    self.players = vgui.Create('DLabel', self)
    self.players:SetText(#player.GetAll() .. '/' .. GetConVarString('maxplayers'))

    self.playerlist = vgui.Create('DScrollPanel', self)
    local sbar = self.playerlist:GetVBar()
    sbar:SetWide(8)
    sbar.Paint = function(self, w, h)
        draw.RoundedBox(64, 2, 0, w, h, Color(45, 46, 74))
    end
    sbar.btnGrip.Paint = function(self, w, h)
        draw.RoundedBox(64, 1.5, 0, w - 2, h, Color(100, 96, 165))
    end
    sbar.btnUp.Paint = nil
    sbar.btnDown.Paint = nil

    local txt = 'Поиск...'
    self.searchPanel = vgui.Create('DTextEntry', self)
    self.searchPanel.Paint = function(self, w, h)
        draw.RoundedBox(2, 0, 0, w, h, searchColor)
        draw.SimpleText(self:GetValue(), 'ScoreBoardUI1', 5, h / 2, color_white, nil, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.searchPanel.OnGetFocus = function()
        txt = 'Введите Ник/SteamID/Название профессии'
    end

    self.searchPanel.OnLoseFocus = function()
        self.searchPanel:RequestFocus()
    end

    self.searchPanel.OnKeyCodeTyped = function(self, key)
        if key == KEY_TAB and not self:GetParent():Searched() then self:GetParent():Close() end
    end

    self.searchPanel.PaintOver = function(self, w, h)
        if self:GetValue() == '' then
            draw.SimpleText(txt, 'ScoreBoardUI1', 5, h / 2, color_white, nil, TEXT_ALIGN_CENTER)
        end
    end

    self.searchPanel.OnChange = function()
        self:LayoutPlayers(self.searchPanel:GetValue():utf8lower())
    end
end

function PANEL:PerformLayout()
    self.hostname:SizeToContents()
    self.hostname:SetPos(self.w / 2 - self.hostname:GetWide() / 2, -10)

    self.hostnameBack:SizeToContents()
    self.hostnameBack:SetPos(self.w / 2 - self.hostname:GetWide() / 2 + 2, -8)

    self.players:SizeToContents()
    self.players:SetPos(self.w / 2 - self.players:GetWide() / 2, 50)

    self.playerlist:SetSize(self.w - 2, self.h - 118)
    self.playerlist:SetPos(1, 118)

    self.searchPanel:SetSize(self.playerlist:GetWide() / 2, 25)
    self.searchPanel:SetPos(self.playerlist:GetWide() / 2 - self.searchPanel:GetWide() / 2, 90)
end

function PANEL:ApplySchemeSettings()
    self.hostname:SetFont('ScoreBoardUI3')
    self.hostnameBack:SetFont('ScoreBoardUI3')
    self.players:SetFont('ScoreBoardUI2')
end

function PANEL:CreateButton(p, x, y, w, h, text, hovertext, double, cback, color, hovercolor)
    local click = false
    local button = vgui.Create('DButton', p)
    button:SetPos(x, y)
    button:SetSize(w, h)
    button:SetText('')

    local start = 0
    button.Paint = function(self, w, h)
        local hover = self:IsHovered()
        local color = (hover and hovercolor) or not (click and double) and color or hovercolor
        local text = (double and click and 'Нажми еще') or (hover and hovertext) or text

        local delta = RealTime() - start
        local prog = math.Clamp(delta / speed, 0, 1)
        local lColor = LerpColor(prog, Color(255, 0, 0), color)

        draw.RoundedBox(2, 0, 0, w, h, double and click and lColor or color)
        draw.SimpleText(text, 'ScoreBoardUI1', w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    button.DoClick = function()
        if double then click = not click end
        start = RealTime()
        if not click and cback then cback() end
    end
end

function PANEL:Reset()
    self.playerlist:Clear()
    self:PerformLayout()
end

function PANEL:LayoutPlayers(info)
    if info then self:Reset() end

    self.SortedPlayers = {}

    for k, v in ipairs(player.GetAll()) do
        self.SortedPlayers[k] = v
    end

    table.sort(self.SortedPlayers, function(a, b) return a:GetJob() < b:GetJob() end)

    self.loadCoroutine = coroutine.create(function()
        for i = 1, #self.SortedPlayers, batchSize do
            for j = i, math.min(i + batchSize - 1, #self.SortedPlayers) do
                local v = self.SortedPlayers[j]
                if IsValid(v) and v:Team() ~= TEAM_CONNECTING then
                    if (not info) or (info and (string.match(v:Nick():utf8lower(), info) or string.match(v:SteamID():utf8lower(), info) or string.match(v:SteamID64():utf8lower(), info) or string.match(v:GetJobName():utf8lower(), info))) then
                        local row = vgui.Create('ScoreBoardRow')
                        row.Open = false
                        row:SetSize(self.playerlist:GetWide(), 30)
                        row:Dock(TOP)
                        row:DockMargin(0, 2, 0, 0)
                        row:SetPlayer(v)

                        row.DoClick = function()
                            row.Open = not row.Open
                            local sbarW = self.playerlist:GetVBar():IsVisible() and self.playerlist:GetVBar():GetWide() or 0
                            row:SizeTo(self.playerlist:GetWide() - sbarW, row.Open and 60 or 30, .2, 0, -1, nil)
                        end

                        local back = vgui.Create('EditablePanel', row)
                        back:Dock(FILL)
                        back:DockMargin(0, 29, 0, 0)
                        back.Paint = function(self, w, h)
                            if IsValid(v) then -- [fastrp] вышедший игрок = NULL, рисуем последним цветом
                                local c = v:GetJobColor()
                                self.bgCol = Color(c.r - 44, c.g - 44, c.b - 44)
                            end
                            draw.RoundedBox(2, 0, 0, w, h, self.bgCol or Color(40, 40, 40))
                        end

                        self:CreateButton(back, 3, 3, 140, 25, 'Скопировать STEAMID', v:SteamID():sub(7), false, function()
                            LocalPlayer():ChatPrint('Скопирован STEAMID игрока — ' .. v:Nick() .. ' (' .. v:SteamID() .. ')')
                            SetClipboardText(v:SteamID())
                        end, buttonColor, buttonHoverColor)
                        self:CreateButton(back, 146, 3, 137, 25, 'Информ. об игроке', '/lookup', false, function()
                            RunConsoleCommand('ba', 'lookup', v:SteamID())
                        end, buttonColor, buttonHoverColor)
                        self:CreateButton(back, 286, 3, 125, 25, 'Телепортироваться', '/goto', true, function()
                            RunConsoleCommand('ba', 'goto', v:SteamID())
                        end, buttonColor, buttonHoverColor)
                        self:CreateButton(back, 414, 3, 127, 25, 'Телепортировать', '/tp', true, function()
                            RunConsoleCommand('ba', 'tele', v:SteamID())
                        end, buttonColor, buttonHoverColor)
                        self:CreateButton(back, 544, 3, 91, 25, 'Вернуть', '/return', true, function()
                            RunConsoleCommand('ba', 'return', v:SteamID())
                        end, buttonColor, buttonHoverColor)
                        self:CreateButton(back, 638, 3, 90, 25, 'Следить', '/spec', true, function()
                            RunConsoleCommand('ba', 'spec', v:SteamID())
                        end, buttonColor, buttonHoverColor)
                        self:CreateButton(back, 731, 3, 81, 25, 'Профиль', nil, false, function()
                            v:ShowProfile()
                        end, buttonColor, buttonHoverColor)

                        self.playerlist:AddItem(row)
                    end
                end
            end

            coroutine.yield()
        end
    end)

    self:ContinueCoroutine()
end

function PANEL:ContinueCoroutine()
    if coroutine.status(self.loadCoroutine) == 'dead' then return end
    coroutine.resume(self.loadCoroutine)

    timer.Simple(0.01, function() if IsValid(self) then self:ContinueCoroutine() end end)
end

function PANEL:Close()
    self:MoveTo(ScrW() - self.w, ScrH() / 2 - self.h / 2, 0.10, 0, 1)

    timer.Create('RemoveWindow', .10, 1, function()
        self:Remove()
        self.backPanel:Remove()
    end)

    initAplha = 0
end

function PANEL:Searched()
    return self.searchPanel:GetValue() == ''
end

vgui.Register('ScoreBoard', PANEL, 'EditablePanel')
