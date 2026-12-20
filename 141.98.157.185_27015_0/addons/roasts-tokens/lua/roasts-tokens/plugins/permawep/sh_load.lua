-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/permawep/sh_load.lua
Tokens.Permaweps = Tokens.Permaweps or {Exists={}}

Tokens.Permaweps.CPBanned = {
	["pickaxe"] = true
}

local function BoughtPermaWeapon(class)
	return function(ply) 
		Cloud.PlayerData.UpdateTable(ply, "permaWeapons", class, true) 
		local wep = ply:Give(class)
        if IsValid(wep) then
            wep.Permawep = true
        end
	end
end

local function RemovePermaWeapon(class)
	return function(ply) Cloud.PlayerData.UpdateTable(ply, "permaWeapons", class, nil) end
end

function Tokens.Permaweps.Create(tbl)
	tbl.func = BoughtPermaWeapon(tbl.swep)
	tbl.onSell = RemovePermaWeapon(tbl.swep)
	tbl.save = true
	if !tbl.description then
		tbl.description = "Permanent weapon."
	end
	local ITEM = Tokens.CFG.CreateItem(tbl)
	ITEM.Swep = tbl.swep
	ITEM.IsPermaWep = true
	Tokens.Permaweps.Exists[tbl.id] = true

	function ITEM:GetSwep()
		return self.Swep
	end
	return ITEM
end

Tokens.IncludeSH("sh_cfg.lua")
Tokens.IncludeSH("sh_legacy_rp_rewards.lua")
/*

Tokens.IncludeCL("cl_variant.lua")
Tokens.IncludeSH("sh_variants.lua")
Tokens.IncludeSV("sv_variants.lua")
*/

local function Load()
	Tokens.Permaweps.Load()
	for _, item in pairs(Tokens.Permaweps.Items) do
		Tokens.CFG.AddItem(item)
	end
	for _, item in pairs(Tokens.Permaweps.LegacyRPRewardItems or {}) do
		Tokens.CFG.AddItem(item)
	end
end
Load()

Tokens.IncludeSV("sv_permawep.lua")
Tokens.IncludeSV("sv_equip.lua")
