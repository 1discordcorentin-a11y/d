-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/shield_generator/entries/coral_shield_selector.lua
return function(...)
if SERVER then
    AddCSLuaFile("pp/equipment/modules/shield_generator/entries/coral_shield_selector.lua")
    return
end

list.Set("ContentCategoryIcons", "Hexa-Core", "icon16/hexa_core.png")

local CLASS_NAME = "weapon_coral_shield"
local ICON_PATH = "vgui/hud/weapon_coral_shield"
local ICON_MATERIAL = Material(ICON_PATH)
local ICON_TEXTURE_ID = surface.GetTextureID(ICON_PATH)

local function refreshIcon()
    ICON_MATERIAL = Material(ICON_PATH)
    ICON_TEXTURE_ID = surface.GetTextureID(ICON_PATH)
    return ICON_TEXTURE_ID
end

local function drawWeaponSelection(self,x,y,wide,tall,alpha)
    if PP and PP.UI then PP.UI.WeaponGlyph("shield_generator",x,y,wide,tall,alpha) end
    if self.PrintWeaponInfo then
        self:PrintWeaponInfo(x+wide+20,y+tall*.95,alpha or 255)
    end
end

local function applySelector(target)
    if not target then return false end
    target.WepSelectIcon = refreshIcon()
    target.BounceWeaponIcon = false
    target.DrawWeaponSelection = drawWeaponSelection
    return true
end

CORAL_SHIELD_INSTALL_SELECTOR = applySelector

local function installStoredSelector()
    local stored = weapons.GetStored(CLASS_NAME)
    if stored then applySelector(stored) end

    local player = LocalPlayer()
    if not IsValid(player) then return end
    for _, weapon in ipairs(player:GetWeapons()) do
        if IsValid(weapon) and weapon:GetClass() == CLASS_NAME then
            applySelector(weapon)
        end
    end
end

timer.Simple(0, installStoredSelector)
hook.Add("InitPostEntity", "CoralShieldInstallSelector", installStoredSelector)
hook.Add("OnReloaded", "CoralShieldReinstallSelector", function()
    timer.Simple(0, installStoredSelector)
end)

concommand.Add("coral_shield_icon_status", function()
    local stored = weapons.GetStored(CLASS_NAME)
    local materialOk = ICON_MATERIAL and not ICON_MATERIAL:IsError()
    print(string.format(
        "[Coral Shield] stored=%s material=%s texture_id=%s custom_draw=%s",
        tostring(stored ~= nil),
        tostring(materialOk),
        tostring(ICON_TEXTURE_ID),
        tostring(stored and stored.DrawWeaponSelection == drawWeaponSelection)
    ))
end)

end

