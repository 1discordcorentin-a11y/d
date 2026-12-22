-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/util/greenzone/init_sh.lua
local PLAYER = FindMetaTable("Player")
local ENTITY = FindMetaTable("Entity")

nw.Register("GreenZoneDelay")
	:Write(net.WriteUInt, 4)
	:Read(net.ReadUInt, 4)
	:SetLocalPlayer()

rp.GreenZone = {
	["rp_bangclaw"] = {
		{
			title = "Спавн",
			mins = Vector(-150, -3118, 43),
			maxs = Vector(377, -2390, 300)
		}
	},
	["rp_bangclaw_bonus"] = {
		-- spawn
		{
			title = "GreenZone",
			mins = Vector(-1282.816040, -1010.579102, 44.342121),
			maxs = Vector(-1708.003540, -1366.125000, 334.83181)
		},
		{
			title = "GreenZone",
			mins = Vector(-150.971298, -3117.681641, 42.843323),
			maxs = Vector(376.929901, -2389.898926, 186.804474)
		},
		{
			title = "Vegas Mall",
			delay = 15,
			mins = Vector(3193.37, -1083.26, 72.03),
			maxs = Vector(1916.15, -64.44, 543.96)
		},
		{
			title = "AFK Zone #1",
			mins = Vector(-9579.196289, -9852.718750, 1.403028),
			maxs = Vector(-10274.354492, -10269.315430, 177.536819)
		},
		{
			title = "AFK Zone #2",
			mins = Vector(-10266.194336, 7784.139160, -25.527306),
			maxs = Vector(-9534.830078, 8233.883789, 221.064407)
		},
		{
			title = "AFK Zone #3",
			mins = Vector(13634.755859, 9805.313477, -9.771675),
			maxs = Vector(14398.163086, 10274.219727, 221.924515)
		}
	}
}

rp.GreenZone.rp_bangclaw_micvol = rp.GreenZone.rp_bangclaw

local zones = rp.GreenZone[game.GetMap()]
if zones then
	for _, zone in ipairs(zones) do
		OrderVectors(zone.mins, zone.maxs)
	end
end

function ENTITY:GetTouchingGreenZone()
	if not zones or not IsValid(self) then return end
	local pos = self:GetPos()
	for i = 1, #zones do
		local zone = zones[i]
		if pos:WithinAABox(zone.mins, zone.maxs) then
			return zone
		end
	end
end

function PLAYER:WithinGreenZone()
	return self:GetTouchingGreenZone() ~= nil and not self:GetNetVar("GreenZoneDelay")
end

function ENTITY:WithinGreenZone()
	return self:GetTouchingGreenZone() ~= nil
end

