-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gangs/package_event/cl_package_event.lua
local event_on = false
local crown_mode = false
local drop_world_pos

local uiForeground2 = Color(255, 133, 51)
local uiBackground2 = Color(92, 92, 92, 120)
local uiDropFg = Color(40, 255, 120)
local uiDropBg = Color(18, 55, 32, 120)

net.Receive("Gangs.PackageEvent.State", function()
	event_on = net.ReadBool()
	crown_mode = net.ReadBool()
	if not event_on then
		drop_world_pos = nil
	end
end)

net.Receive("Gangs.PackageEvent.Drop", function()
	drop_world_pos = net.ReadVector()
end)

local function package_holder(ent)
	local p = ent:GetParent()
	if IsValid(p) and p:IsPlayer() then return p end
	return nil
end

hook.Add("HUDPaint", "Gangs.PackageEvent.ESP", function()
	if not event_on then return end
	local lp = LocalPlayer()
	if not IsValid(lp) or lp:InEvent() or lp:IsCloaked() then return end
	local is_cp = lp:isCP()
	if not is_cp and not lp:GetGang() then return end

	for _, e in ipairs(ents.FindByClass("gang_package")) do
		if not IsValid(e) or not e:GetEventActive() then continue end
		local holder = package_holder(e)
		if IsValid(holder) then
			if not is_cp and holder:isCP() then continue end
			if holder:Team() == TEAM_ADMIN or holder:Team() == TEAM_MOD then continue end
		end
		local pos = e:GetPos():ToScreen()
		if not pos.visible then continue end
		draw.WordBox(2, pos.x, pos.y - 60, crown_mode and "Gang crown" or "Gang package", "UiBold", uiBackground2, uiForeground2)
	end

	if drop_world_pos and not crown_mode then
		local pos = drop_world_pos:ToScreen()
		if pos.visible then
			draw.WordBox(2, pos.x, pos.y - 48, "Package drop-off", "UiBold", uiDropBg, uiDropFg)
		end
	end
end)

