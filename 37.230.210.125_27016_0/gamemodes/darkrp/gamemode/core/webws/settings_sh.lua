-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/webws/settings_sh.lua
--[[
  Живые настройки FastRP из веб-админки (/admin/fastrp/settings).
  Источник правды — таблица fastrp_rp.web_settings (пишет Node). Node шлёт
  settings.apply по WS сразу после сохранения и целиком при каждом подключении;
  при старте сервер сам читает таблицу (если Node лежит). Значение без строки
  в таблице = как в cfg/*.lua.
  Ключ — имя в rp.cfg, 'limit.<имя>' — rp.cfg.Limits[<имя>] (только сервер).
  client = true — значение нужно клиенту (тексты цен, AFK) и рассылается ему.
]]

rp.WebSettings = rp.WebSettings or {}
local S = rp.WebSettings
S.Values = S.Values or {}     -- переопределения из админки: переживают автообновление
S.Defaults = S.Defaults or {} -- значения из cfg/*.lua
S.Defs, S.Order = {}, {}

local function cfgGet(key)
	local lim = key:match('^limit%.(.+)$')
	if lim then return rp.cfg.Limits and rp.cfg.Limits[lim] end
	return rp.cfg[key]
end

local function cfgSet(key, v)
	local lim = key:match('^limit%.(.+)$')
	if lim then
		if rp.cfg.Limits then rp.cfg.Limits[lim] = v end
	else
		rp.cfg[key] = v
	end
end

local function def(group, key, t)
	if key:match('^limit%.') and CLIENT then return end
	local cur = cfgGet(key)
	if not isnumber(cur) then return end -- ключа нет в этой сборке конфига
	t.key, t.group = key, group
	if S.Defaults[key] == nil or S.Values[key] == nil then S.Defaults[key] = cur end
	S.Defs[key] = t
	S.Order[#S.Order + 1] = key
end

-- ─── Определения ────────────────────────────────────────────────────────────

local G = 'Экономика'
def(G, 'StartMoney', { label = 'Стартовые деньги', min = 0, max = 100000000, unit = '$', note = 'Для новых игроков' })
def(G, 'OrgCost', { label = 'Цена создания организации', min = 0, max = 100000000, unit = '$', client = true })
def(G, 'AdvertCost', { label = 'Цена объявления', min = 0, max = 1000000, unit = '$' })
def(G, 'DoorCostMin', { label = 'Цена двери, мин.', min = 0, max = 1000000, unit = '$', client = true, note = 'Цена продажи дома пересчитается после смены карты' })
def(G, 'DoorCostMax', { label = 'Цена двери, макс.', min = 0, max = 1000000, unit = '$', client = true })
def(G, 'DoorTaxMin', { label = 'Налог на дверь, мин.', min = 0, max = 1000000, unit = '$' })
def(G, 'DoorTaxMax', { label = 'Налог на дверь, макс.', min = 0, max = 1000000, unit = '$' })
def(G, 'unarestpriceMin', { label = 'Выкуп из тюрьмы, мин.', min = 0, max = 65535, unit = '$' })
def(G, 'unarestpriceMax', { label = 'Выкуп из тюрьмы, макс.', min = 0, max = 65535, unit = '$' })
def(G, 'MinLotto', { label = 'Лотерея мэра, мин. ставка', min = 0, max = 100000000, unit = '$', client = true })
def(G, 'MaxLotto', { label = 'Лотерея мэра, макс. ставка', min = 0, max = 100000000, unit = '$', client = true })

G = 'Наёмники'
def(G, 'HitMinCost', { label = 'Заказ, мин. цена', min = 0, max = 100000000, unit = '$', client = true })
def(G, 'HitMaxCost', { label = 'Заказ, макс. цена', min = 0, max = 100000000, unit = '$', client = true })
def(G, 'HitCoolDown', { label = 'Перезарядка заказа', min = 0, max = 86400, unit = 'сек' })

G = 'Полиция и мэр'
def(G, 'WantedTime', { label = 'Длительность розыска', min = 10, max = 86400, unit = 'сек' })
def(G, 'WarrantTime', { label = 'Длительность ордера', min = 10, max = 86400, unit = 'сек' })
def(G, 'ArrestTime', { label = 'Срок ареста', min = 10, max = 86400, unit = 'сек' })
def(G, 'LockdownTime', { label = 'Длительность комендантского часа', min = 10, max = 86400, unit = 'сек' })

G = 'Игроки'
def(G, 'WalkSpeed', { label = 'Скорость шага', min = 50, max = 1000, unit = 'ед/с' })
def(G, 'RunSpeed', { label = 'Скорость бега', min = 50, max = 2000, unit = 'ед/с' })
def(G, 'ChangeJobTime', { label = 'Задержка смены профессии', min = 0, max = 3600, unit = 'сек' })
def(G, 'RagdollDelete', { label = 'Удаление трупов через', min = 0, max = 3600, unit = 'сек' })
def(G, 'PropLimit', { label = 'Лимит пропов', min = 0, max = 1000 })

G = 'AFK'
def(G, 'AfkDemote', { label = 'Снятие с профессии', min = 60, max = 86400, unit = 'сек', client = true })
def(G, 'AfkPropRemove', { label = 'Удаление пропов', min = 60, max = 86400, unit = 'сек', client = true })
def(G, 'AfkDoorSell', { label = 'Продажа дверей', min = 60, max = 86400, unit = 'сек', client = true })

G = 'Лимиты сущностей'
if SERVER and rp.cfg.Limits then
	local names = table.GetKeys(rp.cfg.Limits)
	table.sort(names)
	for _, name in ipairs(names) do
		def(G, 'limit.' .. name, { label = name, min = 0, max = 1000 })
	end
end

-- ─── Применение ─────────────────────────────────────────────────────────────

local onApply = {}
if SERVER then
	-- скорость ставится при спавне: живым поправить сразу (кто не в наручниках/аресте)
	onApply.WalkSpeed = function(old, new)
		for _, pl in ipairs(player.GetAll()) do
			if pl:GetWalkSpeed() == old then pl:SetWalkSpeed(new) end
		end
	end
	onApply.RunSpeed = function(old, new)
		for _, pl in ipairs(player.GetAll()) do
			if pl:GetRunSpeed() == old then pl:SetRunSpeed(new) end
		end
	end
end

-- v = nil — вернуть значение из cfg. Возвращает true, если значение поменялось.
local function applyOne(key, v)
	local d = S.Defs[key]
	if not d then return false end
	if v == nil then
		S.Values[key] = nil
		v = S.Defaults[key]
	else
		v = tonumber(v)
		if not v or v ~= v then return false end
		v = math.Clamp(math.floor(v), d.min or 0, d.max or 2^31)
		S.Values[key] = v
	end
	local old = cfgGet(key)
	if old == v then return false end
	cfgSet(key, v)
	if onApply[key] then pcall(onApply[key], old, v) end
	return true
end

-- После автообновления cfg/*.lua вернул файловые значения: накатываем сохранённые.
for key, v in pairs(S.Values) do
	if S.Defs[key] then cfgSet(key, v) end
end

if CLIENT then
	net.Receive('rp.WebSettings', function()
		local t = net.ReadTable()
		for key, v in pairs(t) do
			if S.Defs[key] and isnumber(v) then cfgSet(key, v) end
		end
	end)
	return
end

-- ─── Сервер ─────────────────────────────────────────────────────────────────

util.AddNetworkString 'rp.WebSettings'

local function clientValues()
	local t = {}
	for _, key in ipairs(S.Order) do
		if S.Defs[key].client then t[key] = cfgGet(key) end
	end
	return t
end

local function syncClients(target)
	net.Start('rp.WebSettings')
		net.WriteTable(clientValues())
	if target then net.Send(target) else net.Broadcast() end
end

hook('PlayerInitialSpawn', 'rp.WebSettings', function(pl)
	timer.Simple(10, function()
		if IsValid(pl) and next(S.Values) then syncClients(pl) end
	end)
end)

-- values: { key = number | false (сброс) }; full = true — ключей нет в values → сброс.
function S.Apply(values, full)
	local changed, clientChanged = {}, false
	local seen = {}
	for key, v in pairs(values or {}) do
		if S.Defs[key] then
			seen[key] = true
			if applyOne(key, (v ~= false) and v or nil) then
				changed[#changed + 1] = key
				if S.Defs[key].client then clientChanged = true end
			end
		end
	end
	if full then
		for key in pairs(S.Values) do
			if not seen[key] and applyOne(key, nil) then
				changed[#changed + 1] = key
				if S.Defs[key].client then clientChanged = true end
			end
		end
	end
	if clientChanged then syncClients() end
	if #changed > 0 then hook.Run('WebSettingsChanged', changed) end
	return changed
end

function S.Schema()
	local list = {}
	for _, key in ipairs(S.Order) do
		local d = S.Defs[key]
		list[#list + 1] = {
			key = key, group = d.group, label = d.label, unit = d.unit, note = d.note,
			min = d.min, max = d.max, client = d.client or false,
			default = S.Defaults[key], value = cfgGet(key),
		}
	end
	return list
end

local W = rp.WebWS
if W and W.On then
	W.On('settings.apply', function(data)
		local changed = S.Apply(istable(data.values) and data.values or {}, data.full == true)
		if data.id then W.Reply(data.id, true, { changed = changed }) end
	end)

	hook('WebWSConnected', 'rp.WebSettings', function()
		W.Send('settings.schema', { list = S.Schema() })
	end)
	-- автообновление при живом соединении: схема могла поменяться
	if W.IsConnected and W.IsConnected() then W.Send('settings.schema', { list = S.Schema() }) end
end

-- Фолбэк на старте: Node может быть недоступен, тогда берём значения из базы сами.
if not S._dbLoaded then
	S._dbLoaded = true
	timer.Simple(3, function()
		if not rp._Stats then return end
		rp._Stats:Query('SELECT k, v FROM web_settings;', function(rows)
			if not istable(rows) then return end
			local values = {}
			for _, row in ipairs(rows) do
				local n = tonumber(row.v)
				if row.k and n then values[row.k] = n end
			end
			S.Apply(values, false)
		end)
	end)
end

