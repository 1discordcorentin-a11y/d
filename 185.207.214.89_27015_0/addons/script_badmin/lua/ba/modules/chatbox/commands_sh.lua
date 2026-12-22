-- oink.industries
-- lua source: addons/script_badmin/lua/ba/modules/chatbox/commands_sh.lua
require 'cmd'
require 'pon'

local NET = 'ba.chat.Commands'

local function ParamTypes()
	local out = {}

	if (not cmd) then return out end

	for k, v in pairs(cmd) do
		if isstring(k) and isnumber(v) and (not string.find(k, '^OPT_')) and (not string.find(k, '^ERROR_')) then
			out[v] = string.lower(k)
		end
	end

	return out
end

if (SERVER) then
	util.AddNetworkString(NET)

	local payload, warned

	local function Build()
		local types = ParamTypes()
		local byObj, out = {}, {}

		for name, obj in pairs(cmd.GetTable()) do
			local entry = byObj[obj]

			if (not entry) then
				entry = {n = obj:GetName(), a = {}, p = {}, o = {}}

				byObj[obj] = entry
				out[#out + 1] = entry

				for k, v in ipairs(obj:GetParams()) do
					entry.p[k] = types[v.Enum] or 'string'
					entry.o[k] = v.Opts[cmd.OPT_OPTIONAL] and 1 or 0
				end
			end

			if (name ~= entry.n) then entry.a[#entry.a + 1] = name end
		end

		return out
	end

	net.Receive(NET, function(_, pl)
		if (not IsValid(pl)) or ((pl.baNextCmdSync or 0) > CurTime()) then return end

		pl.baNextCmdSync = CurTime() + 30

		if (not payload) then payload = util.Compress(pon.encode(Build())) end

		if (not payload) or (#payload > 60000) then
			if (not warned) then
				warned = true

				ba.print('Chatbox: список RP команд не влезает в один net-пакет, автодополнение будет неполным')
			end

			return
		end

		net.Start(NET)
			net.WriteUInt(#payload, 32)
			net.WriteData(payload, #payload)
		net.Send(pl)
	end)

	hook.Add('BadminPlguinsLoaded', 'ba.chat.DropCommandCache', function()
		payload, warned = nil, nil
	end)
else
	chat.RPCommands = chat.RPCommands or {}
	chat.RPCommandsVersion = chat.RPCommandsVersion or 0

	local function Request()
		net.Start(NET)
		net.SendToServer()
	end

	net.Receive(NET, function()
		local size = net.ReadUInt(32)
		if (size < 1) then return end

		local raw = util.Decompress(net.ReadData(size))
		if (not raw) or (raw == '') then return end

		local ok, list = pcall(pon.decode, raw)
		if (not ok) or (not istable(list)) then return end

		chat.RPCommands = list
		chat.RPCommandsVersion = chat.RPCommandsVersion + 1
	end)

	hook.Add('InitPostEntity', 'ba.chat.RequestCommands', Request)

	if IsValid(LocalPlayer()) then timer.Simple(1, Request) end
end

