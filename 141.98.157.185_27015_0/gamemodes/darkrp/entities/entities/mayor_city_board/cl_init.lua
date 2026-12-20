-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/mayor_city_board/cl_init.lua
include("shared.lua")

local MAX_DIST_SQR = 1400000
local wantedPlayers = {}
local stats = {
	{ label = "ATM tax" },
	{ label = "ATM interest" },
	{ label = "City vault" },
	{ label = "Wanted criminals" },
}

hook.Add("nw.PlayerWanted", "MayorCityBoard.Wanted", function(ply, isWanted)
	wantedPlayers[ply] = isWanted and true or nil
end)

local function wantedCount()
	local n = 0
	for pl in pairs(wantedPlayers) do
		if IsValid(pl) and pl:isWanted() then
			n = n + 1
		else
			wantedPlayers[pl] = nil
		end
	end
	return n
end

function ENT:Draw()
	self:DrawModel()

	local lp = LocalPlayer()
	if not IsValid(lp) then return end
	if lp:GetPos():DistToSqr(self:GetPos()) > MAX_DIST_SQR then return end

	local rates = Mayor and Mayor.PublicRates or nil
	local tax = (rates and tonumber(rates.tax))
		or 0
	local interest = (rates and tonumber(rates.interest))
		or 0
	local vault = GetGlobalInt("mayor_vault", 0)
	local wanted = wantedCount()

	stats[1].value = string.format("%.4f%%", tax)
	stats[2].value = string.format("%d%%", math.floor(interest))
	stats[3].value = DarkRP.formatMoney(vault)
	stats[4].value = tostring(wanted)
	stats[4].color = wanted > 0 and DankUI.Red or nil

	DarkRP.drawLawBoard(self, "City Bulletin", stats)
end

