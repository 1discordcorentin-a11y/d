-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/navigation/cl_presentation.lua
return function(context)
local PF, SafeCall, StartsWith = context.PF, context.SafeCall, context.StartsWith
local GetCharacterInfo, SafeTrim, SanitizeWaypointName = context.GetCharacterInfo, context.SafeTrim, context.SanitizeWaypointName
local U, PF_State = context.U, context.PF_State
local LocalAuthorized, LocalIncapacitated = context.LocalAuthorized, context.LocalIncapacitated
local GetCachedEntities, GetCachedWaypoints, IsDrawableTarget = context.GetCachedEntities, context.GetCachedWaypoints, context.IsDrawableTarget
    function PF.IsOpticFilterActive()
        return PF_State.Active or PF_State.TurningOff or PF_State.TurningOn
    end

    hook.Remove("PostDrawOpaqueRenderables", "PPPathfinder_ThermalDraw")
    hook.Add("RenderScreenspaceEffects", "PPPathfinder_Visuals", function()
        if not PF.IsOpticFilterActive() then return end
        local ply = LocalPlayer()
        local eyes = PP_Augmentations
        if eyes and eyes.OwnsZoom and eyes.OwnsZoom(ply) then return end
        if PF_State.Active and PF_State.ThermalActive then
            U.Vision.ThermalView(ply, PF_State.Battery, PF.Config.MaxDistanceHUD)
        elseif U.Vision.CanApplyOperatorVision(ply) then
            U.Vision.OpticFilter(PF_State.Active, PF_State.Battery, false)
        end
    end)

    hook.Add("PreDrawHalos", "PPPathfinder_Halos", function()
        if not PF_State.Active then return end
        if not U.Vision.CanApplyOperatorVision(LocalPlayer()) then return end
        local sonarTargets = {}
        local now = CurTime()
        for ent, timeout in pairs(PF_State.PulsedEntities) do
            if timeout <= now or not IsValid(ent) then
                PF_State.PulsedEntities[ent] = nil
            elseif IsDrawableTarget(ent, false) then
                sonarTargets[#sonarTargets + 1] = ent
            end
        end
        U.Vision.Sonar(sonarTargets)
    end)

    local ocularModes = {
        [1]={icon="nvg",label="Vision nocturne"},
        [2]={icon="thermal",label="Vision thermique"},
        [3]={icon="eye",label="Écholocalisation"},
        [4]={icon="eye_zoom",label="Grossissement"},
    }
    local function DrawBattery(w,h,battery,cooldown,mode)
        if battery==nil then battery,cooldown=PF_State.Battery,PF_State.Cooldown end
        if not (PP and PP.UI and PP.UI.Loaded) then include("darkrp/gamemode/core/ui/bootstrap.lua") end
        local paint = PP.UI.HUD.OpticBattery
        if PP.HUD and PP.HUD.DrawWithBobbing then PP.HUD.DrawWithBobbing(paint, battery, cooldown, mode)
        else paint(battery, cooldown, mode) end
    end
    PF.DrawBatteryHUD=DrawBattery

	local markerOffset = Vector(0, 0, 8)
    local function DrawWaypoints()
        for _, wp in ipairs(GetCachedWaypoints()) do
            if PPGM.EMP.Active(wp) then continue end
            if not IsValid(wp) then continue end
			local pos = (wp:GetPos() + markerOffset):ToScreen()
            if not pos.visible then continue end
            U.HUD.WorldMarker(pos,PF.GetMarkerName(wp),"","amber","implant_pathfinder")
        end
    end

    local function DrawBootAnimation(w, h)
        if not PF_State.TurningOn and not PF_State.TurningOff then return end
        local progress = math.Clamp((CurTime() - PF_State.TurnAnimStart) / 0.5, 0, 1)
        U.Vision.OpticShutter(PF_State.TurningOn,progress)
    end

    local function DrawDeviceFrame(w, h)
        local ply = LocalPlayer()
        local tr = IsValid(ply) and ply:GetEyeTrace() or nil
        local distMeters = 0
        if tr and tr.HitPos and IsValid(ply) then distMeters = tr.HitPos:Distance(ply:EyePos()) / 52.49 end
        U.HUD.OpticStatus(PF_State.ThermalActive,distMeters)
    end

    -- Réutiliser le point local pour les huit coins de chaque contact.
    -- La projection reste recalculée à chaque vue, y compris au changement de zoom.
    local corner = Vector()
    local function EntityScreenBounds(ent)
        local x1, y1, z1 = ent:OBBMins():Unpack()
        local x2, y2, z2 = ent:OBBMaxs():Unpack()
        local minX, minY = math.huge, math.huge
        local maxX, maxY = -math.huge, -math.huge
        local transform = ent.LocalToWorld
        for i = 0, 7 do
            corner:SetUnpacked(i < 4 and x1 or x2, i % 4 < 2 and y1 or y2, i % 2 == 0 and z1 or z2)
            local screen = transform(ent, corner):ToScreen()
            if not screen.visible then return end
            if screen.x < minX then minX = screen.x end
            if screen.y < minY then minY = screen.y end
            if screen.x > maxX then maxX = screen.x end
            if screen.y > maxY then maxY = screen.y end
        end

        local bw = math.Clamp(maxX - minX, 28, 340)
        local bh = math.Clamp(maxY - minY, 38, 520)
        local cx = (minX + maxX) / 2
        local cy = (minY + maxY) / 2
        return cx - bw / 2, cy - bh / 2, bw, bh
    end

    local npcNameCache = {}
    local function NormalizeNPCName(name)
        name = SafeTrim(tostring(name or ""))
        if name == "" then return "" end
        if string.lower(name) == "citizen" or string.lower(name) == "npc_citizen" then return "" end
        return name
    end

    local function GetNPCWeaponMatchScore(data, weaponClass)
        if weaponClass == "" then return 0 end

        local weapons = data.Weapons or data.weapons
        if istable(weapons) then
            for _, class in pairs(weapons) do
                if string.lower(tostring(class or "")) == weaponClass then return 3 end
            end
            return 0
        end

        local configuredClass = string.lower(tostring(data.Weapon or data.weapon or ""))
        return configuredClass ~= "" and configuredClass == weaponClass and 3 or 0
    end

    local function GetNPCDisplayName(ent)
        if not IsValid(ent) then return "NPC" end

        for _, key in ipairs({ "PPNPC_DisplayName", "NPCDisplayName", "DisplayName", "NPCName", "NPC_Name", "SpawnName" }) do
            local nw = NormalizeNPCName(ent:GetNWString(key, ""))
            if nw ~= "" then return nw end
        end

        if ent.GetName then
            local name = NormalizeNPCName(ent:GetName())
            if name ~= "" then return name end
        end

        local class = tostring(ent:GetClass() or "")
        local model = string.lower(tostring(ent:GetModel() or ""))
        local wepClass = ""
        local wep = ent.GetActiveWeapon and ent:GetActiveWeapon() or nil
        if IsValid(wep) then wepClass = string.lower(tostring(wep:GetClass() or "")) end

        local cacheKey = class .. "|" .. model .. "|" .. wepClass
        if npcNameCache[cacheKey] ~= nil then return npcNameCache[cacheKey] end

        local bestName = ""
        local bestScore = -1
        local listNPC = list and list.Get and list.Get("NPC") or nil
        if istable(listNPC) then
            for _, data in pairs(listNPC) do
                if not istable(data) or tostring(data.Class or "") ~= class then continue end

                local score = 1
                local dataModel = string.lower(tostring(data.Model or data.model or ""))
                if dataModel ~= "" and dataModel == model then score = score + 8 end
                score = score + GetNPCWeaponMatchScore(data, wepClass)

                local name = NormalizeNPCName(data.Name or data.name or data.PrintName or data.printName)
                if name ~= "" and score > bestScore then
                    bestName, bestScore = name, score
                end
            end
        end

        if bestName == "" then
            local phrase = NormalizeNPCName(language.GetPhrase(class))
            if phrase ~= "" and phrase ~= class then bestName = phrase end
        end
        if bestName == "" then bestName = "PNJ non identifié" end

        npcNameCache[cacheKey] = bestName
        return bestName
    end

    PF.GetNPCDisplayName = GetNPCDisplayName

    local function visibleIdentity(ply, ent)
        if ent:IsDormant() then return false end
        if ent:IsPlayer() and PPSensors and PPSensors.IdentityHidden and PPSensors.IdentityHidden(ent, false, true) then return false end
        if PPLimbo and PPLimbo.IsSeparated and PPLimbo.IsSeparated(ply, ent) then return false end
        if PPRaven and PPRaven.CommunicationBlocked and PPRaven.CommunicationBlocked(ply, ent) then return false end
        if ent.GetDreamID and (tonumber(ent:GetDreamID()) or 0) ~= 0 then return false end
        return IsDrawableTarget(ent, true)
    end

    -- La vue 3D précède le HUD. N’écarter le nom au-dessus de la tête
    -- que si le Pathfinder a effectivement trouvé la place pour sa fiche.
    local displayed = setmetatable({}, {__mode = "k"})
    function PF.ShowsIdentity(ent)
        return PF.IsOpticFilterActive() and (displayed[ent] or -2) >= FrameNumber() - 1
    end

    local function drawContact(ply, ent, center, origin, distance, filter, viewport, meters)
        if not visibleIdentity(ply, ent) then return end
        -- Les objets physiques opaques doivent aussi arrêter la recherche du
        -- joueur. Garder la seconde visée sur les yeux si le buste est couvert.
        local playerTarget = ent:IsPlayer()
        local mask = playerTarget and MASK_VISIBLE_AND_NPCS or MASK_VISIBLE
        local ray = {start=origin, endpos=center, mask=mask, filter=filter}
        local tr = util.TraceLine(ray)
        if tr.StartSolid then return end
        if tr.Hit and tr.Entity ~= ent then
            if not playerTarget then return end
            ray.endpos = ent:EyePos()
            tr = util.TraceLine(ray)
            if tr.StartSolid or (tr.Hit and tr.Entity ~= ent) then return end
        end
        local x, y, bw, bh = EntityScreenBounds(ent)
        if not x then return end
        local status, name
        if playerTarget then
            status, name = PF.OpticIdentity(ent, ply)
            name = name or PF.GetDisplayName(ent)
        else
            status = PF.GetTargetStatus(ent, ply)
            name = ent:GetClass() == "prop_ragdoll" and "CADAVRE" or GetNPCDisplayName(ent)
        end
        -- Les couleurs d'identification personnalisées ont priorité sur les teintes d'uniforme.
        local color = PF.GetStatusColor(status)
        local detail = PF.GetStatusText(status) .. "  ·  " .. math.Round(math.sqrt(distance) * meters) .. " m"
        local card = U.HUD.OpticTarget({x=x,y=y,w=bw,h=bh}, name, detail, color, viewport)
        if playerTarget and card and card.x then displayed[ent] = FrameNumber() end
    end

    local function DrawTargets()
        local ply = LocalPlayer()
        if not IsValid(ply) then return end
        local origin, limit = EyePos(), PF.Config.MaxDistanceHUD ^ 2
        local filter = {ply, ply:GetViewModel()}
        local viewport = {x=0, y=0, w=ScrW(), h=ScrH(), used={}}
        for _, ent in ipairs(GetCachedEntities()) do
            if not IsValid(ent) or ent.LVS or ent.PPLVSVehicle or ent:IsVehicle() then continue end
            local center = ent:WorldSpaceCenter()
            local distance = origin:DistToSqr(center)
            if distance > limit then continue end
            local pos = center:ToScreen()
            if not pos.visible or pos.x < -160 or pos.x > viewport.w + 160 or pos.y < -250 or pos.y > viewport.h + 250 then continue end
            drawContact(ply, ent, center, origin, distance, filter, viewport, 1 / 52.49)
        end
    end

    local flight
    local function stopFlight()
        hook.Remove("Think", "PPPathfinder.AirContacts")
        flight = nil
        PF.SetStatusNeeded("appui", false)
    end
    local function checkFlight()
        if not flight or not IsValid(flight.entity) or RealTime() > flight.lastDraw + .4 or LocalIncapacitated() then
            stopFlight()
            return
        end
        if flight.gunship then
            local s = MW4Gunship and MW4Gunship.GetClientState()
            if not s or s.stage ~= "control" or s.entity ~= flight.entity then stopFlight() end
        elseif not MW4Deathstalker or MW4Deathstalker.Active(LocalPlayer()) ~= flight.entity then
            stopFlight()
        end
    end
    local function byCenter(a, b)
        if a.score == b.score then return a.entity:EntIndex() < b.entity:EntIndex() end
        return a.score < b.score
    end

    -- La position du pilote est connue localement, y compris si son corps
    -- est à couvert. Elle ne dépend ni du tri ni du quota des autres contacts.
    local function drawPilot(ply, origin, viewport, meters)
        local center = ply:WorldSpaceCenter()
        local pos = center:ToScreen()
        local x, y = pos.x, pos.y
        local left, top = viewport.x, viewport.y
        local right, bottom = left + viewport.w, top + viewport.h
        local caption = "VOTRE POSITION"
        local bounds
        if pos.visible and x >= left and x <= right and y >= top and y <= bottom then
            local bx, by, bw, bh = EntityScreenBounds(ply)
            if bx then bounds = {x=bx, y=by, w=bw, h=bh} end
        else
            -- Projeter le cap vers le bord utile de la vue sans présenter un
            -- point hors du champ comme une cible à cette position sur le sol.
            local aim, dir = EyeAngles(), center - origin
            local dx, dy = dir:Dot(aim:Right()), -dir:Dot(aim:Up())
            if math.abs(dx) + math.abs(dy) < .001 then dy = 1 end
            local cx, cy = ScrW() / 2, ScrH() / 2
            local factor = 1 / math.max(math.abs(dx) / (cx - 24),
                math.abs(dy) / ((dy > 0 and bottom - cy or cy - top) - 24))
            x, y = cx + dx * factor, cy + dy * factor
            caption = dir:Dot(aim:Forward()) < 0 and "DERRIÈRE" or "HORS CHAMP"
        end
        local detail = caption .. "  ·  " .. math.Round(origin:Distance(center) * meters) .. " m"
        bounds = bounds or {x=x-14, y=y-19, w=28, h=38}
        U.HUD.OpticTarget(bounds, "VOUS", detail, PF.GetStatusColor(PF.STATUS_ALLY), viewport)
        viewport.used[#viewport.used + 1] = bounds
    end

    -- Appelé seulement pendant le pilotage, une fois la vue distante composée.
    function PF.DrawAirContacts(entity, range, gunship, warning)
        if not IsValid(entity) or LocalIncapacitated() or not PF.SetStatusNeeded then return end
        local ply = LocalPlayer()
        if not flight or flight.entity ~= entity then
            flight = {entity=entity, gunship=gunship, nextScan=0, nearby={}, candidates={}}
            hook.Add("Think", "PPPathfinder.AirContacts", checkFlight)
        end
        flight.lastDraw = RealTime()
        PF.SetStatusNeeded("appui", true)
        local origin = EyePos()
        if CurTime() >= flight.nextScan then
            flight.nextScan = CurTime() + .30
            local list = {}
            for _, ent in ents.Iterator() do
                if ent ~= ply and ent ~= entity and (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() or ent:GetClass() == "prop_ragdoll") then
                    list[#list + 1] = ent
                end
            end
            flight.nearby = list
            flight.filter = gunship and MW4Gunship.TraceFilter(entity, ply, ply:GetActiveWeapon()) or {entity, ply}
        end

        local w, h = ScrW(), ScrH()
        local cx, cy = w / 2, h / 2
        local top, bottom = h * .11, h * (gunship and .72 or .88)
        local viewport = {x=0, y=top, w=w, h=bottom-top, airborne=true, used={
            {x=cx-w*.041, y=cy-h*.061, w=w*.082, h=h*.122}
        }}
        if gunship then
            local ox, oy = math.min(w, h*16/9)*.5, math.min(h, w*9/16)*.5
            viewport.used[2] = {x=cx+ox*.55, y=cy-oy*.84, w=ox*.32, h=oy*.24}
            viewport.used[3] = {x=cx-ox*.85, y=cy-oy*.80, w=ox*.52, h=oy*.16}
            -- Les deux témoins de leurres et leur légende occupent le bas droit.
            viewport.used[4] = {x=cx+ox*.33, y=cy+oy*.27, w=ox*.12, h=oy*.19}
        end
        if warning then viewport.used[#viewport.used + 1] = warning end
        local meters = gunship and MW4Gunship.MetersPerUnit or 1 / 52.49
        drawPilot(ply, origin, viewport, meters)
        local candidates, n, limit = flight.candidates, 0, range * range
        for _, ent in ipairs(flight.nearby) do
            if not IsValid(ent) or ent:IsDormant() then continue end
            local center = ent:WorldSpaceCenter()
            local distance = origin:DistToSqr(center)
            if distance > limit then continue end
            local pos = center:ToScreen()
            if not pos.visible or pos.x < 0 or pos.x > w or pos.y < top or pos.y > bottom then continue end
            n = n + 1
            local row = candidates[n] or {}
            row.entity, row.center, row.distance = ent, center, distance
            row.score = (pos.x-cx)^2 + (pos.y-cy)^2
            candidates[n] = row
        end
        for i = #candidates, n + 1, -1 do candidates[i] = nil end
        if n > 1 then table.sort(candidates, byCenter) end
        for i = 1, math.min(n, 32) do
            local row = candidates[i]
            drawContact(ply, row.entity, row.center, origin, row.distance, flight.filter, viewport, meters)
        end
    end
    hook.Add("OnReloaded", "PPPathfinder.AirContacts", function() if flight then stopFlight() end end)

	local function drawPower(w, h, ply, aug, otherEyes)
		if not otherEyes then
			if LocalAuthorized() then DrawBattery(w, h) end

			return
		end
		local battery = aug.ReadState(ply, "PP_Aug_EyeBattery", "Float", 100)
		local cooldown = aug.ReadState(ply, "PP_Aug_EyeCooldown", "Bool", false)
		local mode = aug.ReadState(ply, "PP_Aug_EyeMode", "Int", 0)
		DrawBattery(w, h, battery, cooldown, ocularModes[mode])
	end

    hook.Add("HUDPaint", "PPPathfinder_HUD", function()
        local w, h = ScrW(), ScrH()
        local ply=LocalPlayer()
        if not U.Vision.IsPrimaryView(ply) then return end
        local aug=PP_Augmentations
        local otherEyes=aug and aug.OwnsZoom(ply)
        if PPReprint and PPReprint.DrawingModule and (PPReprint.IsPrinting(LocalPlayer()) or PPReprint.IsDownedHUD(LocalPlayer())) then
			drawPower(w, h, ply, aug, otherEyes)
            return
        end
        if LocalIncapacitated() then return end
        if PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(ply) then return end
        DrawWaypoints()
		if otherEyes then drawPower(w, h, ply, aug, otherEyes) return end
        if not LocalAuthorized() then return end
        DrawBattery(w, h)
        DrawBootAnimation(w, h)

        if not PF_State.Active and not PF_State.TurningOff and not PF_State.TurningOn then return end
        if PF_State.TurningOff and (CurTime() - PF_State.TurnAnimStart) > 0.45 then return end

        DrawDeviceFrame(w, h)
        DrawTargets()
    end)

end

