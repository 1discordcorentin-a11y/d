-- oink.industries
-- lua source: lua/nxshop/locale.lua
local function assign()
	nxshop.l = nxlocale.getSpecificLngTable("shop", nxserv.region_lang)
end

assign()

hook.Add("LocaleChanged", "nxshop", assign)
