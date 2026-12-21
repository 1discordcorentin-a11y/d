-- oink.industries
-- lua source: lua/autorun/nxui.lua
local components = {
	"tab_scroller",
	"button",
	"input",
	"common",
	"progress",
	"back_button",
	"generic_frame",
	"generic_frame_paged",
	"tooltip",
	"skin",
	"menu",
	"omnibox",
	"menu_bar",
	"list_view",
	"tree",
	"warning",
	"dialogs",
	"selectable_document",
}

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("nxui/style.lua")

	for _, name in ipairs(components) do
		AddCSLuaFile("nxui/" .. name .. ".lua")
	end
	return
end

local style = include("nxui/style.lua")

for _, name in ipairs(components) do
	include("nxui/" .. name .. ".lua")(style)
end

local banned = {
	0x534D, -- left-facing swastika
	0x5350, -- right-facing swastika
}

function nxui.FilterText(str)
	--if nxserv.region_lang ~= "fr" then return str end

	for _, code in ipairs(banned) do
		local char = utf8.char(code)
		str = str:gsub(char, "*")
	end

	return util.FilterText(str, TEXT_FILTER_CHAT)
end

