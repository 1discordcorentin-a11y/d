-- oink.industries
-- lua source: addons/script_cinema/lua/cinema/vgui/menu_cl.lua
local function sendManage(screen, action, entIndex)
    net.Start('cinema.manage')
        net.WriteEntity(screen)
        net.WriteString(action)
        net.WriteUInt(entIndex or 0, 8)
    net.SendToServer()
end

local function requestSync(screen)
    net.Start('cinema.sync')
        net.WriteEntity(screen)
    net.SendToServer()
end

local function resolveMeta(url, callback)
    local service = medialib.load('media').guessService(url)
    
    if not service then 
        return callback('', 0)
    end

    service:query(url, function(err, data)
        if err or not data then 
            return callback('', 0) 
        end
        
        callback(data.title or '', math.floor(data.duration or 0))
    end)
end

local function formatTime(sec)
    sec = math.max(0, math.floor(sec))

    local m = math.floor(sec / 60)
    if m < 60 then
        return string.format('%02d:%02d', m, sec % 60)
    end

    return string.format('%d:%02d:%02d', math.floor(m / 60), m % 60, sec % 60)
end

local function getFullName(item)
    local text = (item.title ~= '' and item.title) or item.id

    if item.dur and item.dur > 0 then 
        text = text .. '  (' .. formatTime(item.dur) .. ')' 
    end

    if item.name and item.name ~= '' then 
        text = text .. '  - ' .. item.name 
    end

    return text
end

local color = Color(255, 255, 255, 100)
local color2 = Color(47, 47, 47, 40)

local function addPanel(parent, item, index, kind, screen, isOwner)
    local row = parent:Add('Panel')
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, 6)
    row:DockPadding(8, 6, 8, 6)
    function row:Paint(w, h)
        RNDX.Draw(4, 0, 0, w, h, color2)
    end

    local name = row:Add('DLabel')
    name:Dock(TOP)
    name:DockMargin(0, 0, 0, 4)
    name:SetWrap(true)
    name:SetAutoStretchVertical(true)
    name:SetText(getFullName(item))

    local buttons = row:Add('Panel')
    buttons:Dock(TOP)
    buttons:SetTall(26)

    local preview = buttons:Add('DButton')
    preview:Dock(LEFT)
    preview:SetWide(84)
    preview:SetText('Превью')
    preview.DoClick = function()
        gui.OpenURL('https://www.youtube.com/watch?v=' .. item.id)
    end

    if isOwner then
        if kind == 'sug' then
            local skip = buttons:Add('DButton')
            skip:Dock(RIGHT)
            skip:DockMargin(6, 0, 0, 0)
            skip:SetWide(60)
            skip:SetText('Скип')
            skip.DoClick = function()
                sendManage(screen, 'reject', index)
            end

            local approve = buttons:Add('DButton')
            approve:Dock(FILL)
            approve:DockMargin(6, 0, 0, 0)
            approve:SetText('В очередь')
            approve.DoClick = function()
                sendManage(screen, 'approve', index)
            end
        else
            local remove = buttons:Add('DButton')
            remove:Dock(FILL)
            remove:DockMargin(6, 0, 0, 0)
            remove:SetText('Убрать')
            remove.DoClick = function()
                sendManage(screen, 'remove', index)
            end
        end
    end

    row.PerformLayout = function(self)
        self:SizeToChildren(false, true)
    end
end

local function openPopup(screen, panel, parent)
    local isOwner = screen:CanManage(LocalPlayer())
    local isSug = panel == 'sug'

    requestSync(screen)

    local fromX = parent:GetX()
    local y = parent:GetY()
    
    local popup = ui.Create('ui_frame', function(self)
        self:SetSize(300, parent:GetTall())
        self:DockPadding(0, 30, 0, 0)
        self:SetTitle(isSug and 'Предложка' or 'Очередь')

        self:SetPos(fromX, y)
        self:SetAlpha(0)
        self:MoveTo(parent:GetX() + parent:GetWide() + 6, y, 0.2, 0, 0.4)
        self:AlphaTo(255, 0.2, 0)

        self.panel = panel
    end)

    local scroll = popup:Add('DScrollPanel')
    scroll:Dock(FILL)
    scroll:DockMargin(8, 8, 8, 8)

    local function rebuild()
        scroll:Clear()

        local lists = CINEMA.getLists(screen)
        local list = lists and (isSug and lists.suggestions or lists.queue) or {}

        popup:SetTitle((isSug and 'Предложка' or 'Очередь') .. ' (' .. #list .. ')')

        for k, v in ipairs(list) do
            addPanel(scroll, v, k, panel, screen, isOwner)
        end

        if #list == 0 then
            local lbl = scroll:Add('DLabel')
            lbl:Dock(TOP)
            lbl:DockMargin(4, 4, 4, 0)
            lbl:SetText('Здесь пока пусто :(')
        end
    end

    rebuild()

    function popup:Close()
        self:AlphaTo(0, 0.2, 0)
        self:MoveTo(fromX, y, 0.2, 0, 0.4, function()
            self:Remove()
        end)
    end

    popup.Think = function(self)
        if not IsValid(parent) then self:Remove() return end

        local lists = CINEMA.getLists(screen)
        local rev = lists and lists.rev or 0

        if rev ~= self.last then
            self.last = rev
            
            rebuild()
        end
    end
    
    return popup
end

function CINEMA.openMenu(screen)
    if IsValid(CINEMA.menu) then CINEMA.menu:Remove() end

    local isOwner = screen:CanManage(LocalPlayer())

    requestSync(screen)

    local frame = ui.Create('ui_frame', function(self)
        self:SetSize(300, isOwner and 384 or 270)
        self:CenterVertical()
        self:SetX(20)
        self:DockPadding(10, 10, 10, 10)
        self:SetTitle(screen:GetTitle())
        self:MakePopup()
        self:DockPadding(0, 30, 0, 0)
    end)

    CINEMA.menu = frame

    local lblNow = frame:Add('DLabel')
    lblNow:Dock(TOP)
    lblNow:DockMargin(8, 4, 8, 0)
    lblNow:SetWrap(true)
    lblNow:SetTall(18)

    local lblTime = frame:Add('DLabel')
    lblTime:Dock(TOP)
    lblTime:DockMargin(8, 2, 8, 0)
    lblTime:SetTall(16)

    local pauseBtn
    if isOwner then
        local function sendSeek(f)
            if not IsValid(screen) then return end

            local dur = screen:GetVideoDuration()
            if dur <= 0 then return end

            net.Start('cinema.seek')
                net.WriteEntity(screen)
                net.WriteFloat(math.Clamp(f, 0, 1) * dur)
            net.SendToServer()
        end

        local seek = frame:Add('DPanel')
        seek:Dock(TOP)
        seek:DockMargin(8, 8, 8, 0)
        seek:SetTall(14)
        seek:SetMouseInputEnabled(true)
        seek:SetCursor('hand')
        seek.frac = 0
        seek.dragging = false
        seek.Paint = function(self, w, h)
            if not IsValid(screen) then return end

            local dur = screen:GetVideoDuration()
            local f = self.dragging and self.frac
                or (dur > 0 and math.Clamp(screen:PlayPosition() / dur, 0, 1) or 0)

            RNDX.Draw(4, 0, h / 2 - 2, w, 4, color)
            RNDX.Draw(4, 0, h / 2 - 2, w * f, 4, color_white)
            RNDX.Draw(6, math.Clamp(w * f - 5, 0, w - 10), h / 2 - 6, 10, 12, color_white)
        end
        seek.OnMousePressed = function(self)
            if not IsValid(screen) or screen:GetVideoDuration() <= 0 then return end
            self.dragging = true
            self.frac = math.Clamp(self:CursorPos() / self:GetWide(), 0, 1)
        end
        seek.OnMouseReleased = function(self)
            if not self.dragging then return end
            self.dragging = false
            sendSeek(self.frac)
        end
        seek.Think = function(self)
            if not self.dragging then return end

            if not input.IsMouseDown(MOUSE_LEFT) then
                self.dragging = false
                sendSeek(self.frac)
                return
            end

            self.frac = math.Clamp(self:CursorPos() / self:GetWide(), 0, 1)
        end

        local panel = frame:Add('Panel')
        panel:Dock(TOP)
        panel:DockMargin(8, 10, 8, 0)
        panel:SetTall(35)

        pauseBtn = panel:Add('DButton')
        pauseBtn:Dock(LEFT)
        pauseBtn:SetWide(139)
        pauseBtn:SetText('Пауза')
        pauseBtn.DoClick = function()
            net.Start('cinema.pause')
                net.WriteEntity(screen)
            net.SendToServer()
        end

        local skip = panel:Add('DButton')
        skip:Dock(LEFT)
        skip:DockMargin(6, 0, 0, 0)
        skip:SetWide(139)
        skip:SetText('Следующее')
        skip.DoClick = function()
            sendManage(screen, 'skip', 0)
        end

        local stop = frame:Add('DButton')
        stop:Dock(TOP)
        stop:DockMargin(8, 5, 8, 0)
        stop:SetTall(35)
        stop:SetText('Стоп')
        stop.DoClick = function()
            sendManage(screen, 'stop', 0)
        end
    end

    local cv_volume = GetConVar('cinema_volume') or CreateClientConVar('cinema_volume', '0.5', true, false, '', 0, 2)

    local myVol = frame:Add('DNumSlider')
    myVol:Dock(TOP)
    myVol:DockMargin(8, 12, 8, 0)
    myVol:SetTall(22)
    myVol:SetText('Громкость')
    myVol:SetMinMax(0, 100)
    myVol:SetDecimals(0)
    myVol:SetValue(math.Round(cv_volume:GetFloat() * 100))

    myVol.Paint = function(self, w, h)
        local s = self.Slider

        RNDX.Draw(8, s:GetX(), h / 2 - 2, s:GetWide(), 4, color)

        local _w = s.Knob:GetPos()
        RNDX.Draw(8, s:GetX(), h / 2 - 2, _w, 4, color_white)
    end

    myVol.OnValueChanged = function(_, v)
        RunConsoleCommand('cinema_volume', tostring(math.Round(v) / 100))
    end

    myVol.PerformLayout = function(self)
        self.Slider:SetPos(0, 0)
        self.TextArea:DockMargin(10, 0, 0, 0)
    end

    local myVolDefault = myVol.Slider

    myVolDefault.Knob:SetSize(10, 10)
    myVolDefault.Paint = nil
    myVolDefault.Knob.Paint = function(self, w, h)
        RNDX.Draw(h, 0, 0, w, h, color_white)
    end

    local function toggleList(panel)
        local popup = frame.Popup

        if IsValid(popup) and popup.panel == panel then
            popup:Close()
            return
        end

        if IsValid(popup) then 
            popup:Close()
        end

        frame.Popup = openPopup(screen, panel, frame)
    end

    local sug = frame:Add('DButton')
    sug:Dock(TOP)
    sug:DockMargin(8, 12, 8, 0)
    sug:SetTall(35)
    sug:SetText('Предложка')
    sug.DoClick = function() 
        toggleList('sug') 
    end

    local que = frame:Add('DButton')
    que:Dock(TOP)
    que:DockMargin(8, 6, 8, 0)
    que:SetTall(35)
    que:SetText('Очередь')
    que.DoClick = function() 
        toggleList('que') 
    end

    local bottom = frame:Add('DPanel')
    bottom:Dock(BOTTOM)
    bottom:DockMargin(8, 8, 8, 8)
    bottom:SetTall(52)
    bottom.Paint = nil

    local info = bottom:Add('DLabel')
    info:Dock(TOP)
    info:SetText('Предложить видео (YouTube-ссылка):')
    info:SizeToContents()

    local panel = bottom:Add('DPanel')
    panel:Dock(FILL)
    panel:DockMargin(0, 4, 0, 0)
    panel.Paint = nil

    local btn = panel:Add('DButton')
    btn:Dock(RIGHT)
    btn:DockMargin(6, 0, 0, 0)
    btn:SetWide(120)
    btn:SetText('Предложить')

    local entry = panel:Add('DTextEntry')
    entry:Dock(FILL)
    entry:RequestFocus()

    local function submit()
        local raw = entry:GetValue():Trim()
        if raw == '' then return end
        entry:SetValue('')

        local id = CINEMA.parseVideo(raw)
        local url = id and CINEMA.videoURL(id) or raw

        resolveMeta(url, function(title, dur)
            if not IsValid(screen) then return end

            net.Start('cinema.request')
                net.WriteEntity(screen)
                net.WriteString(url)
                net.WriteString(title)
                net.WriteUInt(dur, 20)
            net.SendToServer()
        end)
    end

    entry.OnEnter = submit
    btn.DoClick = submit

    frame.Think = function()
        if not IsValid(screen) then frame:Remove() return end

        local id = screen:GetVideoID()
        if id ~= '' then
            local title = screen:GetVideoTitle()
            lblNow:SetText('Сейчас играет: ' .. (title ~= '' and title or id))
        else
            lblNow:SetText('Сейчас ничего не играет')
        end

        lblNow:SizeToContentsY()

        local dur = screen:GetVideoDuration()
        lblTime:SetText(formatTime(screen:PlayPosition()) .. (dur > 0 and (' / ' .. formatTime(dur)) or ''))

        if pauseBtn then
            pauseBtn:SetEnabled(id ~= '')
            pauseBtn:SetText(screen:GetPaused() and 'Продолжить' or 'Пауза')
        end

        local lists = CINEMA.getLists(screen)

        local dataSug = lists and lists.suggestions or {}
        local dataQue = lists and lists.queue or {}

        sug:SetText('Предложка (' .. #dataSug .. ')')
        que:SetText('Очередь (' .. #dataQue .. ')')
    end
end
