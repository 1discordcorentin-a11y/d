-- oink.industries
-- lua source: addons/[ulx]buildmode/lua/autorun/client/build_pvp.lua
local color = Color(192, 255, 192)
local null_ang = Angle(0,0,0)
local me
local min,max
local center, toscreen, my_eyes, direction, trace, dist, font

hook.Add("HUDPaint", "build_pvp", function()
    me = LocalPlayer()
    my_eyes = EyePos()
    for _, ply in ipairs(player.GetAll()) do
        if ply ~= me and ply:GetNWBool("build_pvp") then -- player in build bounds?
            min, max = ply:GetCollisionBounds()
            center = ply:LocalToWorld((min + max) / 2)
            toscreen = center:ToScreen()
            if toscreen.visible then -- player in screen bounds?
                dist = my_eyes:DistToSqr(center)

                -- показываем только в радиусе 300
                if dist <= (300 * 300) then
                    -- разные размеры шрифта в зависимости от расстояния
                    if dist < (150 * 150) then
                        font = "Trebuchet24" -- ближе 150
                    elseif dist < (300 * 300) then
                        font = "Default" -- от 150 до 300
                    else
                        font = nil
                    end

                    if font then
                        direction = WorldToLocal(center, null_ang, my_eyes, null_ang)
                        trace = util.QuickTrace(my_eyes, direction, me)
                        if not trace.HitWorld then -- player visible?
                            draw.SimpleText("Build", font, toscreen.x, toscreen.y, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                        end
                    end
                end
            end
        end
    end
end)

