-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/jackpot/sh_load.lua
Jackpot = Jackpot or {}

Jackpot.MaxEntries = 20
Jackpot.MinBet = 25000

Jackpot.Pots = {}

function Jackpot.RegisterPot(min, max, currency_take, currency_check, format, name, currency_name)
	local id = table.insert(Jackpot.Pots, {min=min, max=max, currency_take=currency_take, currency_check=currency_check, format=format, name=name, currency=currency_name})
	if SERVER then
		Jackpot.ResetPot(id)
	end
	return id
end

function Jackpot.FormatMoney(id, amount)
	if Jackpot.Pots[id].format then
		return Jackpot.Pots[id].format(amount)
	end
	return amount .. " TKN"
end

Cloud.IncludeSV("sv_jackpot.lua")
Cloud.IncludeSV("sv_currency.lua")
Cloud.IncludeSV("sv_data.lua")
Cloud.IncludeCL("cl_ui.lua")
Cloud.IncludeCL("cl_jackpot.lua")
Cloud.IncludeCL("cl_jackpot_player.lua")
