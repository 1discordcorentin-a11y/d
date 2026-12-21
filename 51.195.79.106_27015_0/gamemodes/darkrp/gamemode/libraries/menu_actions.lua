-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/libraries/menu_actions.lua
local menuActions = {}

function menuActions.Option(title, icon, cmd, test)
	local ok, ret = pcall(DarkRP.getPhrase, title)
	return {title = ok and ret or title, icon = icon, cmd = cmd, test = test}
end

function menuActions.SubMenu(title, icon, func, test)
	return {title = title, icon = icon, func = func, test = test}
end

function menuActions.Spacer(test)
	return {test = test}
end

local function processAction(action, value, target)
	if type(action[1]) == "function" then
		action[1](value, target)
		return
	end

	local args = table.Copy(action)
	table.insert(args, value)
	if args[1] == "darkrp" then
		table.remove(args, 1)
		BlueCommand(unpack(args))
	elseif args[1] == "blue" then
		table.remove(args, 1)
		DarkRP.Command(unpack(args))
	else
		RunConsoleCommand(unpack(args))
	end
end

local openDialogs = {}

function menuActions.QueryOnce(title, text, ...)
	if IsValid(openDialogs[title]) and not openDialogs[title]:IsMarkedForDeletion() then return end

	openDialogs[title] = darkrp.DermaQuery(title, text, ...)
end

function menuActions.RequestC(config, ...)
	local action = {...}
	return function(target)
		if IsValid(openDialogs[config.title]) and not openDialogs[config.title]:IsMarkedForDeletion() then return end

		local title = DarkRP.getPhrase(config.title) or config.title
		local text = DarkRP.getPhrase(config.text) or config.text
		local function submit(value)
			processAction(action, value, target)
		end

		local frame
		if not config.number then
			frame = darkrp.StringRequest(title, text, submit)
		else
			local default = isfunction(config.def) and config.def() or config.def
			local min = isfunction(config.min) and config.min() or config.min
			local max = isfunction(config.max) and config.max() or config.max
			frame = darkrp.NumberRequest(title, text, default, submit, nil, nil, nil, min, max)
		end

		openDialogs[config.title] = frame
		if config.warning then frame:SetWarning(DarkRP.getPhrase(config.warning) or config.warning) end
		if config.maxchar then frame:SetMaxCharacters(config.maxchar) end
		if config.price then frame:SetPrice(config.symbol, config.price) end
	end
end

function menuActions.Request(title, text, ...)
	return menuActions.RequestC({title = title, text = text}, ...)
end

function menuActions.RequestN(title, text, def, min, max, ...)
	return menuActions.RequestC({title = title, text = text, number = true, def = def, min = min, max = max}, ...)
end

function menuActions.GetSortedPlayers()
	local players = player.GetAll()
	table.sort(players, function(a, b)
		return ray.Sort(a:Name(), b:Name())
	end)
	return players
end

return menuActions

