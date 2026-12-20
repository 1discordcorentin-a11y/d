-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/custom_chat/client/tags.lua
-- ============================================================================
-- IRONCLAD CUSTOM CHAT - BEAUTIFUL RANKS & RICH CUSTOM PLAYER TAGS
-- Поддержка красивых рангов (градиенты/бейджи/блеск), кастомных Rich-тегов
-- от Суперадмина (цвета + функционал) и 100% совместимость с server_tags.json
-- ============================================================================

local Tags = CustomChat.Tags or {
    byId = {},
    byTeam = {},
    byUserGroup = {},
}

CustomChat.Tags = Tags
CustomChat.RichTags = CustomChat.RichTags or {}

local COL_TEAM_TAG = Color( 45, 220, 120 )
local COL_DEAD_TAG = Color( 255, 70, 90 )
local COL_WHITE    = Color( 255, 255, 255 )

-- Красивые встроенные стили для ULX/Ironclad рангов (используются для рендера бейджей)
Tags.RankVisuals = {
    superadmin = { label = "[Владелец]",      style = "gradient", c1 = Color( 185, 85, 255 ),  c2 = Color( 255, 205, 70 ),  icon = ":star2:",       nameColor = Color( 220, 150, 255 ) },
    owner      = { label = "[Владелец]",      style = "gradient", c1 = Color( 185, 85, 255 ),  c2 = Color( 255, 205, 70 ),  icon = ":star2:",       nameColor = Color( 220, 150, 255 ) },
    founder    = { label = "[Основатель]",    style = "shine",    c1 = Color( 255, 190, 45 ),  c2 = Color( 255, 250, 200 ), icon = ":star2:",       nameColor = Color( 255, 215, 95 )  },
    ga         = { label = "[Главный Админ]", style = "gradient", c1 = Color( 255, 145, 25 ),  c2 = Color( 255, 215, 70 ),  icon = ":fire:",        nameColor = Color( 255, 175, 70 )  },
    admin      = { label = "[Администратор]", style = "cyber",    c1 = Color( 255, 65, 90 ),   c2 = Color( 255, 110, 120 ), icon = "",              nameColor = Color( 255, 105, 120 ) },
    operator   = { label = "[Оператор]",      style = "cyber",    c1 = Color( 35, 185, 255 ),  c2 = Color( 120, 225, 255 ), icon = "",              nameColor = Color( 95, 200, 255 )  },
    legendary  = { label = "[Легенда]",       style = "shine",    c1 = Color( 255, 200, 50 ),  c2 = Color( 255, 255, 225 ), icon = ":gem:",         nameColor = Color( 255, 220, 110 ) },
    ["vip+"]   = { label = "[VIP+]",          style = "gradient", c1 = Color( 255, 185, 35 ),  c2 = Color( 255, 240, 120 ), icon = ":sparkles:",    nameColor = Color( 255, 220, 95 )  },
    vip        = { label = "[VIP]",           style = "pulse",    c1 = Color( 255, 230, 55 ),  c2 = Color( 255, 245, 140 ), icon = "",              nameColor = Color( 255, 238, 120 ) },
    pro        = { label = "[Мастер]",        style = "gradient", c1 = Color( 60, 235, 140 ),  c2 = Color( 140, 255, 200 ), icon = "",              nameColor = Color( 115, 245, 175 ) },
    postoyany  = { label = "[Постоянный]",    style = "solid",    c1 = Color( 65, 235, 185 ),  c2 = Color( 65, 235, 185 ),  icon = "",              nameColor = Color( 130, 245, 210 ) },
    user       = { label = "[Игрок]",         style = "solid",    c1 = Color( 185, 205, 230 ), c2 = Color( 185, 205, 230 ), icon = "",              nameColor = nil },
}

local function MakeColorFromTbl( t, def )
    if not istable( t ) then return def end
    return Color(
        math.Clamp( tonumber( t[1] or t.r ) or 255, 0, 255 ),
        math.Clamp( tonumber( t[2] or t.g ) or 255, 0, 255 ),
        math.Clamp( tonumber( t[3] or t.b ) or 255, 0, 255 )
    )
end

local function InsertStyledTag( message, text, style, c1, c2, icon )
    if type( icon ) == "string" and icon ~= "" then
        message[#message + 1] = COL_WHITE
        message[#message + 1] = icon .. " "
    end

    text = tostring( text or "" )
    if text == "" then return end

    -- Для cyber-бейджа убираем лишний хвостовой пробел (CSS добавит margin-right)
    local trimmed = string.Trim( text )
    local suffixSpace = ( style == "cyber" ) and "" or " "

    if style == "gradient" then
        message[#message + 1] = {
            blockType = "ic_tag_gradient",
            blockValue = { text = trimmed, c1 = c1, c2 = c2 }
        }
        message[#message + 1] = suffixSpace
    elseif style == "rainbow" then
        message[#message + 1] = {
            blockType = "ic_tag_rainbow",
            blockValue = trimmed
        }
        message[#message + 1] = suffixSpace
    elseif style == "pulse" then
        message[#message + 1] = {
            blockType = "ic_tag_pulse",
            blockValue = { text = trimmed, c1 = c1 }
        }
        message[#message + 1] = suffixSpace
    elseif style == "shine" then
        message[#message + 1] = {
            blockType = "ic_tag_shine",
            blockValue = { text = trimmed, c1 = c1, c2 = c2 }
        }
        message[#message + 1] = suffixSpace
    elseif style == "cyber" then
        message[#message + 1] = {
            blockType = "ic_tag_cyber",
            blockValue = { text = trimmed, c1 = c1 }
        }
    else
        message[#message + 1] = c1 or COL_WHITE
        message[#message + 1] = trimmed .. " "
    end
end

function Tags:GetRichTag( ply )
    if not IsValid( ply ) or not ply:IsPlayer() then return nil end
    local sid = ply:SteamID()
    if sid and CustomChat.RichTags and CustomChat.RichTags[sid] then
        return CustomChat.RichTags[sid]
    end
    return nil
end

function Tags:GetParts( ply )
    if not IsValid( ply ) or not ply:IsPlayer() then return nil end

    if self.byId[ply:SteamID()] then
        return self.byId[ply:SteamID()], "id"
    end

    local grp = string.lower( tostring( ply:GetUserGroup() or "user" ) )
    if self.byUserGroup and self.byUserGroup[grp] then
        return self.byUserGroup[grp], "group"
    end

    if self.byTeam[ply:Team()] then
        return self.byTeam[ply:Team()], "team"
    end

    return nil, nil
end

function Tags:GetNameColor( ply )
    if not IsValid( ply ) or not ply:IsPlayer() then return COL_WHITE end

    -- 1. Цвет ника из Rich-тега Суперадмина
    local rt = self:GetRichTag( ply )
    if rt and rt.use_name_color and istable( rt.name_color ) then
        return MakeColorFromTbl( rt.name_color, COL_WHITE )
    end

    -- 2. Цвет ника из server_tags.json (NAME_COL)
    local parts = self:GetParts( ply )
    if parts and #parts > 0 then
        for _, v in ipairs( parts ) do
            if v[1] == "NAME_COL" then
                return Color( v[2], v[3], v[4] )
            end
        end
    end

    -- 3. Красивый цвет ника для ранга
    local grp = string.lower( tostring( ply:GetUserGroup() or "user" ) )
    local rv = Tags.RankVisuals[grp]
    if rv and rv.nameColor then
        return rv.nameColor
    end

    return GAMEMODE:GetTeamColor( ply )
end

function Tags:AddMessageWithCustomTags( ply, text, isTeam, isDead )
    if not IsValid( ply ) or not ply:IsPlayer() then return end

    local rt = self:GetRichTag( ply )
    local parts, partsSource = Tags:GetParts( ply )
    local customParts, keepOriginal = hook.Run( "OverrideCustomChatTags", ply )

    if customParts then
        assert( type( customParts ) == "table" and table.IsSequential( customParts ),
            "OverrideCustomChatTags must return sequential table!" )
        if not keepOriginal then
            parts = nil
        end
    end

    local grp = string.lower( tostring( ply:GetUserGroup() or "user" ) )
    local rankVis = Tags.RankVisuals[grp]

    if not rt and not parts and not customParts and not rankVis then
        return
    end

    local message = {}
    local function Insert( item )
        message[#message + 1] = item
    end

    if isTeam then
        Insert( COL_TEAM_TAG )
        Insert( "(КОМАНДА) " )
    end

    if isDead then
        Insert( COL_DEAD_TAG )
        Insert( "*МЁРТВ* " )
    end

    if customParts and #customParts > 0 then
        for _, v in ipairs( customParts ) do
            Insert( v )
        end
    end

    local messageColor = COL_WHITE
    local useBoldMsg = false

    -- 1. Кастомный Rich-тег игрока от Суперадмина
    if rt then
        local c1 = MakeColorFromTbl( rt.color1, Color( 0, 220, 255 ) )
        local c2 = MakeColorFromTbl( rt.color2, Color( 185, 85, 255 ) )
        InsertStyledTag( message, rt.tag, rt.style or "solid", c1, c2, rt.icon )

        if rt.use_msg_color and istable( rt.msg_color ) then
            messageColor = MakeColorFromTbl( rt.msg_color, COL_WHITE )
        end
        if rt.bold_msg then
            useBoldMsg = true
        end

        -- Опциональный звук сообщения (если у клиента включены звуки чата)
        if CustomChat.Config.chatSounds and type( rt.sound ) == "string" and rt.sound ~= "" then
            if CurTime() > ( self._lastTagSound or 0 ) then
                self._lastTagSound = CurTime() + 0.6
                surface.PlaySound( rt.sound )
            end
        end
    end

    -- 2. Ранг / теги из server_tags.json (показываем если нет Rich-тега ИЛИ включён show_rank)
    local showRank = ( not rt ) or ( rt.show_rank == true )
    if showRank then
        if partsSource == "id" and parts and #parts > 0 then
            -- Совместимость со старым byId (например, [Капитальный Красавчик])
            for _, v in ipairs( parts ) do
                local color = Color( v[2], v[3], v[4] )
                if v[1] == "MESSAGE_COL" then
                    if not ( rt and rt.use_msg_color ) then messageColor = color end
                elseif v[1] ~= "NAME_COL" then
                    Insert( color )
                    Insert( v[1] )
                end
            end
        elseif rankVis then
            -- Берём текст из byUserGroup (если админ переименовал ранг), иначе из RankVisuals
            local rankText = rankVis.label
            if partsSource == "group" and parts and parts[1] and parts[1][1] and parts[1][1] ~= "NAME_COL" and parts[1][1] ~= "MESSAGE_COL" then
                rankText = parts[1][1]
            end
            InsertStyledTag( message, rankText, rankVis.style, rankVis.c1, rankVis.c2, rankVis.icon )
        elseif parts and #parts > 0 then
            for _, v in ipairs( parts ) do
                local color = Color( v[2], v[3], v[4] )
                if v[1] == "MESSAGE_COL" then
                    if not ( rt and rt.use_msg_color ) then messageColor = color end
                elseif v[1] ~= "NAME_COL" then
                    Insert( color )
                    Insert( v[1] )
                end
            end
        end
    end

    -- Ник игрока + аватарка
    Insert( Tags:GetNameColor( ply ) )
    Insert( ply )
    Insert( messageColor )

    if useBoldMsg then
        Insert( { blockType = "ic_bold_text", blockValue = ": " .. tostring( text or "" ) } )
    else
        Insert( ": " .. tostring( text or "" ) )
    end

    chat.AddText( unpack( message ) )
    return true
end

-- ============================================================================
-- РАСШИРЕННЫЙ РЕДАКТОР РАНГОВ, ТЕГОВ И ВХОДА/ВЫХОДА (С ВКЛАДКОЙ ULX-ГРУПП!)
-- ============================================================================
function Tags:OpenEditor()
    local L = CustomChat.GetLanguageText
    local byTeam = table.Copy( Tags.byTeam )
    local byId = table.Copy( Tags.byId )
    local byUserGroup = table.Copy( Tags.byUserGroup or {} )

    local frame = vgui.Create( "DFrame" )
    frame:SetSize( 640, 440 )
    frame:SetTitle( "Редактор рангов, тегов и входа/выхода" )
    frame:ShowCloseButton( true )
    frame:SetDeleteOnClose( true )
    frame:Center()
    frame:MakePopup()

    local sheet = vgui.Create( "DPropertySheet", frame )
    sheet:Dock( FILL )

    ----- 1. ULX UserGroups (Ранги)
    local currentGroup
    local panelGroupTags = vgui.Create( "DPanel", sheet )
    sheet:AddSheet( "Ранги (ULX)", panelGroupTags, "icon16/shield.png" )

    local panelGroupLeft = vgui.Create( "DPanel", panelGroupTags )
    panelGroupLeft:Dock( LEFT )
    panelGroupLeft:SetWide( 170 )

    local listGroups = vgui.Create( "DListView", panelGroupLeft )
    listGroups:Dock( FILL )
    listGroups:SetMultiSelect( false )
    listGroups:AddColumn( "Группа ULX" )

    local btnDelGroup = vgui.Create( "DButton", panelGroupLeft )
    btnDelGroup:SetIcon( "icon16/delete.png" )
    btnDelGroup:SetText( "Удалить группу" )
    btnDelGroup:SetEnabled( false )
    btnDelGroup:Dock( BOTTOM )

    local btnAddGroup = vgui.Create( "DButton", panelGroupLeft )
    btnAddGroup:SetIcon( "icon16/add.png" )
    btnAddGroup:SetText( "Добавить группу" )
    btnAddGroup:Dock( BOTTOM )

    local entryGroup = vgui.Create( "DTextEntry", panelGroupLeft )
    entryGroup:Dock( BOTTOM )
    entryGroup:SetPlaceholderText( "superadmin, vip..." )

    local groupParts = vgui.Create( "CustomChat_TagPartsEditor", panelGroupTags )
    groupParts:Dock( FILL )

    local function RefreshGroups()
        currentGroup = nil
        groupParts:SetParts( {} )
        listGroups:ClearSelection()
        listGroups:Clear()
        local keys = {}
        for g in pairs( byUserGroup ) do keys[#keys + 1] = g end
        table.sort( keys )
        for _, g in ipairs( keys ) do
            listGroups:AddLine( g )
        end
    end

    groupParts.OnPartsChange = function( parts )
        if currentGroup then
            byUserGroup[currentGroup] = parts
        end
    end

    listGroups.OnRowSelected = function( _, _, row )
        currentGroup = row:GetValue( 1 )
        groupParts:SetParts( byUserGroup[currentGroup] or {} )
        btnDelGroup:SetEnabled( true )
    end

    btnAddGroup.DoClick = function()
        local g = string.lower( string.Trim( entryGroup:GetValue() or "" ) )
        if g == "" then return end
        if not byUserGroup[g] then
            byUserGroup[g] = { { "[" .. g .. "] ", 0, 220, 255 } }
            RefreshGroups()
        end
        entryGroup:SetValue( "" )
    end

    btnDelGroup.DoClick = function()
        if currentGroup then
            byUserGroup[currentGroup] = nil
            RefreshGroups()
        end
    end

    RefreshGroups()
    listGroups:SelectFirstItem()

    ----- 2. Tags by team index
    local currentTeamId
    local panelTeamTags = vgui.Create( "DPanel", sheet )
    sheet:AddSheet( L"tab.team_tags", panelTeamTags, "icon16/group.png" )

    local listTeams = vgui.Create( "DListView", panelTeamTags )
    listTeams:Dock( LEFT )
    listTeams:SetWide( 150 )
    listTeams:SetMultiSelect( false )
    listTeams:AddColumn( L"id" )
    listTeams:AddColumn( L"team" )

    local teamParts = vgui.Create( "CustomChat_TagPartsEditor", panelTeamTags )
    teamParts:Dock( FILL )

    for id, t in pairs( team.GetAllTeams() ) do
        if id > 0 then
            listTeams:AddLine( id, t.Name )
        end
    end

    listTeams.OnRowSelected = function( _, _, row )
        currentTeamId = row:GetValue( 1 )
        teamParts:SetParts( byTeam[currentTeamId] or {} )
    end

    teamParts.OnPartsChange = function( parts )
        if #parts == 0 then
            byTeam[currentTeamId] = nil
        else
            byTeam[currentTeamId] = parts
        end
    end

    listTeams:SelectFirstItem()

    ----- 3. Tags by SteamID (classic)
    local currentSteamId
    local panelSteamIdTags = vgui.Create( "DPanel", sheet )
    sheet:AddSheet( L"tab.player_tags", panelSteamIdTags, "icon16/user.png" )

    local panelSteamIdOptions = vgui.Create( "DPanel", panelSteamIdTags )
    panelSteamIdOptions:Dock( LEFT )
    panelSteamIdOptions:SetWide( 165 )

    local listIds = vgui.Create( "DListView", panelSteamIdOptions )
    listIds:Dock( FILL )
    listIds:SetMultiSelect( false )
    listIds:AddColumn( L"steamid" )

    local buttonAddPlayer = vgui.Create( "DButton", panelSteamIdOptions )
    buttonAddPlayer:SetIcon( "icon16/user_green.png" )
    buttonAddPlayer:SetText( L( "tags.add_player" ) )
    buttonAddPlayer:Dock( BOTTOM )

    local buttonRemoveUser = vgui.Create( "DButton", panelSteamIdOptions )
    buttonRemoveUser:SetIcon( "icon16/user_delete.png" )
    buttonRemoveUser:SetText( L( "tags.remove_steamid" ) )
    buttonRemoveUser:SetEnabled( false )
    buttonRemoveUser:Dock( BOTTOM )

    local buttonAddUser = vgui.Create( "DButton", panelSteamIdOptions )
    buttonAddUser:SetIcon( "icon16/user_add.png" )
    buttonAddUser:SetText( L( "tags.add_steamid" ) )
    buttonAddUser:SetEnabled( false )
    buttonAddUser:Dock( BOTTOM )

    local entrySteamId = vgui.Create( "DTextEntry", panelSteamIdOptions )
    entrySteamId:Dock( BOTTOM )
    entrySteamId:SetPlaceholderText( L( "steamid" ) .. "..." )

    entrySteamId.OnChange = function()
        buttonAddUser:SetEnabled( entrySteamId:GetValue() ~= "" )
    end

    local steamIdParts = vgui.Create( "CustomChat_TagPartsEditor", panelSteamIdTags )
    steamIdParts:Dock( FILL )

    local function UpdateSteamIdsList()
        currentSteamId = nil
        steamIdParts:SetParts( {} )
        listIds:ClearSelection()
        listIds:Clear()
        for id, _ in pairs( byId ) do
            listIds:AddLine( id )
        end
    end

    steamIdParts.OnPartsChange = function( parts )
        if currentSteamId then
            byId[currentSteamId] = parts
        end
    end

    listIds.OnRowSelected = function( _, _, row )
        currentSteamId = row:GetValue( 1 )
        steamIdParts:SetParts( byId[currentSteamId] )
        buttonRemoveUser:SetEnabled( true )
    end

    UpdateSteamIdsList()
    listIds:SelectFirstItem()

    local function AddSteamID( id )
        if type( id ) == "Panel" then
            id = id._steamId
        end

        if util.SteamIDTo64( id ) == "0" then
            Derma_Message( L"tags.invalid_steamid", L"invalid_input", L"ok" )
            return
        end

        if byId[id] then
            Derma_Message( L"tags.steamid_already_in_use", L"invalid_input", L"ok" )
            return
        end

        byId[id] = {}
        buttonAddUser:SetEnabled( false )
        listIds:ClearSelection()

        local line = listIds:AddLine( id )
        listIds:SelectItem( line )
    end

    buttonAddPlayer.DoClick = function()
        local menuPlayers = DermaMenu()
        menuPlayers:SetMaxHeight( 200 )
        for _, ply in ipairs( player.GetHumans() ) do
            local item = menuPlayers:AddOption( ply:Nick(), AddSteamID )
            item._steamId = ply:SteamID()
        end
        menuPlayers:Open()
    end

    buttonAddUser.DoClick = function()
        AddSteamID( string.Trim( entrySteamId:GetValue() ) )
    end

    buttonRemoveUser.DoClick = function()
        byId[currentSteamId] = nil
        UpdateSteamIdsList()
        listIds:SelectFirstItem()
    end

    ----- 4. Connect/disconnect messages
    local byConnection = table.Copy( CustomChat.JoinLeave )
    local panelConnectionTags = vgui.Create( "DPanel", sheet )
    panelConnectionTags:SetPaintBackground( false )
    sheet:AddSheet( L"tab.conn_disconn", panelConnectionTags, "icon16/group_go.png" )

    local panelBots = vgui.Create( "DPanel", panelConnectionTags )
    panelBots:Dock( TOP )
    panelBots:SetTall( 28 )
    panelBots:DockMargin( 0, 0, 0, 4 )
    panelBots.Paint = function( s, w, h )
        derma.SkinHook( "Paint", "Frame", s, w, h )
        return true
    end

    local checkBotJoinLeave = vgui.Create( "DCheckBoxLabel", panelBots )
    checkBotJoinLeave:SetText( L"tags.show_bot_joinleave_messages" )
    checkBotJoinLeave:SetTextColor( COL_WHITE )
    checkBotJoinLeave:SetValue( byConnection.botConnectDisconnect )
    checkBotJoinLeave:Dock( FILL )
    checkBotJoinLeave:DockMargin( 6, 0, 0, 0 )
    checkBotJoinLeave.OnChange = function( _, val )
        byConnection.botConnectDisconnect = val
    end

    local panelConnect = vgui.Create( "DPanel", panelConnectionTags )
    panelConnect:Dock( LEFT )
    panelConnect:SetWide( 295 )
    panelConnect:DockPadding( 6, 6, 6, 6 )
    panelConnect.Paint = function( s, w, h )
        derma.SkinHook( "Paint", "Frame", s, w, h )
        return true
    end

    local checkConnect = vgui.Create( "DCheckBoxLabel", panelConnect )
    checkConnect:SetText( L"tags.show_join_messages" )
    checkConnect:SetTextColor( COL_WHITE )
    checkConnect:SetValue( byConnection.showConnect )
    checkConnect:SizeToContents()
    checkConnect:Dock( TOP )
    checkConnect.OnChange = function( _, val ) byConnection.showConnect = val end

    local labelJoinPrefix = vgui.Create( "DLabel", panelConnect )
    labelJoinPrefix:SetText( L"tags.join_prefix" )
    labelJoinPrefix:SizeToContents()
    labelJoinPrefix:Dock( TOP )
    labelJoinPrefix:DockMargin( 0, 10, 0, 4 )

    local entryJoinPrefix = vgui.Create( "DTextEntry", panelConnect )
    entryJoinPrefix:SetValue( byConnection.joinPrefix or "" )
    entryJoinPrefix:Dock( TOP )
    entryJoinPrefix.OnChange = function() byConnection.joinPrefix = entryJoinPrefix:GetValue() end

    local labelJoinSuffix = vgui.Create( "DLabel", panelConnect )
    labelJoinSuffix:SetText( L"tags.join_suffix" )
    labelJoinSuffix:SizeToContents()
    labelJoinSuffix:Dock( TOP )
    labelJoinSuffix:DockMargin( 0, 10, 0, 4 )

    local entryJoinSuffix = vgui.Create( "DTextEntry", panelConnect )
    entryJoinSuffix:SetValue( byConnection.joinSuffix or "" )
    entryJoinSuffix:Dock( TOP )
    entryJoinSuffix.OnChange = function() byConnection.joinSuffix = entryJoinSuffix:GetValue() end

    local joinColorPicker = vgui.Create( "DColorMixer", panelConnect )
    joinColorPicker:Dock( FILL )
    joinColorPicker:DockMargin( 0, 8, 0, 8 )
    joinColorPicker:SetPalette( true )
    joinColorPicker:SetAlphaBar( false )
    joinColorPicker:SetWangs( true )
    joinColorPicker:SetColor( MakeColorFromTbl( byConnection.joinColor, Color( 45, 230, 140 ) ) )
    joinColorPicker.ValueChanged = function( _, col )
        byConnection.joinColor = { col.r, col.g, col.b }
    end

    local panelDisconnect = vgui.Create( "DPanel", panelConnectionTags )
    panelDisconnect:Dock( RIGHT )
    panelDisconnect:SetWide( 295 )
    panelDisconnect:DockPadding( 6, 6, 6, 6 )
    panelDisconnect.Paint = function( s, w, h )
        derma.SkinHook( "Paint", "Frame", s, w, h )
        return true
    end

    local checkDisconnect = vgui.Create( "DCheckBoxLabel", panelDisconnect )
    checkDisconnect:SetText( L"tags.show_leave_messages" )
    checkDisconnect:SetTextColor( COL_WHITE )
    checkDisconnect:SetValue( byConnection.showDisconnect )
    checkDisconnect:SizeToContents()
    checkDisconnect:Dock( TOP )
    checkDisconnect.OnChange = function( _, val ) byConnection.showDisconnect = val end

    local labelLeavePrefix = vgui.Create( "DLabel", panelDisconnect )
    labelLeavePrefix:SetText( L"tags.leave_prefix" )
    labelLeavePrefix:SizeToContents()
    labelLeavePrefix:Dock( TOP )
    labelLeavePrefix:DockMargin( 0, 10, 0, 4 )

    local entryLeavePrefix = vgui.Create( "DTextEntry", panelDisconnect )
    entryLeavePrefix:SetValue( byConnection.leavePrefix or "" )
    entryLeavePrefix:Dock( TOP )
    entryLeavePrefix.OnChange = function() byConnection.leavePrefix = entryLeavePrefix:GetValue() end

    local labelLeaveSuffix = vgui.Create( "DLabel", panelDisconnect )
    labelLeaveSuffix:SetText( L"tags.leave_suffix" )
    labelLeaveSuffix:SizeToContents()
    labelLeaveSuffix:Dock( TOP )
    labelLeaveSuffix:DockMargin( 0, 10, 0, 4 )

    local entryLeaveSuffix = vgui.Create( "DTextEntry", panelDisconnect )
    entryLeaveSuffix:SetValue( byConnection.leaveSuffix or "" )
    entryLeaveSuffix:Dock( TOP )
    entryLeaveSuffix.OnChange = function() byConnection.leaveSuffix = entryLeaveSuffix:GetValue() end

    local leaveColorPicker = vgui.Create( "DColorMixer", panelDisconnect )
    leaveColorPicker:Dock( FILL )
    leaveColorPicker:DockMargin( 0, 8, 0, 8 )
    leaveColorPicker:SetPalette( true )
    leaveColorPicker:SetAlphaBar( false )
    leaveColorPicker:SetWangs( true )
    leaveColorPicker:SetColor( MakeColorFromTbl( byConnection.leaveColor, Color( 255, 80, 95 ) ) )
    leaveColorPicker.ValueChanged = function( _, col )
        byConnection.leaveColor = { col.r, col.g, col.b }
    end

    ----- Apply
    local buttonApply = vgui.Create( "DButton", frame )
    buttonApply:SetIcon( "icon16/accept.png" )
    buttonApply:SetText( L( "tags.apply" ) )
    buttonApply:Dock( BOTTOM )
    buttonApply:SetTall( 28 )

    buttonApply.DoClick = function()
        local data = { connection = byConnection }
        if not table.IsEmpty( byTeam ) then data.byTeam = byTeam end
        if not table.IsEmpty( byId ) then data.byId = byId end
        if not table.IsEmpty( byUserGroup ) then data.byUserGroup = byUserGroup end

        local payload = table.IsEmpty( data ) and "{}" or util.TableToJSON( data )

        Derma_Query( L"tags.apply_query", L"tags.title", L"yes", function()
            net.Start( "customchat.set_tags", false )
            net.WriteString( payload )
            net.SendToServer()
            frame:Close()
        end, L"no" )
    end
end
