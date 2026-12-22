-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/core/complete_helpers.lua
local function GetCommandAutocompleteInput(text)
	return (text or ""):match("^%S+") or ""
end

local function IsTypingCommandArgs(text)
	return string.find(text or "", "%s") ~= nil
end

local function MatchesCommandAutocomplete(command_text, command_input, is_typing_args)
	if command_input == "" then return false end

	if is_typing_args then
		return command_text == command_input
	end

	return string.find(command_text, command_input, 1, true) ~= nil
end

echat:AddAutoComplete("PlayerHelper", function(text, word)
	if not string.find(word, "@", 1, true) then return end

	word = string.sub(string.lower(word),2,-1)
	local checking = word:len() > 0

	local suggestions = {}
	for _, ply in player.Iterator() do
		local new_text = (ply:Nick() or "unknown")
		if checking then
			if not string.find(string.lower(new_text), word, 1, "true") then continue end
		end

		table.insert(suggestions, {type = "player", offset=-1, text=new_text})
	end
	return suggestions
end)

echat:AddAutoComplete("EmojiHelper", function(text, word)
	if not echat.config.emojies then return end
	if word[1] then
		if word[1] ~= ":" then return nil end
	end

	local suggestions = {}

	local limit = echat.addon:GetVar("autocomplete_count") or 20
	for name in pairs(echat:GetEmojiTable()) do

		local command_text = string.Trim(":"..name..":")
		if (string.find(command_text, word, 1, true) ~= nil) then
			suggestions[#suggestions + 1] = {type="command", icon=echat:GetEmoji(name), offset=0, text=command_text}
			if #suggestions >= limit then break end
		end

	end

	return suggestions
end)

echat:AddAutoComplete("ParserHelper", function(text, word)
	if word[1] then
		if word[1] ~= echat.COMMAND_BRACKET_1 then return nil end
	end

	local suggestions = {}
	local ply = LocalPlayer()

	for i, name in ipairs(echat:GetParserList()) do
		local parser = echat:GetParser(name)

		if isfunction(parser.custom_check) then
			if not parser.custom_check(ply, parser) then
				continue
			end
		end

		local example = parser.example or name
		if istable(example) and table.IsSequential(example) then
			for k,v in ipairs(example) do
				local ex = example[k] or name
				local command_text = string.Trim(echat.COMMAND_BRACKET_1..(ex)..echat.COMMAND_BRACKET_2)
				if (string.find(command_text, word, 1, true) ~= nil) then
					table.insert(suggestions, {type="command", icon=parser.icon, offset=0, text=command_text, description = parser.description})
				end
			end
		else
			local command_text = string.Trim(echat.COMMAND_BRACKET_1..(example)..echat.COMMAND_BRACKET_2)
			if (string.find(command_text, word, 1, true) ~= nil) then
				table.insert(suggestions, {type="command", offset=0, text=command_text, description = parser.description})
			end
		end

	end

	return suggestions
end)

echat:AddAutoComplete("CustomCommands",function(text, word)
	local command_input = GetCommandAutocompleteInput(text)
	if command_input == "" then return end

	local is_typing_args = IsTypingCommandArgs(text)
	local suggestions = {}
	for cmd_name, values in pairs(echat.config.custom_commands) do
		local command_text = string.Trim(cmd_name)
		if MatchesCommandAutocomplete(command_text, command_input, is_typing_args) then
			table.insert(suggestions, {
				type="command",
				replace="command",
				offset=0,
				text=command_text,
				args=values["args"],
				description=values["description"]
			})
		end
	end
	return suggestions
end)

echat:AddAutoComplete("PP_Core_Commands",function(text,word)
    local commands=PPGM and PPGM.Commands
    if not commands or type(commands.ChatSuggestions)~="function" then return end
    return commands.ChatSuggestions(text,LocalPlayer())
end)

if DarkRP then
	echat:AddAutoComplete("DarkRP_Commands",function(text, word)
		if not string.StartsWith(text or "", "/") then return end

		local command_input = GetCommandAutocompleteInput(text)
		local is_typing_args = IsTypingCommandArgs(text)
		local suggestions = {}
		for k,v in pairs(DarkRP.chatCommands) do
			local command_text = string.Trim("/"..v.command)
	    	if MatchesCommandAutocomplete(command_text, command_input, is_typing_args) then
				table.insert(suggestions, {type="command", replace="command", offset=0, text=command_text,description=v.description})
			end
		end
		return suggestions
	end)
end

if sam and sam.command then
	local commands = sam.command.get_commands()

    local function getSamCommandsAutoComplete(text, word)
		if not string.StartsWith(text or "", "!") then return end

		local commandInput = GetCommandAutocompleteInput(text)
		local isTypingArgs = IsTypingCommandArgs(text)
        local ply = LocalPlayer()
        local suggestions = {}

        for _, v in ipairs(commands) do

            if PPGM and PPGM.Commands and PPGM.Commands.IsNativePRName(v.name) then continue end

            if not v.name or not sam.ranks.has_permission(ply:GetUserGroup(), v.permission) then
                continue
            end

            local commandText = string.Trim("!" .. v.name)

            if MatchesCommandAutocomplete(commandText, commandInput, isTypingArgs) then
                local args

                if v.args then
                    args = {}

                    for _, arg in ipairs(v.args) do
                        table.insert(args, string.format("<%s>", arg.hint or arg.name))
                    end
                end

                table.insert(suggestions, {
                    type = "command",
                    replace = "command",
                    offset = 0,
                    text = commandText,
                    args = args,
                    description = v.help
                })
            end
        end

        return suggestions
    end

    echat:AddAutoComplete("SAM_Commands", getSamCommandsAutoComplete)
end

if Lyn and Lyn.Command and isfunction(Lyn.Command.GetAll) then
    local function translateLynText(text)
        if not isstring(text) then return text end
        if string.sub(text, 1, 1) ~= "#" then return text end

        local phrase = string.sub(text, 2)
        return language and language.GetPhrase and language.GetPhrase(phrase) or text
    end

    local function canUseLynCommand(ply, cmd)
        if not cmd.permission then return true end

        if isfunction(Lyn.Command.PlayerHasPermission) then
            return Lyn.Command.PlayerHasPermission(cmd.name, ply)
        end

        return true
    end

    local function getLynCommandsAutoComplete(text, word)
        local commands = Lyn.Command.GetAll()
        if not commands then return end

        local commandInput = GetCommandAutocompleteInput(text)
        local isTypingArgs = IsTypingCommandArgs(text)
        local ply = LocalPlayer()
        local suggestions = {}

        for _, cmd in pairs(commands) do
            local prefix = cmd.chat_prefix or "!"

            if not string.StartsWith(text or "", prefix) then
                continue
            end

            if not cmd.name or not canUseLynCommand(ply, cmd) then
                continue
            end

            local args

            if cmd.parameters then
                args = {}

                for _, param in ipairs(cmd.parameters) do
                    local hint = translateLynText(param.hint) or param.name
                    table.insert(args, string.format("<%s>", hint))
                end
            end

            for _, identifier in ipairs(cmd.identifiers or {cmd.name}) do
                local commandText = string.Trim(prefix .. identifier)

                if MatchesCommandAutocomplete(commandText, commandInput, isTypingArgs) then
                    table.insert(suggestions, {
                        type = "command",
                        replace = "command",
                        offset = 0,
                        text = commandText,
                        args = args,
                        description = translateLynText(cmd.help)
                    })
                end
            end
        end

        return suggestions
    end

    echat:AddAutoComplete("Lyn_Commands", getLynCommandsAutoComplete)
end

if sAdmin then
	local sadmin_prefixes = {"!", "/"}
	local commands = sAdmin.commands

	local function getsAdminAutoComplete(text, word)
		local cont = false
		local cmd_pref = "!"

		for _, pref in ipairs(sadmin_prefixes) do
			if string.StartsWith(text or "", pref) then
				cont = true
				cmd_pref = pref
				break
			end
		end
		if not cont then return end

		local command_input = GetCommandAutocompleteInput(text)
		local is_typing_args = IsTypingCommandArgs(text)
        local ply = LocalPlayer()
        local suggestions = {}

        for _, v in pairs(commands) do

            if not v.name then
                continue
            end

            local commandText = cmd_pref..v.name

            if MatchesCommandAutocomplete(commandText, command_input, is_typing_args) then
                local args

                if v.inputs then
                    args = {}

                    for _, arg in ipairs(v.inputs) do
						if not arg[2] then continue end
                        table.insert(args, string.format("<%s>", arg[2]))
                    end
                end

                table.insert(suggestions, {
                    type = "command",
                    replace = "command",
                    offset = 0,
                    text = commandText,
                    args = args,
                    description = v.help
                })
            end
        end

        return suggestions
    end

	echat:AddAutoComplete("sAdmin_Commands", getsAdminAutoComplete)
end

if ulx then
	local cmds = {}
	local prefix = "!"

	for _,category in pairs(ulx.cmdsByCategory) do
		for _,cmd in ipairs(category) do
			local desc = cmd.helpStr

			local args = {}
			for _, v in ipairs(cmd.args or {}) do
				if not v.hint then continue end
				table.insert(args,  "<"..tostring(v.hint)..">")
			end

			for _, v in ipairs(cmd.say_cmd or {}) do
				if string.len(v) < 2 then continue end
				if v[1] ~= prefix then continue end
				table.insert(cmds, {
					["desc"] = desc,
					["cmd"] = v,
					["args"] = args,
				})
			end
		end
	end

	local function getsULXAutoComplete(text, word)
		if text[1] ~= prefix then return end

		local command_input = GetCommandAutocompleteInput(text)
		local is_typing_args = IsTypingCommandArgs(text)
        local ply = LocalPlayer()
        local suggestions = {}

        for _, v in pairs(cmds) do

            local commandText = v.cmd

            if MatchesCommandAutocomplete(commandText, command_input, is_typing_args) then
                table.insert(suggestions, {
                    type = "command",
                    replace = "command",
                    offset = 0,
                    text = commandText,
                    args = v.args,
                    description = v.desc
                })
            end
        end

        return suggestions
    end

	echat:AddAutoComplete("ULX_Commands", getsULXAutoComplete)
end

