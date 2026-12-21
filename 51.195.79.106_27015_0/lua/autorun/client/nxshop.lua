-- oink.industries
-- lua source: lua/autorun/client/nxshop.lua
nxshop = nxshop or {}
nxshop.hidenxshop = server.hidenxshop

local function load()
	include("nxshop/sh_currencies.lua")
	include("nxshop/locale.lua")
	
	include("nxshop/cl_item_panel.lua")
	include("nxshop/cl_wallet_panel.lua")
	include("nxshop/cl_actionmenu.lua")
	include("nxshop/cl_listmenu.lua")
	include("nxshop/cl_shop.lua")
	include("nxshop/aligner.lua")
	include("nxshop/sh_wearables.lua")
	include("nxshop/cl_wearables.lua")
	include("nxshop/cl_dermaskin.lua")

	include("nxshop/sh_items.lua")

	include("nxshop/cl_manifest.lua")
	include("nxshop/cl_networking.lua")
end

load()
concommand.Add("nxshop_cl", load)

