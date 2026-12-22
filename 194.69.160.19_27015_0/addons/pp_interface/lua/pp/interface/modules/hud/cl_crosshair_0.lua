-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_crosshair.lua
local H = PP.HUD
local UI = PP.UI
local nativeFOV = GetConVar("fov_desired")
local hiddenClasses = {
    gmod_camera = true,
    weapon_fists = true,
    weapon_hands = true,
    mvp_perfecthands = true,
}
local PROJECT_TOOLS = {gmod_tool = true, weapon_physgun = true, weapon_physcannon = true}
local scopedNative = {weapon_crossbow = true}
local faceColor, glowColor = UI.Themes.sensors.face, UI.Themes.sensors.glow
local lastWeapon, lastFamily

local function weaponFamily(weapon)
    if weapon == lastWeapon then return lastFamily end

    lastWeapon, lastFamily = weapon, nil
    local record = weapon
    local class = weapon:GetClass()
    for _ = 1, 12 do
        if record.ARC9 or class:sub(1, 5) == "arc9_" then
            lastFamily = "arc9"
            break
        end
        if record.IsTFAWeapon == true or class:sub(1, 4) == "tfa_" then
            lastFamily = "tfa"
            break
        end
        local base = record.Base
        if not isstring(base) or base == "" or base == class then break end
        class = base
        record = weapons.GetStored(class)
        if not record then
            if class:sub(1, 5) == "arc9_" then lastFamily = "arc9" end
            if class:sub(1, 4) == "tfa_" then lastFamily = "tfa" end
            break
        end
    end
    return lastFamily
end

local function flag(weapon, key)
    local value = weapon[key]
    return isfunction(value) and value(weapon) == true
end

local function progress(weapon, key)
    local method = weapon[key]
    return isfunction(method) and (tonumber(method(weapon)) or 0) > .02
end

local function nativeZoom(ply, weapon)
    if weapon:IsScripted() or not scopedNative[weapon:GetClass()] then return false end
    local desired = nativeFOV and nativeFOV:GetFloat() or 90
    return ply:GetFOV() < desired - 2
end

local function isAiming(weapon, family)
    if family == "arc9" then return flag(weapon, "GetInSights") or progress(weapon, "GetSightAmount") end
    if family == "tfa" then
        return flag(weapon, "GetIronSights") or flag(weapon, "GetIronSightsRaw")
            or progress(weapon, "GetIronSightsProgress") or (tonumber(weapon.IronSightsProgressUnpredicted2) or 0) > .02
    end
    return flag(weapon, "GetInSights") or flag(weapon, "GetIronsights")
        or flag(weapon, "GetIronSights") or progress(weapon, "GetIronSightsProgress")
end

-- Le viseur est local. Il ne dépend ni du solde de PR ni de la disponibilité
-- des autres panneaux de l'interface.
local function enabled()
    local modules = H.Config and H.Config.CustomModules
    return modules and modules.Master == true and modules.Crosshair == true
end

function H.GetWeaponCrosshairPolicy(ply)
    ply = ply or LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return end
    local weapon = ply:GetActiveWeapon()
    if IsValid(weapon) then
        if PROJECT_TOOLS[weapon:GetClass()] then return enabled() and "project" or nil end
        if nativeZoom(ply, weapon) then return "provider" end
        if not hiddenClasses[weapon:GetClass()] and not weaponFamily(weapon) and weapon:IsScripted()
            and weapon.DrawCrosshair ~= false and isfunction(weapon.DoDrawCrosshair) then return "provider" end
    end
    if enabled() then return "project" end
end

function H.DrawTacticalCrosshair(ply)
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then return end
    if not enabled() or not H.IsGameplayHUDVisible(ply) then return end
    if PPChar and PPChar.IsHUDOptionEnabled and not PPChar.IsHUDOptionEnabled("crosshair") then return end
    if vgui.CursorVisible() or ply:GetObserverMode() ~= OBS_MODE_NONE or GetViewEntity() ~= ply then return end
    local weapon = ply:GetActiveWeapon()
    -- Le SWEP actif peut avoir son modèle ou son propriétaire réseau masqué
    -- (notamment en noclip). La sélection locale reste la référence.
    if not IsValid(weapon) or hiddenClasses[weapon:GetClass()] then return end
    if ply:GetNW2Bool("PP.Takedown", false) or ply:GetNW2Bool("PP.Blindfold", false) then return end
    if PP_SquadView and (PP_SquadView.Rendering or ply:GetNW2Bool("PP_SquadView.Fullscreen", false)) then return end
    if ARC9 and (ARC9.OverDraw or ARC9.RTScopeRender) then return end
    local pair = ply.ppDuelOpponent or ply.ppDuelActor
    if pair and CPC and CPC.Presented and CPC.Presented(pair) then return end
    if PROJECT_TOOLS[weapon:GetClass()] then H.DrawTacticalReticle() return end
    local family = weaponFamily(weapon)
    if not family and weapon:IsScripted() and (weapon.DrawCrosshair == false or isfunction(weapon.DoDrawCrosshair)) then return end
    if not family and weapon:IsScripted() and weapon.DrawCrosshair ~= true and weapon:GetPrimaryAmmoType() < 0 then return end
    if isAiming(weapon, family) or nativeZoom(ply, weapon) then return end
    if family == "arc9" and (flag(weapon, "GetCustomize") or IsValid(weapon.CustomizeHUD)) then return end

    H.DrawTacticalReticle()
end

function H.DrawTacticalReticle(face, glow)
    face, glow = face or faceColor, glow or glowColor
    local x, y = math.floor(ScrW() / 2), math.floor(ScrH() / 2)
    local size, gap = UI.Scale(11), UI.Scale(9)
    surface.SetDrawColor(glow.r, glow.g, glow.b, 60)
    surface.DrawRect(x - gap - size, y - 1, size, 3)
    surface.DrawRect(x + gap + 1, y - 1, size, 3)
    surface.DrawRect(x - 1, y - gap - size, 3, size)
    surface.DrawRect(x - 1, y + gap + 1, 3, size)
    local stroke=H.TacticalStroke
    if stroke then
        stroke(x-gap-size,y,x-gap-1,y,face,218)
        stroke(x+gap+1,y,x+gap+size,y,face,218)
        stroke(x,y-gap-size,x,y-gap-1,face,218)
        stroke(x,y+gap+1,x,y+gap+size,face,218)
        return
    end
    surface.SetDrawColor(face.r, face.g, face.b, 218)
    surface.DrawRect(x - gap - size, y, size, 1)
    surface.DrawRect(x + gap + 1, y, size, 1)
    surface.DrawRect(x, y - gap - size, 1, size)
    surface.DrawRect(x, y + gap + 1, 1, size)
end

hook.Add("PostDrawHUD", "PP.HUD.Crosshair", function()
    H.DrawTacticalCrosshair(LocalPlayer())
end)

hook.Add("TFA_DrawCrosshair", "PP.HUD.OwnTFAHipCrosshair", function(weapon)
    local ply = LocalPlayer()
    if enabled() and IsValid(ply) and not ply:InVehicle()
        and ply:GetActiveWeapon() == weapon then return true end
end)

return true

