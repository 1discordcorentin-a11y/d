-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/weapon_cctv_monitor/cl_init.lua
include("shared.lua")

local colRec = Color(255, 0, 0)
local colText = Color(200, 200, 200)

local rtSize = 2048
local rtName = "CG_CCTV_Feed_2K"
local cctvRT = nil
local cctvMat = nil

local function EnsureFeedTarget()
	if cctvMat then return end
	cctvRT = GetRenderTarget(rtName, rtSize, rtSize)
	cctvMat = CreateMaterial("CG_CCTV_Mat", "UnlitGeneric", {
		["$basetexture"] = cctvRT:GetName(),
		["$translucent"] = 1,
	})
end

local mouseUnlocked = false

-- Shared state between RenderScene (rendering) and DrawHUD (display)
local feedReady = false
local feedJammed = false
local feedRendering = false
local feedCamEnt = nil
local feedUsedH = rtSize

local function GetCamDisplayName(cam, i)
	if not IsValid(cam) then return "Camera #" .. (i or "?") end
	local name = cam.GetCamName and cam:GetCamName()
	if name and name ~= "" then return name end
	return "Camera #" .. (i or cam:EntIndex())
end

local cctvClickPanel = nil
local cctvButtonPanels = {}

local function CloseCCTVMouse()
	mouseUnlocked = false
	gui.EnableScreenClicker(false)
	if IsValid(cctvClickPanel) then cctvClickPanel:Remove() end
	cctvClickPanel = nil
	cctvButtonPanels = {}
end

local function OpenCCTVMouse(wep)
	if IsValid(cctvClickPanel) then cctvClickPanel:Remove() end
	cctvButtonPanels = {}

	mouseUnlocked = true
	gui.EnableScreenClicker(true)

	cctvClickPanel = vgui.Create("DPanel")
	cctvClickPanel:SetPos(0, 0)
	cctvClickPanel:SetSize(ScrW(), ScrH())
	cctvClickPanel:SetPaintBackground(false)
	cctvClickPanel:SetMouseInputEnabled(true)
	cctvClickPanel:MakePopup()
	cctvClickPanel:SetKeyboardInputEnabled(false)

	local function RebuildButtons()
		for _, btn in ipairs(cctvButtonPanels) do
			if IsValid(btn) then btn:Remove() end
		end
		cctvButtonPanels = {}

		if not IsValid(wep) or not wep.GetViewing or not wep:GetViewing() then
			CloseCCTVMouse()
			return
		end

		local allCams = wep:GetAllCameras()
		local w, h = ScrW(), ScrH()
		local numCams = #allCams
		local entryH = 26
		local listBaseH = 220
		local listNeeded = 34 + numCams * entryH + 20
		local currentListH = math.max(listBaseH, listNeeded)
		local feedH = math.floor(h * 0.5)
		local panelW = math.floor(w * 0.75)
		local panelH = feedH + currentListH + 60
		if panelH > h - 20 then
			currentListH = h - 20 - feedH - 60
			panelH = h - 20
		end
		local panelX = math.floor((w - panelW) / 2)
		local panelY = math.floor((h - panelH) / 2)

		local listX = panelX + 10
		local listW = panelW - 20
		local tabY = panelY + 42
		local tabH = feedH
		local listY = tabY + tabH + 8
		local headerY = listY + 6
		local entryStartY = headerY + 24

		for i, cam in ipairs(allCams) do
			if not IsValid(cam) then continue end

			local ey = entryStartY + (i - 1) * entryH
			local btn = vgui.Create("DButton", cctvClickPanel)
			btn:SetPos(listX + 4, ey - 2)
			btn:SetSize(listW - 8, entryH - 2)
			btn:SetText("")
			btn:SetPaintBackground(false)

			btn.DoClick = function()
				if IsValid(wep) and IsValid(cam) then
					net.Start("CCTV.SelectCam")
						net.WriteUInt(cam:EntIndex(), 16)
					net.SendToServer()
					surface.PlaySound("buttons/button15.wav")
				end
			end

			table.insert(cctvButtonPanels, btn)
		end
	end

	RebuildButtons()

	cctvClickPanel.Think = function(self)
		if not IsValid(wep) or not wep.GetViewing or not wep:GetViewing() then
			CloseCCTVMouse()
			return
		end
		if #wep:GetAllCameras() ~= #cctvButtonPanels then
			RebuildButtons()
		end
	end
end

-- R (reload) toggles mouse cursor for camera selection
hook.Add("PlayerBindPress", "CCTV.ToggleMouse", function(ply, bind, pressed)
	if not pressed then return end
	if not string.find(bind, "+reload") then return end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "weapon_cctv_monitor" then return end
	if not wep.GetViewing or not wep:GetViewing() then return end

	if mouseUnlocked then
		CloseCCTVMouse()
	else
		OpenCCTVMouse(wep)
	end
	return true
end)

hook.Add("Think", "CCTV.MouseCleanup", function()
	if not mouseUnlocked then return end
	local wep = LocalPlayer():GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "weapon_cctv_monitor" or not wep.GetViewing or not wep:GetViewing() then
		CloseCCTVMouse()
	end
end)

-- ============================================================
-- Render CCTV feed in RenderScene for correct rendering distance
-- ============================================================
-- Root cause: render.RenderView() called from DrawHUD runs after
-- the engine has already rendered the main scene from the player's
-- position. The engine caches internal state (BSP vis cluster, fog,
-- entity culling distances) from that main render pass. When we then
-- call RenderView with the camera origin, some subsystems still use
-- the player's cached state for distance-based culling and fog.
--
-- Fix: Render the CCTV feed in RenderScene, which fires BEFORE the
-- main scene. This gives the engine a clean state so all visibility,
-- fog, and culling decisions use the camera's position.
hook.Add("RenderScene", "CCTV.RenderFeed", function()
	if feedRendering then return end

	local ply = LocalPlayer()
	if not IsValid(ply) then
		feedReady = false
		return
	end

	local wep = ply:GetActiveWeapon()
	if not IsValid(wep) or wep:GetClass() ~= "weapon_cctv_monitor" then
		feedReady = false
		feedJammed = false
		return
	end
	if not wep.GetViewing or not wep:GetViewing() then
		feedReady = false
		feedJammed = false
		return
	end

	local cam_ent = wep:GetSelectedCamera()
	if not IsValid(cam_ent) then
		feedReady = false
		feedJammed = false
		return
	end

	local isJammed = false
	if CG.JammerZonesCL then
		for ent, data in pairs(CG.JammerZonesCL) do
			if IsValid(ent) and cam_ent:GetPos():Distance(data.pos) <= data.radius then
				isJammed = true
				break
			end
		end
	end

	if isJammed then
		feedReady = false
		feedJammed = true
		feedCamEnt = cam_ent
		return
	end

	feedJammed = false

	local renderFov = 120
	local renderOrigin = cam_ent:GetPos() + cam_ent:GetForward() * 20
	local renderAngles = cam_ent:GetAngles()

	if cam_ent:GetClass() == "ent_cctv_camera_360" then
		renderFov = 120
		local sweepYaw = (CurTime() * 20) % 360
		renderOrigin = cam_ent:GetPos() - Vector(0, 0, 3)
		renderAngles = Angle(50, sweepYaw, 0)
	end

	EnsureFeedTarget()

	local tabW = math.floor(ScrW() * 0.75) - 20
	local tabH = math.floor(ScrH() * 0.5)
	local feedW = math.min(tabW, math.floor(tabH * 2.7))
	feedUsedH = math.Clamp(math.Round(rtSize * (tabH / feedW)), 64, rtSize)

	feedRendering = true
	cam_ent:SetNoDraw(true)
	render.PushRenderTarget(cctvRT)
		render.Clear(0, 0, 0, 255)
		render.SetViewPort(0, 0, rtSize, feedUsedH)

		render.RenderView({
			origin = renderOrigin, angles = renderAngles,
			x = 0, y = 0, w = rtSize, h = feedUsedH,
			fov = renderFov, drawviewmodel = false, drawhud = false,
			znear = 1, zfar = 32768,
		})

		render.SetViewPort(0, 0, ScrW(), ScrH())
	render.PopRenderTarget()
	cam_ent:SetNoDraw(false)
	feedRendering = false

	feedReady = true
	feedCamEnt = cam_ent
end)

-- Disable fog during CCTV rendering so distance-based fog from the
-- player's area doesn't clip objects near the camera
hook.Add("SetupWorldFog", "CCTV.WorldFog", function()
	if not feedRendering then return end
	render.FogMode(MATERIAL_FOG_NONE)
	render.FogStart(0)
	render.FogEnd(0)
	render.FogMaxDensity(0)
	return true
end)

hook.Add("SetupSkyboxFog", "CCTV.SkyFog", function(scale)
	if not feedRendering then return end
	render.FogMode(MATERIAL_FOG_NONE)
	render.FogStart(0)
	render.FogEnd(0)
	render.FogMaxDensity(0)
	return true
end)

function SWEP:DrawHUD()
	if not self.GetViewing then return end
	if not self:GetViewing() then return end

	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	local allCams = self:GetAllCameras()
	local selectedCam = self:GetSelectedCamera()
	local w, h = ScrW(), ScrH()

	local panelW = math.floor(w * 0.75)
	local numCams = #allCams
	local entryH = 26
	local listBaseH = 220
	local listNeeded = 34 + numCams * entryH + 20
	local listH = math.max(listBaseH, listNeeded)
	local feedH = math.floor(h * 0.5)
	local panelH = feedH + listH + 60
	if panelH > h - 20 then
		listH = h - 20 - feedH - 60
		panelH = h - 20
	end
	local panelX = math.floor((w - panelW) / 2)
	local panelY = math.floor((h - panelH) / 2)

	draw.RoundedBox(8, panelX - 1, panelY - 1, panelW + 2, panelH + 2, Color(0, 0, 0, 200))
	draw.RoundedBox(8, panelX, panelY, panelW, panelH, Color(26, 26, 26, 240))

	draw.RoundedBoxEx(8, panelX, panelY, panelW, 32, Color(34, 34, 34), true, true, false, false)
	surface.SetDrawColor(255, 255, 255, 20)
	surface.DrawRect(panelX + 8, panelY, panelW - 16, 1)
	surface.SetDrawColor(0, 168, 255)
	surface.DrawRect(panelX, panelY, 4, 32)
	draw.SimpleText("CCTV SURVEILLANCE", "DermaDefaultBold", panelX + 16, panelY + 8, Color(248, 248, 252))

	local mouseHint = mouseUnlocked and "R: Lock Mouse" or "R: Unlock Mouse"
	draw.SimpleText(mouseHint, "DermaDefault", panelX + panelW - 10, panelY + 10, Color(166, 166, 166), TEXT_ALIGN_RIGHT)

	local tabX = panelX + 10
	local tabY = panelY + 42
	local tabW = panelW - 20
	local tabH = feedH

	draw.RoundedBox(4, tabX, tabY, tabW, tabH, Color(10, 10, 10, 255))

	if not IsValid(selectedCam) then
		draw.SimpleText("NO SIGNAL", "DermaLarge", tabX + tabW / 2, tabY + tabH / 2, colRec, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif feedJammed then
		for i = 1, 60 do
			surface.SetDrawColor(255, 255, 255, math.random(10, 50))
			surface.DrawRect(math.random(tabX, tabX + tabW - 4), math.random(tabY, tabY + tabH), math.random(2, 10), 1)
		end
		draw.SimpleText("SIGNAL JAMMED", "DermaLarge", tabX + tabW / 2, tabY + tabH / 2, colRec, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif feedReady and IsValid(feedCamEnt) then
		local cam_ent = feedCamEnt

		local feedW = math.min(tabW, math.floor(tabH * 2.7))
		local feedX = tabX + math.floor((tabW - feedW) / 2)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(cctvMat)
		surface.DrawTexturedRectUV(feedX, tabY, feedW, tabH, 0, 0, 1, feedUsedH / rtSize)

		local camName = GetCamDisplayName(cam_ent)
		local typeStr = cam_ent:GetClass() == "ent_cctv_camera_360" and "360" or "STD"
		draw.SimpleText(camName .. " [" .. typeStr .. "]", "DermaDefaultBold", tabX + 10, tabY + 5, colText)
		draw.SimpleText(os.date("%H:%M:%S"), "DermaDefault", tabX + tabW - 10, tabY + 5, colText, TEXT_ALIGN_RIGHT)

		if math.floor(CurTime() * 2) % 2 == 0 then
			surface.SetDrawColor(colRec)
			surface.DrawRect(tabX + 10, tabY + tabH - 20, 8, 8)
			draw.SimpleText("REC", "DermaDefaultBold", tabX + 22, tabY + tabH - 22, colRec)
		end
	else
		draw.SimpleText("NO SIGNAL", "DermaLarge", tabX + tabW / 2, tabY + tabH / 2, colRec, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	surface.SetDrawColor(Color(0, 0, 0, 200))
	surface.DrawOutlinedRect(tabX, tabY, tabW, tabH, 1)

	local listX = panelX + 10
	local listY = tabY + tabH + 8
	local listW = panelW - 20
	local listInnerH = listH - 10

	draw.RoundedBox(6, listX, listY, listW, listInnerH, Color(30, 30, 30, 249))
	surface.SetDrawColor(Color(0, 0, 0, 200))
	surface.DrawOutlinedRect(listX, listY, listW, listInnerH, 1)

	local headerY = listY + 6
	draw.SimpleText("Camera", "DermaDefaultBold", listX + 12, headerY, Color(166, 166, 166))
	draw.SimpleText("Type", "DermaDefaultBold", listX + listW * 0.5, headerY, Color(166, 166, 166))
	draw.SimpleText("Status", "DermaDefaultBold", listX + listW * 0.7, headerY, Color(166, 166, 166))

	surface.SetDrawColor(Color(180, 185, 200, 50))
	surface.DrawRect(listX + 10, headerY + 18, listW - 20, 1)

	local entryStartY = headerY + 24
	local mx, my = gui.MousePos()

	for i, cam in ipairs(allCams) do
		if not IsValid(cam) then continue end

		local ey = entryStartY + (i - 1) * entryH
		local rowX = listX + 4
		local rowW = listW - 8
		local rowH = entryH - 2
		local isSelected = (cam == selectedCam)
		local is360 = cam:GetClass() == "ent_cctv_camera_360"

		local isHovered = mouseUnlocked and mx >= rowX and mx <= rowX + rowW and my >= ey - 2 and my <= ey - 2 + rowH

		if isSelected then
			draw.RoundedBox(4, rowX, ey - 2, rowW, rowH, Color(0, 60, 0, 200))
			surface.SetDrawColor(0, 168, 255)
			surface.DrawRect(rowX, ey - 2, 3, rowH)
		elseif isHovered then
			draw.RoundedBox(4, rowX, ey - 2, rowW, rowH, Color(60, 60, 60, 200))
		else
			draw.RoundedBox(4, rowX, ey - 2, rowW, rowH, Color(46, 46, 46, 150))
		end

		local camName = GetCamDisplayName(cam, i)
		local nameCol = isSelected and Color(248, 248, 252) or (isHovered and Color(230, 230, 240) or Color(210, 212, 220))
		draw.SimpleText(camName, "DermaDefault", listX + 12, ey + 2, nameCol)

		local typeLabel = is360 and "360 Dome" or "Standard"
		local typeCol = is360 and Color(0, 168, 255) or Color(166, 166, 166)
		draw.SimpleText(typeLabel, "DermaDefault", listX + listW * 0.5, ey + 2, typeCol)

		draw.SimpleText("ONLINE", "DermaDefault", listX + listW * 0.7, ey + 2, Color(72, 200, 120))

		if i < #allCams then
			surface.SetDrawColor(Color(180, 185, 200, 30))
			surface.DrawRect(listX + 10, ey + entryH - 4, listW - 20, 1)
		end
	end

	draw.SimpleText("R: Select Camera | LMB: Next | RMB: Close", "DermaDefault", panelX + panelW / 2, panelY + panelH - 18, Color(100, 100, 100), TEXT_ALIGN_CENTER)
end

-- Force local player model to draw during CCTV render so you can see yourself on camera
hook.Add("ShouldDrawLocalPlayer", "CCTV.DrawLocalPlayer", function()
	if feedRendering then return true end
end)

