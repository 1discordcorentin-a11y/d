-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_staff_noclip.lua
PP = PP or {}
PP.HUD = PP.HUD or {}

local T = PP.HUD.Theme

local UI=PP.UI

local function isStaffNoClipping(ply)
    if not IsValid(ply) or ply:InVehicle() or ply:GetMoveType() ~= MOVETYPE_NOCLIP then return false end
    if ply:GetNWBool("PP_CoreStaffNoClipActive", false) then return true end
    return ply:GetNW2Bool("PPChar_IsStaff", false) or ply:IsSuperAdmin()
end

function PP.HUD.IsStaffNoClipOverlayActive()
    local cfg = PP.HUD.Config.StaffNoClipOverlay or {}
    return cfg.Enabled ~= false and isStaffNoClipping(LocalPlayer())
end

local function getRPName(ply)
    local name = string.Trim(PPChar.ReadPlayerState(ply,"PPChar_DisplayName", ""))
    if name == "" then name = string.Trim(ply:GetNWString("PP_RPName", "")) end
    if name == "" then name = ply:Nick() end
    return name
end

local function getMaxArmor(ply)
    local maximum = 0
    if ply.GetMaxArmor then
        local ok, value = pcall(ply.GetMaxArmor, ply)
        if ok then maximum = tonumber(value) or 0 end
    end
    if maximum <= 0 then maximum = PPChar.ReadPlayerState(ply,"PP_MaxArmor", 0) end
    if maximum <= 0 and ply.GetNW2Int then maximum = ply:GetNW2Int("PP_MaxArmor", 0) end
    return math.max(100, math.floor(maximum))
end

local function getMarkerPosition(ply)
    if PP.HUD.GetStaffBodyMarker then return PP.HUD.GetStaffBodyMarker(ply) end
end

local function getAFKStatus(ply, telemetry)
    local afk = telemetry and telemetry.afk
    if not telemetry then afk = ply:GetNW2Bool("PP_AFK", false) end
    if not afk then return false, "ACTIF" end

    local now = CurTime()
    local since = telemetry and telemetry.afkSince or ply:GetNW2Float("PP_AFKSince", now)
    since = math.max(0, tonumber(since) or now)
    local elapsed = math.max(0, math.floor(now - since))
    return true, string.format("AFK depuis %02d:%02d", math.floor(elapsed / 60), elapsed % 60)
end

local voiceGlow=setmetatable({}, {__mode="k"})
function PP.HUD.StaffVoiceGlow(ply,dt)
    local audible=IsValid(ply) and ply:IsSpeaking() and not ply:IsMuted()
    if audible and PPRaven and PPRaven.CommunicationBlocked then
        audible=not PPRaven.CommunicationBlocked(ply,LocalPlayer())
    end
    local value=math.Approach(voiceGlow[ply] or 0,audible and 1 or 0,math.Clamp(dt,0,.1)*(audible and 7 or 3))
    voiceGlow[ply]=value
    return value
end

local display = setmetatable({}, {__mode = "k"})
local function drawEntry(entry, cfg)
	local target, screen = entry.ply, entry.screen
	local telemetry = entry.telemetry
	local afk, status = getAFKStatus(target, telemetry)
	if entry.dead then afk, status = false, "DÉCÉDÉ" end
	if not entry.cyber and entry.distance > (tonumber(cfg.NameDistance) or 4200) then
		UI.HUD.StaffMarker(screen.x, screen.y, afk, false, 175)
		return
	end

	local card = display[target]
	if not card then
		card = {readings = {{icon = "health"}, {icon = "armor_stat"}}}
		display[target] = card
	end
	card.x, card.y = screen.x, screen.y
	card.name = getRPName(target)
	card.cyber, card.afk, card.status, card.dead = entry.cyber, afk, status, entry.dead
	card.nameColor = PPChar and PPChar.GetPlayerBranchColor and PPChar.GetPlayerBranchColor(target) or team.GetColor(target:Team())
	card.glow = PP.HUD.StaffVoiceGlow(target, RealFrameTime())
	if entry.distance <= (tonumber(cfg.VitalsDistance) or 1700) then
		local health, armor = card.readings[1], card.readings[2]
		health.value = entry.dead and 0 or telemetry and telemetry.health or math.max(0, math.floor(target:Health()))
		health.maximum = telemetry and telemetry.maxHealth or math.max(1, math.floor(target:GetMaxHealth()))
		armor.value = telemetry and telemetry.armor or math.max(0, math.floor(target:Armor()))
		armor.maximum = telemetry and telemetry.maxArmor or getMaxArmor(target)
		card.vitals = card.readings
	else
		card.vitals = nil
	end
	UI.HUD.StaffCard(card)
end

local function backToFront(a, b)
	if (a.cyber == true) ~= (b.cyber == true) then return b.cyber == true end

	return a.distance > b.distance
end
local iteratePlayers = player.Iterator or function() return ipairs(player.GetAll()) end
local entries = {}

local overlayWasActive = false
hook.Add("HUDPaint", "PP.HUD.StaffNoClipOverlay", function()
    local cfg = PP.HUD.Config.StaffNoClipOverlay or {}
    if not T or not PP.HUD.IsStaffNoClipOverlayActive() then
        if overlayWasActive and PP.HUD.ClearStaffEpisodes then PP.HUD.ClearStaffEpisodes() end
        overlayWasActive = false
        return
    end
    overlayWasActive = true

    local localPlayer = LocalPlayer()

    local count = 0
    local eyePos = localPlayer:EyePos()
    local now = RealTime()

    for _, target in iteratePlayers() do
        if target ~= localPlayer and IsValid(target)
            and not PPChar.ReadPlayerState(target,"PPChar_NoActiveCharacter", false) then
            local native = not target:IsDormant()
            local telemetry, cyber
            if PP.HUD.GetStaffPlayerTelemetry then telemetry, cyber = PP.HUD.GetStaffPlayerTelemetry(target) end
			local alive = native and target:Alive() or not native and telemetry and telemetry.alive
			local worldPos
			if native and alive then
				worldPos = getMarkerPosition(target)
			elseif not alive and PP.HUD.GetStaffCorpseMarker then
				worldPos = PP.HUD.GetStaffCorpseMarker(target)
			end
			if not worldPos and telemetry and telemetry.alive == alive and PP.HUD.GetStaffPlayerMarkerPosition then
				worldPos = PP.HUD.GetStaffPlayerMarkerPosition(telemetry, now)
			end
            if not worldPos then continue end
            local screen = worldPos:ToScreen()
            if screen.visible and screen.x >= -64 and screen.x <= ScrW() + 64 and screen.y >= -64 and screen.y <= ScrH() + 64 then
                if cyber and native then
                    local crisis = PP.CyberPsychosis
                    cyber = crisis and crisis.Active and crisis.Active(target)
                end
                count = count + 1
                local entry = entries[count] or {}
                entry.cyber, entry.ply, entry.screen, entry.dead = alive and cyber, target, screen, not alive
                entry.distance = eyePos:Distance(worldPos)
                entry.telemetry = not native and telemetry or nil
                entries[count] = entry
            end
        end
    end

    for i = #entries, count + 1, -1 do entries[i] = nil end
    table.sort(entries, backToFront)
    for _, entry in ipairs(entries) do
        drawEntry(entry, cfg)
        entry.ply, entry.telemetry, entry.screen = nil, nil, nil
    end
end)

hook.Remove("OnEntityCreated", "PP.HUD.StaffNPCTrack")
hook.Remove("InitPostEntity", "PP.HUD.StaffNPCInitial")
hook.Add("HUDPaint", "PP.HUD.StaffNPCMarkers", function()
    if not T or not PP.HUD.IsStaffNoClipOverlayActive() then return end
    if RealTime() - (PP.HUD.StaffNPCUpdatedAt or 0) > 3 then return end
    if not PP.HUD.GetStaffNPCMarkerPosition then return end
    for _, entry in ipairs(PP.HUD.StaffNPCPositions or {}) do
        local pos = PP.HUD.GetStaffNPCMarkerPosition(entry, RealTime())
        if not pos then continue end
        local screen = pos:ToScreen()
        if not screen.visible then continue end
        UI.HUD.StaffMarker(screen.x,screen.y,false,true)
    end
end)

return true

