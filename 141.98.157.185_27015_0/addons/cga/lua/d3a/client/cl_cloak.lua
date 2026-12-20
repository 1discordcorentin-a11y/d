-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_cloak.lua
local player_GetAll = player.GetAll
local ents_GetAll = ents.GetAll
local drawEsp = Cloud.DrawESP

local convar = CreateClientConVar("cloak_view_ents", "0")

local blacklist = {
	['env_sprite'] = true,
	['prop_dynamic'] = true,
	['prop_physics'] = true,
	['class C_BaseEntity'] = true,
	['class C_BaseFlex'] = true,
	['class C_BaseToggle'] = true,
	['class C_EnvTonemapController'] = true,
	['class C_FuncAreaPortalWindow'] = true,
}

local exploiting_ents = {
	['printr_automated'] = true,
	['weed_plant_automated'] = true,
	['gang_credit_printer'] = true
}

local invisible_weapons = {
	['keys'] = true,
	['bhop_swep'] = true,
	['climb_swep2'] = true
}

net.Receive("CGA.Cloak", function(l, ply)
	local weapons_shown = false
	local flashlight_on = false
	local cloaked = true
	hook.Add("HUDPaint", "CGA.ESP", function()
		if !LocalPlayer():IsCloaked() then
			hook.Remove("HUDPaint", "CGA.ESP")

			if timer.Exists("CGA.ShownWeaponsReminder") then
				timer.Remove("CGA.ShownWeaponsReminder")
			end
			if timer.Exists("CGA.ShownFlashlightReminder") then
				timer.Remove("CGA.ShownFlashlightReminder")
			end
			cloaked = false
		end

		-- Trialling this, might remove if getting bad feeedback
		-- Currently, cloaked people with weapons out can be seen by everyone.
		-- Only happens after switching weapons when cloaked
		-- Could resolve server side with a hook to SetNoDraw()
		if cloaked then
			if IsValid(LocalPlayer():GetActiveWeapon()) and !D3A.IsCurrentlySpectating() and LocalPlayer():GetActiveWeapon():GetNoDraw() == false and !invisible_weapons[LocalPlayer():GetActiveWeapon():GetClass()] and !weapons_shown then
				weapons_shown = true
				local function remindWeaponsShown()
					D3A.Chat.Add("Reminder: Your weapons are visible while cloaked. Use keys to ensure they are hidden.")
				end
				timer.Create("CGA.ShownWeaponsReminder", (Cloud.TestMode and 5 or 30), 0, remindWeaponsShown)
				remindWeaponsShown()
			end
	
			if D3A.IsCurrentlySpectating() or IsValid(LocalPlayer():GetActiveWeapon()) and invisible_weapons[LocalPlayer():GetActiveWeapon():GetClass()] then
				weapons_shown = false
				if timer.Exists("CGA.ShownWeaponsReminder") then
					timer.Remove("CGA.ShownWeaponsReminder")
				end
			end
	
			if LocalPlayer():FlashlightIsOn() && !flashlight_on then
				flashlight_on = true
				local function remindFlashlightShown()
					D3A.Chat.Add("Reminder: Your flashlight is visible while cloaked.")
				end
				timer.Create("CGA.ShownFlashlightReminder", (Cloud.TestMode and 5 or 30), 0, remindFlashlightShown)
				remindFlashlightShown()
			end
	
			if !LocalPlayer():FlashlightIsOn() then
				flashlight_on = false
				if timer.Exists("CGA.ShownFlashlightReminder") then
					timer.Remove("CGA.ShownFlashlightReminder")
				end
			end
		end

		for k, v in pairs(player_GetAll()) do
			if v==LocalPlayer() then continue end

			-- If LP is Event Staff, show other event staff and event players, *regardless of rank*
			if LocalPlayer():Team() == TEAM_EVENT && (v:InEvent() || v:Team() == TEAM_EVENT) then
				drawEsp(v, true)
				continue
				-- If LP is Event Staff, hide non-event players.
			elseif LocalPlayer():Team() == TEAM_EVENT and !v:InEvent() then
				continue
			end

			if v:IsCloaked() && v:GetGroupWeight() > LocalPlayer():GetGroupWeight() then
				continue
			end

			drawEsp(v, true)
		end

		if LocalPlayer():IsSeniorAdmin() then
			for k, v in pairs(ents_GetAll()) do
				if convar:GetBool() && !v:IsDoor() && !blacklist[v:GetClass()] && !v:IsPlayer() && !string.StartWith(v:GetClass(), 'pcasino') then
					if convar:GetString() == "2" and !exploiting_ents[v:GetClass()] then continue end
					Cloud.DrawEntity(v)
				end
			end
		end
	end)
end)
