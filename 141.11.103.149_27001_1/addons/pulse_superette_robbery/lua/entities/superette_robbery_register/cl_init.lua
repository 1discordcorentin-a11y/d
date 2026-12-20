-- oink.industries
-- lua source: addons/pulse_superette_robbery/lua/entities/superette_robbery_register/cl_init.lua
include("shared.lua")

surface.CreateFont("SuperetteRobbery_Title", { font = "Roboto", size = 64, weight = 900, antialias = true })
surface.CreateFont("SuperetteRobbery_Big",   { font = "Roboto", size = 52, weight = 800, antialias = true })
surface.CreateFont("SuperetteRobbery_Mid",   { font = "Roboto", size = 40, weight = 700, antialias = true })

local function FormatTime(sec)
    sec = math.max(0, sec)
    if sec >= 60 then
        local m = math.ceil(sec / 60)
        return m .. " minute" .. (m > 1 and "s" or "")
    end
    local s = math.ceil(sec)
    return s .. " seconde" .. (s > 1 and "s" or "")
end

function ENT:Draw()
    self:DrawModel()

    local cfg = SuperetteRobbery.Config
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local pos = self:GetPos()
    if lp:GetPos():DistToSqr(pos) > (cfg.DisplayDistance ^ 2) then return end

    local nextRob = self:GetNWFloat("SR_NextRob", 0)
    local robbing = self:GetNWBool("SR_Robbing", false)
    local remain  = nextRob - CurTime()

    local drawPos = pos + Vector(0, 0, cfg.DisplayHeight + math.sin(CurTime() * 2) * 1.5)
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)

    cam.Start3D2D(drawPos, ang, 0.1)
        draw.SimpleTextOutlined("SUPÉRETTE", "SuperetteRobbery_Title", 0, -95, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(0, 0, 0, 255))

        if robbing then
            local a = 150 + math.abs(math.sin(CurTime() * 6)) * 105
            draw.SimpleTextOutlined("BRAQUAGE EN COURS...", "SuperetteRobbery_Big", 0, -35, Color(255, 50, 50, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(0, 0, 0, 255))
        elseif remain <= 0 then
            draw.SimpleTextOutlined("Appuyer sur [E] pour braquer", "SuperetteRobbery_Mid", 0, -35, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 255))
        else
            draw.SimpleTextOutlined("Braquable dans " .. FormatTime(remain), "SuperetteRobbery_Big", 0, -35, Color(255, 150, 40), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(0, 0, 0, 255))
        end
    cam.End3D2D()
end
