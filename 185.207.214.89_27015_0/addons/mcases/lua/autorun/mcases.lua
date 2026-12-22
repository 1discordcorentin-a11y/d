-- oink.industries
-- lua source: addons/mcases/lua/autorun/mcases.lua
mCases = mCases or {}

-- meta
do
	AddCSLuaFile("mcases/meta/item.lua")
	include("mcases/meta/item.lua")

	AddCSLuaFile("mcases/meta/case.lua")
	include("mcases/meta/case.lua")

	AddCSLuaFile("mcases/meta/rarity.lua")
	include("mcases/meta/rarity.lua")
end

-- config
do
	AddCSLuaFile("mcases/config/rarity.lua")
	include("mcases/config/rarity.lua")

	AddCSLuaFile("mcases/config/items.lua")
	include("mcases/config/items.lua")

	AddCSLuaFile("mcases/config/cases.lua")
	include("mcases/config/cases.lua")
end

-- core
do
	AddCSLuaFile("mcases/core/vars.lua")
	include("mcases/core/vars.lua")

	AddCSLuaFile("mcases/core/banner.lua")

	if SERVER then
		include("mcases/core/claimed.lua")
		include("mcases/core/spin.lua")
		include("mcases/core/open.lua")
		include("mcases/core/weapons.lua")
	else
		include("mcases/core/banner.lua")
	end
end

-- ui
do
	AddCSLuaFile("mcases/ui/vgui/tooltip.lua")
	AddCSLuaFile("mcases/ui/vgui/deposit.lua")
	AddCSLuaFile("mcases/ui/vgui/label.lua")
	AddCSLuaFile("mcases/ui/vgui/button.lua")
	AddCSLuaFile("mcases/ui/vgui/category.lua")
	AddCSLuaFile("mcases/ui/vgui/frame.lua")

	AddCSLuaFile("mcases/ui/menu.lua")

	if CLIENT then
		include("mcases/ui/vgui/tooltip.lua")
		include("mcases/ui/vgui/deposit.lua")
		include("mcases/ui/vgui/label.lua")
		include("mcases/ui/vgui/button.lua")
		include("mcases/ui/vgui/category.lua")
		include("mcases/ui/vgui/frame.lua")

		include("mcases/ui/menu.lua")
	end
end

if SERVER then
	include("mcases/dailyshuffler.lua")
end
