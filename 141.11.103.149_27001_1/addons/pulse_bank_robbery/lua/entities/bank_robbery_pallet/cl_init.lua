-- oink.industries
-- lua source: addons/pulse_bank_robbery/lua/entities/bank_robbery_pallet/cl_init.lua
include("shared.lua")

surface.CreateFont("BankRobbery_Title", {
    font = "Roboto", size = 64, weight = 900, antialias = true,
})
surface.CreateFont("BankRobbery_Big", {
    font = "Roboto", size = 52, weight = 800, antialias = true,
})
surface.CreateFont("BankRobbery_Mid", {
    font = "Roboto", size = 40, weight = 700, antialias = true,
})

local function FormatMoney(n)
    if DarkRP and DarkRP.formatMoney then
        return DarkRP.formatMoney(n)
    end
    return "$" .. string.Comma(n)
end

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

    local cfg = BankRobbery.Config
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local pos = self:GetPos()
    if lp:GetPos():DistToSqr(pos) > (cfg.DisplayDistance ^ 2) then return end

    local money   = self:GetNWInt("BR_Money", 0)
    local nextRob = self:GetNWFloat("BR_NextRob", 0)
    local robbing = self:GetNWBool("BR_Robbing", false)
    local remain  = nextRob - CurTime()

    local drawPos = pos + Vector(0, 0, 38 + math.sin(CurTime() * 2) * 2)
    local ang = Angle(0, lp:EyeAngles().y - 90, 90)

    cam.Start3D2D(drawPos, ang, 0.1)
        -- Titre
        draw.SimpleTextOutlined("BANQUE", "BankRobbery_Title", 0, -150, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(0, 0, 0, 255))

        -- Montant
        draw.SimpleTextOutlined(FormatMoney(money), "BankRobbery_Mid", 0, -95, Color(90, 220, 110), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 255))

        if robbing then
            local a = 150 + math.abs(math.sin(CurTime() * 6)) * 105
            draw.SimpleTextOutlined("BRAQUAGE EN COURS...", "BankRobbery_Big", 0, -40, Color(255, 50, 50, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(0, 0, 0, 255))
        elseif remain <= 0 and money > 0 then
            draw.SimpleTextOutlined("BRAQUABLE", "BankRobbery_Big", 0, -40, Color(60, 255, 90), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(0, 0, 0, 255))
            draw.SimpleTextOutlined("Appuyer sur [E] pour braquer", "BankRobbery_Mid", 0, 10, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 255))
        else
            draw.SimpleTextOutlined("Braquable dans " .. FormatTime(remain), "BankRobbery_Big", 0, -40, Color(255, 150, 40), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(0, 0, 0, 255))
        end
    cam.End3D2D()
end

