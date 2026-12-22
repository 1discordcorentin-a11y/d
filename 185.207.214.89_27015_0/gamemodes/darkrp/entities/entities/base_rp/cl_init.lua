-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/base_rp/cl_init.lua
plib.IncludeSH 'shared.lua'

function ENT:Draw()

    self:DrawModel()

end



local color_white = ui.col.White:Copy()

local color_black = ui.col.Black:Copy()

local ang_off = Angle(0, 0, 90)

function ENT:DrawIcon3d2d(pos, ang, scale, material, line1, line2)

    local inView, dist = self:InDistance(150000)



    if (not inView) then return inView, dist  end



    ang:RotateAroundAxis(ang:Right(), (ang - LocalPlayer():EyeAngles()).y + 90)



    local alpha = 255 - (dist/590)

    color_white.a = alpha

    color_black.a = alpha



    local x = math.sin(CurTime() * math.pi) * 30



    cam.Start3D2D(pos, ang, scale)

        surface.SetDrawColor(255, 255, 255, alpha)

        surface.SetMaterial(material)

        surface.DrawTexturedRect(-64, -246 + x, 128, 128)



        draw.SimpleTextOutlined(line1, '3d2d', 0, x, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)

        if line2 then

            draw.SimpleTextOutlined(line2, '3d2d', 0, x + 110, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)

        end

    cam.End3D2D()



    return inView, dist

end

