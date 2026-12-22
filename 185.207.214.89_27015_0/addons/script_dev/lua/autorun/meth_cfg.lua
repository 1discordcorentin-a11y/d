-- oink.industries
-- lua source: addons/script_dev/lua/autorun/meth_cfg.lua
﻿MethProd_CanExplode = false
MethProd_ExpChance = 1500

MethProd_LabHealth = 150

MethProd_SellPrice = 1250

MethProd_Lvl1_CookSpeed = 180
MethProd_Lvl3_CookSpeed = 120

MethProd_Lvl1_MaxMeth = 100
MethProd_Lvl3_Maxmeth = 200

MethProd_Lvl1_ps = 2
MethProd_Lvl3_ps = 5

local ENT = FindMetaTable("Entity")
local oldSetModelScale = ENT.SetModelScale

function ENT:SetModelScale( scale, deltaTime )
	oldSetModelScale( self, scale, deltaTime )

	if not IsValid(self) then
		return
	end

	local min, max = self:OBBMins(), self:OBBMaxs()
	if min:Distance(max) > 12000 then
		print("This entity is way too big!")
		oldSetModelScale( self, 1, 0 )
	end
end
