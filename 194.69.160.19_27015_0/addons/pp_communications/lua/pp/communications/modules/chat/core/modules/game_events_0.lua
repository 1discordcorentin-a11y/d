-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/core/modules/game_events.lua
local presentation = PPGM.Library.Presentation
if SERVER then

local cfg = echat.config.game_events

local function connectionRecipients()
    local recipients = {}
    if not PP or not PP.HUD or not isfunction(PP.HUD.CanSeeConnectionEvents) then return recipients end
    for _, ply in ipairs(player.GetHumans()) do
        if PP.HUD.CanSeeConnectionEvents(ply) then recipients[#recipients + 1] = ply end
    end
    return recipients
end

if cfg["player_connect"] and cfg["player_connect"].enable then
    hook.Add("player_connect", "echat.game_event.player_connect", function(data)
        if not data then return end

        local msg = cfg["player_connect"]["format"]
		local formatted_msg = presentation.text:KeyFormat(msg, {
            ["username"] = echat:EscapeParsed(data.name or "Inconnu"),
            ["steamid"] = data.networkid or "STEAM_0:0:0",
        })

        local players = connectionRecipients()
        if #players == 0 then return end
        local parsed = echat:ParseText(echat:FinalParse(formatted_msg))
        echat:SendParsedMessageToPlayer(nil, players, parsed)

    end)
    gameevent.Listen( "player_connect" )
end

if cfg["player_disconnect"] and cfg["player_disconnect"].enable then
    hook.Add("player_disconnect", "echat.game_event.player_disconnect", function(data)
        if not data then return end

        local msg = cfg["player_disconnect"]["format"]
		local formatted_msg = presentation.text:KeyFormat(msg, {
            ["username"] = echat:EscapeParsed(data.name or "Inconnu"),
            ["steamid"] = data.networkid or "STEAM_0:0:0",
            ["reason"] = data.reason or "Inconnue"
        })

        local players = connectionRecipients()
        if #players == 0 then return end
        local parsed = echat:ParseText(echat:FinalParse(formatted_msg))
        echat:SendParsedMessageToPlayer(nil, players, parsed)

    end)
    gameevent.Listen( "player_disconnect" )
end

if cfg["server_say"] and cfg["server_say"].enable then
    hook.Add( "player_say", "echat.game_event.server_say", function( data )
        if (not data.userid) or (data.userid != 0) then return end
        if (not data.text) or (data.text == "") then return end

        local msg = data.text or "???"
        local fmt = cfg["server_say"]["format"]
		local formatted_msg = presentation.text:KeyFormat(fmt, {
            ["text"] = msg,
        })

        local players = player.GetAll()
        local parsed = echat:ParseText(echat:FinalParse(formatted_msg))
        echat:SendParsedMessageToPlayer(nil, players, parsed)
    end )

    gameevent.Listen( "player_say" )
end

end

if CLIENT then

    hook.Add( "player_say", "echat.game_event.client_console_say", function( data )
        if (not data.userid) then return end
        if (LocalPlayer():UserID() ~= data.userid) then return end
        if (not data.text) or (data.text == "") then return end

        echat:SendMessageToServer(data.text)
    end )
    gameevent.Listen( "player_say" )

end

