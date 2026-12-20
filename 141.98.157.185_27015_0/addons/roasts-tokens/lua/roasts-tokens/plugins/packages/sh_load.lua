-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/packages/sh_load.lua
Tokens.Packages = Tokens.Packages or {}

local to_make = {}
function Tokens.Packages.Create(tbl)
	table.insert(to_make, tbl)
end

Tokens.IncludeCL("cl_packages.lua")
Tokens.IncludeSV("sv_packages.lua")
Tokens.IncludeSH("sh_cfg.lua")

timer.Simple(10, function() -- item prices are not all there at load
	Tokens.Packages.Items = {}
	for k, tbl in pairs(to_make) do
		tbl.canSell = false
		tbl.save = false
		tbl.noSale = true
		//tbl.hidden = true
		local items = Tokens.Packages.Included[tbl.id].ids
		local total = 0
		for _, id in pairs(items) do
			local item = Tokens.GetItem(id)
			if !item then continue end
			total = total + item:GetPrice()
		end 
		tbl.price = math.Round(total - (total * 0.1))
		local ITEM = Tokens.CFG.CreateItem(tbl)
		table.insert(Tokens.Packages.Items, ITEM)
	end
	for _, item in pairs(Tokens.Packages.Items) do
		Tokens.CFG.AddItem(item)
		if SERVER then
			Tokens.DefineItem(item)
		end
	end
end)
