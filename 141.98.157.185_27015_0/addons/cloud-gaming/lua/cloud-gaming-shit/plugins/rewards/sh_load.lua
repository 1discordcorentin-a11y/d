-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/rewards/sh_load.lua
Cloud.Rewards = Cloud.Rewards or {}

local function GiveRPCash(amount)
    return function(ply) ply:addMoney(amount) end
end

local function GiveTokens(amount)
    return function(ply) Tokens.Give(ply, amount) end
end


Cloud.Rewards.Daily = {
    [1] = {name="2.5k", func=GiveRPCash(2500)},
    [2] = {name="5k", func=GiveRPCash(5000)},
    [3] = {name="10k", func=GiveRPCash(10000)},
    [4] = {name="20k", func=GiveRPCash(20000)},
    [5] = {name="30k", func=GiveRPCash(30000)},
    [6] = {name="40k", func=GiveRPCash(40000)},
    [7] = {name="50k", func=GiveRPCash(50000)},
    [8] = {name="60k", func=GiveRPCash(60000)},
    [9] = {name="1 tokens", func=GiveTokens(1)},
    [10] = {name="2 tokens", func=GiveTokens(2)},
    [11] = {name="3 tokens", func=GiveTokens(3)},
    [12] = {name="4 tokens", func=GiveTokens(4)}
}

Cloud.IncludeSV("sv_time.lua")
Cloud.IncludeSV("sv_rewards.lua")
Cloud.IncludeSV("sv_daily_rewards.lua")
Cloud.IncludeSV("sv_steamgroup.lua")
Cloud.IncludeCL("cl_steamgroup.lua")
Cloud.IncludeCL("cl_rewards.lua")
