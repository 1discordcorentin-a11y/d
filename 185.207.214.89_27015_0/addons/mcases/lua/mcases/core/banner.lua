-- oink.industries
-- lua source: addons/mcases/lua/mcases/core/banner.lua
local function scale(value)
    return value * math.min(ScrW() / 1920, ScrH() / 1080)
end

local BACK = Color(29, 28, 26, 150)
local GOLD = Color(250, 197, 103)
local MUTED = Color(255, 255, 255, 130)
local ICON = WebMaterial('hud/daily-case-v2.png', 'smooth nomips noclamp')

local function bannerY()
    local button = BATTLEPASS.Minimize
    return IsValid(button) and button:IsVisible() and (BATTLEPASS_HUD_Y or scale(64)) + scale(8) or scale(24)
end

local function createBanner()
    if IsValid(mCases.Banner) then mCases.Banner:Remove() end
    local button = vgui.Create('DButton')
    button:SetText('')
    button:SetSize(scale(410), scale(96))
    button:SetPos(scale(20), bannerY())
    button.Paint = function() end
    button.DoClick = function()
        RunConsoleCommand('rp', 'case')
    end
    button.Think = function(self)
        self:SetPos(scale(20), bannerY())
        self:SetSize(scale(410), scale(96))
        local client = LocalPlayer()
        if IsValid(client) and mCases.Daily and mCases.Daily[client:SteamID()] then
            self:Remove()
        end
    end
    mCases.Banner = button
end

hook.Add('InitPostEntity', 'mCases_Banner', function()
    timer.Simple(2, createBanner)
end)
if IsValid(LocalPlayer()) then createBanner() end

hook.Add('HUDPaint', 'mCases_Banner', function()
    local client = LocalPlayer()
    local button = mCases.Banner
    if not IsValid(client) or not IsValid(button) then return end
    if mCases.Daily and mCases.Daily[client:SteamID()] then return end

    local x, y, width, height = scale(20), bannerY(), scale(410), scale(96)
    RNDX.Draw(scale(8), x, y, width, height, BACK, RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(scale(8), x, y, width, height, Color(250, 197, 103, button:IsHovered() and 90 or 32), scale(1), RNDX.SHAPE_FIGMA)
    RNDX.Draw(scale(5), x + scale(12), y + scale(10), scale(28), scale(20), Color(250, 197, 103, 24), RNDX.SHAPE_FIGMA)
    draw.SimpleText('F2', vg.font('Montserrat', 'Bold', 14), x + scale(26), y + scale(20), GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText('Открыть', vg.font('Montserrat', 'Medium', 14), x + scale(48), y + scale(20), MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText('Кейс Ежедневный', vg.font('Montserrat', 'Bold', 18), x + scale(12), y + scale(38), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText('Открывай каждые 24 часа', vg.font('Montserrat', 'Medium', 14), x + scale(12), y + scale(68), MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    RNDX.DrawMaterial(0, x + width - scale(132), y - scale(16), scale(132), scale(132), color_white, ICON)
end)

