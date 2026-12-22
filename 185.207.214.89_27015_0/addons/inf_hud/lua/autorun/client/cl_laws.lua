-- oink.industries
-- lua source: addons/inf_hud/lua/autorun/client/cl_laws.lua
local function scale(value)
    return value * math.min(ScrW() / 1920, ScrH() / 1080)
end

local BACK = Color(29, 28, 26, 150)
local GOLD = Color(250, 197, 103)
local ICON = WebMaterial('hud/laws.png', 'smooth mips noclamp')
local PANEL = {}

function PANEL:Init()
    self:SetKeyboardInputEnabled(false)
    self:SetMouseInputEnabled(true)
    self.Collapsed = cookie.GetNumber('gmodrp_laws_collapsed', 0) == 1
    self.Toggle = self:Add('DButton')
    self.Toggle:SetText('')
    self.Toggle:SetCursor('hand')
    self.Toggle.DoClick = function()
        self.Collapsed = not self.Collapsed
        cookie.Set('gmodrp_laws_collapsed', self.Collapsed and '1' or '0')
        self:UpdateLaws()
    end
    self.Toggle.Paint = function(_, w, h)
        surface.SetDrawColor(GOLD)
        local direction = self.Collapsed and -1 or 1
        local x, y = w / 2, h / 2
        surface.DrawLine(x - direction * scale(3), y - scale(5), x + direction * scale(3), y)
        surface.DrawLine(x + direction * scale(3), y, x - direction * scale(3), y + scale(5))
    end
    self.Scroll = self:Add('DScrollPanel')
    local bar = self.Scroll:GetVBar()
    bar:SetHideButtons(true)
    bar.Paint = function(_, w, h)
        RNDX.Draw(scale(2), 0, 0, w, h, Color(255, 255, 255, 18), RNDX.SHAPE_FIGMA)
    end
    bar.btnGrip.Paint = function(_, w, h)
        RNDX.Draw(scale(2), 0, 0, w, h, GOLD, RNDX.SHAPE_FIGMA)
    end
    self:UpdateLaws()
end

function PANEL:GetLaws()
    return rp.cfg.DefaultLaws .. '\n' .. (nw.GetGlobal('TheLaws') or '')
end

function PANEL:UpdateLaws()
    self.Laws = self:GetLaws()
    self.ScreenW, self.ScreenH = ScrW(), ScrH()
    self.Scroll:SetVisible(not self.Collapsed)
    self.Toggle:SetSize(scale(28), scale(28))
    if self.Collapsed then
        self:SetSize(scale(32), scale(32))
        self:SetPos(ScrW() - self:GetWide() - scale(20), scale(110))
        self.Toggle:SetPos(scale(2), scale(2))
        return
    end
    local width = math.max(260, scale(340))
    self.Toggle:SetPos(width - scale(38), scale(9))
    local textWidth = width - scale(36)
    local font = 'GmodRP.HUD.Laws'
    surface.CreateFont(font, {font = 'GmodRP HUD Medium', size = math.max(16, math.Round(scale(18))), weight = 500, extended = true})
    surface.CreateFont('GmodRP.HUD.LawsTitle', {font = 'GmodRP HUD Bold', size = math.max(17, math.Round(scale(20))), weight = 700, extended = true})
    local bar = self.Scroll:GetVBar()
    local previousScroll = bar:GetScroll()
    bar:SetWide(math.max(3, scale(4)))
    self.Scroll:Clear()
    surface.SetFont(font)
    local _, lineHeight = surface.GetTextSize('А')
    local offset = 0
    for _, rule in ipairs(string.Explode('\n', self.Laws)) do
        rule = string.Trim(rule)
        if rule ~= '' then
            local lines = string.Wrap(font, rule, textWidth)
            local label = self.Scroll:Add('DLabel')
            label:SetFont(font)
            label:SetText(table.concat(lines, '\n'))
            label:SetTextColor(color_white)
            label:SetContentAlignment(7)
            label:SetMouseInputEnabled(false)
            label:SetPos(0, offset)
            label:SetSize(textWidth, lineHeight * #lines)
            offset = offset + label:GetTall() + scale(10)
        end
    end
    local contentHeight = math.max(0, offset - scale(10))
    local height = math.min(contentHeight, ScrH() * 0.35)
    self:SetSize(width, scale(64) + height)
    self:SetPos(ScrW() - width - scale(20), scale(110))
    self.Scroll:SetPos(scale(12), scale(52))
    self.Scroll:SetSize(width - scale(24), height)
    self.Scroll:GetCanvas():SetTall(contentHeight)
    self.Scroll:InvalidateLayout(true)
    bar:SetScroll(previousScroll)
end

function PANEL:Think()
    if self.NextUpdate and self.NextUpdate > CurTime() then return end
    self.NextUpdate = CurTime() + 0.5
    if self.Laws ~= self:GetLaws() or self.ScreenW ~= ScrW() or self.ScreenH ~= ScrH() then
        self:UpdateLaws()
    end
end

function PANEL:Paint(w, h)
    RNDX.Draw(scale(8), 0, 0, w, h, BACK, RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(scale(8), 0, 0, w, h, Color(250, 197, 103, 26), scale(1), RNDX.SHAPE_FIGMA)
    if self.Collapsed then return end
    RNDX.Draw(scale(6), scale(6), scale(6), w - scale(12), scale(34), Color(250, 197, 103, 20), RNDX.SHAPE_FIGMA)
    RNDX.DrawMaterial(0, scale(14), scale(13), scale(18), scale(20), GOLD, ICON)
    draw.SimpleText('Законы города', 'GmodRP.HUD.LawsTitle', scale(42), scale(23), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

vgui.Register('gmodrp.hud.laws', PANEL, 'EditablePanel')

local function createLaws()
    if IsValid(rp.LawsPanel) then rp.LawsPanel:Remove() end
    rp.LawsPanel = vgui.Create('gmodrp.hud.laws')
end

hook.Add('InitPostEntity', 'gmodrp.hud.laws', createLaws)
if IsValid(LocalPlayer()) then createLaws() end

