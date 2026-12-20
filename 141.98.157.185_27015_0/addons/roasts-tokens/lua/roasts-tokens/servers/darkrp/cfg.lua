-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/servers/darkrp/cfg.lua
if SERVER then
    Tokens.CFG.AllowedGroups = { -- groups who can use admin commands
        ["owner"] = true
    }
end

Tokens.CFG.Symbol = "TKN"
Tokens.CFG.Command = "store" -- no need to add / or !
Tokens.CFG.SellPercent = 0.40 -- amount of original price they get for selling e.g. 60%
Tokens.CFG.RPCashSellPercent = 0.10
Tokens.CFG.BitCount = 16 -- whats the most tokens a player will have? 16 = 65k, 20 = 1 million, 28 = 500 million, 32 = 4 billion (leave it as 32 if you are unsure)
Tokens.CFG.Skin = "tokens"

Tokens.CFG.RewardOverTime = true -- give player tokens over time
Tokens.CFG.TimeBetweenReward = 100 -- how often in minutes
Tokens.CFG.Reward = 1 -- how much

Tokens.CFG.TokenRPCash = 900000
Tokens.CFG.TokenPaypal = 0.15

Tokens.CFG.PriceColors = {
    [80] = Color(147, 112, 219),
    [100] = Color(255, 105, 180),
    [150] = Color(250, 20, 20)
}

Tokens.CFG.RankBenefits = {
    ["vip"] = {money=1000000},
    ["ultimatevip"] = {money=2500000},
    ["mod"] = {money=2500000}
}

Tokens.CFG.DisabledPlugins = {

}
