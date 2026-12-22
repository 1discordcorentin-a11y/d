-- oink.industries
-- lua source: addons/gmodrp_guard/lua/autorun/guard_init.lua
include("guard_system/sh_config.lua")
AddCSLuaFile("guard_system/sh_config.lua")
AddCSLuaFile("guard_system/cl_menu.lua")
if CLIENT then
    include("guard_system/cl_menu.lua")
end

nw.Register('guardSettings')
    :Write(net.WriteTable)
    :Read(net.ReadTable)
    :SetLocalPlayer()

if SERVER then
    include("guard_system/sv_db.lua")
    include("guard_system/sv_purchase.lua")

    function GuardSystem.FindSafeTeleportPos(pos)
        local hullMin, hullMax = Vector(-16, -16, 0), Vector(16, 16, 72)
        local positions = { pos }
        for radius = 30, 100, 20 do
            for angle = 0, 360, 45 do
                local rad = math.rad(angle)
                table.insert(positions, pos + Vector(math.cos(rad) * radius, math.sin(rad) * radius, 0))
            end
        end
        for _, checkpos in ipairs(positions) do
            local groundTrace = util.TraceLine({
                start = checkpos + Vector(0, 0, 50),
                endpos = checkpos - Vector(0, 0, 500),
                mask = MASK_SOLID_BRUSHONLY
            })
            if groundTrace.Hit and groundTrace.HitNormal.z > 0.7 then
                local finalPos = groundTrace.HitPos
                local hullTrace = util.TraceHull({
                    start = finalPos + Vector(0, 0, 1),
                    endpos = finalPos + Vector(0, 0, 1),
                    mins = hullMin,
                    maxs = hullMax,
                    mask = MASK_SOLID,
                    filter = player.GetAll()
                })
                if not hullTrace.Hit and util.IsInWorld(finalPos) then
                    return finalPos + Vector(0, 0, 1)
                end
            end
        end
        return nil
    end

    local function RemovePlayerGuards(ply)
        if not ply.Guards then return end
        for class, guard in pairs(ply.Guards) do
            if IsValid(guard) then guard:Remove() end
            ply.Guards[class] = nil
        end
    end

    local function SpawnPlayerGuard(ply, class, checkfield, namefield, enabledfield)
        if tonumber(ply.guardData[checkfield]) ~= 1 then return end

        ply.Guards = ply.Guards or {}
        if IsValid(ply.Guards[class]) then ply.Guards[class]:Remove() end
        if tonumber(ply.guardData[enabledfield] or 1) ~= 1 then return end

        local desiredPos = ply:GetPos()
        local safePos = GuardSystem.FindSafeTeleportPos(desiredPos) or (ply:GetPos() + Vector(0, 0, 10))

        local guard = ents.Create(class)
        guard:SetOwner(ply)
        guard:SetPos(safePos)
        local guard_name = ply.guardData[namefield] or ""
        if guard_name ~= "" then
            guard:SetNWString("GuardDisplayName", guard_name)
        end

        guard:Spawn()

        ply.Guards[class] = guard
    end
    function GmodRPGuardCheckAndSpawn(ply)
        if not IsValid(ply) then return end

        if ply:Team() == TEAM_ADMIN then
            RemovePlayerGuards(ply)
            return
        end

        timer.Simple(5, function()
            if not IsValid(ply) then return end

            if ply:Team() == TEAM_ADMIN then
                RemovePlayerGuards(ply)
                return
            end

            SpawnPlayerGuard(ply, "npc_guard_defensive", "has_defensive", "name_defensive", "enabled_defensive")
            SpawnPlayerGuard(ply, "npc_guard_aggressive", "has_aggressive", "name_aggressive", "enabled_aggressive")
        end)
    end

    hook.Add("PlayerSpawn", "SpawnPlayerGuards", function(ply)
        GmodRPGuardCheckAndSpawn(ply)
    end)

    for _, ply in ipairs(player.GetAll()) do
        if ply:Team() == TEAM_ADMIN then
            RemovePlayerGuards(ply)
        end
    end

    hook.Add("PlayerDeath", "RemoveGuardsOnOwnerDeath", function(ply)
        if ply.Guards then
            for _, guard in pairs(ply.Guards) do
                if IsValid(guard) then guard:Remove() end
            end
            ply.Guards = {}
        end
    end)

    -- Блокировка урона своему владельцу
    hook.Add("EntityTakeDamage", "GuardPreventOwnerDamage", function(target, dmg)
        local attacker = dmg:GetAttacker()
        if not IsValid(attacker) then return end
        if (attacker:GetClass() == "npc_guard_defensive" or attacker:GetClass() == "npc_guard_aggressive") then
            if target:IsPlayer() and attacker:GetOwner() == target then
                dmg:SetDamage(0)
                dmg:ScaleDamage(0)
                return true
            end
        end
    end)
else -- CLIENT
    local guards, refreshGuards = {}, true
    local layouts = {}
    local headOffset = Vector(0, 0, 30)

    local function guardChanged(ent)
        if string.sub(ent:GetClass(), 1, 10) == "npc_guard_" then
            refreshGuards = true
        end
    end
    hook.Add("OnEntityCreated", "GuardOwnerHUD", guardChanged)
    hook.Add("NetworkEntityCreated", "GuardOwnerHUD", guardChanged)
    hook.Add("EntityRemoved", "GuardOwnerHUD", function(ent)
        if layouts[ent] then
            layouts[ent] = nil
            refreshGuards = true
        end
    end)

    local function resetLayouts()
        layouts = {}
        refreshGuards = true
    end
    hook.Add("OnScreenSizeChanged", "GuardOwnerHUD", resetLayouts)
    hook.Add("OnReloaded", "GuardOwnerHUD", resetLayouts)

    local function stockDraw(fn)
        local ok, info = pcall(debug.getinfo, fn, "S")
        return ok and info and info.short_src and info.short_src:match("includes/modules/draw%.lua$") ~= nil
    end
    local simple, outlined = draw.SimpleText, draw.SimpleTextOutlined
    local stockOutline = stockDraw(simple) and stockDraw(outlined)

    local function drawLabel(label, text, font, y, color)
        if not stockOutline or draw.SimpleText ~= simple or draw.SimpleTextOutlined ~= outlined then
            draw.SimpleTextOutlined(text, font, 0, y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
            return
        end

        surface.SetFont(font)
        if label.text ~= text then
            label.text = text
            label.x = math.ceil(-surface.GetTextSize(text) / 2)
        end

        local x = label.x
        surface.SetTextColor(color_black)
        for dx = -1, 1 do
            for dy = -1, 1 do
                surface.SetTextPos(x + dx, y + dy)
                surface.DrawText(text)
            end
        end
        surface.SetTextColor(color or color_white)
        surface.SetTextPos(x, y)
        surface.DrawText(text)
    end

    hook.Add("PostDrawTranslucentRenderables", "GuardOwnerHUD", function(depth, _, skybox3d)
        if depth or skybox3d then return end
        if refreshGuards then
            guards = ents.FindByClass("npc_guard_*")
            for _, ent in ipairs(guards) do
                if not layouts[ent] then layouts[ent] = { name = {}, nick = {} } end
            end
            refreshGuards = false
        end

        if not guards[1] then return end

        local facing
        local eyePos, eyeDir = EyePos(), EyeVector()
        for _, ent in ipairs(guards) do
            if not IsValid(ent) or ent:IsDormant() or ent:GetNoDraw() then continue end
            local toGuard = ent:GetPos()
            toGuard:Sub(eyePos)
            if toGuard:LengthSqr() > 1500 * 1500 then continue end
            toGuard.z = toGuard.z + 90
            if toGuard:Dot(eyeDir) < -64 then continue end

            local owner = ent:GetOwner()
            if not (IsValid(owner) and owner:IsPlayer()) then continue end

            local layout = layouts[ent]
            local model = ent:GetModel()
            if layout.model ~= model or layout.bone == nil then
                layout.model = model
                layout.bone = ent:LookupBone("ValveBiped.Bip01_Head1")
                if layout.bone == nil and ent:GetBoneCount() > 0 then layout.bone = false end
            end
            local pos = (layout.bone and ent:GetBonePosition(layout.bone)) or ent:EyePos() or ent:GetPos()

            if not facing then
                local ang = LocalPlayer():EyeAngles()
                ang:RotateAroundAxis(ang:Forward(), 90)
                ang:RotateAroundAxis(ang:Right(), 90)
                facing = Angle(0, ang.y, 90)
            end

            cam.Start3D2D(pos + headOffset, facing, 0.2)
            drawLabel(layout.name, ent:GetNWString("GuardDisplayName", "Охранник"), "donate.bold.24", 0, color_white)
            drawLabel(layout.nick, owner:Nick(), "donate.regular.18", 30, owner:GetJobColor())
            cam.End3D2D()
        end
    end)
end

if SERVER then
    util.AddNetworkString("GuardSystem_RequestSync")
    util.AddNetworkString("GuardSystem_OpenMenu")

    net.Receive("GuardSystem_RequestSync", function(len, ply)
        GuardSystem.OpenMenuSync(ply)
    end)

    function GuardSystem.OpenMenuSync(ply)
        net.Start("GuardSystem_OpenMenu")
        net.WriteTable(ply.guardData or {})
        net.Send(ply)
    end

    hook.Add("OnGamemodeLoaded", "GuardSystem.Commands", function()
        rp.AddCommand("guard_menu", function(pl)
            pl:ConCommand('guard_menu')
        end)
    end)
end


if CLIENT then
    concommand.Add("guard_menu", function()
        net.Start("GuardSystem_RequestSync")
        net.SendToServer()
    end)

    net.Receive("GuardSystem_OpenMenu", function()
        LocalPlayer().guardData = net.ReadTable()
        GuardSystem.OpenMenu()
    end)
end

