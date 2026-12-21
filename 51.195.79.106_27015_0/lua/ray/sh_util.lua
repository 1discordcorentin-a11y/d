-- oink.industries
-- lua source: lua/ray/sh_util.lua
-- Ray SH Util Module

-- for when Moder Mode plugin is not used
function ray.meta.Player:ModerMode()
	return false
end

include("ray/sh_util_tasker.lua")

include("ray/sh_util_idip.lua")

ray.colors = {black = Color(0, 0, 0), white = Color(255, 255, 255), gray = Color(170, 170, 170), red = Color(255, 34, 34), green = Color(34, 255, 34), blue = Color(34, 34, 255), orange = Color(255, 136, 0)}

function ray.SortByMember(tbl, key, func)
	if func then
		table.sort(tbl, function(a, b) return func(a[key], b[key]) end)
	else
		table.sort(tbl, function(a, b) return a[key] < b[key] end)
	end
end

function ray.IsColor(var)
	if IsColor(var) then
		return true
	end
	if istable(var) and var.r and var.g and var.b then
		for k in pairs(var) do
			if k ~= "r" and k ~= "g" and k ~= "b" and k ~= "a" then
				return false
			end
		end
		return true
	end
	return false
end

function ray.Sort(a, b)
	return tostring(a):uforce():ucasefold() < tostring(b):uforce():ucasefold()
end

function ray.meta.Entity:ToString()
	return self:IsValid() and ("[" .. self:EntIndex() .. "][" .. self:GetClass() .. "]") or "[0][worldspawn]"
end

function ray.ParseCommand(raw, argn)
	local args = {}
	local inq = false
	local newarg = true
	local poss = {1}
	for pos = 1, raw:len() do
		local chr = raw[pos]
		if argn and #args == argn and not inq then
			args[#args] = args[#args] .. chr
		elseif chr == "\"" then
			newarg = true
			inq = not inq
			if inq then
				poss[#args + 1] = pos -- 1|2
			end
		elseif chr == " " and not inq then
			newarg = true
			poss[#args + 1] = pos + 1 -- 2|3
		elseif newarg then
			newarg = false
			args[#args + 1] = chr
			-- if not poss[#args] then
				-- poss[#args] = pos -- 1
			-- end
		else
			args[#args] = args[#args] .. chr
			-- poss[#args + 1] = pos + 1 -- 3
		end
	end
	return args, poss
end
function ray.BuildCommand(args, argn)
	argn = argn or #args
	local result = {}
	for k, v in ipairs(args) do
		if k < argn then
			if v:find(" ", nil, true) then
				v = "\"" .. v .. "\""
			end
			table.insert(result, v)
		end
	end
	return table.concat(result, " ")
end

function ray.getupvalue(func, name)
	local n = 1
	while true do
		local k, v = debug.getupvalue(func, n)
		if not k then
			break
		elseif k == name then
			return v
		end
		n = n + 1
	end
end

include("ray/sh_util_time.lua")

function ray.FindPlayer(text)
	if not text then return end

	local players = player.GetAll()

	local uid = tonumber(text)
	if uid then
		local tar = Player(uid)
		if tar:IsValid() then
			return tar
		end
	end

	local aid = text:AID() or text:SIDAID()
	if aid then
		for _, v in ipairs(players) do
			if v:AccountID() == aid then
				return v
			end
		end
	end

	local ip = SERVER and text:IP_AN()
	if ip then
		for _, v in ipairs(players) do
			if v:rayip() == ip then
				return v
			end
		end
	end

	if uid or aid then
		return -- чтобы случайно не нацелиться на игрока, у которого числа в имени похожи на UID, если мы искали игрока по точному ID
	end

	local tar
	local mindist = math.huge
	text = text:ucasefold()
	if text:find("^bot%d*$") then
		players = player.GetBots() -- чтобы гарантированно случайно не кикнуть игрока вместо бота
	end
	for _, v in ipairs(players) do
		local name = v:Name():ucasefold()
		if name == text then
			return v
		end
		if name:find(text, nil, true) then
			local dist = string.Levenshtein(name, text)
			if dist < mindist then
				tar = v
				mindist = dist
			end
		end

		-- todo: make it prefer rp name instead of steam name

		if v.SteamName then
			local name = v:SteamName():ucasefold()
			if name == text then
				return v
			end
			if name:find(text, nil, true) then
				local dist = string.Levenshtein(name, text)
				if dist < mindist then
					tar = v
					mindist = dist
				end
			end
		end
	end
	return tar
end

function ray.WeaponName(class)
	local wep = weapons.GetStored(class)
	if wep and wep.PrintName and wep.PrintName ~= "" then
		if wep.PrintName[1] ~= "#" then
			return wep.PrintName
		elseif language then
			return language.GetPhrase(wep.PrintName)
		end
	end
	return class
end

include("ray/sh_util_file.lua")

