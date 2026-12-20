-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/custom_chat/client/vgui/chat_frame.lua
-- ============================================================================
-- IRONCLAD CUSTOM CHAT - MAIN CHAT FRAME & NEON DM DIALOG SYSTEM
-- Включает: кнопку "Отправить", шапку личного диалога (ЛС), неоновый список
-- собеседников с поиском и рангами, оптимизированный blur без лагов
-- ============================================================================

surface.CreateFont( "CustomChatEntry", {
    font = "Roboto",
    extended = true,
    size = math.floor( ScrH() * 0.019 ),
    weight = 400,
    antialias = true,
} )

surface.CreateFont( "CustomChatDMTitle", {
    font = "Roboto",
    extended = true,
    size = 16,
    weight = 700,
    antialias = true,
} )

surface.CreateFont( "CustomChatDMText", {
    font = "Roboto",
    extended = true,
    size = 14,
    weight = 600,
    antialias = true,
} )

surface.CreateFont( "CustomChatDMSmall", {
    font = "Roboto",
    extended = true,
    size = 12,
    weight = 500,
    antialias = true,
} )

local L = CustomChat.GetLanguageText
local PANEL = {}

-- Кэшированные цвета (0 аллокаций в Paint)
local COL_DM_BG       = Color( 11, 16, 28, 246 )
local COL_DM_HDR      = Color( 15, 22, 38, 250 )
local COL_DM_CARD     = Color( 22, 31, 50, 232 )
local COL_DM_CARD_H   = Color( 30, 44, 70, 245 )
local COL_DM_INPUT    = Color( 10, 14, 24, 235 )
local COL_DM_ONLINE   = Color( 45, 235, 145, 255 )
local COL_DM_OFFLINE  = Color( 145, 155, 175, 255 )
local COL_DM_CLOSE    = Color( 255, 70, 95, 255 )
local COL_DM_TEXT     = Color( 240, 246, 255, 255 )
local COL_DM_MUTED    = Color( 150, 170, 200, 255 )
local COL_DM_ACCENT   = Color( 0, 220, 255, 255 )
local COL_WHITE       = Color( 255, 255, 255, 255 )

function PANEL:Init()
    self:SetTitle( "" )
    self:ShowCloseButton( false )

    self.channels = {}
    self.channelIndexes = {}
    self.channelListBackgroundColor = Color( 0, 0, 0 )
    self.highlightColor = Color( 0, 220, 255, 255 )

    -- 1. Верхняя панель активного ЛС-диалога (видна только в ЛС при открытом чате)
    self.dmHeader = vgui.Create( "DPanel", self )
    self.dmHeader:Dock( TOP )
    self.dmHeader:DockMargin( 0, -24, 0, 4 )
    self.dmHeader:SetTall( 34 )
    self.dmHeader:SetVisible( false )
    self.dmHeader._dmNick = ""
    self.dmHeader._dmSteamId = ""
    self.dmHeader._dmOnline = false

    self.dmHeader.Paint = function( s, w, h )
        local acc = self.highlightColor or COL_DM_ACCENT
        draw.RoundedBox( 6, 0, 0, w, h, COL_DM_HDR )
        surface.SetDrawColor( acc.r, acc.g, acc.b, 95 )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
        draw.RoundedBox( 2, 0, 5, 3, h - 10, acc )

        -- Имя собеседника и статус онлайн/офлайн
        draw.SimpleText( "ЛС: " .. tostring( s._dmNick or "" ), "CustomChatDMText", 38, 9, COL_DM_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        draw.RoundedBox( 4, 38, 21, 7, 7, s._dmOnline and COL_DM_ONLINE or COL_DM_OFFLINE )
        draw.SimpleText( s._dmOnline and "В сети" or "Не в сети", "CustomChatDMSmall", 49, 24, s._dmOnline and COL_DM_ONLINE or COL_DM_OFFLINE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    self.dmAvatar = vgui.Create( "AvatarImage", self.dmHeader )
    self.dmAvatar:SetSize( 24, 24 )
    self.dmAvatar:SetPos( 8, 5 )

    local btnCloseDM = vgui.Create( "DButton", self.dmHeader )
    btnCloseDM:Dock( RIGHT )
    btnCloseDM:DockMargin( 4, 5, 6, 5 )
    btnCloseDM:SetWide( 74 )
    btnCloseDM:SetText( "" )
    btnCloseDM:SetCursor( "hand" )
    btnCloseDM:SetTooltip( "Закрыть этот личный диалог" )
    btnCloseDM.Paint = function( s, w, h )
        surface.SetDrawColor( 255, 70, 95, s:IsHovered() and 85 or 35 )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( 255, 70, 95, s:IsHovered() and 220 or 120 )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
        draw.SimpleText( "Закрыть", "CustomChatDMSmall", w * 0.5, h * 0.5, COL_DM_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    btnCloseDM.DoClick = function()
        if self.lastChannelId and self.channels[self.lastChannelId] and self.channels[self.lastChannelId].isDM then
            self:RemoveChannel( self.lastChannelId )
        end
    end

    local btnNewDM = vgui.Create( "DButton", self.dmHeader )
    btnNewDM:Dock( RIGHT )
    btnNewDM:DockMargin( 4, 5, 0, 5 )
    btnNewDM:SetWide( 78 )
    btnNewDM:SetText( "" )
    btnNewDM:SetCursor( "hand" )
    btnNewDM:SetTooltip( "Выбрать другого собеседника" )
    btnNewDM.Paint = function( s, w, h )
        local acc = self.highlightColor or COL_DM_ACCENT
        surface.SetDrawColor( acc.r, acc.g, acc.b, s:IsHovered() and 75 or 28 )
        surface.DrawRect( 0, 0, w, h )
        surface.SetDrawColor( acc.r, acc.g, acc.b, s:IsHovered() and 210 or 110 )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
        draw.SimpleText( "Новый ЛС", "CustomChatDMSmall", w * 0.5, h * 0.5, COL_DM_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    btnNewDM.DoClick = function()
        self:OpenDirectMessage()
    end

    -- 2. История сообщений (DHTML)
    self.history = vgui.Create( "CustomChat_History", self )
    self.history:Dock( FILL )
    self.history:DockMargin( 0, -24, 0, 0 )
    self.history:SetFontSize( CustomChat.Config.fontSize )
    self.history:UpdateEmojiPanel()

    self.history.OnClickLink = function( url )
        if type( url ) == "string" and ( string.StartWith( url, "https://" ) or string.StartWith( url, "http://" ) ) then
            gui.OpenURL( url )
        end
    end

    self.history.OnPressEnter = function()
        if self.isChatOpen then self:SubmitMessage() end
    end

    self.history.OnSelectEmoji = function( id )
        if self.isChatOpen then self:AppendAtCaret( ":" .. id .. ":" ) end
    end

    self.history.OnRightClick = function( data )
        if self.isChatOpen then self.OnRightClick( data ) end
    end

    -- 3. Нижняя панель ввода с кнопкой "Отправить"
    self.entryDock = vgui.Create( "DPanel", self )
    self.entryDock:Dock( BOTTOM )
    self.entryDock:DockMargin( 0, 4, 0, 0 )
    self.entryDock._backgroundColor = Color( 0, 0, 0 )
    self.entryDock._lastTall = 26

    self.entryDock.Paint = function( s, w, h )
        draw.RoundedBox( 4, 0, 0, w, h, s._backgroundColor )

        if not s._calculatedFontHeight then
            surface.SetFont( "CustomChatEntry" )
            local _, textH = surface.GetTextSize( "A" )
            s._calculatedFontHeight = textH
        end
    end

    self.entryDock._originalPerformLayout = self.entryDock.PerformLayout

    -- Кнопка "Отправить" (работает в общем чате, командном и ЛС!)
    local sendButton = vgui.Create( "DButton", self.entryDock )
    sendButton:Dock( RIGHT )
    sendButton:DockMargin( 3, 2, 2, 2 )
    sendButton:SetWide( 82 )
    sendButton:SetText( "" )
    sendButton:SetCursor( "hand" )
    sendButton:SetTooltip( "Отправить сообщение (Enter)" )
    sendButton.Paint = function( s, w, h )
        local acc = self.highlightColor or COL_DM_ACCENT
        local hov = s:IsHovered()
        draw.RoundedBox( 4, 0, 0, w, h, hov and acc or COL_DM_HDR )
        if not hov then
            surface.SetDrawColor( acc.r, acc.g, acc.b, 175 )
            surface.DrawOutlinedRect( 0, 0, w, h, 1 )
        end
        draw.SimpleText( "Отправить", "CustomChatDMSmall", w * 0.5, h * 0.5, hov and COL_DM_BG or COL_DM_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    sendButton.DoClick = function()
        if self.isChatOpen then
            self:SubmitMessage()
        end
    end
    self.sendButton = sendButton

    local emojisButton = vgui.Create( "DImageButton", self.entryDock )
    emojisButton:SetImage( "icon16/emoticon_smile.png" )
    emojisButton:SetStretchToFit( false )
    emojisButton:SetWide( 22 )
    emojisButton:SetTooltip( "Эмодзи" )
    emojisButton:Dock( RIGHT )

    emojisButton.DoClick = function()
        self.history:ToggleEmojiPanel()
    end

    local settingsButton = vgui.Create( "DImageButton", self.entryDock )
    settingsButton:SetImage( "icon16/cog.png" )
    settingsButton:SetStretchToFit( false )
    settingsButton:SetWide( 22 )
    settingsButton:SetTooltip( "Настройки чата (!чат)" )
    settingsButton:Dock( RIGHT )

    settingsButton.DoClick = function()
        chat.Close()
        if CustomChat.OpenIroncladMenu then
            CustomChat.OpenIroncladMenu()
        end
    end

    self.entry = vgui.Create( "DTextEntry", self.entryDock )
    self.entry:SetFont( "CustomChatEntry" )
    self.entry:SetDrawBorder( false )
    self.entry:SetPaintBackground( false )
    self.entry:SetMaximumCharCount( CustomChat.MAX_MESSAGE_LENGTH )
    self.entry:SetTabbingDisabled( true )
    self.entry:SetMultiline( true )
    self.entry:SetHistoryEnabled( true )
    self.entry:SetDrawLanguageID( false )
    self.entry:Dock( FILL )
    self.entry:DockMargin( 4, 0, 4, 0 )

    self.entry.Paint = function( s, w, h )
        derma.SkinHook( "Paint", "TextEntry", s, w, h )
    end

    self.entry.GetLineCount = function( s )
        local _, lineCount = string.gsub( s:GetText(), "\n", "\n" )
        return math.Clamp( lineCount + 1, 1, 5 )
    end

    self.entry.OnChange = function( s )
        if not s.GetText then return end

        hook.Run( "ChatTextChanged", s:GetText() or "" )
        self.entryDock:InvalidateLayout()
    end

    self.entry.OnKeyCodeTyped = function( s, code )
        if code == KEY_ESCAPE then
            chat.Close()

        elseif code == KEY_F then
            if input.IsControlDown() then
                self.history:FindText()
            end

        elseif code == KEY_TAB then
            if input.IsControlDown() then
                self:NextChannel()
                return
            end

            local text = s:GetText()
            local replaceText = hook.Run( "OnChatTab", text )

            if type( replaceText ) == "string" and replaceText ~= text:Trim() then
                s:SetText( replaceText )
                s:SetCaretPos( string.len( replaceText ) )
            else
                self:AppendAtCaret( "  " )
            end

        elseif code == KEY_ENTER and not input.IsShiftDown() then
            self:SubmitMessage()
            return true
        end

        if not s._multilineMode and s.m_bHistory then
            if code == KEY_UP then
                s.HistoryPos = s.HistoryPos - 1
                s:UpdateFromHistory()
                s:SetCaretPos( 0 )
            end

            if code == KEY_DOWN then
                s.HistoryPos = s.HistoryPos + 1
                s:UpdateFromHistory()
                s:SetCaretPos( 0 )
            end
        end
    end

    self.entryDock.PerformLayout = function( s )
        local lineCount = self.entry:GetLineCount()
        self.entry._multilineMode = lineCount > 1
        local targetH = math.max( 26, math.floor( lineCount * ( s._calculatedFontHeight or 20 ) * 1.35 ) )
        if s._lastTall ~= targetH then
            s._lastTall = targetH
            s:SetTall( targetH )
        end
    end

    self:CreateChannel( "global", L"channel.global", "icon16/world.png" )
    self:CreateChannel( "team", L"channel.team", CustomChat.TEAM_CHAT_ICON )

    self:SetActiveChannel( "global" )
    self:LoadThemeData()
    self:CloseChat()
end

function PANEL:UpdateDMHeader()
    if not IsValid( self.dmHeader ) then return end

    local ch = self.lastChannelId and self.channels[self.lastChannelId]
    local show = self.isChatOpen and istable( ch ) and ch.isDM == true

    self.dmHeader:SetVisible( show )

    if show then
        local ply = player.GetBySteamID( self.lastChannelId )
        self.dmHeader._dmSteamId = self.lastChannelId
        self.dmHeader._dmOnline = IsValid( ply )
        self.dmHeader._dmNick = IsValid( ply ) and ply:Nick() or ( ch.name or self.lastChannelId )

        if IsValid( self.dmAvatar ) then
            if IsValid( ply ) then
                self.dmAvatar:SetPlayer( ply, 64 )
                self.dmAvatar:SetVisible( true )
            else
                self.dmAvatar:SetVisible( false )
            end
        end

        self.history:DockMargin( 0, 0, 0, 0 )
        if IsValid( self.channelList ) then self.channelList:DockMargin( 0, 0, 4, 0 ) end
    else
        self.history:DockMargin( 0, -24, 0, 0 )
        if IsValid( self.channelList ) then self.channelList:DockMargin( 0, -24, 4, 0 ) end
    end

    self:InvalidateLayout( true )
end

function PANEL:StartDirectMessageWith( ply )
    if not IsValid( ply ) or not ply:IsPlayer() or ply:IsBot() or ply == LocalPlayer() then return end

    local sid = ply:SteamID()
    if not sid or sid == "" then return end

    if not CustomChat.isOpen then
        chat.Open()
    end

    local ch = self.channels[sid]
    if not ch then
        ch = self:CreateChannel( sid, ply:Nick(), ply )
        ch.isDM = true
    end

    self:SetActiveChannel( sid )
    if IsValid( self.entry ) then
        self.entry:RequestFocus()
    end
end

function PANEL:SetSidebarEnabled( enable )
    if not enable then
        if IsValid( self.channelList ) then
            self.channelList:Remove()
        end

        self.channelList = nil
        return
    end

    self.channelList = vgui.Create( "DPanel", self )
    self.channelList:SetWide( 34 )
    self.channelList:Dock( LEFT )
    self.channelList:DockMargin( 0, -24, 4, 0 )
    self.channelList:DockPadding( 2, 2, 2, 2 )

    self.channelList.Paint = function( _, w, h )
        surface.SetDrawColor( self.channelListBackgroundColor:Unpack() )
        surface.DrawRect( 0, 0, w, h )
    end

    self:UpdateChannelList()
end

function PANEL:UpdateChannelList()
    if not IsValid( self.channelList ) then return end

    self.channelList:Clear()
    self.channelList:SetVisible( self.isChatOpen )

    for _, id in ipairs( self.channelIndexes ) do
        local channel = self.channels[id]
        if channel then
            local button = vgui.Create( "CustomChat_ChannelButton", self.channelList )
            button:SetTall( 30 )
            button:SetTooltip( channel.isDM and ( "ЛС: " .. tostring( channel.name ) .. " (ПКМ — закрыть)" ) or channel.name )
            button:SetIcon( channel.icon )
            button:Dock( TOP )
            button:DockMargin( 0, 0, 0, 3 )
            button.channelId = id
            button.isDM = ( channel.isDM == true )
            button.isSelected = channel.isSelected
            button.colorSelected = self.highlightColor
            button.notificationCount = channel.notificationCount
        end
    end

    if CustomChat.GetConVarBool( "enable_dms" ) then
        local buttonOpenDM = vgui.Create( "DButton", self.channelList )
        buttonOpenDM:SetText( "" )
        buttonOpenDM:SetIcon( "icon16/email_add.png" )
        buttonOpenDM:SetTall( 28 )
        buttonOpenDM:SetCursor( "hand" )
        buttonOpenDM:SetTooltip( "Личные сообщения (ЛС) — начать диалог" )
        buttonOpenDM:Dock( BOTTOM )
        buttonOpenDM.Paint = function( s, w, h )
            local acc = self.highlightColor or COL_DM_ACCENT
            surface.SetDrawColor( acc.r, acc.g, acc.b, s:IsHovered() and 75 or 25 )
            surface.DrawRect( 1, 1, w - 2, h - 2 )
            surface.SetDrawColor( acc.r, acc.g, acc.b, s:IsHovered() and 200 or 90 )
            surface.DrawOutlinedRect( 1, 1, w - 2, h - 2, 1 )
        end

        buttonOpenDM.DoClick = function()
            self:OpenDirectMessage()
        end
    end
end

function PANEL:OpenChat()
    self.entryDock._lastTall = 26
    self.entryDock:SetTall( 26 )
    self.history:ScrollToBottom()

    self:SetTemporaryMode( false )
    self.isChatOpen = true

    if CustomChat.isUsingTeamOnly == true then
        self:SetActiveChannel( "team" )
    else
        if self.lastChannelId == "team" then
            self.lastChannelId = nil
        end

        self:SetActiveChannel( self.lastChannelId or "global" )
    end

    if not CustomChat.GetConVarBool( "enable_dms" ) then
        for id, channel in pairs( self.channels ) do
            if channel.isDM then
                self:RemoveChannel( id )
            end
        end
    end

    self:UpdateDMHeader()
end

function PANEL:CloseChat()
    self.history:ClearSelection()
    self.entry:SetText( "" )
    self.entry.HistoryPos = 0
    self.entry._multilineMode = false

    self:SetTemporaryMode( true )
    self.isChatOpen = false
    self:UpdateDMHeader()

    if IsValid( self.frameOpenDM ) then
        self.frameOpenDM:Close()
    end
end

function PANEL:SetTemporaryMode( tempMode )
    self.history:SetTemporaryMode( tempMode )

    for _, pnl in ipairs( self:GetChildren() ) do
        if pnl ~= self.history and
            pnl ~= self.dmHeader and
            pnl ~= self.btnMaxim and
            pnl ~= self.btnClose and
            pnl ~= self.btnMinim
        then
            pnl:SetVisible( not tempMode )
        end
    end
end

function PANEL:ClearEverything()
    self.history:ClearEverything()

    for id, _ in pairs( self.channels ) do
        self:SetChannelNotificationCount( id, 0 )
    end
end

function PANEL:NextChannel()
    local currentIndex = 1

    for i, id in ipairs( self.channelIndexes ) do
        if self.channels[id] and self.channels[id].isSelected then
            currentIndex = i
            break
        end
    end

    local nextIndex = currentIndex + 1

    if nextIndex > #self.channelIndexes then
        nextIndex = 1
    end

    self:SetActiveChannel( self.channelIndexes[nextIndex] )
end

function PANEL:CreateChannel( id, name, icon )
    local channel = self.channels[id]

    if channel then
        channel.name = name
        channel.icon = icon

        self:UpdateChannelList()

        return channel
    end

    self.history:QueueJavascript( "CreateChannel('" .. string.JavascriptSafe( tostring( id ) ) .. "');" )

    channel = {
        name = name,
        icon = icon,
        missedCount = 0,
        notificationCount = 0
    }

    self.channels[id] = channel
    self.channelIndexes[#self.channelIndexes + 1] = id
    self:UpdateChannelList()

    return channel
end

function PANEL:RemoveChannel( id )
    if not self.channels[id] then return end

    local wasActive = ( id == self.lastChannelId )
    self.history:QueueJavascript( "RemoveChannel('" .. string.JavascriptSafe( tostring( id ) ) .. "');" )

    table.RemoveByValue( self.channelIndexes, id )
    self.channels[id] = nil

    if wasActive then
        self:SetActiveChannel( "global" )
    else
        self:UpdateChannelList()
    end
end

function PANEL:SetActiveChannel( id )
    local channel = self.channels[id]
    if not channel then return end

    self.lastChannelId = id
    channel.missedCount = 0

    self:SetChannelNotificationCount( id, 0 )

    if self.isChatOpen then
        self.history:QueueJavascript( "SetActiveChannel('" .. string.JavascriptSafe( tostring( id ) ) .. "');" )
    end

    for chid, c in pairs( self.channels ) do
        c.isSelected = chid == id
    end

    if id == "team" then
        local color = team.GetColor( LocalPlayer():Team() )
        local teamBg = Color( color.r * 0.3, color.g * 0.3, color.b * 0.3, self.inputBackgroundColor and self.inputBackgroundColor.a or 190 )
        self:SetEntryLabel( CustomChat.TEAM_CHAT_LABEL, teamBg )

    elseif id == "global" then
        self:SetEntryLabel( "custom_chat.say" )

    else
        self:SetEntryLabel( "Написать ЛС для " .. tostring( channel.name ) .. "..." )
    end

    self:UpdateDMHeader()

    if self.isChatOpen then
        self.entry:RequestFocus()
        self:UpdateChannelList()
    end
end

function PANEL:SetChannelNotificationCount( id, count )
    if self.channels[id] then
        self.channels[id].notificationCount = count
        if IsValid( self.channelList ) then
            for _, child in ipairs( self.channelList:GetChildren() ) do
                if child.channelId == id then
                    child.notificationCount = count
                    return
                end
            end
        end
    end
end

function PANEL:SetEntryLabel( text, color )
    self.entry:SetPlaceholderText( text )
    self.entryDock._backgroundColor = color or self.inputBackgroundColor
end

function PANEL:LoadThemeData( data )
    CustomChat.Theme.Parse( data, self )

    self.history:SetDefaultFont( self.fontName )
    self.history:SetFontShadowEnabled( self.enableFontShadow )
    self.history:SetEnableAnimations( self.enableSlideAnimation )
    self.history:SetEnableAvatars( self.enableAvatars )

    self.history:SetBackgroundColor( self.inputBackgroundColor )
    self.history:SetScrollBarColor( self.scrollBarColor )
    self.history:SetScrollBackgroundColor( self.scrollBackgroundColor )
    self.history:SetHighlightColor( self.highlightColor )

    self:DockPadding( self.padding, self.padding + 24, self.padding, self.padding )

    self.entry:SetTextColor( self.inputColor )
    self.entry:SetCursorColor( self.inputColor )
    self.entry:SetHighlightColor( self.highlightColor )

    self.entryDock._backgroundColor = self.inputBackgroundColor
    self.channelListBackgroundColor = self.inputBackgroundColor

    self:UpdateChannelList()
    self:InvalidateChildren()
end

function PANEL:AppendContents( contents, channelId, showTimestamp )
    local channel = self.channels[channelId]
    if not channel then return end

    if self.lastChannelId ~= channelId or not self.isChatOpen then
        channel.missedCount = channel.missedCount + 1
    end

    if channel.missedCount > 0 then
        self:SetChannelNotificationCount( channelId, channel.missedCount )
    end

    self.history:AppendContents( contents, channelId, showTimestamp )
end

function PANEL:AppendAtCaret( text )
    local caretPos = self.entry:GetCaretPos()
    local oldText = self.entry:GetText()
    local newText = oldText:sub( 1, caretPos ) .. text .. oldText:sub( caretPos + 1 )

    if string.len( newText ) < self.entry:GetMaximumCharCount() then
        self.entry:SetText( newText )
        self.entry:SetCaretPos( caretPos + text:len() )
    else
        surface.PlaySound( "resource/warning.wav" )
    end
end

function PANEL:SubmitMessage()
    local text = CustomChat.CleanupString( self.entry:GetText() )

    if string.len( text ) > 0 then
        local history = self.entry.History
        table.RemoveByValue( history, text )

        local historyCount = #history
        history[historyCount + 1] = text

        if historyCount >= 50 then
            table.remove( history, 1 )
        end
    end

    self.entry:SetText( "" )
    self.OnSubmitMessage( text, self.lastChannelId )
end

-- ============================================================================
-- НЕОНОВОЕ ДИАЛОГОВОЕ ОКНО ВЫБОРА СОБЕСЕДНИКА ДЛЯ ЛИЧНЫХ СООБЩЕНИЙ (ЛС)
-- ============================================================================
function PANEL:OpenDirectMessage()
    if not CustomChat.GetConVarBool( "enable_dms" ) then
        Derma_Message( L"server_dms_disabled", L"open_dm", L"ok" )
        return
    end

    if IsValid( self.frameOpenDM ) then
        self.frameOpenDM:Close()
    end

    local localPly = LocalPlayer()
    local targets = {}

    for _, ply in ipairs( player.GetHumans() ) do
        if IsValid( ply ) and ply ~= localPly then
            targets[#targets + 1] = ply
        end
    end

    table.sort( targets, function( a, b )
        local aOpen = self.channels[a:SteamID()] ~= nil
        local bOpen = self.channels[b:SteamID()] ~= nil
        if aOpen ~= bOpen then return aOpen end
        return string.lower( a:Nick() ) < string.lower( b:Nick() )
    end )

    local acc = self.highlightColor or COL_DM_ACCENT

    local frame = vgui.Create( "DFrame" )
    frame:SetSize( 410, 380 )
    frame:SetTitle( "" )
    frame:ShowCloseButton( false )
    frame:SetDeleteOnClose( true )
    frame:MakePopup()

    frame.Paint = function( _, w, h )
        draw.RoundedBox( 10, 0, 0, w, h, COL_DM_BG )
        draw.RoundedBoxEx( 10, 0, 0, w, 40, COL_DM_HDR, true, true, false, false )
        surface.SetDrawColor( acc.r, acc.g, acc.b, 130 )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
        surface.SetDrawColor( acc.r, acc.g, acc.b, 90 )
        surface.DrawRect( 0, 40, w, 1 )
        draw.SimpleText( "ЛИЧНЫЕ СООБЩЕНИЯ (ЛС)", "CustomChatDMTitle", 14, 20, acc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        draw.SimpleText( "Игроков: " .. #targets, "CustomChatDMSmall", w - 46, 20, COL_DM_MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
    end

    local btnX = vgui.Create( "DButton", frame )
    btnX:SetSize( 28, 28 )
    btnX:SetPos( frame:GetWide() - 34, 6 )
    btnX:SetText( "" )
    btnX:SetCursor( "hand" )
    btnX.Paint = function( s, w, h )
        draw.RoundedBox( 6, 0, 0, w, h, s:IsHovered() and COL_DM_CLOSE or COL_DM_CARD )
        draw.SimpleText( "X", "CustomChatDMText", w * 0.5, h * 0.5, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    btnX.DoClick = function() frame:Close() end

    frame.OnClose = function()
        self.frameOpenDM = nil
    end

    self.frameOpenDM = frame
    CustomChat:PutFrameToTheSide( frame )

    -- Поле поиска сверху
    local searchWrap = vgui.Create( "DPanel", frame )
    searchWrap:Dock( TOP )
    searchWrap:DockMargin( 10, 22, 10, 8 )
    searchWrap:SetTall( 32 )
    searchWrap.Paint = function( _, w, h )
        draw.RoundedBox( 6, 0, 0, w, h, COL_DM_INPUT )
        surface.SetDrawColor( acc.r, acc.g, acc.b, 85 )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
    end

    local entryFilter = vgui.Create( "DTextEntry", searchWrap )
    entryFilter:Dock( FILL )
    entryFilter:DockMargin( 8, 4, 8, 4 )
    entryFilter:SetFont( "CustomChatDMText" )
    entryFilter:SetDrawBorder( false )
    entryFilter:SetPaintBackground( false )
    entryFilter:SetTextColor( COL_DM_TEXT )
    entryFilter:SetCursorColor( acc )
    entryFilter:SetTabbingDisabled( true )
    entryFilter:SetDrawLanguageID( false )
    entryFilter:SetPlaceholderText( "Поиск игрока по нику или SteamID..." )

    local playersScroll = vgui.Create( "DScrollPanel", frame )
    playersScroll:Dock( FILL )
    playersScroll:DockMargin( 10, 0, 10, 10 )

    local vbar = playersScroll:GetVBar()
    if IsValid( vbar ) then
        vbar:SetWide( 6 )
        vbar:SetHideButtons( true )
        vbar.Paint = function( _, w, h ) draw.RoundedBox( 3, 0, 0, w, h, COL_DM_INPUT ) end
        vbar.btnGrip.Paint = function( _, w, h ) draw.RoundedBox( 3, 0, 0, w, h, acc ) end
    end

    if #targets == 0 then
        local emptyLbl = vgui.Create( "DLabel", playersScroll )
        emptyLbl:Dock( TOP )
        emptyLbl:DockMargin( 0, 30, 0, 0 )
        emptyLbl:SetTall( 40 )
        emptyLbl:SetFont( "CustomChatDMText" )
        emptyLbl:SetTextColor( COL_DM_MUTED )
        emptyLbl:SetContentAlignment( 5 )
        emptyLbl:SetText( "На сервере сейчас нет других игроков для ЛС." )
        return
    end

    local function OpenChatWithPlayer( ply )
        if IsValid( frame ) then frame:Close() end
        if IsValid( ply ) then
            self:StartDirectMessageWith( ply )
        end
    end

    local function UpdateList( filter )
        playersScroll:Clear()

        local shown = 0
        for _, ply in ipairs( targets ) do
            if IsValid( ply ) then
                local playerName = ply:Nick()
                local sid = ply:SteamID()
                local match = ( not filter )
                    or string.find( string.lower( playerName ), filter, 1, true )
                    or string.find( string.lower( sid ), filter, 1, true )

                if match then
                    shown = shown + 1
                    local alreadyOpen = ( self.channels[sid] ~= nil )
                    local grp = string.lower( tostring( ply:GetUserGroup() or "user" ) )
                    local rv = CustomChat.Tags and CustomChat.Tags.RankVisuals and CustomChat.Tags.RankVisuals[grp]
                    local rankLbl = rv and rv.label or ( "[" .. grp .. "]" )
                    local rankCol = ( rv and rv.c1 ) or COL_DM_MUTED

                    local card = vgui.Create( "DPanel", playersScroll )
                    card:Dock( TOP )
                    card:DockMargin( 0, 0, 4, 6 )
                    card:SetTall( 48 )
                    card:SetCursor( "hand" )

                    card.Paint = function( s, w, h )
                        local hov = s:IsHovered()
                        draw.RoundedBox( 8, 0, 0, w, h, hov and COL_DM_CARD_H or COL_DM_CARD )
                        surface.SetDrawColor( acc.r, acc.g, acc.b, ( hov or alreadyOpen ) and 140 or 45 )
                        surface.DrawOutlinedRect( 0, 0, w, h, 1 )

                        draw.SimpleText( playerName, "CustomChatDMText", 48, 15, COL_DM_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                        draw.SimpleText( rankLbl, "CustomChatDMSmall", 48, 33, rankCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                    end

                    card.OnMousePressed = function( _, kc )
                        if kc == MOUSE_LEFT then
                            OpenChatWithPlayer( ply )
                        end
                    end

                    local avatar = vgui.Create( "AvatarImage", card )
                    avatar:SetSize( 32, 32 )
                    avatar:SetPos( 8, 8 )
                    avatar:SetPlayer( ply, 64 )

                    local btnWrite = vgui.Create( "DButton", card )
                    btnWrite:Dock( RIGHT )
                    btnWrite:DockMargin( 6, 10, 8, 10 )
                    btnWrite:SetWide( 88 )
                    btnWrite:SetText( "" )
                    btnWrite:SetCursor( "hand" )
                    btnWrite.Paint = function( s, w, h )
                        local hov = s:IsHovered()
                        draw.RoundedBox( 6, 0, 0, w, h, hov and acc or COL_DM_HDR )
                        if not hov then
                            surface.SetDrawColor( acc.r, acc.g, acc.b, 165 )
                            surface.DrawOutlinedRect( 0, 0, w, h, 1 )
                        end
                        draw.SimpleText( alreadyOpen and "Открыть" or "Написать", "CustomChatDMSmall", w * 0.5, h * 0.5, hov and COL_DM_BG or COL_DM_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                    end
                    btnWrite.DoClick = function()
                        OpenChatWithPlayer( ply )
                    end
                end
            end
        end

        if shown == 0 then
            local noneLbl = vgui.Create( "DLabel", playersScroll )
            noneLbl:Dock( TOP )
            noneLbl:DockMargin( 0, 20, 0, 0 )
            noneLbl:SetTall( 30 )
            noneLbl:SetFont( "CustomChatDMText" )
            noneLbl:SetTextColor( COL_DM_MUTED )
            noneLbl:SetContentAlignment( 5 )
            noneLbl:SetText( "Игрок не найден." )
        end
    end

    UpdateList()

    entryFilter.OnChange = function( s )
        local text = string.lower( string.Trim( s:GetText() or "" ) )
        if #text < 1 then text = nil end
        UpdateList( text )
    end
end

local MAT_BLUR = Material( "pp/blurscreen" )
local _icLastBlurVal = -1

function PANEL:Paint( w, h )
    if not self.isChatOpen then return end

    local blur = self.backgroundBlur or 0
    if blur > 0 then
        surface.SetDrawColor( 255, 255, 255, 255 )
        surface.SetMaterial( MAT_BLUR )

        if _icLastBlurVal ~= blur then
            MAT_BLUR:SetFloat( "$blur", blur )
            MAT_BLUR:Recompute()
            _icLastBlurVal = blur
        end

        render.UpdateScreenEffectTexture()

        local x, y = self:LocalToScreen( 0, 0 )
        surface.DrawTexturedRect( -x, -y, ScrW(), ScrH() )
    end

    draw.RoundedBox( self.cornerRadius or 6, 0, 0, w, h, self.backgroundColor )

    -- Тонкая неоновая рамка Ironclad
    if self.highlightColor then
        surface.SetDrawColor( self.highlightColor.r, self.highlightColor.g, self.highlightColor.b, 95 )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
    end
end

function PANEL.OnSubmitMessage( _text, _channelId ) end
function PANEL.OnRightClick( _data ) end

vgui.Register( "CustomChat_Frame", PANEL, "DFrame" )

