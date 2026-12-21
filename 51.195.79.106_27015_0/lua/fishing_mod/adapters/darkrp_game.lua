-- oink.industries
-- lua source: lua/fishing_mod/adapters/darkrp_game.lua
local adapter = fishingmod.adapter

function adapter.getLanguage()
	return DarkRP and DarkRP.getLanguage and DarkRP.getLanguage()
end

if SERVER then
	function adapter.cosmogramDestination(pl)
		return chance(0.1) and DarkRP.retrieveJailPos() or select(2, hook.Run("PlayerSelectSpawn", pl))
	end

	function adapter.addFishingBeacon(pl, ent)
		local beacons = DarkRP and DarkRP.Analytics and DarkRP.Analytics.beacons
		local activity = beacons and pl.Activity and pl:Activity("fishing")
		if activity and activity.AddBeacon and not beacons[ent] then activity:AddBeacon(ent) end
	end

	function adapter.notifyDebug(pl, message)
		if DarkRP and DarkRP.notify then DarkRP.notify(pl, 1, 4, message) else pl:ChatPrint(message) end
	end

	hook.Add("PlayerCanPickupItem", "item_battery", function(pl, ent)
		if ent:GetClass() == "item_battery" and pl:Armor() + 15 > 50 then return false end
	end)

	local destructible = {fishing_mod_catch_stove = true, prop_thumper = true, fishing_mod_catch_cosmogram = true}
	hook.Add("FishingModCaught", "не_стройте_неуничтожаемые_стены_из_печек", function(_, ent)
		if not destructible[ent:GetClass()] then return end
		propd.InitHealth(ent)
		ent:SetPropHealth(ent.maxhp)
	end)

	hook.Add("frozen_CanUnfreeze", "fishing", function(_, ent)
		if ent:CatchData() then return false end
	end)

	hook.Add("ShouldGhost", "fishing", function(_, ent)
		if ent:CatchData() then return true end
	end)
else
	function adapter.formatMoney(amount)
		if DarkRP and DarkRP.formatMoney then return DarkRP.formatMoney(amount) end
		return "$" .. string.Comma(amount)
	end

	function adapter.canDrawRodHUD(owner)
		local pl = LocalPlayer()
		return owner == pl or pl:Team() == TEAM_FISH
	end

	function adapter.catchDisplayY()
		if DarkRP and isnumber(DarkRP.EntityDisplayOY) and isnumber(DarkRP.EntityDisplaySpacing) then return DarkRP.EntityDisplayOY end
	end

	function adapter.finishCatchDisplay(y)
		DarkRP.EntityDisplayOY = y + DarkRP.EntityDisplaySpacing
	end

	function adapter.drawWeaponControls(weapon)
		if not (DarkRP and DarkRP.drawWeaponControls) then return end
		DarkRP.drawWeaponControls(weapon)
		return true
	end

	function adapter.dispatchesStoveUse() return GAMEMODE and GAMEMODE.CanUse end
	function adapter.handlesBuyLastBind() return xinput and xinput.binds and xinput.binds[KEY_G] end
end

