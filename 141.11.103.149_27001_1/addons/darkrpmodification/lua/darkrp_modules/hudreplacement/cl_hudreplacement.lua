-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/hudreplacement/cl_hudreplacement.lua
--[[
    ==========================================
             CUSTOM DARKRP HUD
    ==========================================
    Vie       : Vert foncé
    Kevlar    : Bleu foncé
    Faim      : Orange foncé
    Position  : Bas gauche
    Style     : Barres horizontales collées
    ==========================================
]]

-- ==========================================
-- MASQUER LES ELEMENTS DU HUD ORIGINAL
-- ==========================================

local hideHUDElements = {
    ["DarkRP_HUD"] = false,
    ["DarkRP_EntityDisplay"] = false,
    ["DarkRP_LocalPlayerHUD"] = true,
    ["DarkRP_Hungermod"] = true,
    ["DarkRP_Agenda"] = false,
    ["DarkRP_LockdownHUD"] = false,
    ["DarkRP_ArrestedHUD"] = false,
    ["DarkRP_ChatReceivers"] = false,
}

hook.Add("HUDShouldDraw", "HideDefaultDarkRPHud", function(name)
    if hideHUDElements[name] then
        return false
    end
end)

-- ==========================================
-- CONFIGURATION DU HUD
-- ==========================================

local HUD = {}

HUD.Width = 70          -- largeur de chaque barre
HUD.Height = 15
HUD.Gap = 0             -- 0 = barres collées

HUD.PositionX = 25
HUD.PositionBottom = 22 -- plus petit = plus bas

HUD.Background = Color(12, 14, 18, 235)
HUD.Outline = Color(255, 255, 255, 25)

HUD.HealthColor = Color(25, 140, 50)   -- vert foncé
HUD.ArmorColor = Color(20, 95, 180)    -- bleu foncé
HUD.HungerColor = Color(200, 95, 10)   -- orange foncé

-- ==========================================
-- VARIABLES D'ANIMATION
-- ==========================================

local smoothHealth = 100
local smoothArmor = 0
local smoothHunger = 100

-- ==========================================
-- FONCTION DE DESSIN DES BARRES
-- ==========================================

local function DrawStatusBar(x, y, value, color)

    local w = HUD.Width
    local h = HUD.Height

    value = math.Clamp(value, 0, 100)

    -- Fond sombre
    draw.RoundedBox(5, x, y, w, h, HUD.Background)

    -- Contour discret
    surface.SetDrawColor(HUD.Outline)
    surface.DrawOutlinedRect(x, y, w, h, 1)

    -- Remplissage
    local fillWidth = (w - 4) * (value / 100)

    if fillWidth > 0 then
        draw.RoundedBox(4, x + 2, y + 2, fillWidth, h - 4, color)
    end

end

-- ==========================================
-- HUD PRINCIPAL
-- ==========================================

hook.Add("HUDPaint", "CustomDarkRPHUD", function()

    local ply = LocalPlayer()

    if not IsValid(ply) then return end
    if not ply:Alive() then return end

    -- VIE
    local maxHealth = math.max(ply:GetMaxHealth(), 1)
    local health = math.Clamp((ply:Health() / maxHealth) * 100, 0, 100)

    -- KEVLAR / ARMURE
    local armor = math.Clamp(ply:Armor(), 0, 100)

    -- FAIM DARKRP
    local hunger = ply:getDarkRPVar("Energy")

    if hunger == nil then
        hunger = 100
    end

    hunger = math.Clamp(hunger, 0, 100)

    -- ANIMATIONS FLUIDES
    local animationSpeed = FrameTime() * 8

    smoothHealth = Lerp(animationSpeed, smoothHealth, health)
    smoothArmor = Lerp(animationSpeed, smoothArmor, armor)
    smoothHunger = Lerp(animationSpeed, smoothHunger, hunger)

    -- POSITION
    local x = HUD.PositionX
    local y = ScrH() - HUD.PositionBottom - HUD.Height

    -- BARRE 1 : VIE (VERT FONCE)
    DrawStatusBar(x, y, smoothHealth, HUD.HealthColor)

    -- BARRE 2 : KEVLAR (BLEU FONCE)
    DrawStatusBar(x + HUD.Width + HUD.Gap, y, smoothArmor, HUD.ArmorColor)

    -- BARRE 3 : FAIM (ORANGE FONCE)
    DrawStatusBar(x + (HUD.Width + HUD.Gap) * 2, y, smoothHunger, HUD.HungerColor)

end)
