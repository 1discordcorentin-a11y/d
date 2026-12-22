-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/vgui/chatcomplete_cl.lua
chat.ac = chat.ac or {}

local AC = chat.ac

-- utf8_lower из utf8fix падает на utf8.clen, поэтому свой проход по символам
local UC_LC = utf8_uc_lc or {}
local UC_PATTERN = utf8_charpattern or '[%z\x01-\x7F\xC2-\xF4][\x80-\xBF]*'

local function Map(char)
	return UC_LC[char]
end

function AC.Lower(str)
	if (not str) or (str == '') then return '' end

	return string.lower((string.gsub(str, UC_PATTERN, Map)))
end

local Lower = AC.Lower

local PLAYER_TYPES = {
	player_steamid = true,
	player_entity = true,
	player_steamid_silent = true,
	player_entity_silent = true,
	player_entity_multi = true,
	player_steamid32 = true,
	player_steamid64 = true,
}

local TYPE_LABELS = {
	player = 'игрок',
	time = 'время',
	rank = 'ранг',
	number = 'число',
	word = 'слово',
	string = 'текст',
}

local KEY_LABELS = {
	target = 'игрок',
	targets = 'игроки',
	steamid = 'игрок',
	reason = 'причина',
	time = 'время',
	exp_time = 'срок',
	exp_rank = 'ранг',
	rank = 'ранг',
	amount = 'количество',
	message = 'сообщение',
	text = 'текст',
	name = 'ник',
	model = 'модель',
	health = 'здоровье',
	armor = 'броня',
	number = 'число',
	lua = 'код',
}

local UNIT_LABELS = {
	mi = 'минут',
	h = 'часов',
	d = 'дней',
	w = 'недель',
	mo = 'месяцев',
	y = 'лет',
}

local UNIT_ORDER = {'mi', 'h', 'd', 'w', 'mo', 'y'}
local TIME_PRESETS = {'30mi', '1h', '6h', '1d', '3d', '7d'}

AC.Labels = {
	advert = 'Реклама',
	ooc = 'OOC',
	looc = 'Локальный',
	me = 'Действие',
	['do'] = 'Описание',
	pm = 'ЛС',
	re = 'Ответ',
	whisper = 'Шёпот',
	yell = 'Крик',
	group = 'Группа',
	gang = 'Банда',
	org = 'Организация',
	darknet = 'ДаркНЕТ',
	broadcast = 'Мэр города',
	radiobrodact = 'Радиовещание',
	try = 'Попытка',
	roll = 'Кубик',
	report = 'Жалоба',
}

AC.Modes = {
	{ID = 'say', Label = 'Рядом', Color = chat.COL_NEUTRAL},
	{ID = 'ooc', Cmd = 'ooc', Label = 'OOC', Color = ui.col.DarkGreen},
	{ID = 'ad', Cmd = 'advert', Label = 'AD', Color = ui.col.DarkRed},
	{ID = 'me', Cmd = 'me', Label = 'ME', Color = ui.col.SUP},
	{ID = 'do', Cmd = 'do', Label = 'DO', Color = ui.col.Purple},
	{ID = 'looc', Cmd = 'looc', Label = 'LOOC', Color = Color(0, 150, 168)},
	{ID = 'pm', Cmd = 'pm', Label = 'ЛС', Color = Color(232, 196, 60)},
}

-- набранное вместо команды: // это /ooc, /// это /looc
AC.Prefixes = {
	['//'] = 'ooc',
	['///'] = 'looc',
}

-- команды, которые вместо режима открывают свою вкладку
local TAB_BY_CMD = {
	darknet = chat.TAB_CRIME,
	group = chat.TAB_GROUP,
	gang = chat.TAB_GANG,
}

AC.CmdColor = Color(32, 76, 208)

-- заполняется в chatcmds_cl.lua
AC.RPCommands = AC.RPCommands or {}
AC.Custom = AC.Custom or {}
AC.CustomVersion = AC.CustomVersion or 0

local MODE_FALLBACK = {
	ooc = {'string'},
	advert = {'string'},
	me = {'string'},
	['do'] = {'string'},
	looc = {'string'},
	pm = {'player', 'string'},
}

local MODE_BY_CMD = {}

for _, mode in ipairs(AC.Modes) do
	if mode.Cmd then MODE_BY_CMD[mode.Cmd] = mode end
end

function AC.ModeByCmd(name)
	return MODE_BY_CMD[name or '']
end

function AC.TabByCmd(name)
	return TAB_BY_CMD[name or '']
end

function AC.PrefixMode(prefix)
	local name = AC.Prefixes[prefix or '']

	return name and AC.Lookup(name)
end

local function ParamTypeMap()
	local out = {}

	if (not cmd) then return out end

	for k, v in pairs(cmd) do
		if isstring(k) and isnumber(v) and (not string.find(k, '^OPT_')) and (not string.find(k, '^ERROR_')) then
			out[v] = string.lower(k)
		end
	end

	return out
end

local function NormalType(name)
	name = string.lower(name or '')

	if PLAYER_TYPES[name] then return 'player' end
	if (name == 'raw') then return 'string' end
	if TYPE_LABELS[name] then return name end

	return 'string'
end

local function MakeArg(ptype, key, optional)
	local t = NormalType(ptype)

	return {
		Type = t,
		Key = key,
		Optional = (optional == true),
		Label = KEY_LABELS[key or ''] or TYPE_LABELS[t] or 'значение',
	}
end

local function CustomArgs(list)
	local out = {}

	for k, v in ipairs(list or {}) do
		if isstring(v) then
			out[k] = MakeArg(v)
		else
			out[k] = MakeArg(v[1] or v.Type, v[2] or v.Key, (v[3] or v.Optional) == true)
		end
	end

	return out
end

function AC.Register(name, data)
	data = data or {}
	data.Name = string.lower(name)
	data.Args = CustomArgs(data.Args)

	AC.Custom[data.Name] = data
	AC.CustomVersion = AC.CustomVersion + 1

	return data
end

local function CleanAliases(src, name)
	local out = {}

	for _, v in ipairs(src or {}) do
		if (v ~= name) and string.match(v, '^[%w_]+$') then out[#out + 1] = v end
	end

	return out
end

local function GroupByObject(tbl)
	local out = {}

	for name, obj in pairs(tbl) do
		local names = out[obj]

		if (not names) then
			names = {}
			out[obj] = names
		end

		names[#names + 1] = name
	end

	return out
end

local cache, cacheMap, cacheKey

local function BuildAdmin(add)
	if (not ba.cmd) then return end

	local pl = LocalPlayer()

	if (not pl:GetRankTable()) then return end

	for obj, names in pairs(GroupByObject(ba.cmd.GetTable())) do
		if pl:HasAccess(obj:GetFlag()) then
			local args = {}

			for k, v in ipairs(obj:GetArgs()) do
				args[k] = MakeArg(v.Param, v.Key, v.Flag == 'optional')
			end

			add(obj:GetName(), 'ba', args, CleanAliases(names, obj:GetName()), obj:GetHelp())
		end
	end
end

local function BuildRP(add)
	local allow = {}

	for _, name in ipairs(AC.RPCommands) do
		allow[string.lower(name)] = true
	end

	if (cmd and cmd.GetTable) then
		local types = ParamTypeMap()

		for obj, names in pairs(GroupByObject(cmd.GetTable())) do
			if allow[obj:GetName()] then
				local args = {}

				for k, v in ipairs(obj:GetParams()) do
					args[k] = MakeArg(types[v.Enum], nil, v.Opts[cmd.OPT_OPTIONAL] == true)
				end

				add(obj:GetName(), 'rp', args, CleanAliases(names, obj:GetName()))
			end
		end
	end

	for _, v in ipairs(chat.RPCommands or {}) do
		if allow[v.n] then
			local args = {}

			for k, t in ipairs(v.p or {}) do
				args[k] = MakeArg(t, nil, (v.o and v.o[k]) == 1)
			end

			add(v.n, 'rp', args, CleanAliases(v.a, v.n))
		end
	end
end

local function BuildCustom(add)
	local pl = LocalPlayer()

	for name, data in pairs(AC.Custom) do
		if data.Visible and (not data.Visible(pl)) then continue end

		if (not data.Flag) or (pl:GetRankTable() and pl:HasAccess(data.Flag)) then
			add(name, 'ba', data.Args, CleanAliases(data.Aliases, name), data.Help)
		end
	end
end

function AC.Commands()
	local pl = LocalPlayer()

	if (not IsValid(pl)) or (not pl.GetRankTable) then return {}, {} end

	local rank = pl:GetRankTable()
	local key = (rank and rank:GetName() or '?') .. '|' .. (chat.RPCommandsVersion or 0) .. '|' .. AC.CustomVersion .. '|' .. table.Count(ba.cmd and ba.cmd.GetTable() or {})

	if cache and (cacheKey == key) then return cache, cacheMap end

	local list, byName = {}, {}

	local function add(name, kind, args, aliases, help)
		if byName[name] then return end

		local entry = {
			Name = name,
			Kind = kind,
			Args = args,
			Aliases = aliases,
			Help = help,
			Label = AC.Labels[name] or ('/' .. name),
		}

		list[#list + 1] = entry
		byName[name] = entry

		for _, alias in ipairs(aliases) do
			if (not byName[alias]) then byName[alias] = entry end
		end
	end

	BuildAdmin(add)
	BuildRP(add)
	BuildCustom(add)

	for name, types in pairs(MODE_FALLBACK) do
		if (not byName[name]) then
			local args = {}

			for k, t in ipairs(types) do
				args[k] = MakeArg(t)
			end

			add(name, 'rp', args, {})
		end
	end

	table.sort(list, function(a, b) return a.Name < b.Name end)

	cache, cacheMap, cacheKey = list, byName, key

	return cache, cacheMap
end

function AC.Lookup(name)
	if (not name) or (name == '') then return end

	local _, map = AC.Commands()

	return map[string.lower(name)]
end

function AC.AvailableModes()
	local out = {}

	for _, mode in ipairs(AC.Modes) do
		if (not mode.Cmd) or AC.Lookup(mode.Cmd) then out[#out + 1] = mode end
	end

	return out
end

function AC.Signature(entry)
	if entry.Sig then return entry.Sig end

	local out = {}

	for k, arg in ipairs(entry.Args) do
		out[k] = arg.Optional and ('[' .. arg.Label .. ']') or ('<' .. arg.Label .. '>')
	end

	entry.Sig = out
	entry.SigText = table.concat(out, ' ')

	return out
end

function AC.SignatureText(entry)
	AC.Signature(entry)

	return entry.SigText
end

--
-- Suggestions
--
local function ScoreCommand(entry, low)
	if (low == '') then return MODE_BY_CMD[entry.Name] and 0 or 2 end
	if (entry.Name == low) then return 0 end
	if string.StartWith(entry.Name, low) then return 1 end

	for _, alias in ipairs(entry.Aliases) do
		if string.StartWith(alias, low) then return 2 end
	end

	if string.find(entry.Name, low, 1, true) then return 3 end
end

local function SortByScore(a, b)
	if (a.Score ~= b.Score) then return a.Score < b.Score end
	if (#a.Insert ~= #b.Insert) then return #a.Insert < #b.Insert end

	return a.Insert < b.Insert
end

function AC.CommandSuggestions(token)
	local low = string.lower(token)
	local out = {}

	for _, entry in ipairs(AC.Commands()) do
		local score = ScoreCommand(entry, low)

		if score then
			out[#out + 1] = {
				Text = '/' .. entry.Name,
				Insert = entry.Name,
				Hint = AC.SignatureText(entry),
				Cmd = entry,
				Score = score,
			}
		end
	end

	table.sort(out, SortByScore)

	return out
end

-- в поле ввода игрок выглядит как Ник[STEAM_0:1:1], перед отправкой остаётся только SteamID
function AC.PlayerToken(pl)
	return (string.gsub(pl:Name(), '%s+', '')) .. '[' .. pl:SteamID() .. ']'
end

function AC.StripTokens(text)
	return (string.gsub(text, '[^%s]-%[(STEAM_%d+:%d:%d+)%]', '%1'))
end

local function FindBySteamID64(id)
	if player.GetBySteamID64 then return player.GetBySteamID64(id) end

	return player.GetBySteamID(util.SteamIDFrom64(id))
end

-- что игрок ввёл до подмены: SteamID, SteamID64 или ничего, если выбрал из списка
AC.TokenSource = AC.TokenSource or {}

local function ResolveToken(token)
	local pl

	if string.match(token, '^STEAM_%d+:%d:%d+$') then
		pl = player.GetBySteamID(token)
	elseif string.match(token, '^7656119%d%d%d%d%d%d%d%d%d%d$') then
		pl = FindBySteamID64(token)
	else
		return
	end

	if (not IsValid(pl)) then return end

	AC.TokenSource[pl:SteamID()] = token

	return AC.PlayerToken(pl)
end

AC.TOKEN_PATTERN = '%[STEAM_%d+:%d:%d+%]'

local resolveSkip, resolveUndone

local function FixToken(token)
	if (token == resolveSkip) then return end
	if string.match(token, '^.-' .. AC.TOKEN_PATTERN .. '$') then return end

	-- шаблон разбит: возвращаем то, что игрок вводил, иначе просто ник
	if string.find(token, '%[STEAM', 1) then
		local source = AC.TokenSource[string.match(token, '%[(STEAM_%d+:%d:%d+)') or '']

		if source then
			resolveUndone = source

			return source
		end

		return (string.gsub(token, '%[STEAM[^%s%]]*%]?', ''))
	end

	return ResolveToken(token)
end

-- вставленный SteamID/SteamID64 онлайн игрока сразу превращается в Ник[STEAM_0:1:1]
function AC.ResolveIDs(text, skip)
	resolveSkip, resolveUndone = skip, nil

	local out = string.gsub(text, '%S+', FixToken)

	resolveSkip = nil

	return out, resolveUndone
end

function AC.PlayerSuggestions(token)
	local low = Lower(token)
	local out = {}

	for _, pl in ipairs(player.GetAll()) do
		local name = pl:Name()
		local pos = (low == '') and 1 or string.find(Lower(name), low, 1, true)

		if pos then
			out[#out + 1] = {
				Text = name,
				Insert = AC.PlayerToken(pl),
				Hint = pl:GetJobName(),
				Score = (pos == 1) and 0 or 1,
				Sort = Lower(name),
				Player = pl,
			}
		end
	end

	table.sort(out, function(a, b)
		if (a.Score ~= b.Score) then return a.Score < b.Score end

		return a.Sort < b.Sort
	end)

	return out
end

function AC.TimeSuggestions(entry, token)
	local units = (entry.Kind == 'ba') and ba.NumberUntits or (cmd and cmd.TimeUnits)
	local out = {}

	if (not units) then return out end

	local num = string.match(token, '^(%d+)$')

	if num then
		for _, unit in ipairs(UNIT_ORDER) do
			if units[unit] then
				out[#out + 1] = {Text = num .. unit, Insert = num .. unit, Hint = num .. ' ' .. UNIT_LABELS[unit]}
			end
		end

		return out
	end

	if (token == '') then
		for _, preset in ipairs(TIME_PRESETS) do
			local n, unit = string.match(preset, '^(%d+)(%a+)$')

			if units[unit] then
				out[#out + 1] = {Text = preset, Insert = preset, Hint = n .. ' ' .. UNIT_LABELS[unit]}
			end
		end

		return out
	end

	local parts, valid = {}, true

	for n, unit in string.gmatch(string.lower(token), '(%d+)(%a+)') do
		if units[unit] then
			parts[#parts + 1] = n .. ' ' .. UNIT_LABELS[unit]
		else
			valid = false
		end
	end

	if valid and (#parts > 0) then
		out[1] = {Text = token, Insert = token, Hint = table.concat(parts, ' ')}
	end

	return out
end

function AC.RankSuggestions(token)
	if (not ba.ranks) then return {} end

	local low = string.lower(token)
	local seen, out = {}, {}

	for _, rank in pairs(ba.ranks.GetTable()) do
		if (not seen[rank]) then
			seen[rank] = true

			local name = rank:GetName()

			if (low == '') or string.find(name, low, 1, true) then
				out[#out + 1] = {
					Text = rank:GetNiceName(),
					Insert = name,
					Score = string.StartWith(name, low) and 0 or 1,
				}
			end
		end
	end

	table.sort(out, SortByScore)

	return out
end

function AC.EmoteSuggestions(token)
	local low = string.lower(token)
	local out = {}

	for name, emote in pairs(ba.chatEmotes or {}) do
		if string.StartWith(string.lower(name), low) then
			out[#out + 1] = {Text = name, Insert = name, Emote = emote, Score = 0}
		end
	end

	table.sort(out, SortByScore)

	return out
end

--
-- Analysis
--
local function CountTokens(text)
	local n = 0

	for _ in string.gmatch(text, '%S+') do
		n = n + 1
	end

	return n
end

local function SplitTail(text)
	return string.match(text, '^(.-)([^%s]*)$')
end

local function FreeTextSuggestions(ctx)
	if (ctx.Token == '') then return {} end
	if (string.sub(ctx.Token, 1, 1) == ':') then return AC.EmoteSuggestions(ctx.Token) end

	return AC.PlayerSuggestions(ctx.Token)
end

function AC.Analyze(text, mode)
	local ctx = {Stage = 'none', Head = '', Token = '', Suggestions = {}}
	local prefix = string.sub(text, 1, 1)
	local entry, argStart = mode, 1

	if (prefix == '/') or (prefix == '!') then
		local space = string.find(text, ' ', 2, true)

		if (not space) then
			ctx.Stage = 'cmd'
			ctx.Head = prefix
			ctx.Token = string.sub(text, 2)
			ctx.Suggestions = AC.CommandSuggestions(ctx.Token)

			return ctx
		end

		entry = AC.Lookup(string.sub(text, 2, space - 1))
		argStart = space + 1

		if (not entry) then return ctx end
	elseif (not entry) then
		ctx.Stage = 'chat'
		ctx.NoSpace = true
		ctx.Head, ctx.Token = SplitTail(text)
		ctx.Suggestions = FreeTextSuggestions(ctx)

		return ctx
	end

	local head, token = SplitTail(string.sub(text, argStart))
	local index = CountTokens(head) + 1
	local last = #entry.Args

	ctx.Stage = 'arg'
	ctx.Cmd = entry
	ctx.Head = string.sub(text, 1, argStart - 1) .. head
	ctx.Token = token
	ctx.ArgIndex = index

	if (last == 0) then
		ctx.ArgIndex = 0

		return ctx
	end

	if (index > last) and (entry.Args[last].Type ~= 'string') then
		ctx.ArgIndex = 0

		return ctx
	end

	local arg = entry.Args[math.min(index, last)]

	ctx.Arg = arg
	ctx.ArgIndex = math.min(index, last)

	if (arg.Type == 'player') then
		ctx.Suggestions = AC.PlayerSuggestions(token)
	elseif (arg.Type == 'time') then
		ctx.Suggestions = AC.TimeSuggestions(entry, token)
	elseif (arg.Type == 'rank') then
		ctx.Suggestions = AC.RankSuggestions(token)
	elseif (arg.Type == 'string') then
		ctx.NoSpace = true
		ctx.FullToken = (entry.Kind == 'ba')
		ctx.Suggestions = FreeTextSuggestions(ctx)
	end

	return ctx
end

--
-- Popup
--
local FONT_ROW = 'ba.chat.Tab'
local FONT_HINT = 'ba.chat.PMText'

local ROW_H = 26
local HEAD_H = 26
local HELP_H = 20
local PAD = 6
local MAX_ROWS = 7

local COL_BG = Color(255, 255, 255, 22)
local COL_LINE = Color(255, 255, 255, 61)
local COL_SEL = Color(255, 255, 255, 62)
local COL_HOVER = Color(255, 255, 255, 90)
local COL_ROW = Color(225, 225, 232)

local POP = {}

function POP:Init()
	self:SetMouseInputEnabled(true)
	self:SetKeyboardInputEnabled(false)

	self.Hovered = 0
	self.First = 1
	self.Sel = 1
end

function POP:Setup(chatbox)
	self.ChatBox = chatbox
end

function POP:Rows()
	return self.RowCount or 0
end

function POP:HeaderTall()
	local ctx = self.Ctx

	if (not ctx) then return 0 end
	if (ctx.Stage == 'cmd') then return HEAD_H end
	if (not ctx.Cmd) then return 0 end

	return HEAD_H + (ctx.Cmd.Help and HELP_H or 0)
end

function POP:Update(ctx, sel, x, bottom, wide)
	self.Ctx = ctx
	self.Sel = sel or 1
	self.RowCount = 0

	if (not ctx) or ((#ctx.Suggestions == 0) and (not ctx.Cmd)) then
		self:SetVisible(false)

		return
	end

	local head = self:HeaderTall()
	local room = math.floor((bottom - 8 - head - PAD * 2) / ROW_H)
	local rows = math.Clamp(math.min(#ctx.Suggestions, MAX_ROWS), 0, math.max(room, 0))
	local tall = head + rows * ROW_H + PAD * ((rows > 0) and 2 or 1)

	if (tall < ROW_H) then
		self:SetVisible(false)

		return
	end

	self.RowCount = rows
	self.First = math.Clamp(self.Sel - math.floor(rows * .5), 1, math.max(#ctx.Suggestions - rows + 1, 1))

	self:SetVisible(true)
	self:SetSize(wide, tall)
	self:SetPos(x, bottom - tall)
	self:MoveToFront()
end

function POP:RowAt(y)
	local top = self:HeaderTall() + PAD
	local idx = math.floor((y - top) / ROW_H) + self.First

	if (y < top) or (idx < self.First) or (idx > self.First + self:Rows() - 1) then return end

	return idx
end

function POP:OnCursorMoved(x, y)
	self.Hovered = self:RowAt(y) or 0
end

function POP:OnCursorExited()
	self.Hovered = 0
end

function POP:OnMousePressed(mb)
	if (mb ~= MOUSE_LEFT) then return end

	local idx = self:RowAt(select(2, self:CursorPos()))
	if (not idx) then return end

	self.ChatBox.ACSel = idx
	self.ChatBox:AcceptComplete()
	self.ChatBox.txtEntry:RequestFocus()
end

local KEYS_HINT = 'Tab — выбрать   ↑↓ — листать'

function POP:PaintHeader(w, ctx, a)
	surface.SetFont(FONT_HINT)

	local room = w - PAD * 2 - surface.GetTextSize(KEYS_HINT) - 16

	draw.SimpleText(KEYS_HINT, FONT_HINT, w - PAD - 6, HEAD_H * .5, ColorAlpha(chat.COL_NEUTRAL, 190 * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local entry = ctx.Cmd

	if (not entry) then
		draw.SimpleText('Команды', FONT_HINT, PAD + 6, HEAD_H * .5, ColorAlpha(COL_ROW, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		return
	end

	local name = '/' .. entry.Name
	local x = PAD + 6

	surface.SetFont(FONT_ROW)
	draw.SimpleText(name, FONT_ROW, x, HEAD_H * .5, ColorAlpha(ui.col.White, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	x = x + surface.GetTextSize(name) + 8

	for k, part in ipairs(AC.Signature(entry)) do
		local wide = surface.GetTextSize(part)

		if (x + wide > room) then break end

		local col = (ctx.ArgIndex == k) and ui.col.SUP or COL_ROW

		draw.SimpleText(part, FONT_ROW, x, HEAD_H * .5, ColorAlpha(col, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		x = x + wide + 6
	end

	if entry.Help then
		draw.SimpleText(entry.Help, FONT_HINT, PAD + 6, HEAD_H + HELP_H * .5 - 3, ColorAlpha(chat.COL_NEUTRAL, 235 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

function POP:Paint(w, h)
	local ctx = self.Ctx
	if (not ctx) then return end

	local a = (IsValid(self.ChatBox) and self.ChatBox:GetFadeAlpha()) or 1
	if (a <= 0) then return true end

	RNDX.Draw(8, 0, 0, w, h, nil, RNDX.BLUR + RNDX.SHAPE_FIGMA)
	RNDX.Draw(8, 0, 0, w, h, ColorAlpha(COL_BG, COL_BG.a * a), RNDX.SHAPE_FIGMA)
	RNDX.DrawOutlined(8, 0, 0, w, h, ColorAlpha(COL_LINE, COL_LINE.a * a), 1, RNDX.SHAPE_FIGMA)

	local head = self:HeaderTall()

	if (head > 0) then self:PaintHeader(w, ctx, a) end

	local rows = self:Rows()
	local y = head + PAD

	for i = 0, rows - 1 do
		local idx = self.First + i
		local item = ctx.Suggestions[idx]

		if (not item) then break end

		local active = (idx == self.Sel)

		if active or (idx == self.Hovered) then
			local col = active and COL_SEL or COL_HOVER

			RNDX.Draw(8, PAD, y, w - PAD * 2, ROW_H, ColorAlpha(col, col.a * a), RNDX.SHAPE_FIGMA)
		end

		local tx = PAD + 8

		if item.Emote then
			if (not item.Emote.mat) and (not item.Emote.matloading) then ba.LoadSingleEmote(item.Emote) end

			if item.Emote.mat then
				surface.SetDrawColor(255, 255, 255, 255 * a)
				surface.SetMaterial(item.Emote.mat)
				surface.DrawTexturedRect(tx, y + 5, 16, 16)
			end

			tx = tx + 22
		end

		draw.SimpleText(item.Text, FONT_ROW, tx, y + ROW_H * .5, ColorAlpha(active and ui.col.White or COL_ROW, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if item.Hint then
			surface.SetFont(FONT_ROW)

			local used = tx + surface.GetTextSize(item.Text)

			surface.SetFont(FONT_HINT)

			if (used + surface.GetTextSize(item.Hint) + 24 < w) then
				draw.SimpleText(item.Hint, FONT_HINT, w - PAD - 8, y + ROW_H * .5, ColorAlpha(chat.COL_NEUTRAL, (active and 255 or 200) * a), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end

		y = y + ROW_H
	end

	return true
end

vgui.Register('ba_chat_complete', POP, 'ui_panel')

