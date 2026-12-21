-- oink.industries
-- lua source: lua/ray/sh_commands.lua
-- Ray SH Commands Module

ray.CmdPlAcTypes = tokeys{"ply", "mix"}

function ray.FindChatCommand(ply, text)
	local commands = ray.GetCommands()

	local found_cmd
	local found_len = 0
	for cmdname, cmd in pairs(commands) do
		if cmd.prefix and text:Left(#cmd.prefix) == cmd.prefix and #cmd.prefix > found_len and ply:HasAccess(cmd.access or cmd.name) then
			found_cmd = cmd
			found_len = #cmd.prefix
		end
	end
	if found_cmd then
		return found_cmd, text:sub(found_len + 1)
	end

	local prefix, cmdname, text = text:match("^(%p)(%S+)%s*(.*)$")
	if prefix == "!" or prefix == "$" and ply:HasAccess("silent") then
		local cmd = commands[cmdname:ucasefold()]
		if cmd and ply:HasAccess(cmd.access or cmd.name) then
			return cmd, text, prefix == "$"
		end
	end
end

