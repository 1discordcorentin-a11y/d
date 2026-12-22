-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/shared/sh_pp_connection_visibility.lua
if SERVER then AddCSLuaFile("pp/interface/modules/hud/shared/sh_pp_connection_visibility.lua") end

PP = PP or {}
PP.HUD = PP.HUD or {}

function PP.HUD.CanSeeConnectionEvents(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if not sam or not isfunction(ply.HasPermission) then return false end

    local permissions = PP_Core and PP_Core.Config and PP_Core.Config.SAM and PP_Core.Config.SAM.Permissions or {}
    local permission = tostring(permissions.Staff or "ppcore_status_staff")
    if permission == "" then return false end

    local ok, allowed = pcall(ply.HasPermission, ply, permission)
    return ok and allowed == true
end

if CLIENT then
    hook.Remove("ChatText", "PP.HUD.ChatTextNotification")
    hook.Add("ChatText", "PP.HUD.ConnectionVisibility", function(index, name, text, typeName)
        if typeName ~= "joinleave" then return end
        if not PP.HUD.CanSeeConnectionEvents(LocalPlayer()) then return true end

        if isfunction(PP.HUD.IsCustomEnabled) then
            if PP.HUD.IsCustomEnabled("Notifications") and isfunction(PP.HUD.AddNotification) then
                PP.HUD.AddNotification(text, 4, 4)
            end
            if PP.HUD.IsCustomEnabled("ChatBox") and isfunction(PP.HUD.AddChatMessage) then
                PP.HUD.AddChatMessage(PP.HUD.Config.ChatBox.PrefixSystem, text, PP.UI.Color("amber"))
            end
        end
        if isfunction(PP.HUD.ShouldSuppressLuaElement)
            and PP.HUD.ShouldSuppressLuaElement("ChatBox", "ChatBox") then return true end
    end)
end
return true

