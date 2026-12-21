-- oink.industries
-- lua source: lua/restvideo/cl_properties.lua
-- Entity context menu is a presentation adapter; all mutations are rechecked server-side.
local function isRestVideoEntity(ent)
	return IsValid(ent) and ent.IsRestVideoEntity
end

local function canUse(self, ent, pl)
	if not isRestVideoEntity(ent) then return false end
	return gamemode.Call("CanProperty", pl, self.InternalName, ent) ~= false
end

local function addControl(name, label, action, callback)
	properties.Add("restvideo_" .. name, {
		MenuLabel = label,
		Order = 1000,
		MenuIcon = "icon16/control_play_blue.png",
		Filter = function(self, ent, pl)
			if not canUse(self, ent, pl) then return false end
			local screen = ent:GetScreen()
			return screen and screen:CanControl(action) or false
		end,
		Action = function(_, ent)
			if not isRestVideoEntity(ent) then return end
			local screen = ent:GetScreen()
			if screen and screen:CanControl(action) then callback(screen) end
		end,
	})
end

addControl("request", "RestVideo: Add URL to queue", "play", function(screen)
	local dialog = nxui.StringRequest("RestVideo", "Source URL (add to queue)", function(url) screen:Play(url) end, "")
	dialog:SetMaxCharacters(2048)
end)
addControl("pause", "RestVideo: Pause", "pause", function(screen) screen:Pause() end)
addControl("resume", "RestVideo: Resume", "resume", function(screen) screen:Resume() end)
addControl("stop", "RestVideo: Stop", "stop", function(screen) screen:Stop() end)
addControl("seek", "RestVideo: Seek", "seek", function(screen)
	nxui.StringRequest("RestVideo", "Position in seconds", function(position) screen:Seek(position) end, "0")
end)

addControl("lock", "RestVideo: Toggle requests open/closed", "lock", function(screen) screen:SetLocked(not screen:IsLocked()) end)
addControl("skip", "RestVideo: Skip current request", "skip", function(screen) screen:Skip() end)
addControl("vote", "RestVideo: Vote/unvote skip (cinema)", "vote", function(screen) screen:VoteSkip(not screen:GetState().hasVoted) end)

local function currentURL(ent)
	if not isRestVideoEntity(ent) then return end
	local screen = ent:GetScreen()
	if not screen or not screen:IsValid() then return end
	local current = screen:GetState().current
	local url = current and current.url
	if not isstring(url) or #url > 2048 or not url:match("^https?://%S+$") or url:find("[%z\1-\32\127]") then return end
	return url
end

properties.Add("restvideo_copy_url", {
	MenuLabel = "RestVideo: Copy media URL",
	Order = 1000,
	MenuIcon = "icon16/page_copy.png",
	Filter = function(self, ent, pl)
		return canUse(self, ent, pl) and currentURL(ent) ~= nil
	end,
	Action = function(self, ent)
		if not canUse(self, ent, LocalPlayer()) then return end
		local url = currentURL(ent)
		if url then SetClipboardText(url) end
	end,
})

properties.Add("restvideo_controls", {
	MenuLabel = "RestVideo: Open controls / queue",
	Order = 1000,
	MenuIcon = "icon16/television.png",
	Filter = function(self, ent, pl)
		return isfunction(RestVideo.OpenControls) and canUse(self, ent, pl)
	end,
	Action = function(_, ent)
		if isRestVideoEntity(ent) and isfunction(RestVideo.OpenControls) then RestVideo.OpenControls(ent:GetScreenID()) end
	end,
})

properties.Add("restvideo_local", {
	MenuLabel = "RestVideo: Toggle locally (E)",
	Order = 999,
	MenuIcon = "icon16/sound_mute.png",
	Filter = function(_, ent) return isRestVideoEntity(ent) end,
	Action = function(_, ent)
		if isRestVideoEntity(ent) then RestVideo.ToggleLocalScreen(ent:GetScreenID()) end
	end,
})

