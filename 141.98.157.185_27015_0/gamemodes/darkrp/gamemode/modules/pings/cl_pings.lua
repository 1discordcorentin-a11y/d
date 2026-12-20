-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/pings/cl_pings.lua
local pingKey = CreateClientConVar("cg_ping_key", MOUSE_MIDDLE, true, false)
local DOUBLE_CLICK_SECONDS = 0.3
local BLOCKED_WEAPONS = {ztm_trashcollector = true}
local pings = {}

local function DrawPings()
	local plyPos = LocalPlayer():GetPos()
	for label, ping in pairs(pings) do
		local dist = math.Round(plyPos:DistToSqr(ping.pos) / 10000)
		if ping.expires < CurTime() || dist < 10 then
			pings[label] = nil
		else
			local screen = ping.pos:ToScreen()
			if screen.visible then
				draw.SimpleTextOutlined(label, "dank_ui.small", screen.x, screen.y - 20, ping.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
				draw.SimpleTextOutlined(dist .. "m", "dank_ui.small", screen.x, screen.y, ping.color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
			end
		end
	end
	if !next(pings) then
		hook.Remove("HUDPaint", "Pings.Draw")
	end
end

net.Receive("Pings.Show", function()
	local pos, pingType, sender = net.ReadVector(), net.ReadString(), net.ReadPlayer()
	local info = Pings.Types[pingType]
	if !info || !IsValid(sender) || !GetConVar("cg_waypoints"):GetBool() then return end
	pings[sender:Nick() .. ": " .. info.label] = {pos = pos, color = info.color, expires = CurTime() + Pings.SECONDS}
	hook.Add("HUDPaint", "Pings.Draw", DrawPings)
end)

local function CanPingWithMouse(ply)
	if !ply:Alive() || ply:IsTyping() || vgui.CursorVisible() then return false end
	local weapon = ply:GetActiveWeapon()
	if IsValid(weapon) && BLOCKED_WEAPONS[weapon:GetClass()] then return false end
	return hook.Run("Pings.CanPing", ply) == true
end

hook.Add("PlayerButtonDown", "Pings.Button", function(ply, button)
	if button != pingKey:GetInt() || ply != LocalPlayer() || !IsFirstTimePredicted() || !CanPingWithMouse(ply) then return end
	if timer.Exists("Pings.Click") then
		timer.Remove("Pings.Click")
		RunConsoleCommand("cg_ping", "enemy")
		return
	end
	timer.Create("Pings.Click", DOUBLE_CLICK_SECONDS, 1, function()
		RunConsoleCommand("cg_ping", "go")
	end)
end)

