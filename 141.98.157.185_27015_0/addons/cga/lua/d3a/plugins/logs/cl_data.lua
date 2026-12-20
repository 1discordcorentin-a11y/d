-- oink.industries
-- lua source: addons/cga/lua/d3a/plugins/logs/cl_data.lua
local on_receive
local amount_to_receive 
local data_received = {}
local receive_count = 0

function Logs.RequestData(type, page, cback)
	net.Start("Logs.Data")
		net.WriteUInt(page, 2)
		net.WriteString(type)
	net.SendToServer()
	on_receive = cback
end

function Logs.RequestPlayerData(steamid, cback)
	net.Start("Logs.PlayerData")
		net.WriteString(steamid)
	net.SendToServer()
	on_receive = cback
end

net.Receive("Logs.StreamData", function()
	amount_to_receive = net.ReadUInt(4)
end)

local function ReceiveData(data)
	for k, v in ipairs(data) do
		table.insert(data_received, 1, v)
	end
	receive_count = receive_count + 1
	if receive_count >= amount_to_receive then
		if on_receive then
			on_receive(data_received)
		end
		receive_count = 0
		data_received = {}
		on_receive = nil
	end
end

function Logs.SetDataCallback(cback)
	on_receive = cback
end

net.Receive("Logs.Data", function()
	local data = net.ReadTable()
	ReceiveData(data)
end)

local function ReadEvent()
	local time = net.ReadFloat()
	local attacker = net.ReadUInt(2)
	local victim = net.ReadUInt(2)
	local event = net.ReadString()
	local wep = net.ReadUInt(2)
	local info = net.ReadTable()
	return {time=time, attacker=attacker, victim=victim, event=event, wep=wep, info=info}
end

local function ReadEvents()
	local events = {}
	local amount = net.ReadUInt(6)
	for i=1, amount do
		events[i] = ReadEvent()
	end
	return events
end

net.Receive("Logs.ViewInteraction", function()
	local data = net.ReadTable()
	if receive_count == 0 then
		local id = net.ReadUInt(16)
		on_receive = function(data)
			Logs.InteractionMenu(id, data)
		end
	end
	ReceiveData(data)
end)
