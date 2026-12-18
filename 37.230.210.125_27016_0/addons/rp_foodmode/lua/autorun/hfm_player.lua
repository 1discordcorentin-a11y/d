-- oink.industries
-- lua source: addons/rp_foodmode/lua/autorun/hfm_player.lua
local meta = FindMetaTable("Player")

function meta:CanCookFood(luaname)
	
	local FTB = HFMGetTable(luaname)
	
	for k,v in pairs(FTB.Ingredients or {}) do
		--print("dddd "..self:HFM_AmountItem(k))
		if self:HFM_AmountItem(k) < v then
			 return false
		end
	end
	return true
end

if SERVER then
	function meta:HFM_AmountItem(luaname)
		local count = 0
		
		for k, v in pairs( self:GetInv() ) do
			if v.SubClass == luaname then
				count = v.Count
			end
		end
		return count
	end

else

	function meta:HFM_AmountItem(luaname)
		local count = 0
		for k, v in pairs( rp.inv.Data ) do
			if v.Title == HFM_Config.TableFoods[luaname][1][1] then
				count = v.Count
				break
			end
		end
		return count
	end

end

