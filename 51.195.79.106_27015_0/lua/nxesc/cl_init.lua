-- oink.industries
-- lua source: lua/nxesc/cl_init.lua
include("menucontainer.lua")

local function rebuild()
	local visible = IsValid(spawnedMenuContainer) and spawnedMenuContainer:IsVisible()
	if IsValid(spawnedMenuContainer) then spawnedMenuContainer:Remove() end

	spawnedMenuContainer = vgui.Create("NxEscMenuContainer")
	spawnedMenuContainer:SetVisible(visible)
	if visible then spawnedMenuContainer:MakePopup() end
end

rebuild()
hook.Add("LocaleChanged", "nxesc2", rebuild)
hook.Add("OnScreenSizeChanged", "nxesc2", rebuild)

hook.Add("NxShowPauseMenu", "nxesc", function()
	if not IsValid(LocalPlayer()) or not IsValid(spawnedMenuContainer) then return end

	spawnedMenuContainer:SetVisible(true)
	spawnedMenuContainer:MakePopup()
	return false
end)

concommand.Add("killesc", function()
	if not LocalPlayer():IsAdmin() then return end

	hook.Remove("NxShowPauseMenu", "nxesc")
	hook.Remove("LocaleChanged", "nxesc2")
	hook.Remove("OnScreenSizeChanged", "nxesc2")
	if IsValid(spawnedMenuContainer) then spawnedMenuContainer:Remove() end
end)

