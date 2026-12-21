-- oink.industries
-- lua source: lua/restvideo/cl_controls.lua
local controlsPanel, requestPanel

local function validScreen(screen)
	return screen and screen:IsValid() and RestVideo.GetScreen(screen:GetId()) == screen
end

function RestVideo.CloseControls()
	if IsValid(controlsPanel) then controlsPanel:Remove() end
	controlsPanel = nil
end

function RestVideo.RequestMedia(screen)
	if not validScreen(screen) or not screen:CanControl("play") then return end
	RestVideo.CloseControls()
	if IsValid(requestPanel) then requestPanel:Remove() end

	requestPanel = nxui.StringRequest("ADD MEDIA", "Source URL (add to queue)", function(url)
		if not validScreen(screen) or not screen:CanControl("play") then return end
		if not isstring(url) then return end
		screen:Play(url)
	end, "")
	requestPanel:SetMaxCharacters(2048)
	requestPanel.restVideoScreenId = screen:GetId()
end

function RestVideo.OpenControls(id)
	local screen = RestVideo.GetScreen(id)
	if not validScreen(screen) then return end
	RestVideo.CloseControls()
	if MediaPlayer and MediaPlayer.HideSidebar then MediaPlayer.HideSidebar() end

	controlsPanel = vgui.Create("RestVideoControls")
	controlsPanel:SetScreen(screen)
	controlsPanel:MakePopup()
	controlsPanel:MoveToFront()
	controlsPanel:SetKeyboardInputEnabled(false)
	controlsPanel:SetMouseInputEnabled(true)
	return controlsPanel
end

hook.Add("RestVideoScreenUpdated", "RestVideoMenu", function(screen)
	if not IsValid(controlsPanel) then return end
	local selected = controlsPanel:GetScreen()
	if not selected or selected:GetId() ~= screen:GetId() then return end
	if selected ~= screen or not validScreen(screen) then RestVideo.CloseControls() return end
	controlsPanel:UpdateScreen()
end)
hook.Add("RestVideoScreenRemoved", "RestVideoMenu", function(id)
	local screen = IsValid(controlsPanel) and controlsPanel:GetScreen()
	if screen and screen:GetId() == id then RestVideo.CloseControls() end
	if IsValid(requestPanel) and requestPanel.restVideoScreenId == id then requestPanel:Remove() end
end)

-- Open after DarkRP has made its fullscreen context menu a popup.
hook.Add("ContextMenuOpened", "RestVideoMenu", function()
	local pl = LocalPlayer()
	if not IsValid(pl) then return end
	local ent = pl:GetEyeTrace().Entity
	if IsValid(ent) and ent.IsRestVideoEntity then RestVideo.OpenControls(ent:GetScreenID()) end
end)
hook.Add("OnContextMenuClose", "RestVideoMenu", RestVideo.CloseControls)
hook.Add("ShutDown", "RestVideoMenu", function()
	RestVideo.CloseControls()
	if IsValid(requestPanel) then requestPanel:Remove() end
end)

concommand.Add("restvideo_watch", function(_, _, args)
	local id = args[1]

	if not id then
		local pl = LocalPlayer()
		if not IsValid(pl) then return end
		local ent = pl:GetEyeTrace().Entity
		if IsValid(ent) and ent.IsRestVideoEntity then id = ent:GetScreenID() end
	end

	RestVideo.OpenControls(id)
end)
concommand.Add("restvideo_close", function()
	RestVideo.CloseControls()
	if IsValid(requestPanel) then requestPanel:Remove() end
end)

