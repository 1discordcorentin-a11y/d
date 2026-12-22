-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_core.lua
PP = PP or {}
PP.HUD = PP.HUD or {}
PP.HUD.State = PP.HUD.State or table.Copy(PP.HUD.Config.DefaultIdentity or {})
PP.HUD.Runtime = PP.HUD.Runtime or {}

if CLIENT then
    hook.Remove("ForceDermaSkin", "PP.HUD.ForceDermaSkin")
    hook.Remove("SpawnMenuOpen", "PP.HUD.StyleSpawnMenu")
    hook.Remove("SpawnMenuClose", "PP.HUD.SpawnMenuCloseSound")
    hook.Remove("OnContextMenuOpen", "PP.HUD.StyleContextMenu")
    hook.Remove("OnContextMenuClose", "PP.HUD.ContextMenuCloseSound")
    hook.Remove("PopulateToolMenu", "PP.HUD.AddInterfacePanel")

    timer.Simple(0, function()
        if IsValid(g_SpawnMenu) and IsValid(g_SpawnMenu.PP_HUD_SpawnHeader) then
            g_SpawnMenu.PP_HUD_SpawnHeader:Remove()
            g_SpawnMenu.PP_HUD_SpawnHeader = nil
        end
        if IsValid(g_ContextMenu) and IsValid(g_ContextMenu.PP_HUD_ContextHeader) then
            g_ContextMenu.PP_HUD_ContextHeader:Remove()
            g_ContextMenu.PP_HUD_ContextHeader = nil
        end
    end)

    local nextF3CursorToggle = 0
    local f3WasDown = false

    local function toggleF3Cursor()
        if RealTime() < nextF3CursorToggle then return end
        nextF3CursorToggle = RealTime() + 0.12

        local enabled = not vgui.CursorVisible()
        gui.EnableScreenClicker(enabled)
        hook.Run("PP_F3CursorToggled", enabled)
    end

    hook.Add("ShowSpare1", "PP.HUD.RestoreNativeF3Cursor", toggleF3Cursor)
    hook.Add("PlayerBindPress", "PP.HUD.RestoreF3CursorFromBind", function(_, bind, pressed)
        if not pressed then return end
        bind = string.lower(tostring(bind or ""))
        if string.find(bind, "gm_showspare1", 1, true) then toggleF3Cursor() end
    end)
    hook.Add("PlayerButtonDown", "PP.HUD.RestoreF3CursorFromButton", function(ply, button)
        if ply == LocalPlayer() and button == KEY_F3 then toggleF3Cursor() end
    end)
    hook.Add("Think", "PP.HUD.RestoreF3CursorPolling", function()
        local down = input.IsKeyDown(KEY_F3)
        if down and not f3WasDown then toggleF3Cursor() end
        f3WasDown = down
    end)
end

function PP.HUD.IsCustomEnabled(moduleName)
    if not PP.HUD.IsCustomPresenterReady() then return false end
    if PPChar and isfunction(PPChar.IsEntireHUDEnabled) and not PPChar.IsEntireHUDEnabled() then return false end
    local modules = PP.HUD.Config.CustomModules or {}
    if modules.Master ~= true then return false end
    if moduleName == "Master" then return true end
    return modules[moduleName] == true
end

function PP.HUD.IsSandboxEnabled(elementName)
    if not PP.HUD.CanCustomPresenterSuppress() then return true end
    local elements = PP.HUD.Config.SandboxHudElements or {}
    if elements[elementName] == nil then return true end
    return elements[elementName] == true
end

function PP.HUD.IsSandboxLuaEnabled(moduleName)
    if not PP.HUD.CanCustomPresenterSuppress() then return true end
    local elements = PP.HUD.Config.SandboxLuaElements or {}
    if elements[moduleName] == nil then return true end
    return elements[moduleName] == true
end

function PP.HUD.ShouldSuppressLuaElement(moduleName, customModule)
    if PP.HUD.IsCustomEnabled(customModule or moduleName) then return true end
    return not PP.HUD.IsSandboxLuaEnabled(moduleName)
end

function PP.HUD.Scale(value)
    local s = ScrW() / 1920
    s = math.Clamp(s, PP.HUD.Config.Layout.MinScale or 0.82, PP.HUD.Config.Layout.MaxScale or 1.08)
    return math.floor(value * s)
end

concommand.Add("pp_hud_reload", function()
    chat.AddText(Color(0, 210, 230), "[PP HUD] ", color_white, "La configuration Lua est chargée au démarrage. Redémarre/reconnecte pour appliquer les changements fichier.")
end)

return true

