-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/hud/cl_context_menu.lua
if IsValid(DarkRP.ContextMenu) then
	DarkRP.ContextMenu:Remove()
end

local convar = GetConVar("cg_thirdperson")

local options = {
	["Share Props"] = function() RunConsoleCommand("share_props") end,
	["Third Person"] = function() RunConsoleCommand("cg_thirdperson", convar:GetBool() && 0 || 1) end,
	["Loadout"] = function() RunConsoleCommand("job_loadout") end,
	["Suicide"] = function() RunConsoleCommand("kill") end,
	["Surrender"] = function() RunConsoleCommand("surrender") end,
	["Marketplace"] = function() RunConsoleCommand("say", "!marketplace") end,
}
local options_count = table.Count(options)

hook.Add("OnContextMenuOpen", "DarkRP.Menu", function()
	if !IsValid(menu) then
		menu = vgui.Create("DPanel", g_ContextMenu)
		menu:SetSize(ScrW() * 0.1, ScrH() * 0.1)
		menu:SetPos(0, ScrH() / 2 - menu:GetTall() / 2)
		menu:SetSkin("material_dark")
		menu:SetMouseInputEnabled(true)

		local count = 0
		for k, v in pairs(options) do
			local btn = vgui.Create("DButton", menu)
			btn:SetSize(menu:GetWide(), menu:GetTall() / options_count)
			btn:SetPos(0, count * btn:GetTall())
			btn:SetText(k)
			btn.DoClick = v
			count = count + 1
		end
		DarkRP.ContextMenu = menu
	end
end)

hook.Add("CreateMove", "DarkRP.ContextMenuBlockAttack", function(cmd)
	if IsValid(g_ContextMenu) && g_ContextMenu:IsVisible() then
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
	end
end)
