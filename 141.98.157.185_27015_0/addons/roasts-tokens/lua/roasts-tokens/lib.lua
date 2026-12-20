-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/lib.lua
Tokens.Lib = Tokens.Lib or {}

function Tokens.Lib.FindPlayer(steamid64)
    for k, v in pairs(player.GetAll()) do
        if v:SteamID64() == steamid64 then
            return v
        end
    end
end

function Tokens.Lib.SecondsToMinutes(seconds)
    return math.Round(seconds / 60, 0)
end
