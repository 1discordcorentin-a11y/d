-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/chat/sh_chatcommands.lua
function DarkRP.removeChatCommand(command)
    if SERVER then
        DarkRP.RemoveCommand(command)
    end
end

TalkDistances = {}

TalkDistances.Whisper = 90 * 90
TalkDistances.Me = 250 * 250
TalkDistances.Range = 300 * 300
TalkDistances.Yell = 620 * 620
TalkDistances.Roll = 450 * 450
