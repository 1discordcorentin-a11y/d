-- oink.industries
-- lua source: lua/restvideo/cl_screens.lua
-- Client screen registry. Hosts render these room-bound objects; none owns a window.
RestVideo = RestVideo or {}
RestVideo.Screens = RestVideo.Screens or {}
local lastEndReport = setmetatable({}, {__mode = "k"})

function RestVideo.GetScreen(id)
	return RestVideo.Screens[id]
end

function RestVideo.SetListening(id, enabled)
	if not isstring(id) or #id > 48 or not id:match("^[%w_-]+$") then return end

	net.Start("restvideo_listen")
	net.WriteString(id)
	net.WriteBool(enabled == true)
	net.SendToServer()
end

function RestVideo.ReportEnded(id, mediaId, position)
	local screen = RestVideo.GetScreen(id)
	if not screen or not screen:IsValid() then return end
	local now = RealTime()
	if now < (lastEndReport[screen] or 0) then return end
	lastEndReport[screen] = now + .5

	net.Start("restvideo_ended")
	net.WriteString(id)
	net.WriteString(mediaId)
	net.WriteDouble(position)
	net.SendToServer()
end

local function removeScreen(id)
	local screen = RestVideo.Screens[id]
	if not screen then return end

	RestVideo.Screens[id] = nil
	screen:Remove()
	hook.Run("RestVideoScreenRemoved", id)
end

net.Receive("restvideo_state", function()
	local id = net.ReadString()
	local subscribed = net.ReadBool()
	if #id > 48 or not id:match("^[%w_-]+$") then return end
	if not subscribed then removeScreen(id) return end

	local url = net.ReadString()
	local active = net.ReadBool()
	local capabilities = net.ReadUInt(16)
	local state = net.ReadTable()
	if #url > 2048 or not url:match("^https?://%S+/watch/[%w_-]+$") then return end
	if not istable(state) or not istable(state.queue) or #state.queue > 20 then return end

	local screen = RestVideo.Screens[id]
	if screen and screen:GetWatchURL() ~= url then
		removeScreen(id)
		screen = nil
	end

	if not screen then
		screen = RestVideo.Screen(id, url)
		RestVideo.Screens[id] = screen
	end

	screen:ApplyState(active, capabilities, state)
	hook.Run("RestVideoScreenUpdated", screen)
end)

net.Receive("restvideo_notice", function()
	local id = net.ReadString()
	local code = net.ReadString()
	hook.Run("RestVideoNotice", id, code)
end)

hook.Add("ShutDown", "RestVideoScreens", function()
	for id in pairs(RestVideo.Screens) do removeScreen(id) end
end)

