-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/darkrp/logs/nlr_sh.lua
nw.Register 'NLR'
	:Write(function(tbl)
		net.WriteTable(tbl)
	end)
	:Read(function()
		return net.ReadTable(tbl)
	end)
	:SetLocalPlayer()

local maxDist = 122500
function PLAYER:InNLRZone()
	if self:Health() <= 0 or not self:GetNetVar('NLR') then return end

	local nlrs = self:GetNetVar('NLR')
	local pos = self:GetPos()
	-- [GMRP] в круге конвоя/инкассации NLR не действует (core/convoy)
	if rp.Convoy and rp.Convoy.InZone and rp.Convoy.InZone(pos) then return false end

	for _, zone in ipairs(nlrs) do
 		if zone.Pos:DistToSqr(pos) < maxDist then return true end
	end

	return false
end
