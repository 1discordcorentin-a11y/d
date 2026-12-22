-- oink.industries
-- lua source: lua/autorun/gmodrp_idle_updates.lua
local id = "GmodRP.IdleUpdates"
if SERVER then
    AddCSLuaFile()
    local function configure()
        if GetConVar("sv_minupdaterate"):GetInt() == 33 and GetConVar("sv_maxupdaterate"):GetInt() == 33 then
            RunConsoleCommand("sv_minupdaterate", "11")
        end
    end
    hook.Add("InitPostEntity", id, configure)
    timer.Simple(3, configure)
    return
end

local rate = GetConVar("cl_updaterate")
local minimum = GetConVar("sv_minupdaterate")
if not rate or not minimum then return end
local previous = (hook.GetTable().ShutDown or {})[id]
if previous then previous() end

local saved, original, last, hp, armor, x, y, focused
local function active()
    last = SysTime()
    if not saved then return end
    local old = saved
    saved = nil
    if rate:GetInt() == 11 or rate:GetString() == old then
        if tonumber(old) == 32 and GetConVar("sv_maxupdaterate"):GetInt() == 33 then
            original = old
            old = "33"
        end
        RunConsoleCommand("cl_updaterate", old)
    end
end

local function own(p)
    if p == LocalPlayer() then active() end
end

active()
hook.Add("ShutDown", id, function()
    local current = rate:GetInt()
    if saved and (current == 11 or rate:GetString() == saved) then
        RunConsoleCommand("cl_updaterate", original or saved)
    elseif original and current == 33 then
        RunConsoleCommand("cl_updaterate", original)
    end
    saved, original = nil, nil
end)
hook.Add("InitPostEntity", id, active)
hook.Add("OnPauseMenuShow", id, active)
hook.Add("PlayerButtonDown", id, own)
hook.Add("PlayerStartVoice", id, own)
hook.Add("PlayerBindPress", id, own)
hook.Add("StartChat", id, active)
hook.Add("ChatTextChanged", id, active)
hook.Add("VGUIMousePressed", id, active)
hook.Add("OnContextMenuOpen", id, active)
hook.Add("OnSpawnMenuOpen", id, active)
hook.Add("ScoreboardShow", id, active)
hook.Add("CreateMove", id, function(cmd)
    if cmd:GetButtons() ~= 0 or cmd:GetMouseX() ~= 0 or cmd:GetMouseY() ~= 0
        or cmd:GetMouseWheel() ~= 0 or cmd:GetForwardMove() ~= 0 or cmd:GetSideMove() ~= 0
        or cmd:GetUpMove() ~= 0 or cmd:GetImpulse() ~= 0 then active() end
end)
gameevent.Listen("player_hurt")
hook.Add("player_hurt", id, function(event)
    local p = LocalPlayer()
    if IsValid(p) and p:UserID() == event.userid then active() end
end)

timer.Create(id, 0.25, 0, function()
    local p = LocalPlayer()
    if original and not saved and rate:GetInt() ~= 33 then original = nil end
    if not IsValid(p) or not p:Alive() or p:InVehicle() or p:GetMoveType() ~= MOVETYPE_WALK
        or p:GetObserverMode() ~= OBS_MODE_NONE or p:GetViewEntity() ~= p or p:IsSpeaking() or p:IsTyping() then
        active()
        return
    end
    local health, protection = p:Health(), p:Armor()
    if hp and (health < hp or protection < armor) then active() end
    hp, armor = health, protection
    local cx, cy = gui.MousePos()
    local focus = system.HasFocus()
    if cx ~= x or cy ~= y or (focus and not focused) then active() end
    x, y, focused = cx, cy, focus
    if p:GetVelocity():LengthSqr() > 1 or minimum:GetInt() > 11 then
        active()
    elseif saved then
        if rate:GetInt() ~= 11 then active() end
    elseif SysTime() - last >= 180 and rate:GetInt() >= 32 then
        saved = rate:GetString()
        RunConsoleCommand("cl_updaterate", "11")
    end
end)

