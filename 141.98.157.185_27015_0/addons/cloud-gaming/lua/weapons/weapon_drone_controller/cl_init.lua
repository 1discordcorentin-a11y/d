-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_drone_controller/cl_init.lua
include("shared.lua")

local colRec = Color(255, 0, 0)
local colText = Color(200, 200, 200)
local colWarn = Color(255, 50, 50)
local colOk = Color(72, 200, 120)

local inputInterval = 0.1
local nextInput = 0
local lastInput
local lockedViewAngles

local rtSize = 2048
local rtName = "CG_DRONE_Feed_2K"
local droneRT = nil
local droneMat = nil

local function EnsureFeedTarget()
	if droneMat then return end
	droneRT = GetRenderTarget(rtName, rtSize, rtSize)
	droneMat = CreateMaterial("CG_DRONE_Mat", "UnlitGeneric", {
		["$basetexture"] = droneRT:GetName(),
		["$translucent"] = 1,
	})
end

-- StartChat / FinishChat cover the chat box before any character is typed (IsTyping can lag behind).
local droneChatOpen = false
hook.Add("StartChat", "Drone.ChatOpen", function()
	droneChatOpen = true
end)
hook.Add("FinishChat", "Drone.ChatClose", function()
	droneChatOpen = false
end)

local function InputBlockedByTextUI()
	if gui.IsConsoleVisible() then return true end
	local ply = LocalPlayer()
	if not IsValid(ply) then return true end
	if ply:IsTyping() or droneChatOpen then return true end
	return false
end

local function IsDroneFeedJammed(drone)
	if not IsValid(drone) or not CG.JammerZonesCL then return false end
	for ent, data in pairs(CG.JammerZonesCL) do
		if IsValid(ent) and drone:GetPos():Distance(data.pos) <= data.radius then
			return true
		end
	end
	return false
end

function SWEP:DrawHUD()
	local w, h = ScrW(), ScrH()

	if not self.GetPiloting or not self:GetPiloting() then
		if self.GetCooldownEnd and self:GetCooldownEnd() > CurTime() then
			local remaining = math.ceil(self:GetCooldownEnd() - CurTime())
			draw.SimpleText("DRONE RECHARGING: " .. remaining .. "s", "DermaDefaultBold", w / 2, h - 60, colWarn, TEXT_ALIGN_CENTER)
		end
		return
	end

	local drone = self:GetDrone()
	local owner = self:GetOwner()

	local panelW = math.floor(w * 0.75)
	local feedH = math.floor(h * 0.5)
	local statusH = 120
	local panelH = feedH + statusH + 60
	if panelH > h - 20 then
		feedH = h - 20 - statusH - 60
		panelH = feedH + statusH + 60
	end
	local panelX = math.floor((w - panelW) / 2)
	local panelY = math.floor((h - panelH) / 2)

	draw.RoundedBox(8, panelX - 1, panelY - 1, panelW + 2, panelH + 2, Color(0, 0, 0, 200))
	draw.RoundedBox(8, panelX, panelY, panelW, panelH, Color(26, 26, 26, 240))

	draw.RoundedBoxEx(8, panelX, panelY, panelW, 32, Color(34, 34, 34), true, true, false, false)
	surface.SetDrawColor(255, 255, 255, 20)
	surface.DrawRect(panelX + 8, panelY, panelW - 16, 1)
	surface.SetDrawColor(72, 200, 120)
	surface.DrawRect(panelX, panelY, 4, 32)
	draw.SimpleText("DRONE CONTROLLER", "DermaDefaultBold", panelX + 16, panelY + 8, Color(248, 248, 252))

	local tabX = panelX + 10
	local tabY = panelY + 42
	local tabW = panelW - 20
	local tabH = feedH

	draw.RoundedBox(4, tabX, tabY, tabW, tabH, Color(10, 10, 10, 255))

	if not IsValid(drone) then
		draw.SimpleText("NO SIGNAL", "DermaLarge", tabX + tabW / 2, tabY + tabH / 2, colRec, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	else
		local jammed = IsDroneFeedJammed(drone)

		if jammed then
			for i = 1, 60 do
				surface.SetDrawColor(255, 255, 255, math.random(10, 50))
				surface.DrawRect(math.random(tabX, tabX + tabW - 4), math.random(tabY, tabY + tabH), math.random(2, 10), 1)
			end
			draw.SimpleText("SIGNAL JAMMED", "DermaLarge", tabX + tabW / 2, tabY + tabH / 2, colRec, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			local a = drone:GetAngles()
			local renderAngles = Angle(a.p, a.y, 0)
			local renderOrigin = drone:GetPos() + drone:GetForward() * 9 + drone:GetUp() * 2
			local renderFov = 90
			local drawW = math.min(tabW, math.floor(tabH * 2.7))
			local drawX = tabX + math.floor((tabW - drawW) / 2)
			local rtUsedH = math.Clamp(math.Round(rtSize * (tabH / drawW)), 64, rtSize)

			EnsureFeedTarget()

			render.PushRenderTarget(droneRT)
				render.Clear(0, 0, 0, 255)
				render.RenderView({
					origin = renderOrigin,
					angles = renderAngles,
					x = 0, y = 0, w = rtSize, h = rtUsedH,
					fov = renderFov,
					drawviewmodel = false,
					drawhud = false,
					drawviewer = true,
				})
			render.PopRenderTarget()

			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(droneMat)
			surface.DrawTexturedRectUV(drawX, tabY, drawW, tabH, 0, 0, 1, rtUsedH / rtSize)

			draw.SimpleText("LIVE FEED - UAV-1", "DermaDefaultBold", tabX + 10, tabY + 5, colText)
			draw.SimpleText(os.date("%H:%M:%S"), "DermaDefault", tabX + tabW - 10, tabY + 5, colText, TEXT_ALIGN_RIGHT)

			if math.floor(CurTime() * 2) % 2 == 0 then
				surface.SetDrawColor(colRec)
				surface.DrawRect(tabX + 10, tabY + tabH - 20, 8, 8)
				draw.SimpleText("REC", "DermaDefaultBold", tabX + 22, tabY + tabH - 22, colRec)
			end
		end
	end

	surface.SetDrawColor(Color(0, 0, 0, 200))
	surface.DrawOutlinedRect(tabX, tabY, tabW, tabH, 1)

	local listX = panelX + 10
	local listY = tabY + tabH + 8
	local listW = panelW - 20
	local listInnerH = statusH

	draw.RoundedBox(6, listX, listY, listW, listInnerH, Color(30, 30, 30, 249))
	surface.SetDrawColor(Color(0, 0, 0, 200))
	surface.DrawOutlinedRect(listX, listY, listW, listInnerH, 1)

	local batteryLeft = IsValid(drone) and math.max(0, self:GetBatteryEnd() - CurTime()) or 0
	local batteryFrac = self.BatteryTime > 0 and (batteryLeft / self.BatteryTime) or 0
	local barW = math.min(280, listW - 40)
	local barH = 10
	local bx, by = listX + 14, listY + 14

	draw.SimpleText("Battery", "DermaDefaultBold", bx, by, Color(166, 166, 166))
	draw.RoundedBox(2, bx, by + 18, barW, barH, Color(40, 40, 40))
	draw.RoundedBox(2, bx, by + 18, barW * batteryFrac, barH, batteryFrac > 0.2 and colOk or colWarn)
	draw.SimpleText(math.ceil(batteryLeft) .. " s", "DermaDefault", bx + barW + 10, by + 16, colText)

	local row2y = by + 44
	if IsValid(drone) and IsValid(owner) then
		local alt = math.floor(drone:GetPos().z - owner:GetPos().z)
		local dist = math.floor(drone:GetPos():Distance(owner:GetPos()))
		local distCol = dist > 2400 and colWarn or colText
		draw.SimpleText("Altitude (rel.): " .. alt .. " units", "DermaDefault", bx, row2y, colText)
		draw.SimpleText("Range: " .. dist .. " / 3000", "DermaDefault", bx + math.floor(listW * 0.45), row2y, distCol)
	else
		draw.SimpleText("Telemetry unavailable", "DermaDefault", bx, row2y, colWarn)
	end

	draw.SimpleText("LMB / RMB: Recall   |   W / S: Fly   |   A / D: Turn   |   Space / Ctrl: Up / Down", "DermaDefault", panelX + panelW / 2, panelY + panelH - 18, Color(100, 100, 100), TEXT_ALIGN_CENTER)
end

function SWEP:Think()
	if not self.GetPiloting or not self:GetPiloting() then
		lastInput = nil
		return
	end

	local drone = self:GetDrone()
	if not IsValid(drone) then return end

	if CurTime() < nextInput then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local forward = 0
	local turn = 0
	local up = 0

	if not InputBlockedByTextUI() then
		if input.IsKeyDown(KEY_W) then forward = 1 end
		if input.IsKeyDown(KEY_S) then forward = -1 end
		if input.IsKeyDown(KEY_D) then turn = 1 end
		if input.IsKeyDown(KEY_A) then turn = -1 end
		if input.IsKeyDown(KEY_SPACE) then up = 1 end
		if input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL) then up = -1 end
	end

	local state = forward .. "|" .. turn .. "|" .. up
	if state == lastInput then return end
	lastInput = state
	nextInput = CurTime() + inputInterval

	RunConsoleCommand("_drone_input", tostring(drone:EntIndex()), tostring(forward), tostring(turn), tostring(up))
end

hook.Add("CreateMove", "Drone.StripMovement", function(cmd)
	local wep = LocalPlayer():GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "weapon_drone_controller" or not wep.GetPiloting or not wep:GetPiloting() then
		lockedViewAngles = nil
		return
	end

	if not lockedViewAngles then
		lockedViewAngles = cmd:GetViewAngles()
	end
	cmd:SetViewAngles(lockedViewAngles)

	local buttons = cmd:GetButtons()
	buttons = bit.band(buttons, bit.bnot(IN_FORWARD))
	buttons = bit.band(buttons, bit.bnot(IN_BACK))
	buttons = bit.band(buttons, bit.bnot(IN_MOVELEFT))
	buttons = bit.band(buttons, bit.bnot(IN_MOVERIGHT))
	buttons = bit.band(buttons, bit.bnot(IN_JUMP))
	buttons = bit.band(buttons, bit.bnot(IN_DUCK))
	buttons = bit.band(buttons, bit.bnot(IN_SPEED))
	cmd:SetButtons(buttons)
	cmd:SetForwardMove(0)
	cmd:SetSideMove(0)
	cmd:SetUpMove(0)
end)

hook.Add("PostPlayerDraw", "Drone.OverheadText", function(ply)
	if ply == LocalPlayer() then return end
	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "weapon_drone_controller" then return end
	if not wep.GetPiloting or not wep:GetPiloting() then return end

	local pos = ply:GetPos() + Vector(0, 0, 85)
	local ang = LocalPlayer():EyeAngles()
	ang:RotateAroundAxis(ang:Up(), -90)
	ang:RotateAroundAxis(ang:Forward(), 90)

	cam.Start3D2D(pos, ang, 0.15)
		draw.SimpleTextOutlined("Operating Drone", "DermaDefault", 0, 0, Color(180, 180, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0))
	cam.End3D2D()
end)

function SWEP:DrawWorldModel() end

