-- oink.industries
-- lua source: lua/autorun/wchat_antispam.lua
local n_max = 3
local n_delay = 4

local comp_old = 30

local linkedChannels = {
	{"city", "advert"},
}

local function forchannel(data, channel)
	data[channel] = data[channel] or {}
	data = data[channel]

	data.n = data.n or 0

	return data
end

local function increment(data)
	data.n = data.n + 1
	data.last = RealTime()
end

local function CheckChatFlood(data, text)
	if data.last then
		data.n = math.max(0, data.n - math.floor((RealTime() - data.last) / n_delay))
	end

	if data.n >= n_max then
		-- print("REASON: N")
		return true
	end
end

local LocalChatFlood = {}

hook.Add("wChatPreSend", "CheckChatFlood", function(text, channel, pl)
	if hook.Run("CheckChatFloodIgnore", text) then return end

	local result = text:InputCheck(1, 4000)
	if result then
		-- print("REASON: InputCheck")
		return true
	end

	local data
	if pl then
		pl.ChatFlood = pl.ChatFlood or {}
		data = pl.ChatFlood
	else
		data = LocalChatFlood
	end

	for _, list in ipairs(linkedChannels) do
		if table.iHasValue(list, channel) then
			channel = list[1]
			break
		end
	end

	data = forchannel(data, channel)

	if CheckChatFlood(data, text) then
		return true
	elseif SERVER then
		increment(data, text)
	end
end)

if CLIENT then
	net.Receive("CheckChatFlood", function()
		increment(forchannel(LocalChatFlood, net.ReadString()))
	end)
end

if SERVER then
	util.AddNetworkString("CheckChatFlood")

	hook.Add("PlayerSay", "CheckChatFlood", function(pl, msg, team, chatType, prs)
		if not chatType then
			chatType = team and "team" or "all"
		end
		if KARMA and chatType == "team" and not pl:IsActiveSpecial() then
			chatType = "all"
		end

		if hook.Run("wChatPreSend", msg, chatType, pl) then
			pl:Print("❌")
			return ""
		end

		net.Start("CheckChatFlood")
		net.WriteString(chatType)
		net.Send(pl)
	end)
end
