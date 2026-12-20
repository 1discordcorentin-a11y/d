-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/stores/sh_cfg.lua
Stores = Stores || {}

Stores.MinPrice = Cloud.DevMode && 2 || 500
Stores.MaxPrice = 2147483647
Stores.Fee = 0.05
Stores.MaxSaleSlots = 20
