-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/inventory/items/_hacking_usb.lua
ITEM.Name = "Hacking USB"
ITEM.Description = "Plug into a powered bitminer to hack it."
ITEM.Model = "models/craphead_scripts/bitminers/dlc/usb.mdl"
ITEM.Stackable = false
ITEM.Entity = "ch_bitminer_hacking_usb"
ITEM.Class = "ch_bitminer_hacking_usb"
ITEM.CountClass = "ch_bitminer_hacking_usb"
ITEM.CanUse = false
ITEM.Base = "base_commodity"
ITEM.ShouldSave = true

function ITEM:GetDropLimit(ply)
	for _, entity in ipairs(DarkRPEntities) do
		if entity.ent == self.Entity then
			return hook.Run("DarkRP.EntLimit", entity.ent, entity.max, ply) or tonumber(entity.max or 3)
		end
	end
end
