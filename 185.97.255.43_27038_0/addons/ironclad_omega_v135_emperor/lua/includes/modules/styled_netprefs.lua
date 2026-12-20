-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/includes/modules/styled_netprefs.lua
-- ============================================================================
-- IRONCLAD CUSTOM CHAT - HARDENED STYLED NETPREFS
-- Защищённая и оптимизированная синхронизация серверных настроек чата
-- ============================================================================

local NetPrefs = _G.NetPrefs or {
    values = {},
    MAX_KEY_LENGTH = 48,
    MAX_VALUE_SIZE = 1024 * 48
}

_G.NetPrefs = NetPrefs

--- Gets a value saved on the server.
function NetPrefs.Get( key, default )
    return NetPrefs.values[key] or default
end

--- Calculates the size (in bytes) of a value after being compressed.
function NetPrefs.CalculateValueSize( value )
    if type( value ) ~= "string" then
        ErrorNoHalt( "[Ironclad NetPrefs] Only string values are supported.\n" )
        return 0
    end

    return string.len( util.Compress( value ) or "" )
end

if SERVER then
    if _G.IroncladAPI and isfunction( _G.IroncladAPI.RegisterNetChannel ) then
        _G.IroncladAPI.RegisterNetChannel( "netprefs.sync_value", { large = true } )
    else
        util.AddNetworkString( "netprefs.sync_value" )
    end

    local queue = {}

    local function QueueItem( key, target )
        for i = #queue, 1, -1 do
            local item = queue[i]
            if key == item.key and ( target == "all" or target == item.target ) then
                table.remove( queue, i )
            end
        end

        queue[#queue + 1] = { key = key, target = target }
    end

    --- Sets a value on the server. Only supports strings.
    function NetPrefs.Set( key, value )
        if type( key ) ~= "string" or type( value ) ~= "string" then
            ErrorNoHalt( "[Ironclad NetPrefs] Key and value must be strings.\n" )
            return false
        end

        if string.len( key ) > NetPrefs.MAX_KEY_LENGTH then
            ErrorNoHalt( "[Ironclad NetPrefs] Key is too long, max. " .. NetPrefs.MAX_KEY_LENGTH .. " characters.\n" )
            return false
        end

        local compressedSize = NetPrefs.CalculateValueSize( value )
        if compressedSize > NetPrefs.MAX_VALUE_SIZE then
            ErrorNoHalt( "[Ironclad NetPrefs] Value is too big, max. " .. string.NiceSize( NetPrefs.MAX_VALUE_SIZE ) .. "\n" )
            return false
        end

        NetPrefs.values[key] = value

        if player.GetCount() > 0 then
            QueueItem( key, "all" )
        end

        hook.Run( "NetPrefs_OnChange", key, value )
        return true
    end

    timer.Create( "NetPrefs.AutoSync", 0.25, 0, function()
        if #queue == 0 then return end

        local item = table.remove( queue, 1 )
        if player.GetCount() == 0 then return end
        if item.target ~= "all" and not IsValid( item.target ) then return end

        local raw = NetPrefs.values[item.key]
        if type( raw ) ~= "string" then return end

        local value = util.Compress( raw )
        if not value then return end
        local valueSize = #value
        if valueSize == 0 or valueSize > 65000 then return end

        net.Start( "netprefs.sync_value", false )
        net.WriteString( item.key )
        net.WriteUInt( valueSize, 16 )
        net.WriteData( value, valueSize )

        if item.target == "all" then
            net.Broadcast()
        else
            net.Send( item.target )
        end
    end )

    hook.Add( "ClientSignOnStateChanged", "NetPrefs.SendValues", function( user, _, new )
        if new ~= SIGNONSTATE_FULL then return end

        timer.Simple( 3, function()
            local ply = Player( user )
            if not IsValid( ply ) or ply:IsBot() then return end

            for k, _ in pairs( NetPrefs.values ) do
                QueueItem( k, ply )
            end
        end )
    end )
end

if CLIENT then
    local COL_PREF = Color( 0, 220, 255 )
    local COL_WHITE = Color( 255, 255, 255 )

    net.Receive( "netprefs.sync_value", function()
        local key = net.ReadString()
        local valueSize = net.ReadUInt( 16 )
        if not valueSize or valueSize == 0 or valueSize > NetPrefs.MAX_VALUE_SIZE then return end

        local compressed = net.ReadData( valueSize )
        if not compressed then return end

        local value = util.Decompress( compressed )
        if type( value ) ~= "string" then return end

        NetPrefs.values[key] = value
        MsgC( COL_PREF, "[Ironclad Chat] ", COL_WHITE, string.format( "Синхронизирован ключ '%s'\n", tostring( key ) ) )

        hook.Run( "NetPrefs_OnChange", key, value )
    end )
end

