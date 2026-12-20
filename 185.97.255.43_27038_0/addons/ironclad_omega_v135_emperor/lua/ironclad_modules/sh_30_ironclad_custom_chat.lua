-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/ironclad_modules/sh_30_ironclad_custom_chat.lua
-- ============================================================================
-- IRONCLAD OMEGA V135 EMPEROR - MODULE 30: IRONCLAD CUSTOM CHAT PRO
-- Официальный модуль чата Ironclad:
--   1. Полный функционал Custom Chat (каналы, ЛС, эмодзи, аватарки, ссылки,
--      спойлеры, markdown, градиенты, радуга, бегущая строка, поиск, вход/выход)
--   2. Безопасность Ironclad Omega (фикс SQLi, XSS, JS-инъекций, антифлуд)
--   3. Красивые ранги (градиенты/кибер-бейджи/блеск) + совместимость с server_tags.json
--   4. Кастомные Rich-теги игрокам от Суперадмина (6 эффектов + функционал)
--   5. 6 фирменных тем оформления на выбор игрока + меню управления !чат
--   6. Периодические авто-оповещения в чат с гибкой настройкой интервала (SQLite)
-- ============================================================================

AddCSLuaFile()

_G.Ironclad = _G.Ironclad or {}
_G.CustomChat = _G.CustomChat or {}
_G._IRONCLAD_CUSTOM_CHAT_ACTIVE = true

local CustomChat = _G.CustomChat

-- Базовые константы CustomChat (100% совместимость)
CustomChat.DATA_DIR = "custom_chat/"
CustomChat.MAX_MESSAGE_LENGTH = 400
CustomChat.MAX_CHANNEL_ID_LENGTH = 200

if CLIENT then
    CustomChat.TEAM_CHAT_LABEL = "custom_chat.team_say"
    CustomChat.TEAM_CHAT_ICON = "icon16/group.png"

    CustomChat.chatFonts = {
        ["monospace"] = "monospace",
        ["lucida"]    = "Lucida Console",
        ["comic"]     = "Comic Sans MS",
        ["arial"]     = "Arial",
        ["calibri"]   = "Calibri",
        ["consolas"]  = "Consolas",
        ["impact"]    = "Impact",
        ["symbol"]    = "Symbol",
        ["helvetica"] = "Helvetica Neue",
        ["sugoe"]     = "Sugoe Script",
        ["roboto"]    = "Roboto",
    }
end

if SERVER then
    CustomChat.LAST_SEEN_TABLE = "customchat_last_seen"
end

-- Проверка прав Суперадмина (через ядро Ironclad)
local function IsSuperOwner( ply )
    if not IsValid( ply ) or not ply:IsPlayer() then return false end
    if _G.Ironclad and isfunction( _G.Ironclad.CanUseOwnerPower ) then
        return _G.Ironclad.CanUseOwnerPower( ply )
    end
    return ply:IsSuperAdmin()
end

function CustomChat.CanSetServerTheme( ply )
    return IsSuperOwner( ply )
end

function CustomChat.CanSetServerEmojis( ply )
    return IsSuperOwner( ply )
end

function CustomChat.CanSetChatTags( ply )
    return IsSuperOwner( ply )
end

-- Серверные и клиентские ConVars (сохранены все оригинальные)
CreateConVar( "custom_chat_safe_mode", "0", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "Enable safe mode to all players. Only show images after clicking them.", 0, 1 )

CreateConVar( "custom_chat_allow_colors", "1", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "Allows the usage of color formatting options.", 0, 1 )

CreateConVar( "custom_chat_max_lines", "6", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "Limits how many lines each message can have.", 1, 10 )

CreateConVar( "custom_chat_enable_absence_messages", "1", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "On first spawn, show messages about when a player was last present on the server.", 0, 1 )

CreateConVar( "custom_chat_absence_mintime", "300", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "Minimum time in seconds to show absence messages. Set to 0 to disable.", 0 )

CreateConVar( "custom_chat_enable_friend_messages", "1", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "Show messages to players when their friends spawn on the server.", 0, 1 )

CreateConVar( "custom_chat_enable_dms", "1", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "Allow players to chat with each other privately.", 0, 1 )

CreateConVar( "custom_chat_always_allow_embeds", "0", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "Allows embeds to be displayed on the chat, even if the message did not come from a player.", 0, 1 )

CreateConVar( "custom_chat_print_chats", "1", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED, FCVAR_NOTIFY ),
    "Print chat messages to the server console.", 0, 1 )

if CLIENT then
    CreateClientConVar( "custom_chat_enable", "1", true, false )
    CreateClientConVar( "custom_chat_show_steamid_on_join_leave", "0", true, false,
        "Should the SteamID be visible when showing join/leave messages?", 0, 1 )
end

if SERVER then
    CreateConVar( "custom_chat_server_log_method", "0", bit.bor( FCVAR_ARCHIVE, FCVAR_NOTIFY ),
        "Set the logging method to be used server-side. 0 for MsgC only, 1 for MsgC & ServerLog, 2 for ServerLog only.", 0, 2 )
end

local COL_LOG_PREFIX = Color( 0, 220, 255 )
local COL_LOG_TEXT   = Color( 255, 255, 255 )

function CustomChat.Print( str, ... )
    local msg = string.format( tostring( str ), ... )
    if SERVER then
        local logMethod = CustomChat.GetConVarInt( "server_log_method", 0 )
        if logMethod > 0 then
            ServerLog( "[Ironclad Chat] " .. msg .. "\n" )
            if logMethod == 2 then return end
        end
    end
    MsgC( COL_LOG_PREFIX, "[Ironclad Chat] ", COL_LOG_TEXT, msg, "\n" )
end

function CustomChat.GetConVarInt( name, default )
    local cvar = GetConVar( "custom_chat_" .. name )
    return cvar and cvar:GetInt() or default
end

function CustomChat.GetConVarBool( name )
    local cvar = GetConVar( "custom_chat_" .. name )
    return cvar and cvar:GetBool()
end

function CustomChat.ToJSON( tbl )
    return util.TableToJSON( tbl ) or "{}"
end

function CustomChat.FromJSON( str )
    if type( str ) ~= "string" or str == "" then
        return {}
    end
    return util.JSONToTable( str ) or {}
end

function CustomChat.EnsureDataDir()
    if not file.IsDir( CustomChat.DATA_DIR, "DATA" ) then
        file.CreateDir( CustomChat.DATA_DIR )
    end
    if SERVER then return end
    local themesDir = CustomChat.DATA_DIR .. "themes/"
    if not file.IsDir( themesDir, "DATA" ) then
        file.CreateDir( themesDir )
    end
end

function CustomChat.LoadDataFile( path )
    return file.Read( CustomChat.DATA_DIR .. path, "DATA" )
end

function CustomChat.SaveDataFile( path, data )
    CustomChat.Print( "%s: сохранено %s", path, string.NiceSize( string.len( data ) ) )
    file.Write( CustomChat.DATA_DIR .. path, data )
end

function CustomChat.IsStringValid( str )
    return type( str ) == "string" and str ~= ""
end

local cleanupLookup = {
    [utf8.char( 0x200b )] = "",
    [utf8.char( 0x200c )] = "",
    [utf8.char( 0x200d )] = "",
    [utf8.char( 0x2060 )] = "",
    [utf8.char( 0x00a0 )] = " ",
    [utf8.char( 0x1680 )] = "  ",
    [utf8.char( 0x2000 )] = "  ",
    [utf8.char( 0x2001 )] = "   ",
    [utf8.char( 0x2002 )] = "  ",
    [utf8.char( 0x2003 )] = "   ",
    [utf8.char( 0x2004 )] = " ",
    [utf8.char( 0x2005 )] = " ",
    [utf8.char( 0x2006 )] = " ",
    [utf8.char( 0x2007 )] = "  ",
    [utf8.char( 0x2008 )] = " ",
    [utf8.char( 0x2009 )] = " ",
    [utf8.char( 0x200a )] = " ",
    [utf8.char( 0x2028 )] = "\n",
    [utf8.char( 0x2029 )] = "\n\n",
    [utf8.char( 0x202f )] = " ",
    [utf8.char( 0x205f )] = " ",
    [utf8.char( 0x3000 )] = "   ",
    [utf8.char( 0x03164 )] = "  ",
    [utf8.char( 0x0e00aa )] = "",
    [utf8.char( 0x03 )] = "^C",
    [utf8.char( 0x2067 )] = "",
}

function CustomChat.CleanupString( str )
    if type( str ) ~= "string" then return "" end
    str = utf8.force( str )
    for code, replacement in pairs( cleanupLookup ) do
        str = str:gsub( code, replacement )
    end
    str = str:gsub( "\n\n+", "\n" )

    local maxLines = CustomChat.GetConVarInt( "max_lines", 6 )
    local breaks = 0
    str = str:gsub( "\n", function()
        breaks = breaks + 1
        return breaks > maxLines and "" or "\n"
    end )

    return string.Trim( str )
end

-- ============================================================================
-- ЗАГРУЗКА КОМПОНЕНТОВ CUSTOM CHAT
-- ============================================================================
if SERVER then
    require( "styled_netprefs" )
    AddCSLuaFile( "includes/modules/styled_netprefs.lua" )

    include( "custom_chat/override_istyping.lua" )
    AddCSLuaFile( "custom_chat/override_istyping.lua" )

    include( "custom_chat/server/main.lua" )
    include( "custom_chat/server/net_config.lua" )
    include( "custom_chat/server/net_messages.lua" )
    include( "custom_chat/server/player_spawn.lua" )

    AddCSLuaFile( "custom_chat/client/config.lua" )
    AddCSLuaFile( "custom_chat/client/main.lua" )
    AddCSLuaFile( "custom_chat/client/block_types.lua" )
    AddCSLuaFile( "custom_chat/client/emojis.lua" )
    AddCSLuaFile( "custom_chat/client/highlighter.lua" )
    AddCSLuaFile( "custom_chat/client/join_leave.lua" )
    AddCSLuaFile( "custom_chat/client/parser.lua" )
    AddCSLuaFile( "custom_chat/client/tags.lua" )
    AddCSLuaFile( "custom_chat/client/theme.lua" )
    AddCSLuaFile( "custom_chat/client/whitelist.lua" )

    AddCSLuaFile( "custom_chat/client/vgui/chat_frame.lua" )
    AddCSLuaFile( "custom_chat/client/vgui/chat_history.lua" )
    AddCSLuaFile( "custom_chat/client/vgui/chat_channel_button.lua" )
    AddCSLuaFile( "custom_chat/client/vgui/tag_parts_editor.lua" )
    AddCSLuaFile( "custom_chat/client/vgui/theme_editor.lua" )
end

if CLIENT then
    require( "styled_netprefs" )
    include( "custom_chat/override_istyping.lua" )

    include( "custom_chat/client/config.lua" )
    include( "custom_chat/client/main.lua" )
    include( "custom_chat/client/block_types.lua" )
    include( "custom_chat/client/emojis.lua" )
    include( "custom_chat/client/highlighter.lua" )
    include( "custom_chat/client/join_leave.lua" )
    include( "custom_chat/client/parser.lua" )
    include( "custom_chat/client/tags.lua" )
    include( "custom_chat/client/theme.lua" )
    include( "custom_chat/client/whitelist.lua" )

    include( "custom_chat/client/vgui/chat_frame.lua" )
    include( "custom_chat/client/vgui/chat_history.lua" )
    include( "custom_chat/client/vgui/chat_channel_button.lua" )
    include( "custom_chat/client/vgui/tag_parts_editor.lua" )
    include( "custom_chat/client/vgui/theme_editor.lua" )
end

-- ============================================================================
-- СЕРВЕРНАЯ ЛОГИКА: RICH-ТЕГИ ИГРОКОВ + ПЕРИОДИЧЕСКИЕ ОПОВЕЩЕНИЯ + !ЧАТ
-- ============================================================================
if SERVER then
    local function RegNet( name, opts )
        if _G.IroncladAPI and isfunction( _G.IroncladAPI.RegisterNetChannel ) then
            _G.IroncladAPI.RegisterNetChannel( name, opts )
        else
            util.AddNetworkString( name )
        end
    end

    RegNet( "IC_Chat_OpenMenu",        { large = false } )
    RegNet( "IC_Chat_SyncRichTags",    { large = true } )
    RegNet( "IC_Chat_SaveRichTag",     { large = false, internal = true } )
    RegNet( "IC_Chat_DeleteRichTag",   { large = false, internal = true } )
    RegNet( "IC_Chat_SyncAdverts",     { large = true,  internal = true } )
    RegNet( "IC_Chat_SaveAdvert",      { large = false, internal = true } )
    RegNet( "IC_Chat_DeleteAdvert",    { large = false, internal = true } )
    RegNet( "IC_Chat_TestAdvert",      { large = false, internal = true } )
    RegNet( "IC_Chat_AdvertBroadcast", { large = false } )
    RegNet( "IC_Chat_SetConVar",       { large = false, internal = true } )

    -- Повторная регистрация всех каналов после загрузки sv_01_ironclad_omega.lua (т.к. sh_* грузится раньше sv_*)
    local ALL_CHAT_CHANNELS = {
        { "netprefs.sync_value",       { large = true } },
        { "customchat.say",            { large = false } },
        { "customchat.player_spawned", { large = false } },
        { "customchat.set_theme",      { large = true, internal = true } },
        { "customchat.set_emojis",     { large = true, internal = true } },
        { "customchat.set_tags",       { large = true, internal = true } },
        { "IC_Chat_OpenMenu",          { large = false } },
        { "IC_Chat_SyncRichTags",      { large = true } },
        { "IC_Chat_SaveRichTag",       { large = false, internal = true } },
        { "IC_Chat_DeleteRichTag",     { large = false, internal = true } },
        { "IC_Chat_SyncAdverts",       { large = true, internal = true } },
        { "IC_Chat_SaveAdvert",        { large = false, internal = true } },
        { "IC_Chat_DeleteAdvert",      { large = false, internal = true } },
        { "IC_Chat_TestAdvert",        { large = false, internal = true } },
        { "IC_Chat_AdvertBroadcast",   { large = false } },
        { "IC_Chat_SetConVar",         { large = false, internal = true } },
    }
    local function RegisterAllWithIroncladAPI()
        if not ( _G.IroncladAPI and isfunction( _G.IroncladAPI.RegisterNetChannel ) ) then return end
        for i = 1, #ALL_CHAT_CHANNELS do
            _G.IroncladAPI.RegisterNetChannel( ALL_CHAT_CHANNELS[i][1], ALL_CHAT_CHANNELS[i][2] )
        end
    end
    timer.Simple( 0, RegisterAllWithIroncladAPI )
    hook.Add( "InitPostEntity", "Ironclad_CustomChat_RegisterAllNet", RegisterAllWithIroncladAPI )

    local function CheckCD( ply, key, cd )
        local now = CurTime()
        ply._icChatModCD = ply._icChatModCD or {}
        if ( ply._icChatModCD[key] or 0 ) > now then return false end
        ply._icChatModCD[key] = now + ( cd or 0.35 )
        return true
    end

    local function SendNotify( ply, msg, kind )
        if _G.Ironclad and isfunction( _G.Ironclad.SendNotify ) then
            _G.Ironclad.SendNotify( ply, msg, kind or "info", 5 )
        else
            ply:ChatPrint( "[Ironclad Chat] " .. tostring( msg ) )
        end
    end

    local function SafeColorTbl( tbl, def )
        if not istable( tbl ) then return def end
        return {
            math.Clamp( math.floor( tonumber( tbl[1] or tbl.r ) or def[1] ), 0, 255 ),
            math.Clamp( math.floor( tonumber( tbl[2] or tbl.g ) or def[2] ), 0, 255 ),
            math.Clamp( math.floor( tonumber( tbl[3] or tbl.b ) or def[3] ), 0, 255 ),
        }
    end

    local VALID_STYLES = {
        solid = true, gradient = true, rainbow = true,
        pulse = true, shine = true, cyber = true,
    }
    local VALID_ADV_STYLES = {
        cyber = true, gradient = true, pulse = true, normal = true, marquee = true,
    }
    local VALID_SOUNDS = {
        [""] = true,
        ["buttons/lightswitch2.wav"] = true,
        ["ui/buttonclick.wav"] = true,
        ["ambient/water/drip1.wav"] = true,
        ["garrysmod/balloon_pop_cute.wav"] = true,
        ["buttons/blip1.wav"] = true,
    }
    local VALID_ICONS = {
        [""] = true,
        [":star2:"] = true,
        [":fire:"] = true,
        [":gem:"] = true,
        [":zap:"] = true,
        [":sparkles:"] = true,
        [":heart:"] = true,
        [":key:"] = true,
        [":100:"] = true,
        [":rocket:"] = true,
    }

    -- ------------------------------------------------------------------------
    -- 1. SQLITE: КАСТОМНЫЕ RICH-ТЕГИ ИГРОКОВ
    -- ------------------------------------------------------------------------
    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironclad_chat_rich_tags (
            steamid TEXT NOT NULL PRIMARY KEY,
            nick_hint TEXT NOT NULL DEFAULT '',
            tag TEXT NOT NULL DEFAULT '',
            style TEXT NOT NULL DEFAULT 'gradient',
            color1 TEXT NOT NULL DEFAULT '[0,220,255]',
            color2 TEXT NOT NULL DEFAULT '[185,85,255]',
            icon TEXT NOT NULL DEFAULT '',
            use_name_color INTEGER NOT NULL DEFAULT 0,
            name_color TEXT NOT NULL DEFAULT '[255,255,255]',
            use_msg_color INTEGER NOT NULL DEFAULT 0,
            msg_color TEXT NOT NULL DEFAULT '[255,255,255]',
            bold_msg INTEGER NOT NULL DEFAULT 0,
            show_rank INTEGER NOT NULL DEFAULT 1,
            sound TEXT NOT NULL DEFAULT ''
        )
    ]])

    CustomChat.RichTags = {}

    local function LoadRichTags()
        CustomChat.RichTags = {}
        local rows = sql.Query( "SELECT * FROM ironclad_chat_rich_tags" )
        if not istable( rows ) then return end
        for i = 1, #rows do
            local r = rows[i]
            local sid = tostring( r.steamid or "" )
            if sid ~= "" then
                CustomChat.RichTags[sid] = {
                    steamid        = sid,
                    nick_hint      = tostring( r.nick_hint or "" ),
                    tag            = tostring( r.tag or "" ),
                    style          = VALID_STYLES[r.style] and r.style or "solid",
                    color1         = SafeColorTbl( CustomChat.FromJSON( r.color1 ), { 0, 220, 255 } ),
                    color2         = SafeColorTbl( CustomChat.FromJSON( r.color2 ), { 185, 85, 255 } ),
                    icon           = VALID_ICONS[r.icon] and r.icon or "",
                    use_name_color = tonumber( r.use_name_color ) == 1,
                    name_color     = SafeColorTbl( CustomChat.FromJSON( r.name_color ), { 255, 255, 255 } ),
                    use_msg_color  = tonumber( r.use_msg_color ) == 1,
                    msg_color      = SafeColorTbl( CustomChat.FromJSON( r.msg_color ), { 255, 255, 255 } ),
                    bold_msg       = tonumber( r.bold_msg ) == 1,
                    show_rank      = tonumber( r.show_rank ) ~= 0,
                    sound          = VALID_SOUNDS[r.sound] and r.sound or "",
                }
            end
        end
    end
    LoadRichTags()

    local function SyncRichTags( target )
        local raw = CustomChat.ToJSON( CustomChat.RichTags )
        local comp = util.Compress( raw )
        if not comp or #comp > 60000 then return end
        net.Start( "IC_Chat_SyncRichTags", false )
        net.WriteUInt( #comp, 16 )
        net.WriteData( comp, #comp )
        if IsValid( target ) then
            net.Send( target )
        else
            net.Broadcast()
        end
    end

    net.Receive( "IC_Chat_SaveRichTag", function( _, ply )
        if not IsValid( ply ) or not ply:IsPlayer() then return end
        if not CheckCD( ply, "save_tag", 0.35 ) then return end
        if not IsSuperOwner( ply ) then
            SendNotify( ply, "Только Суперадмин может выдавать кастомные теги.", "error" )
            return
        end

        local raw = net.ReadString()
        if type( raw ) ~= "string" or #raw == 0 or #raw > 4096 then return end
        local d = CustomChat.FromJSON( raw )
        if not istable( d ) then return end

        local sid = string.Trim( tostring( d.steamid or "" ) )
        if sid == "" or util.SteamIDTo64( sid ) == "0" then
            SendNotify( ply, "Некорректный SteamID!", "error" )
            return
        end

        local tagText = string.Trim( string.Left( tostring( d.tag or "" ), 48 ) )
        if tagText == "" then
            SendNotify( ply, "Текст тега не может быть пустым.", "error" )
            return
        end

        local nickHint = string.Trim( string.Left( tostring( d.nick_hint or "" ), 64 ) )
        local onlinePly = player.GetBySteamID( sid )
        if IsValid( onlinePly ) then
            nickHint = onlinePly:Nick()
        end

        local style = VALID_STYLES[d.style] and d.style or "gradient"
        local c1 = SafeColorTbl( d.color1, { 0, 220, 255 } )
        local c2 = SafeColorTbl( d.color2, { 185, 85, 255 } )
        local icon = VALID_ICONS[d.icon] and d.icon or ""
        local useNameCol = tobool( d.use_name_color )
        local nameCol = SafeColorTbl( d.name_color, { 255, 255, 255 } )
        local useMsgCol = tobool( d.use_msg_color )
        local msgCol = SafeColorTbl( d.msg_color, { 255, 255, 255 } )
        local boldMsg = tobool( d.bold_msg )
        local showRank = ( d.show_rank ~= false )
        local snd = VALID_SOUNDS[d.sound] and d.sound or ""

        local q = string.format(
            "INSERT OR REPLACE INTO ironclad_chat_rich_tags (steamid, nick_hint, tag, style, color1, color2, icon, use_name_color, name_color, use_msg_color, msg_color, bold_msg, show_rank, sound) VALUES (%s,%s,%s,%s,%s,%s,%s,%d,%s,%d,%s,%d,%d,%s)",
            sql.SQLStr( sid ),
            sql.SQLStr( nickHint ),
            sql.SQLStr( tagText ),
            sql.SQLStr( style ),
            sql.SQLStr( CustomChat.ToJSON( c1 ) ),
            sql.SQLStr( CustomChat.ToJSON( c2 ) ),
            sql.SQLStr( icon ),
            useNameCol and 1 or 0,
            sql.SQLStr( CustomChat.ToJSON( nameCol ) ),
            useMsgCol and 1 or 0,
            sql.SQLStr( CustomChat.ToJSON( msgCol ) ),
            boldMsg and 1 or 0,
            showRank and 1 or 0,
            sql.SQLStr( snd )
        )
        sql.Query( q )

        CustomChat.RichTags[sid] = {
            steamid = sid, nick_hint = nickHint, tag = tagText, style = style,
            color1 = c1, color2 = c2, icon = icon,
            use_name_color = useNameCol, name_color = nameCol,
            use_msg_color = useMsgCol, msg_color = msgCol,
            bold_msg = boldMsg, show_rank = showRank, sound = snd,
        }

        SyncRichTags()
        SendNotify( ply, "Кастомный тег '" .. tagText .. "' сохранён для " .. ( nickHint ~= "" and nickHint or sid ) .. ".", "success" )
    end )

    net.Receive( "IC_Chat_DeleteRichTag", function( _, ply )
        if not IsValid( ply ) or not ply:IsPlayer() then return end
        if not CheckCD( ply, "del_tag", 0.35 ) then return end
        if not IsSuperOwner( ply ) then return end

        local sid = string.Trim( net.ReadString() or "" )
        if sid == "" or #sid > 64 then return end

        sql.Query( "DELETE FROM ironclad_chat_rich_tags WHERE steamid = " .. sql.SQLStr( sid ) )
        CustomChat.RichTags[sid] = nil
        SyncRichTags()
        SendNotify( ply, "Кастомный тег удалён (" .. sid .. ").", "info" )
    end )

    -- ------------------------------------------------------------------------
    -- 2. SQLITE: ПЕРИОДИЧЕСКИЕ ОПОВЕЩЕНИЯ В ЧАТ (AUTO-ADVERTS)
    -- ------------------------------------------------------------------------
    sql.Query([[
        CREATE TABLE IF NOT EXISTS ironclad_chat_adverts (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            enabled INTEGER NOT NULL DEFAULT 1,
            prefix TEXT NOT NULL DEFAULT '[СЕРВЕР]',
            text TEXT NOT NULL DEFAULT '',
            interval_sec INTEGER NOT NULL DEFAULT 300,
            style TEXT NOT NULL DEFAULT 'cyber',
            prefix_col TEXT NOT NULL DEFAULT '[0,220,255]',
            text_col TEXT NOT NULL DEFAULT '[238,244,255]'
        )
    ]])

    CustomChat.Adverts = {}

    local DEFAULT_ADVERTS = {
        { enabled = 1, prefix = "[НАВИГАТОР]", text = "Нажми [F7], чтобы открыть Навигатор Сервера — кланы, дуэли, гайды и команды в одном месте!", interval_sec = 420, style = "cyber", prefix_col = { 0, 220, 255 }, text_col = { 235, 244, 255 } },
        { enabled = 1, prefix = "[{SHOP}]",    text = "Загляни в {SHOP} на [F3]: 3D-примерка аксессуаров, питомцы, радио и рынок игроков за {CURRENCY}!", interval_sec = 540, style = "gradient", prefix_col = { 255, 200, 55 }, text_col = { 250, 246, 232 } },
        { enabled = 1, prefix = "[ЧАТ]",       text = "Настрой тему оформления чата, размер шрифта и звуки под себя командой !чат.", interval_sec = 600, style = "cyber", prefix_col = { 175, 95, 255 }, text_col = { 242, 238, 255 } },
        { enabled = 1, prefix = "[ПОМОЩЬ]",    text = "Есть вопрос по серверу? Подойди к Мике или открой !мика. Режим строителя без PvP: !build | Поднять FPS: !fps.", interval_sec = 720, style = "pulse", prefix_col = { 45, 235, 145 }, text_col = { 236, 255, 246 } },
    }

    local function LoadAdverts()
        CustomChat.Adverts = {}
        local rows = sql.Query( "SELECT * FROM ironclad_chat_adverts ORDER BY id ASC" )
        if istable( rows ) and #rows > 0 then
            local now = CurTime()
            for i = 1, #rows do
                local r = rows[i]
                local interval = math.Clamp( math.floor( tonumber( r.interval_sec ) or 300 ), 30, 10800 )
                CustomChat.Adverts[#CustomChat.Adverts + 1] = {
                    id           = tonumber( r.id ) or i,
                    enabled      = tonumber( r.enabled ) ~= 0,
                    prefix       = tostring( r.prefix or "[ИНФО]" ),
                    text         = tostring( r.text or "" ),
                    interval_sec = interval,
                    style        = VALID_ADV_STYLES[r.style] and r.style or "cyber",
                    prefix_col   = SafeColorTbl( CustomChat.FromJSON( r.prefix_col ), { 0, 220, 255 } ),
                    text_col     = SafeColorTbl( CustomChat.FromJSON( r.text_col ), { 238, 244, 255 } ),
                    next_run     = now + math.min( interval, 60 + i * 45 ),
                }
            end
        else
            for i = 1, #DEFAULT_ADVERTS do
                local a = DEFAULT_ADVERTS[i]
                sql.Query( string.format(
                    "INSERT INTO ironclad_chat_adverts (enabled, prefix, text, interval_sec, style, prefix_col, text_col) VALUES (%d,%s,%s,%d,%s,%s,%s)",
                    a.enabled,
                    sql.SQLStr( a.prefix ),
                    sql.SQLStr( a.text ),
                    a.interval_sec,
                    sql.SQLStr( a.style ),
                    sql.SQLStr( CustomChat.ToJSON( a.prefix_col ) ),
                    sql.SQLStr( CustomChat.ToJSON( a.text_col ) )
                ) )
            end
            LoadAdverts()
        end
    end
    LoadAdverts()

    local function ExpandVars( str )
        local shopName = ( _G.Ironclad and isfunction( _G.Ironclad.GetShopName ) ) and _G.Ironclad.GetShopName() or "DedShop"
        local curName  = ( _G.Ironclad and isfunction( _G.Ironclad.GetCurrencyName ) ) and _G.Ironclad.GetCurrencyName() or "поинтов"
        local srvName  = ( _G.Ironclad and _G.Ironclad.Settings and _G.Ironclad.Settings.server_name ) or "ДЕДУШКА | ПЕСОЧНИЦА"
        local online   = tostring( player.GetCount() )

        str = string.gsub( str, "{SHOP}", shopName )
        str = string.gsub( str, "{CURRENCY}", curName )
        str = string.gsub( str, "{SERVER}", tostring( srvName ) )
        str = string.gsub( str, "{ONLINE}", online )
        return str
    end

    local function BroadcastAdvert( adv )
        if not istable( adv ) or adv.text == "" then return end
        local pref = ExpandVars( tostring( adv.prefix or "[ИНФО]" ) )
        local msg  = ExpandVars( tostring( adv.text or "" ) )
        local pc   = adv.prefix_col or { 0, 220, 255 }
        local tc   = adv.text_col or { 238, 244, 255 }

        net.Start( "IC_Chat_AdvertBroadcast", false )
        net.WriteString( pref )
        net.WriteString( msg )
        net.WriteString( adv.style or "cyber" )
        net.WriteUInt( pc[1] or 0, 8 )
        net.WriteUInt( pc[2] or 220, 8 )
        net.WriteUInt( pc[3] or 255, 8 )
        net.WriteUInt( tc[1] or 238, 8 )
        net.WriteUInt( tc[2] or 244, 8 )
        net.WriteUInt( tc[3] or 255, 8 )
        net.Broadcast()
    end

    local function SendAdvertsToAdmin( ply )
        if not IsValid( ply ) or not IsSuperOwner( ply ) then return end
        local out = {}
        for i = 1, #CustomChat.Adverts do
            local a = CustomChat.Adverts[i]
            out[i] = {
                id = a.id, enabled = a.enabled, prefix = a.prefix,
                text = a.text, interval_sec = a.interval_sec, style = a.style,
                prefix_col = a.prefix_col, text_col = a.text_col,
            }
        end
        local comp = util.Compress( CustomChat.ToJSON( out ) )
        if not comp or #comp > 60000 then return end
        net.Start( "IC_Chat_SyncAdverts", false )
        net.WriteUInt( #comp, 16 )
        net.WriteData( comp, #comp )
        net.Send( ply )
    end

    -- Один лёгкий таймер на все оповещения (проверка раз в 5 секунд)
    timer.Create( "Ironclad_CustomChat_AdvertsLoop", 5, 0, function()
        if player.GetCount() == 0 then return end
        local now = CurTime()
        for i = 1, #CustomChat.Adverts do
            local a = CustomChat.Adverts[i]
            if a.enabled and a.text ~= "" and now >= ( a.next_run or 0 ) then
                a.next_run = now + math.Clamp( tonumber( a.interval_sec ) or 300, 30, 10800 )
                BroadcastAdvert( a )
                break -- Не более 1 оповещения за один тик таймера (защита от спама пачкой)
            end
        end
    end )

    net.Receive( "IC_Chat_SaveAdvert", function( _, ply )
        if not IsValid( ply ) or not ply:IsPlayer() then return end
        if not CheckCD( ply, "save_adv", 0.35 ) then return end
        if not IsSuperOwner( ply ) then
            SendNotify( ply, "Только Суперадмин может настраивать оповещения.", "error" )
            return
        end

        local raw = net.ReadString()
        if type( raw ) ~= "string" or #raw == 0 or #raw > 4096 then return end
        local d = CustomChat.FromJSON( raw )
        if not istable( d ) then return end

        local text = string.Trim( string.Left( tostring( d.text or "" ), 340 ) )
        if text == "" then
            SendNotify( ply, "Текст оповещения не может быть пустым.", "error" )
            return
        end

        local id = math.floor( tonumber( d.id ) or 0 )
        local enabled = ( d.enabled ~= false )
        local prefix = string.Trim( string.Left( tostring( d.prefix or "[ИНФО]" ), 40 ) )
        if prefix == "" then prefix = "[ИНФО]" end
        local interval = math.Clamp( math.floor( tonumber( d.interval_sec ) or 300 ), 30, 10800 )
        local style = VALID_ADV_STYLES[d.style] and d.style or "cyber"
        local pCol = SafeColorTbl( d.prefix_col, { 0, 220, 255 } )
        local tCol = SafeColorTbl( d.text_col, { 238, 244, 255 } )

        if id > 0 then
            sql.Query( string.format(
                "UPDATE ironclad_chat_adverts SET enabled=%d, prefix=%s, text=%s, interval_sec=%d, style=%s, prefix_col=%s, text_col=%s WHERE id=%d",
                enabled and 1 or 0,
                sql.SQLStr( prefix ),
                sql.SQLStr( text ),
                interval,
                sql.SQLStr( style ),
                sql.SQLStr( CustomChat.ToJSON( pCol ) ),
                sql.SQLStr( CustomChat.ToJSON( tCol ) ),
                id
            ) )
        else
            if #CustomChat.Adverts >= 40 then
                SendNotify( ply, "Достигнут лимит оповещений (40 шт.).", "error" )
                return
            end
            sql.Query( string.format(
                "INSERT INTO ironclad_chat_adverts (enabled, prefix, text, interval_sec, style, prefix_col, text_col) VALUES (%d,%s,%s,%d,%s,%s,%s)",
                enabled and 1 or 0,
                sql.SQLStr( prefix ),
                sql.SQLStr( text ),
                interval,
                sql.SQLStr( style ),
                sql.SQLStr( CustomChat.ToJSON( pCol ) ),
                sql.SQLStr( CustomChat.ToJSON( tCol ) )
            ) )
        end

        LoadAdverts()
        SendAdvertsToAdmin( ply )
        SendNotify( ply, "Оповещение сохранено (интервал: " .. math.Round( interval / 60, 1 ) .. " мин).", "success" )
    end )

    net.Receive( "IC_Chat_DeleteAdvert", function( _, ply )
        if not IsValid( ply ) or not ply:IsPlayer() then return end
        if not CheckCD( ply, "del_adv", 0.35 ) then return end
        if not IsSuperOwner( ply ) then return end

        local id = net.ReadUInt( 16 )
        if not id or id == 0 then return end

        sql.Query( "DELETE FROM ironclad_chat_adverts WHERE id = " .. id )
        LoadAdverts()
        SendAdvertsToAdmin( ply )
        SendNotify( ply, "Оповещение #" .. id .. " удалено.", "info" )
    end )

    net.Receive( "IC_Chat_TestAdvert", function( _, ply )
        if not IsValid( ply ) or not ply:IsPlayer() then return end
        if not CheckCD( ply, "test_adv", 1.5 ) then return end
        if not IsSuperOwner( ply ) then return end

        local id = net.ReadUInt( 16 )
        for i = 1, #CustomChat.Adverts do
            if CustomChat.Adverts[i].id == id then
                BroadcastAdvert( CustomChat.Adverts[i] )
                SendNotify( ply, "Тестовое оповещение #" .. id .. " отправлено в чат.", "success" )
                return
            end
        end
    end )

    -- Безопасное переключение серверных ConVars чата Суперадмином
    local ALLOWED_CVARS = {
        ["custom_chat_safe_mode"]               = { 0, 1 },
        ["custom_chat_allow_colors"]            = { 0, 1 },
        ["custom_chat_enable_dms"]              = { 0, 1 },
        ["custom_chat_enable_friend_messages"]  = { 0, 1 },
        ["custom_chat_enable_absence_messages"] = { 0, 1 },
        ["custom_chat_print_chats"]             = { 0, 1 },
        ["custom_chat_max_lines"]               = { 1, 10 },
    }

    net.Receive( "IC_Chat_SetConVar", function( _, ply )
        if not IsValid( ply ) or not ply:IsPlayer() then return end
        if not CheckCD( ply, "set_cvar", 0.2 ) then return end
        if not IsSuperOwner( ply ) then return end

        local name = net.ReadString()
        local val  = net.ReadInt( 16 )
        local lim  = ALLOWED_CVARS[name]
        if not lim then return end

        val = math.Clamp( val, lim[1], lim[2] )
        RunConsoleCommand( name, tostring( val ) )
        SendNotify( ply, "Параметр " .. name .. " = " .. val, "success" )
    end )

    -- Синхронизация Rich-тегов при входе игрока
    hook.Add( "PlayerInitialSpawn", "IroncladChat_SyncRichTagsOnJoin", function( ply )
        timer.Simple( 4, function()
            if IsValid( ply ) and not ply:IsBot() then
                SyncRichTags( ply )
            end
        end )
    end )

    -- Команда открытия меню !чат / /чат / !chat / /chat
    local CHAT_MENU_CMDS = {
        ["!чат"] = true, ["/чат"] = true,
        ["!chat"] = true, ["/chat"] = true,
    }

    hook.Add( "PlayerSay", "IroncladChat_OpenMenuCmd", function( ply, text )
        if not IsValid( ply ) then return end
        local low = string.lower( string.Trim( tostring( text or "" ) ) )
        if CHAT_MENU_CMDS[low] then
            if IsSuperOwner( ply ) then
                SendAdvertsToAdmin( ply )
            end
            net.Start( "IC_Chat_OpenMenu", false )
            net.Send( ply )
            return ""
        end
    end )

    CustomChat.Print( "Модуль Ironclad Custom Chat PRO успешно загружен (SERVER)." )
    return
end

-- ============================================================================
-- КЛИЕНТСКАЯ ЧАСТЬ: СИНХРОНИЗАЦИЯ, ПРИЁМ ОПОВЕЩЕНИЙ И НЕОНОВОЕ МЕНЮ !ЧАТ
-- ============================================================================
CustomChat.RichTags = CustomChat.RichTags or {}
CustomChat.ClientAdverts = CustomChat.ClientAdverts or {}

net.Receive( "IC_Chat_SyncRichTags", function()
    local len = net.ReadUInt( 16 )
    if not len or len == 0 or len > 60000 then return end
    local raw = util.Decompress( net.ReadData( len ) )
    local tbl = raw and CustomChat.FromJSON( raw )
    if istable( tbl ) then
        CustomChat.RichTags = tbl
        if IsValid( CustomChat._menuFrame ) and isfunction( CustomChat._menuFrame._RefreshRichTags ) then
            CustomChat._menuFrame._RefreshRichTags()
        end
    end
end )

net.Receive( "IC_Chat_SyncAdverts", function()
    local len = net.ReadUInt( 16 )
    if not len or len == 0 or len > 60000 then return end
    local raw = util.Decompress( net.ReadData( len ) )
    local tbl = raw and CustomChat.FromJSON( raw )
    if istable( tbl ) then
        CustomChat.ClientAdverts = tbl
        if IsValid( CustomChat._menuFrame ) and isfunction( CustomChat._menuFrame._RefreshAdverts ) then
            CustomChat._menuFrame._RefreshAdverts()
        end
    end
end )

net.Receive( "IC_Chat_AdvertBroadcast", function()
    local pref  = net.ReadString()
    local msg   = net.ReadString()
    local style = net.ReadString()
    local pr, pg, pb = net.ReadUInt( 8 ), net.ReadUInt( 8 ), net.ReadUInt( 8 )
    local tr, tg, tb = net.ReadUInt( 8 ), net.ReadUInt( 8 ), net.ReadUInt( 8 )

    local pCol = Color( pr, pg, pb )
    local tCol = Color( tr, tg, tb )

    if style == "marquee" then
        chat.AddText( pCol, "[[" .. pref .. " " .. msg .. "]]" )
    elseif style == "cyber" then
        chat.AddText(
            { blockType = "ic_tag_cyber", blockValue = { text = pref, c1 = pCol } },
            tCol, msg
        )
    elseif style == "gradient" then
        local c2 = Color( math.min( pr + 70, 255 ), math.min( pg + 70, 255 ), math.min( pb + 70, 255 ) )
        chat.AddText(
            { blockType = "ic_tag_gradient", blockValue = { text = pref, c1 = pCol, c2 = c2 } },
            " ", tCol, msg
        )
    elseif style == "pulse" then
        chat.AddText(
            { blockType = "ic_tag_pulse", blockValue = { text = pref, c1 = pCol } },
            " ", tCol, msg
        )
    else
        chat.AddText( pCol, pref .. " ", tCol, msg )
    end
end )

-- Шрифты меню !чат (кэшируются 1 раз, extended = true для кириллицы)
surface.CreateFont( "IC_ChatMenu_Title", { font = "Roboto", size = 20, weight = 700, extended = true } )
surface.CreateFont( "IC_ChatMenu_Sub",   { font = "Roboto", size = 15, weight = 600, extended = true } )
surface.CreateFont( "IC_ChatMenu_Text",  { font = "Roboto", size = 14, weight = 500, extended = true } )
surface.CreateFont( "IC_ChatMenu_Small", { font = "Roboto", size = 13, weight = 400, extended = true } )

-- Кэшированные цвета для меню (0 аллокаций в Paint)
local MC_BG      = Color( 10, 14, 24, 248 )
local MC_HEADER  = Color( 14, 20, 34, 252 )
local MC_PANEL   = Color( 18, 25, 42, 238 )
local MC_CARD    = Color( 23, 33, 54, 235 )
local MC_CARD_H  = Color( 30, 44, 72, 245 )
local MC_ACCENT  = Color( 0, 220, 255, 255 )
local MC_ACCENT2 = Color( 175, 95, 255, 255 )
local MC_GREEN   = Color( 45, 230, 145, 255 )
local MC_RED     = Color( 255, 70, 95, 255 )
local MC_GOLD    = Color( 255, 205, 65, 255 )
local MC_TEXT    = Color( 238, 245, 255, 255 )
local MC_MUTED   = Color( 148, 168, 198, 255 )
local MC_BORDER  = Color( 0, 220, 255, 75 )
local MC_DARK    = Color( 8, 11, 19, 230 )

local QUICK_COLORS = {
    { name = "Циан",      col = { 0, 220, 255 } },
    { name = "Фиолет",    col = { 185, 85, 255 } },
    { name = "Золото",    col = { 255, 205, 65 } },
    { name = "Алый",      col = { 255, 65, 90 } },
    { name = "Изумруд",   col = { 45, 235, 145 } },
    { name = "Оранжевый", col = { 255, 145, 35 } },
    { name = "Розовый",   col = { 255, 95, 185 } },
    { name = "Белый",     col = { 242, 246, 255 } },
}

local STYLE_OPTIONS = {
    { id = "gradient", name = "Градиент (2 цвета)" },
    { id = "cyber",    name = "Кибер-бейдж (рамка)" },
    { id = "rainbow",  name = "Переливающаяся радуга" },
    { id = "pulse",    name = "Неоновая пульсация" },
    { id = "shine",    name = "Золотой / Неоновый блеск" },
    { id = "solid",    name = "Однотонный цвет" },
}

local ICON_OPTIONS = {
    { id = "",           name = "Без иконки" },
    { id = ":star2:",    name = "Звезда (:star2:)" },
    { id = ":fire:",     name = "Огонь (:fire:)" },
    { id = ":gem:",      name = "Алмаз (:gem:)" },
    { id = ":zap:",      name = "Молния (:zap:)" },
    { id = ":sparkles:", name = "Искры (:sparkles:)" },
    { id = ":heart:",    name = "Сердце (:heart:)" },
    { id = ":key:",      name = "Ключ (:key:)" },
    { id = ":100:",      name = "100 (:100:)" },
    { id = ":rocket:",   name = "Ракета (:rocket:)" },
}

local SOUND_OPTIONS = {
    { id = "",                               name = "Без звука" },
    { id = "buttons/lightswitch2.wav",       name = "Мягкий клик" },
    { id = "ui/buttonclick.wav",             name = "Клик интерфейса" },
    { id = "ambient/water/drip1.wav",        name = "Капля (мягкий)" },
    { id = "buttons/blip1.wav",              name = "Неон-пинг" },
    { id = "garrysmod/balloon_pop_cute.wav", name = "Хлопок" },
}

local ADV_STYLE_OPTIONS = {
    { id = "cyber",    name = "Кибер-бейдж" },
    { id = "gradient", name = "Градиентный префикс" },
    { id = "pulse",    name = "Неоновая пульсация" },
    { id = "normal",   name = "Классический" },
    { id = "marquee",  name = "Бегущая строка" },
}

local function MakeNeonButton( parent, text, accentCol, onClick )
    local btn = vgui.Create( "DButton", parent )
    btn:SetText( "" )
    btn:SetCursor( "hand" )
    btn._label = text
    btn._accent = accentCol or MC_ACCENT
    btn.Paint = function( s, w, h )
        local hov = s:IsHovered()
        draw.RoundedBox( 6, 0, 0, w, h, hov and MC_CARD_H or MC_CARD )
        surface.SetDrawColor( s._accent.r, s._accent.g, s._accent.b, hov and 220 or 110 )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
        draw.SimpleText( s._label, "IC_ChatMenu_Text", w * 0.5, h * 0.5, hov and MC_TEXT or s._accent, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    btn.DoClick = onClick
    return btn
end

local function MakeColorStrip( parent, currentTbl, onPick )
    local strip = vgui.Create( "DPanel", parent )
    strip:SetTall( 26 )
    strip:SetPaintBackground( false )
    for i = 1, #QUICK_COLORS do
        local qc = QUICK_COLORS[i]
        local sw = vgui.Create( "DButton", strip )
        sw:SetText( "" )
        sw:SetWide( 26 )
        sw:Dock( LEFT )
        sw:DockMargin( 0, 0, 4, 0 )
        sw:SetTooltip( qc.name )
        sw._c = Color( qc.col[1], qc.col[2], qc.col[3] )
        sw.Paint = function( s, w, h )
            draw.RoundedBox( 4, 0, 0, w, h, s._c )
            if s:IsHovered() then
                surface.SetDrawColor( 255, 255, 255, 255 )
                surface.DrawOutlinedRect( 0, 0, w, h, 2 )
            end
        end
        sw.DoClick = function()
            onPick( { qc.col[1], qc.col[2], qc.col[3] } )
        end
    end

    local btnCustom = MakeNeonButton( strip, "RGB...", MC_MUTED, function()
        local pop = vgui.Create( "DFrame" )
        pop:SetSize( 260, 260 )
        pop:SetTitle( "Выбор цвета" )
        pop:Center()
        pop:MakePopup()
        local mix = vgui.Create( "DColorMixer", pop )
        mix:Dock( FILL )
        mix:SetAlphaBar( false )
        mix:SetColor( Color( currentTbl[1] or 0, currentTbl[2] or 220, currentTbl[3] or 255 ) )
        local ok = vgui.Create( "DButton", pop )
        ok:Dock( BOTTOM )
        ok:SetTall( 28 )
        ok:SetText( "Применить цвет" )
        ok.DoClick = function()
            local c = mix:GetColor()
            onPick( { c.r, c.g, c.b } )
            pop:Close()
        end
    end )
    btnCustom:Dock( LEFT )
    btnCustom:SetWide( 64 )
    return strip
end

function CustomChat.OpenIroncladMenu()
    if IsValid( CustomChat._menuFrame ) then
        CustomChat._menuFrame:Remove()
    end

    local isSA = IsSuperOwner( LocalPlayer() )
    local Config = CustomChat.Config
    local Theme = CustomChat.Theme

    local frame = vgui.Create( "DFrame" )
    frame:SetSize( math.min( 920, ScrW() - 40 ), math.min( 640, ScrH() - 40 ) )
    frame:SetTitle( "" )
    frame:ShowCloseButton( false )
    frame:SetDeleteOnClose( true )
    frame:Center()
    frame:MakePopup()
    CustomChat._menuFrame = frame

    frame.Paint = function( _, w, h )
        draw.RoundedBox( 10, 0, 0, w, h, MC_BG )
        draw.RoundedBoxEx( 10, 0, 0, w, 46, MC_HEADER, true, true, false, false )
        surface.SetDrawColor( MC_BORDER )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
        surface.SetDrawColor( MC_ACCENT.r, MC_ACCENT.g, MC_ACCENT.b, 120 )
        surface.DrawRect( 0, 45, w, 1 )
        draw.SimpleText( "IRONCLAD CHAT PRO  |  УПРАВЛЕНИЕ ЧАТОМ", "IC_ChatMenu_Title", 18, 23, MC_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    end

    local btnClose = vgui.Create( "DButton", frame )
    btnClose:SetText( "" )
    btnClose:SetSize( 32, 28 )
    btnClose:SetPos( frame:GetWide() - 42, 9 )
    btnClose.Paint = function( s, w, h )
        draw.RoundedBox( 6, 0, 0, w, h, s:IsHovered() and MC_RED or MC_CARD )
        draw.SimpleText( "X", "IC_ChatMenu_Sub", w * 0.5, h * 0.5, MC_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end
    btnClose.DoClick = function() frame:Close() end

    -- Панель вкладок
    local tabBar = vgui.Create( "DPanel", frame )
    tabBar:SetPos( 14, 54 )
    tabBar:SetSize( frame:GetWide() - 28, 36 )
    tabBar:SetPaintBackground( false )

    local contentHolder = vgui.Create( "DPanel", frame )
    contentHolder:SetPos( 14, 98 )
    contentHolder:SetSize( frame:GetWide() - 28, frame:GetTall() - 112 )
    contentHolder:SetPaintBackground( false )

    local tabs = {}
    local activeTabId = nil

    local function SelectTab( id )
        activeTabId = id
        for tid, t in pairs( tabs ) do
            if IsValid( t.panel ) then t.panel:SetVisible( tid == id ) end
        end
    end

    local function AddTab( id, title, accentCol )
        local pnl = vgui.Create( "DPanel", contentHolder )
        pnl:Dock( FILL )
        pnl:SetVisible( false )
        pnl:SetPaintBackground( false )

        local btn = vgui.Create( "DButton", tabBar )
        btn:SetText( "" )
        btn:Dock( LEFT )
        btn:DockMargin( 0, 0, 8, 0 )
        btn:SetWide( 195 )
        btn._col = accentCol or MC_ACCENT
        btn.Paint = function( s, w, h )
            local isAct = ( activeTabId == id )
            local hov = s:IsHovered()
            draw.RoundedBox( 6, 0, 0, w, h, isAct and MC_CARD_H or ( hov and MC_CARD or MC_PANEL ) )
            if isAct then
                surface.SetDrawColor( s._col )
                surface.DrawRect( 0, h - 2, w, 2 )
            end
            draw.SimpleText( title, "IC_ChatMenu_Sub", w * 0.5, h * 0.5, isAct and s._col or MC_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        btn.DoClick = function() SelectTab( id ) end

        tabs[id] = { btn = btn, panel = pnl }
        return pnl
    end

    -- ========================================================================
    -- ВКЛАДКА 1: ОФОРМЛЕНИЕ И ТЕМЫ (ДОСТУПНА ВСЕМ ИГРОКАМ)
    -- ========================================================================
    local tabThemes = AddTab( "themes", "Оформление и Темы", MC_ACCENT )

    local scrollT = vgui.Create( "DScrollPanel", tabThemes )
    scrollT:Dock( FILL )

    local lblThemes = vgui.Create( "DLabel", scrollT )
    lblThemes:Dock( TOP )
    lblThemes:SetTall( 24 )
    lblThemes:SetFont( "IC_ChatMenu_Sub" )
    lblThemes:SetTextColor( MC_ACCENT )
    lblThemes:SetText( "Выберите тему оформления чата (сохраняется автоматически):" )

    local gridThemes = vgui.Create( "DIconLayout", scrollT )
    gridThemes:Dock( TOP )
    gridThemes:DockMargin( 0, 6, 0, 12 )
    gridThemes:SetSpaceX( 10 )
    gridThemes:SetSpaceY( 10 )

    local themeIds = Theme.BuiltInOrder or { "ic_cyber_neon", "default" }
    for i = 1, #themeIds do
        local tid = themeIds[i]
        local td = ( tid == "default" ) and Theme.GetDefaultTheme() or Theme.BuiltInPresets[tid]
        if td then
            local card = gridThemes:Add( "DButton" )
            card:SetSize( 205, 76 )
            card:SetText( "" )
            card._tid = tid
            card._name = ( tid == "default" ) and "Классическая тёмная" or td.name
            card._desc = td.description or ""
            card._bg = Color( td.bg_r or 20, td.bg_g or 25, td.bg_b or 35, 240 )
            card._hi = Color( td.highlight_r or 0, td.highlight_g or 220, td.highlight_b or 255, 255 )

            card.Paint = function( s, w, h )
                local selected = ( Config.themeId == s._tid )
                draw.RoundedBox( 8, 0, 0, w, h, s._bg )
                draw.RoundedBoxEx( 8, 0, 0, 6, h, s._hi, true, false, true, false )
                surface.SetDrawColor( s._hi.r, s._hi.g, s._hi.b, selected and 255 or ( s:IsHovered() and 180 or 70 ) )
                surface.DrawOutlinedRect( 0, 0, w, h, selected and 2 or 1 )
                draw.SimpleText( s._name, "IC_ChatMenu_Sub", 16, 18, selected and s._hi or MC_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                draw.SimpleText( selected and "[АКТИВНА]" or "Нажми чтобы выбрать", "IC_ChatMenu_Small", 16, 42, selected and MC_GREEN or MC_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                draw.SimpleText( string.Left( s._desc, 28 ), "IC_ChatMenu_Small", 16, 60, MC_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            end

            card.DoClick = function()
                Config.themeId = tid
                Config:Save( true )
                CustomChat:SetTheme( tid )
                surface.PlaySound( "ui/buttonclick.wav" )
            end
        end
    end

    -- Настройки игрока
    local boxOpts = vgui.Create( "DPanel", scrollT )
    boxOpts:Dock( TOP )
    boxOpts:SetTall( 250 )
    boxOpts:DockPadding( 14, 12, 14, 12 )
    boxOpts.Paint = function( _, w, h )
        draw.RoundedBox( 8, 0, 0, w, h, MC_PANEL )
        surface.SetDrawColor( MC_BORDER )
        surface.DrawOutlinedRect( 0, 0, w, h, 1 )
    end

    local lblOpts = vgui.Create( "DLabel", boxOpts )
    lblOpts:Dock( TOP )
    lblOpts:SetTall( 22 )
    lblOpts:SetFont( "IC_ChatMenu_Sub" )
    lblOpts:SetTextColor( MC_ACCENT )
    lblOpts:SetText( "Персональные параметры чата:" )

    local sliderSize = vgui.Create( "DNumSlider", boxOpts )
    sliderSize:Dock( TOP )
    sliderSize:SetTall( 30 )
    sliderSize:SetText( "Размер шрифта (px)" )
    sliderSize:SetMin( 12 )
    sliderSize:SetMax( 32 )
    sliderSize:SetDecimals( 0 )
    sliderSize:SetValue( Config.fontSize or 18 )
    sliderSize.Label:SetTextColor( MC_TEXT )
    sliderSize.OnValueChanged = function( _, val )
        Config.fontSize = math.Round( math.Clamp( val, 12, 32 ) )
        if IsValid( CustomChat.frame ) and IsValid( CustomChat.frame.history ) then
            CustomChat.frame.history:SetFontSize( Config.fontSize )
        end
        Config:Save()
    end

    local function AddCheck( parent, label, initVal, onChange )
        local cb = vgui.Create( "DCheckBoxLabel", parent )
        cb:Dock( TOP )
        cb:DockMargin( 0, 6, 0, 0 )
        cb:SetText( label )
        cb:SetTextColor( MC_TEXT )
        cb:SetFont( "IC_ChatMenu_Text" )
        cb:SetValue( initVal and 1 or 0 )
        cb.OnChange = function( _, v ) onChange( tobool( v ) ) end
        return cb
    end

    AddCheck( boxOpts, "Показывать время сообщений (Timestamps)", Config.timestamps, function( v )
        Config.timestamps = v
        Config:Save()
    end )

    AddCheck( boxOpts, "Звуки специальных тегов и уведомлений чата", Config.chatSounds ~= false, function( v )
        Config.chatSounds = v
        Config:Save()
    end )

    AddCheck( boxOpts, "Показывать боковую панель каналов и ЛС", not Config.hideSidebar, function( v )
        Config.hideSidebar = not v
        Config:Save()
        if IsValid( CustomChat.frame ) then
            CustomChat.frame:SetSidebarEnabled( v )
        end
    end )

    AddCheck( boxOpts, "Показывать SteamID при входе и выходе игроков", CustomChat.GetConVarInt( "show_steamid_on_join_leave", 0 ) > 0, function( v )
        RunConsoleCommand( "custom_chat_show_steamid_on_join_leave", v and "1" or "0" )
    end )

    local rowActions = vgui.Create( "DPanel", boxOpts )
    rowActions:Dock( BOTTOM )
    rowActions:SetTall( 34 )
    rowActions:SetPaintBackground( false )

    local bReset = MakeNeonButton( rowActions, "Сбросить позицию и размер", MC_GOLD, function()
        if IsValid( CustomChat.frame ) then
            CustomChat.frame:SetSize( Config:GetDefaultSize() )
            Config:ResetDefaultPosition()
            CustomChat.frame:SetPos( Config:GetDefaultPosition() )
            Config:Save( true )
        end
    end )
    bReset:Dock( LEFT )
    bReset:SetWide( 210 )
    bReset:DockMargin( 0, 0, 8, 0 )

    local bAdvTheme = MakeNeonButton( rowActions, "Редактор тем (свои/импорт)", MC_ACCENT, function()
        frame:Close()
        Theme.OpenEditor()
    end )
    bAdvTheme:Dock( LEFT )
    bAdvTheme:SetWide( 220 )
    bAdvTheme:DockMargin( 0, 0, 8, 0 )

    local bClear = MakeNeonButton( rowActions, "Очистить чат", MC_RED, function()
        if IsValid( CustomChat.frame ) then
            CustomChat.frame:ClearEverything()
        end
    end )
    bClear:Dock( LEFT )
    bClear:SetWide( 130 )

    -- ========================================================================
    -- ВКЛАДКИ ТОЛЬКО ДЛЯ СУПЕРАДМИНА (ДЕДУШКИ)
    -- ========================================================================
    if isSA then
        -- --------------------------------------------------------------------
        -- ВКЛАДКА 2: КАСТОМНЫЕ ТЕГИ ИГРОКОВ (ЦВЕТА + ЭФФЕКТЫ + ФУНКЦИОНАЛ)
        -- --------------------------------------------------------------------
        local tabTags = AddTab( "rich_tags", "Теги игроков (SA)", MC_ACCENT2 )

        local leftTags = vgui.Create( "DPanel", tabTags )
        leftTags:Dock( LEFT )
        leftTags:SetWide( 275 )
        leftTags:DockMargin( 0, 0, 10, 0 )
        leftTags:DockPadding( 8, 8, 8, 8 )
        leftTags.Paint = function( _, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, MC_PANEL )
        end

        local listRich = vgui.Create( "DListView", leftTags )
        listRich:Dock( FILL )
        listRich:SetMultiSelect( false )
        listRich:AddColumn( "Игрок / SteamID" )
        listRich:AddColumn( "Тег" )

        local btnPickOnline = MakeNeonButton( leftTags, "Выбрать игрока онлайн", MC_GREEN, function()
            local dm = DermaMenu()
            for _, p in ipairs( player.GetHumans() ) do
                dm:AddOption( p:Nick() .. " (" .. p:SteamID() .. ")", function()
                    if IsValid( frame._eTagSid ) then frame._eTagSid:SetValue( p:SteamID() ) end
                    if IsValid( frame._eTagNick ) then frame._eTagNick:SetValue( p:Nick() ) end
                end )
            end
            dm:Open()
        end )
        btnPickOnline:Dock( BOTTOM )
        btnPickOnline:SetTall( 30 )
        btnPickOnline:DockMargin( 0, 6, 0, 0 )

        local btnOpenClassicTags = MakeNeonButton( leftTags, "Ранги ULX и Вход/Выход", MC_GOLD, function()
            frame:Close()
            CustomChat.Tags:OpenEditor()
        end )
        btnOpenClassicTags:Dock( BOTTOM )
        btnOpenClassicTags:SetTall( 30 )
        btnOpenClassicTags:DockMargin( 0, 6, 0, 0 )

        local rightTags = vgui.Create( "DScrollPanel", tabTags )
        rightTags:Dock( FILL )
        rightTags:DockPadding( 12, 10, 12, 10 )
        rightTags.Paint = function( _, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, MC_PANEL )
        end

        local stateTag = {
            color1 = { 0, 220, 255 },
            color2 = { 185, 85, 255 },
            name_color = { 255, 220, 95 },
            msg_color = { 240, 246, 255 },
            style = "gradient",
            icon = ":star2:",
            sound = "",
        }

        local function AddFieldLabel( parent, txt )
            local l = vgui.Create( "DLabel", parent )
            l:Dock( TOP )
            l:DockMargin( 0, 6, 0, 2 )
            l:SetTall( 18 )
            l:SetFont( "IC_ChatMenu_Small" )
            l:SetTextColor( MC_MUTED )
            l:SetText( txt )
            return l
        end

        AddFieldLabel( rightTags, "SteamID игрока (STEAM_0:...):" )
        local eTagSid = vgui.Create( "DTextEntry", rightTags )
        eTagSid:Dock( TOP )
        eTagSid:SetTall( 26 )
        eTagSid:SetPlaceholderText( "STEAM_0:1:381031819" )
        frame._eTagSid = eTagSid

        local eTagNick = vgui.Create( "DTextEntry", rightTags )
        eTagNick:SetVisible( false )
        frame._eTagNick = eTagNick

        AddFieldLabel( rightTags, "Текст кастомного тега (например [Босс] или [Легенда]):" )
        local eTagText = vgui.Create( "DTextEntry", rightTags )
        eTagText:Dock( TOP )
        eTagText:SetTall( 26 )
        eTagText:SetPlaceholderText( "[Кастомный Тег]" )

        AddFieldLabel( rightTags, "Эффект / стиль тега:" )
        local cbStyle = vgui.Create( "DComboBox", rightTags )
        cbStyle:Dock( TOP )
        cbStyle:SetTall( 26 )
        for _, opt in ipairs( STYLE_OPTIONS ) do
            cbStyle:AddChoice( opt.name, opt.id, opt.id == stateTag.style )
        end
        cbStyle.OnSelect = function( _, _, _, data ) stateTag.style = data end

        AddFieldLabel( rightTags, "Иконка перед тегом:" )
        local cbIcon = vgui.Create( "DComboBox", rightTags )
        cbIcon:Dock( TOP )
        cbIcon:SetTall( 26 )
        for _, opt in ipairs( ICON_OPTIONS ) do
            cbIcon:AddChoice( opt.name, opt.id, opt.id == stateTag.icon )
        end
        cbIcon.OnSelect = function( _, _, _, data ) stateTag.icon = data end

        local lblC1 = AddFieldLabel( rightTags, "Основной цвет тега:" )
        local stripC1 = MakeColorStrip( rightTags, stateTag.color1, function( c )
            stateTag.color1 = c
            lblC1:SetTextColor( Color( c[1], c[2], c[3] ) )
        end )
        stripC1:Dock( TOP )

        local lblC2 = AddFieldLabel( rightTags, "Второй цвет (для градиента и блеска):" )
        local stripC2 = MakeColorStrip( rightTags, stateTag.color2, function( c )
            stateTag.color2 = c
            lblC2:SetTextColor( Color( c[1], c[2], c[3] ) )
        end )
        stripC2:Dock( TOP )

        local chkShowRank = AddCheck( rightTags, "Показывать тег ВМЕСТЕ с рангом (выкл = заменить ранг)", true, function() end )
        local chkBoldMsg  = AddCheck( rightTags, "Жирный шрифт сообщений этого игрока", false, function() end )
        local chkNameCol  = AddCheck( rightTags, "Использовать свой цвет ника (выберите ниже)", false, function() end )
        local stripNameC  = MakeColorStrip( rightTags, stateTag.name_color, function( c )
            stateTag.name_color = c
            chkNameCol:SetTextColor( Color( c[1], c[2], c[3] ) )
        end )
        stripNameC:Dock( TOP )
        stripNameC:DockMargin( 0, 4, 0, 0 )

        local chkMsgCol = AddCheck( rightTags, "Использовать свой цвет текста сообщений (выберите ниже)", false, function() end )
        local stripMsgC = MakeColorStrip( rightTags, stateTag.msg_color, function( c )
            stateTag.msg_color = c
            chkMsgCol:SetTextColor( Color( c[1], c[2], c[3] ) )
        end )
        stripMsgC:Dock( TOP )
        stripMsgC:DockMargin( 0, 4, 0, 0 )

        AddFieldLabel( rightTags, "Звук при сообщении этого игрока:" )
        local cbSound = vgui.Create( "DComboBox", rightTags )
        cbSound:Dock( TOP )
        cbSound:SetTall( 26 )
        for _, opt in ipairs( SOUND_OPTIONS ) do
            cbSound:AddChoice( opt.name, opt.id, opt.id == "" )
        end
        cbSound.OnSelect = function( _, _, _, data ) stateTag.sound = data end

        local rowTagBtns = vgui.Create( "DPanel", rightTags )
        rowTagBtns:Dock( TOP )
        rowTagBtns:DockMargin( 0, 12, 0, 6 )
        rowTagBtns:SetTall( 34 )
        rowTagBtns:SetPaintBackground( false )

        local btnSaveTag = MakeNeonButton( rowTagBtns, "Сохранить тег игроку", MC_GREEN, function()
            local payload = CustomChat.ToJSON( {
                steamid        = string.Trim( eTagSid:GetValue() ),
                nick_hint      = string.Trim( eTagNick:GetValue() ),
                tag            = string.Trim( eTagText:GetValue() ),
                style          = stateTag.style,
                color1         = stateTag.color1,
                color2         = stateTag.color2,
                icon           = stateTag.icon,
                show_rank      = chkShowRank:GetChecked(),
                bold_msg       = chkBoldMsg:GetChecked(),
                use_name_color = chkNameCol:GetChecked(),
                name_color     = stateTag.name_color,
                use_msg_color  = chkMsgCol:GetChecked(),
                msg_color      = stateTag.msg_color,
                sound          = stateTag.sound,
            } )
            net.Start( "IC_Chat_SaveRichTag", false )
            net.WriteString( payload )
            net.SendToServer()
        end )
        btnSaveTag:Dock( LEFT )
        btnSaveTag:SetWide( 200 )
        btnSaveTag:DockMargin( 0, 0, 8, 0 )

        local btnDelTag = MakeNeonButton( rowTagBtns, "Удалить тег", MC_RED, function()
            local sid = string.Trim( eTagSid:GetValue() )
            if sid == "" then return end
            net.Start( "IC_Chat_DeleteRichTag", false )
            net.WriteString( sid )
            net.SendToServer()
        end )
        btnDelTag:Dock( LEFT )
        btnDelTag:SetWide( 130 )

        local function RefreshRichTags()
            if not IsValid( listRich ) then return end
            listRich:Clear()
            for sid, info in pairs( CustomChat.RichTags ) do
                local label = ( info.nick_hint and info.nick_hint ~= "" ) and ( info.nick_hint .. " [" .. sid .. "]" ) or sid
                local line = listRich:AddLine( label, info.tag or "" )
                line._sid = sid
            end
        end
        frame._RefreshRichTags = RefreshRichTags
        RefreshRichTags()

        listRich.OnRowSelected = function( _, _, row )
            local sid = row._sid
            local info = CustomChat.RichTags[sid]
            if not info then return end
            eTagSid:SetValue( sid )
            eTagNick:SetValue( info.nick_hint or "" )
            eTagText:SetValue( info.tag or "" )
            stateTag.style = info.style or "gradient"
            stateTag.icon = info.icon or ""
            stateTag.color1 = table.Copy( info.color1 or { 0, 220, 255 } )
            stateTag.color2 = table.Copy( info.color2 or { 185, 85, 255 } )
            stateTag.name_color = table.Copy( info.name_color or { 255, 255, 255 } )
            stateTag.msg_color = table.Copy( info.msg_color or { 255, 255, 255 } )
            stateTag.sound = info.sound or ""
            chkShowRank:SetValue( info.show_rank ~= false and 1 or 0 )
            chkBoldMsg:SetValue( info.bold_msg and 1 or 0 )
            chkNameCol:SetValue( info.use_name_color and 1 or 0 )
            chkMsgCol:SetValue( info.use_msg_color and 1 or 0 )
            lblC1:SetTextColor( Color( stateTag.color1[1], stateTag.color1[2], stateTag.color1[3] ) )
            lblC2:SetTextColor( Color( stateTag.color2[1], stateTag.color2[2], stateTag.color2[3] ) )
        end

        -- --------------------------------------------------------------------
        -- ВКЛАДКА 3: ПЕРИОДИЧЕСКИЕ АВТО-ОПОВЕЩЕНИЯ В ЧАТ
        -- --------------------------------------------------------------------
        local tabAdv = AddTab( "adverts", "Авто-оповещения (SA)", MC_GOLD )

        local leftAdv = vgui.Create( "DPanel", tabAdv )
        leftAdv:Dock( LEFT )
        leftAdv:SetWide( 310 )
        leftAdv:DockMargin( 0, 0, 10, 0 )
        leftAdv:DockPadding( 8, 8, 8, 8 )
        leftAdv.Paint = function( _, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, MC_PANEL )
        end

        local listAdv = vgui.Create( "DListView", leftAdv )
        listAdv:Dock( FILL )
        listAdv:SetMultiSelect( false )
        listAdv:AddColumn( "Статус" ):SetFixedWidth( 54 )
        listAdv:AddColumn( "Мин" ):SetFixedWidth( 42 )
        listAdv:AddColumn( "Оповещение" )

        local stateAdv = {
            id = 0,
            style = "cyber",
            prefix_col = { 0, 220, 255 },
            text_col = { 238, 244, 255 },
        }

        local rightAdv = vgui.Create( "DScrollPanel", tabAdv )
        rightAdv:Dock( FILL )
        rightAdv:DockPadding( 12, 10, 12, 10 )
        rightAdv.Paint = function( _, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, MC_PANEL )
        end

        local chkAdvEnabled = AddCheck( rightAdv, "Оповещение активно (отправляется автоматически)", true, function() end )

        AddFieldLabel( rightAdv, "Префикс оповещения (например [ИНФО] или [{SHOP}]):" )
        local eAdvPrefix = vgui.Create( "DTextEntry", rightAdv )
        eAdvPrefix:Dock( TOP )
        eAdvPrefix:SetTall( 26 )
        eAdvPrefix:SetValue( "[ИНФО]" )

        AddFieldLabel( rightAdv, "Текст сообщения (переменные: {SHOP}, {CURRENCY}, {SERVER}, {ONLINE}):" )
        local eAdvText = vgui.Create( "DTextEntry", rightAdv )
        eAdvText:Dock( TOP )
        eAdvText:SetTall( 64 )
        eAdvText:SetMultiline( true )
        eAdvText:SetPlaceholderText( "Введите текст периодического оповещения..." )

        local sliderInt = vgui.Create( "DNumSlider", rightAdv )
        sliderInt:Dock( TOP )
        sliderInt:DockMargin( 0, 8, 0, 0 )
        sliderInt:SetTall( 28 )
        sliderInt:SetText( "Периодичность (минут)" )
        sliderInt:SetMin( 1 )
        sliderInt:SetMax( 180 )
        sliderInt:SetDecimals( 0 )
        sliderInt:SetValue( 10 )
        sliderInt.Label:SetTextColor( MC_TEXT )

        local quickMins = vgui.Create( "DPanel", rightAdv )
        quickMins:Dock( TOP )
        quickMins:SetTall( 24 )
        quickMins:SetPaintBackground( false )
        for _, m in ipairs( { 1, 3, 5, 10, 15, 30, 60 } ) do
            local qb = MakeNeonButton( quickMins, m .. "м", MC_ACCENT, function()
                sliderInt:SetValue( m )
            end )
            qb:Dock( LEFT )
            qb:SetWide( 44 )
            qb:DockMargin( 0, 0, 5, 0 )
        end

        AddFieldLabel( rightAdv, "Стиль оформления оповещения:" )
        local cbAdvStyle = vgui.Create( "DComboBox", rightAdv )
        cbAdvStyle:Dock( TOP )
        cbAdvStyle:SetTall( 26 )
        for _, opt in ipairs( ADV_STYLE_OPTIONS ) do
            cbAdvStyle:AddChoice( opt.name, opt.id, opt.id == "cyber" )
        end
        cbAdvStyle.OnSelect = function( _, _, _, data ) stateAdv.style = data end

        local lblAP = AddFieldLabel( rightAdv, "Цвет префикса:" )
        local stripAP = MakeColorStrip( rightAdv, stateAdv.prefix_col, function( c )
            stateAdv.prefix_col = c
            lblAP:SetTextColor( Color( c[1], c[2], c[3] ) )
        end )
        stripAP:Dock( TOP )

        local lblAT = AddFieldLabel( rightAdv, "Цвет текста:" )
        local stripAT = MakeColorStrip( rightAdv, stateAdv.text_col, function( c )
            stateAdv.text_col = c
            lblAT:SetTextColor( Color( c[1], c[2], c[3] ) )
        end )
        stripAT:Dock( TOP )

        local rowAdvBtns = vgui.Create( "DPanel", rightAdv )
        rowAdvBtns:Dock( TOP )
        rowAdvBtns:DockMargin( 0, 14, 0, 6 )
        rowAdvBtns:SetTall( 34 )
        rowAdvBtns:SetPaintBackground( false )

        local btnSaveAdv = MakeNeonButton( rowAdvBtns, "Сохранить", MC_GREEN, function()
            local payload = CustomChat.ToJSON( {
                id           = stateAdv.id,
                enabled      = chkAdvEnabled:GetChecked(),
                prefix       = string.Trim( eAdvPrefix:GetValue() ),
                text         = string.Trim( eAdvText:GetValue() ),
                interval_sec = math.Clamp( math.Round( sliderInt:GetValue() * 60 ), 30, 10800 ),
                style        = stateAdv.style,
                prefix_col   = stateAdv.prefix_col,
                text_col     = stateAdv.text_col,
            } )
            net.Start( "IC_Chat_SaveAdvert", false )
            net.WriteString( payload )
            net.SendToServer()
        end )
        btnSaveAdv:Dock( LEFT )
        btnSaveAdv:SetWide( 120 )
        btnSaveAdv:DockMargin( 0, 0, 8, 0 )

        local btnTestAdv = MakeNeonButton( rowAdvBtns, "Тест в чат", MC_GOLD, function()
            if stateAdv.id > 0 then
                net.Start( "IC_Chat_TestAdvert", false )
                net.WriteUInt( stateAdv.id, 16 )
                net.SendToServer()
            end
        end )
        btnTestAdv:Dock( LEFT )
        btnTestAdv:SetWide( 115 )
        btnTestAdv:DockMargin( 0, 0, 8, 0 )

        local btnDelAdv = MakeNeonButton( rowAdvBtns, "Удалить", MC_RED, function()
            if stateAdv.id > 0 then
                net.Start( "IC_Chat_DeleteAdvert", false )
                net.WriteUInt( stateAdv.id, 16 )
                net.SendToServer()
                stateAdv.id = 0
                eAdvText:SetValue( "" )
            end
        end )
        btnDelAdv:Dock( LEFT )
        btnDelAdv:SetWide( 100 )

        local btnNewAdv = MakeNeonButton( leftAdv, "+ Новое оповещение", MC_ACCENT, function()
            stateAdv.id = 0
            chkAdvEnabled:SetValue( 1 )
            eAdvPrefix:SetValue( "[ИНФО]" )
            eAdvText:SetValue( "" )
            sliderInt:SetValue( 10 )
            listAdv:ClearSelection()
        end )
        btnNewAdv:Dock( BOTTOM )
        btnNewAdv:SetTall( 30 )
        btnNewAdv:DockMargin( 0, 6, 0, 0 )

        local function RefreshAdverts()
            if not IsValid( listAdv ) then return end
            listAdv:Clear()
            for _, a in ipairs( CustomChat.ClientAdverts ) do
                local st = a.enabled and "ВКЛ" or "ВЫКЛ"
                local mins = math.max( 1, math.Round( ( a.interval_sec or 300 ) / 60 ) )
                local line = listAdv:AddLine( st, tostring( mins ), ( a.prefix or "" ) .. " " .. string.Left( a.text or "", 40 ) )
                line._adv = a
            end
        end
        frame._RefreshAdverts = RefreshAdverts
        RefreshAdverts()

        listAdv.OnRowSelected = function( _, _, row )
            local a = row._adv
            if not a then return end
            stateAdv.id = a.id or 0
            stateAdv.style = a.style or "cyber"
            stateAdv.prefix_col = table.Copy( a.prefix_col or { 0, 220, 255 } )
            stateAdv.text_col = table.Copy( a.text_col or { 238, 244, 255 } )
            chkAdvEnabled:SetValue( a.enabled and 1 or 0 )
            eAdvPrefix:SetValue( a.prefix or "[ИНФО]" )
            eAdvText:SetValue( a.text or "" )
            sliderInt:SetValue( math.max( 1, math.Round( ( a.interval_sec or 300 ) / 60 ) ) )
            lblAP:SetTextColor( Color( stateAdv.prefix_col[1], stateAdv.prefix_col[2], stateAdv.prefix_col[3] ) )
            lblAT:SetTextColor( Color( stateAdv.text_col[1], stateAdv.text_col[2], stateAdv.text_col[3] ) )
        end

        -- --------------------------------------------------------------------
        -- ВКЛАДКА 4: СЕРВЕРНЫЕ НАСТРОЙКИ ЧАТА
        -- --------------------------------------------------------------------
        local tabAdmin = AddTab( "admin", "Сервер (SA)", MC_RED )

        local boxAdm = vgui.Create( "DPanel", tabAdmin )
        boxAdm:Dock( FILL )
        boxAdm:DockPadding( 16, 14, 16, 14 )
        boxAdm.Paint = function( _, w, h )
            draw.RoundedBox( 8, 0, 0, w, h, MC_PANEL )
        end

        local function SendCVar( name, val )
            net.Start( "IC_Chat_SetConVar", false )
            net.WriteString( name )
            net.WriteInt( val, 16 )
            net.SendToServer()
        end

        local lblAdm = vgui.Create( "DLabel", boxAdm )
        lblAdm:Dock( TOP )
        lblAdm:SetTall( 24 )
        lblAdm:SetFont( "IC_ChatMenu_Sub" )
        lblAdm:SetTextColor( MC_ACCENT )
        lblAdm:SetText( "Глобальные серверные параметры Custom Chat:" )

        AddCheck( boxAdm, "Безопасный режим картинок (показывать только по клику)", CustomChat.GetConVarBool( "safe_mode" ), function( v )
            SendCVar( "custom_chat_safe_mode", v and 1 or 0 )
        end )
        AddCheck( boxAdm, "Разрешить личные сообщения (DM) между игроками", CustomChat.GetConVarBool( "enable_dms" ), function( v )
            SendCVar( "custom_chat_enable_dms", v and 1 or 0 )
        end )
        AddCheck( boxAdm, "Разрешить цветное форматирование <R,G,B> в сообщениях", CustomChat.GetConVarBool( "allow_colors" ), function( v )
            SendCVar( "custom_chat_allow_colors", v and 1 or 0 )
        end )
        AddCheck( boxAdm, "Показывать сообщения о входе друзей Steam", CustomChat.GetConVarBool( "enable_friend_messages" ), function( v )
            SendCVar( "custom_chat_enable_friend_messages", v and 1 or 0 )
        end )
        AddCheck( boxAdm, "Показывать сообщения о последнем визите игрока", CustomChat.GetConVarBool( "enable_absence_messages" ), function( v )
            SendCVar( "custom_chat_enable_absence_messages", v and 1 or 0 )
        end )
        AddCheck( boxAdm, "Дублировать сообщения чата в консоль сервера", CustomChat.GetConVarBool( "print_chats" ), function( v )
            SendCVar( "custom_chat_print_chats", v and 1 or 0 )
        end )

        local rowAdmTools = vgui.Create( "DPanel", boxAdm )
        rowAdmTools:Dock( TOP )
        rowAdmTools:DockMargin( 0, 20, 0, 0 )
        rowAdmTools:SetTall( 36 )
        rowAdmTools:SetPaintBackground( false )

        local bEmojis = MakeNeonButton( rowAdmTools, "Редактор серверных эмодзи", MC_ACCENT, function()
            frame:Close()
            CustomChat.OpenEmojiEditor()
        end )
        bEmojis:Dock( LEFT )
        bEmojis:SetWide( 220 )
        bEmojis:DockMargin( 0, 0, 10, 0 )

        local bRanks = MakeNeonButton( rowAdmTools, "Редактор рангов и Входа/Выхода", MC_GOLD, function()
            frame:Close()
            CustomChat.Tags:OpenEditor()
        end )
        bRanks:Dock( LEFT )
        bRanks:SetWide( 240 )
        bRanks:DockMargin( 0, 0, 10, 0 )

        local bSrvTheme = MakeNeonButton( rowAdmTools, "Серверная тема по умолчанию", MC_ACCENT2, function()
            frame:Close()
            Theme.OpenEditor()
        end )
        bSrvTheme:Dock( LEFT )
        bSrvTheme:SetWide( 230 )
    end

    SelectTab( "themes" )
end

net.Receive( "IC_Chat_OpenMenu", function()
    CustomChat.OpenIroncladMenu()
end )

concommand.Add( "ic_chat_menu", function()
    CustomChat.OpenIroncladMenu()
end )

CustomChat.Print( "Модуль Ironclad Custom Chat PRO успешно загружен (CLIENT)." )

