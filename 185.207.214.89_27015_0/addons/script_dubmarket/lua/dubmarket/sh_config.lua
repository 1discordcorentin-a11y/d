-- oink.industries
-- lua source: addons/script_dubmarket/lua/dubmarket/sh_config.lua
IMarket = IMarket or {}
IMarket.Config = IMarket.Config or {}

local cfg = IMarket.Config

--
--	Статус ответа на IMarket:View
--
IMarket.VIEW_OK = 0
IMarket.VIEW_FAIL = 1
IMarket.VIEW_BUSY = 2

cfg.minPrice = 50000
cfg.maxPrice = 15000000

cfg.minKb = 1
cfg.maxKb = 16

cfg.minName = 3
cfg.maxName = 30

cfg.maxLots = 6
cfg.maxDays = 7

cfg.minPlayTime = 60 * 60 * 5

cfg.access = '*'

cfg.serverDir = 'addons/script_dubmarket/dupes'
cfg.serverPricePerProp = 2500
cfg.serverOnlyVerified = false

--
--	Точки спавна NPC. Ставятся сами при загрузке карты и вотчдогом, если NPC убрали
--
cfg.npcSpawns = {
	{pos = Vector(-765.916687, -993.304443, 136.031250), ang = Angle(0, -90, 0)},
}

cfg.npcCheck = 60
cfg.npcRadius = 64

function IMarket.ServerPrice(props)
	return math.Clamp(math.floor((tonumber(props) or 0) * cfg.serverPricePerProp), cfg.minPrice, cfg.maxPrice)
end

function IMarket.ServerList()
	local out = {}

	for _, lot in ipairs(IMarket.ServerLots or {}) do
		if cfg.serverOnlyVerified and (lot.gmodrp ~= 'yes') then continue end

		out[#out + 1] = lot
	end

	return out
end

function IMarket.IsAdmin(pl)
	if (not IsValid(pl)) or (not isfunction(pl.HasAccess)) then return false end

	return pl:HasAccess(cfg.access) == true
end

--
--	Модерация лотов игроков: снять публикацию и посмотреть автора
--
function IMarket.CanModerate(pl)
	if not IsValid(pl) then return false end

	if isfunction(pl.IsServerModerator) and pl:IsServerModerator() then return true end

	return IMarket.IsAdmin(pl)
end

function IMarket.FormatLeft(expires)
	local left = (tonumber(expires) or 0) - os.time()
	if (left <= 0) then return 'истёк' end

	local days = math.floor(left / 86400)
	local hours = math.floor((left % 86400) / 3600)

	if (days > 0) then return days .. 'д. ' .. hours .. 'ч' end
	if (hours > 0) then return hours .. 'ч' end

	return math.max(1, math.floor(left / 60)) .. 'м'
end

