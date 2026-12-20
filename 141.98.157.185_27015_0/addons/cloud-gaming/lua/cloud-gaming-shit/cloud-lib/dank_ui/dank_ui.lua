-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/cloud-lib/dank_ui/dank_ui.lua
DankUI = DankUI or {}

DankUI.IncludeCL = (SERVER) and AddCSLuaFile or include
DankUI.Print = function(msg)
	print("Dank UI | " .. msg)
end

DankUI.Print("Loading...")

if CLIENT then
	local nerd = ScrH() <= 720

	local fontSizes = {
		["dank_ui.medium"] = nerd and 24 or 31,
		["dank_ui.small"] = nerd and 15 or 19,
		["dank_ui.large"] = nerd and 45 or 60,
		["dank_ui.30"] = nerd and 30 or 39,
		["dank_ui.20"] = nerd and 20 or 26,
	}

	surface.CreateFont("dank_ui.small", {
		font = "roboto", 
		size = fontSizes["dank_ui.small"],
		weight = 300
	})

	surface.CreateFont("dank_ui.medium", {
		font = "roboto", 
		size = fontSizes["dank_ui.medium"],
		weight = 500
	})

	surface.CreateFont("dank_ui.large", {
		font = "roboto", 
		size = fontSizes["dank_ui.large"],
		weight = 800
	})

	surface.CreateFont("dank_ui.30", {
		font = "roboto", 
		size = fontSizes["dank_ui.30"],
		weight = 30
	})

	surface.CreateFont("dank_ui.20", {
		font = "roboto", 
		size = fontSizes["dank_ui.20"],
		weight = 30
	})

	local surface = surface
	local surface_setdrawcolor = surface.SetDrawColor
	local surface_drawrect = surface.DrawRect
	local surface_drawoutlinedrect = surface.DrawOutlinedRect

	function DankUI.DrawBox(x, y, w, h, col)
		surface_setdrawcolor(col)
		surface_drawrect(x, y, w, h)
	end

	function DankUI.DrawOutline(w, h, col)
		surface_setdrawcolor(col)
		surface_drawoutlinedrect(0, 0, w, h)
	end

	function DankUI.DrawOutlinedBox(x, y, w, h, col1, col2)
		DankUI.DrawBox(x, y, w, h, col1)
		DankUI.DrawOutline(w, h, col2)
	end
end

DankUI.IncludeCL("util.lua")
DankUI.IncludeCL("element.lua")
DankUI.IncludeCL("fade.lua")
DankUI.IncludeCL("gradient.lua")

DankUI.IncludeCL("skins/default_skin.lua")
DankUI.IncludeCL("skins/material_dark.lua")

DankUI.IncludeCL("vgui/sidemenu.lua")
DankUI.IncludeCL("vgui/frame.lua")
DankUI.IncludeCL("vgui/selection.lua")
DankUI.IncludeCL("vgui/confirmation.lua")
DankUI.IncludeCL("vgui/fireworks.lua")
DankUI.IncludeCL("vgui/scroll.lua")
DankUI.IncludeCL("vgui/topmenu.lua")
DankUI.IncludeCL("vgui/divider.lua")
DankUI.IncludeCL("vgui/entry.lua")
DankUI.IncludeCL("vgui/button_list.lua")
DankUI.IncludeCL("vgui/searchable_list.lua")
DankUI.IncludeCL("vgui/categorylist.lua")
