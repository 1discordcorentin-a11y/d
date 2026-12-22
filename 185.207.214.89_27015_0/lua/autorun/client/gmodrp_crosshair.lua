-- oink.industries
-- lua source: lua/autorun/client/gmodrp_crosshair.lua
hook.Add('HUDPaint', 'GmodRP.Crosshair', function()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:Alive() or gui.IsGameUIVisible() then return end
    local weapon = ply:GetActiveWeapon()
    if IsValid(weapon) and weapon.GetIronsights and weapon:GetIronsights() then return end

    local style = GetConVar('gmodrp_crosshair'):GetString()
    if style == 'none' then return end
    local size = math.Clamp(GetConVar('gmodrp_crosshair_size'):GetInt(), 1, 32)
    local color = Color(GetConVar('gmodrp_crosshair_r'):GetInt(), GetConVar('gmodrp_crosshair_g'):GetInt(),
        GetConVar('gmodrp_crosshair_b'):GetInt())
    local x, y = ScrW() / 2, ScrH() / 2
    if ply.third_person_state then
        local hit = ply:GetEyeTrace().HitPos:ToScreen()
        if not hit.visible then return end
        x, y = hit.x, hit.y
    end

    surface.SetDrawColor(color)
    if style == 'circle' then
        draw.RoundedBox(size, x - size / 2, y - size / 2, size, size, color)
    elseif style == 'circle_empty' or style == 'circle_empty_cross' then
        surface.DrawCircle(x, y, size, color)
        if style == 'circle_empty_cross' then
            surface.DrawRect(x - 1, y - size, 2, size * 2)
            surface.DrawRect(x - size, y - 1, size * 2, 2)
        end
    elseif style == 'rect_empty' then
        surface.DrawOutlinedRect(x - size / 2, y - size / 2, size, size, 1)
    elseif style == 'rect' then
        surface.DrawRect(x - size / 2, y - size / 2, size, size)
    elseif style == 'cross' then
        surface.DrawRect(x - 1, y - size, 2, size * 2)
        surface.DrawRect(x - size, y - 1, size * 2, 2)
    end
end)

