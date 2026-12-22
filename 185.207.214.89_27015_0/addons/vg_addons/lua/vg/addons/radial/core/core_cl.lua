-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/radial/core/core_cl.lua
local radialMenu = vg.addons.radialMenu

local function getTarget(ply)
    if not IsValid(ply) then return end
    local ent = ply:GetEyeTrace().Entity
    if not IsValid(ent) or ent == ply or not ent:IsPlayer() or ent:GetNoDraw() then return end
    local range = radialMenu.playerDistance
    if range > 0 and ply:GetPos():DistToSqr(ent:GetPos()) < range * range then return ent end
end

function radialMenu.sendAction(name, target, payload)
    local ply = LocalPlayer()

    if not radialMenu.canUse(ply, target) then
        rp.Notify(NOTIFY_ERROR, 'Игрок слишком далеко!')
        return
    end

    net.Start('vg.radial.action')
        net.WriteString(name)
        net.WriteEntity(target)
        net.WriteUInt(math.floor(radialMenu.getDistance(ply, target)), 16)
        net.WriteString(payload or '')
    net.SendToServer()
end

local function monitorTarget()
    if radialMenu.held and not input.IsKeyDown(KEY_G) then return radialMenu.close() end
    if not IsValid(radialMenu.frame) or not radialMenu.canUse(LocalPlayer(), radialMenu.target) then
        radialMenu.close()
    end
end

hook.Remove('Think', 'vg.radial.target')
if radialMenu.target and IsValid(radialMenu.frame) then hook.Add('Think', 'vg.radial.target', monitorTarget) end

function radialMenu.open(config, title, target)
    if IsValid(radialMenu.frame) then return end

    radialMenu.config = config
    radialMenu.title = title
    radialMenu.target = target

    local frame = vgui.Create('vg.radial')
    frame:SetSize(ScrW(), ScrH())
    frame:MakePopup()
    frame:SetKeyboardInputEnabled(false)
    frame:SetAlpha(0)
    frame:AlphaTo(255, 0.2)

    timer.Simple(0, function()
        if not IsValid(frame) then return end
        
        frame:MoveToFront()
    end)

    radialMenu.frame = frame
    if target then hook.Add('Think', 'vg.radial.target', monitorTarget) end

    return frame
end

function radialMenu.close()
    hook.Remove('Think', 'vg.radial.target')
    radialMenu.target = nil
    radialMenu.held = nil

    if IsValid(radialMenu.frame) then
        radialMenu.frame:Close()
    end
end

hook.Add('OnContextMenuOpen', 'vg.radial.open', function()
    if vg.addons.contextmenu then return end

    radialMenu.open(radialMenu.buildConfig(), 'Меню')
end)

hook.Add('OnContextMenuClose', 'vg.radial.close', function()
    if vg.addons.contextmenu then return end

    radialMenu.close()
end)

hook.Add('PlayerButtonDown', 'vg.radial.g', function(ply, button)
    if button ~= KEY_G then return end
    if ply ~= LocalPlayer() or IsValid(radialMenu.frame) then return end
    if IsValid(vgui.GetKeyboardFocus()) then return end

    local target = getTarget(ply)
    if not target then return end

    if radialMenu.open(radialMenu.buildPlayerConfig(target), target:Name(), target) then
        radialMenu.held = true
    end
end)

hook.Add('PlayerButtonUp', 'vg.radial.g.release', function(ply, button)
    if button ~= KEY_G then return end
    if ply ~= LocalPlayer() then return end
    if not radialMenu.held then return end

    radialMenu.close()
end)

local hintFont, hintX, hintY
local hintAngle = Angle(0, 0, 90)
local targetFrame, hintTarget

hook.Add('OnScreenSizeChanged', 'vg.radial.hintFont', function()
    hintFont, hintX, hintY = nil, nil, nil
end)

hook.Add('PostDrawTranslucentRenderables', 'vg.radial.hint', function(depth, _, sky3d)
    if depth or sky3d then return end
    if radialMenu.frame then
        if IsValid(radialMenu.frame) then return end
        radialMenu.frame = nil
    end

    local frame = FrameNumber()
    if targetFrame ~= frame then
        targetFrame, hintTarget = frame, getTarget(LocalPlayer())
    end
    if not hintTarget or not IsValid(hintTarget) then return end

    local pos = hintTarget:WorldSpaceCenter()
    pos.z = pos.z + 15
    hintAngle.y = EyeAngles().y - 90

    cam.IgnoreZ(true)
    cam.Start3D2D(pos, hintAngle, 0.02)
        hintFont = hintFont or vg.font('Gilroy', 'Bold', 140)
        surface.SetFont(hintFont)
        if not hintX then
            local w, h = surface.GetTextSize('G')
            hintX, hintY = math.ceil(-w / 2), math.ceil(-h / 2)
        end
        surface.SetTextPos(hintX, hintY)
        surface.SetTextColor(color_white.r, color_white.g, color_white.b, color_white.a)
        surface.DrawText('G')
    cam.End3D2D()
    cam.IgnoreZ(false)
end)

