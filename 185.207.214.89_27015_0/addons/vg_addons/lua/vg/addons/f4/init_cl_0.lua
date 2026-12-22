-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/init_cl.lua
if not GAMEMODE then return end

local sh = vg.screenScale

local drawRect = vg.paint.rects.drawRect

local id = 1
local fr

local function updateFonts(panel)
    for _, child in ipairs(panel:GetChildren()) do
        updateFonts(child)

        local size = child.GetFont and tonumber(string.match(child:GetFont() or '', '^ui%.(%d+)$'))
        if not size then continue end

        child:SetFont(vg.font('Montserrat', 'Bold', math.max(size, 16)))
    end
end

local function styleTab(button, material, color)
    local title = button:GetText()
    button:SetText('')

    local info = button:Add('vg.panel')
    info:Dock(FILL)
    info:SetInfo(vg.color(color), material, sh(24), sh(10), color_white, vg.font('Montserrat', 'Bold', 16), title)
    info:SetPadding(sh(10))
    info:SetMouseInputEnabled(false)

    function button:Paint(w, h)
        self.hover = Lerp(FrameTime() * 12, self.hover or 0, (self.Active or self:IsHovered()) and 1 or 0)

        vg.roundedBox(4, 0, 0, w, h, ColorAlpha(vg.color('FAC567'), 61 * self.hover))
    end

    return button
end

local function drawLine(x, y, size, h, skew, color)
    local transparent = vg.color('FFFFFF', 0)

    drawRect(x, y, size, h, {transparent, color, color, transparent}, nil, 0, 0, 1, 1, skew)
    drawRect(x + size, y, size, h, {color, transparent, transparent, color}, nil, 0, 0, 1, 1, skew)
end

local function addDonate(parent)
    local donate = parent:Add('vg.button')
    donate:Dock(TOP)
    donate:SetGap(5)
    donate:SetTall(40)
    donate:SetInfo(vg.material('icon16/ant-design_star-filled'), sh(24), sh(10), vg.font('Montserrat', 'Bold', 14), 'Донат')
    donate:SetPadding(sh(10))
    donate:SetRounded(4)

    donate:SetLerped({
        default = vg.color('FAC567', 8),
        hovered = vg.color('FAC567')
    })

    donate:SetLerped({
        default = vg.color('FAC567'),
        hovered = vg.color('1D1C1A')
    }, 'info')
    donate:HandleAppearance(false)

    function donate:PaintOver(w, h)
        local x, y = self:LocalToScreen(0, 0)

        vg.mask(function()
            vg.drawOutline(4, 0, 0, w, h, vg.color('1D1C1A', 1))
        end, function()
            vg.drawCircle(x + sh(100), y, sh(60), sh(177), {vg.color('FAC567', 60), vg.color('FAC567', 0)})
        end)
    end

    function donate:PostPaint(w, h)
        local x, y = self:LocalToScreen(0, 0)

        vg.drawCircle(x + sh(118), y - sh(220), sh(216), sh(309), {vg.color('FAC567', 16), vg.color('FAC567', 0)})

        local size = sh(30)
        local glintSize = sh(6)
        local total = size * 2 + sh(10) + glintSize * 2
        local skew = h * 0.8
        local progress = CurTime() % 2.5 / 0.6
        local pos = math.floor(x - total - skew + (w + total + skew) * progress)

        drawLine(pos, y, size, h, skew, vg.color('FFFFFF', 10))
    end

    function donate:DoClick()
        fr:Close()
        RunConsoleCommand('say', '/donate')
    end
end

function rp.ToggleF4Menu()
    if IsValid(fr) then
        fr:Close()

        return
    end

    local d, e = math.Clamp(ScrW() * 0.75, 1100, ScrW()), math.Clamp(ScrH() * 0.7, 575, ScrH())

    fr = ui.Create('ui_frame', function(self)
        self:SetTitle('Главное меню')
        self.lblTitle:SetFont(vg.font('Montserrat', 'Bold', 18))
        self:SetSize(d, e)
        self:MakePopup()
        self:Center()
        local f = false

        function self:Think()
            if input.IsKeyDown(KEY_F4) and f then
                self:Close()
            elseif not input.IsKeyDown(KEY_F4) then
                f = true
            end

            if (self.nextFonts or 0) > CurTime() then return end

            self.nextFonts = CurTime() + 0.2
            updateFonts(self)
        end

        function self:OnClose()
            id = self.tabs:GetActiveTabID()
        end
    end)

    fr.tabs = ui.Create('ui_tablist', fr)
    fr.tabs.Paint = function() end
    fr.tabs:DockToFrame()
    fr.tabs.tabList:SetWide(sh(230))
    fr.tabs.tabList:Margin(5, 5, 5, ui.SpacerHeight * 3 + 30)

    styleTab(fr.tabs:AddTab('Действия', function(self)
        return ui.Create'rp_commandlist'
    end), vg.material('icon16/bi_lightning-charge-fill'), 'FACC15')

    styleTab(fr.tabs:AddTab('Работы', function(self)
        return ui.Create'vg.f4.jobslist'
    end), vg.material('icon16/fa7-solid_user'), '60A5FA')

    styleTab(fr.tabs:AddTab('Личные профессии', function(self)
        return ui.Create'vg.f4.personaljobslist'
    end), vg.material('icon16/fa7-solid_user'), 'A78BFA')

    local client = LocalPlayer()
    if not client:GetTeamTable().hirable then
        for _, ply in ipairs(player.GetAll()) do
            if ply ~= client and (ply:IsHirable() or ply:GetNetVar('Employer') == client) then
                styleTab(fr.tabs:AddTab('Сотрудники', function(self)
                    return ui.Create'rp_employment_manager'
                end), vg.material('icon16/fa7-solid_users'), '4ADE80')
                break
            end
        end
    end

    styleTab(fr.tabs:AddTab('Магазин', function(self)
        return ui.Create'rp_shoplist'
    end), vg.material('icon16/bxs_dollar-circle'), '4ADE80')

    styleTab(fr.tabs:AddTab('Аксессуары', function(self)
        return ui.Create'vg.f4.accessories'
    end), vg.material('icon16/basil_diamond-solid'), 'FF5FA2')

    if vg.addons.gangs then
        styleTab(fr.tabs:AddButton('Банды', function()
            fr:Close()
            timer.Simple(0, vg.addons.gangs.open)
        end), vg.material('icon16/fa7-solid_users'), '20C997')
    end

    styleTab(fr.tabs:AddButton('Уровни', function()
        fr:Close()
        RunConsoleCommand('levels_menu')
    end), vg.material('icon16/mdi_medal'), 'FDE047')

    styleTab(fr.tabs:AddButton('Крафтинг', function()
        fr:Close()
        cmd.Run('crafts')
    end), vg.material('icon16/basil_diamond-solid'), 'FF5FA2')

    styleTab(fr.tabs:AddTab('Настройки', function()
        return ui.Create'rp_settings'
    end), vg.material('icon16/bi_lightning-charge-fill'), 'FDE047')

    hook.Call('PopulateF4Tabs', GAMEMODE, fr.tabs, fr)

    local panel = ui.Create('Panel', fr)
    panel:SetSize(sh(230), ui.SpacerHeight * 3 + 30)
    panel:SetPos(5, fr:GetTall() - panel:GetTall())

    addDonate(panel)

    local discord = styleTab(fr.tabs:AddButton('Discord', function()
        gui.OpenURL('https://discord.gg/6eGbSbnXvE')
    end), vg.material('escape/akar-icons_discord-fill'), '5865F2')
    discord:SetParent(panel)
    discord:Dock(TOP)
    discord:SetGap(5)

    local rules = styleTab(fr.tabs:AddTab('Правила', ui.Create('rp_rulespanel')), vg.material('icon16/basil_document-solid'), '93C5FD')
    rules:SetParent(panel)
    rules:Dock(TOP)
    rules:SetGap(5)

    fr.tabs:SetActiveTab(fr.tabs:GetButtons()[id] and id or 1)

    function fr.tabs:TabChanged(tab)
        if not IsValid(fr) then return end

        updateFonts(fr)
        hook.Call('F4TabChanged', nil, tab)
    end
end

local PANEL = {}

function PANEL:Init()
    self.HTML = ui.Create("DHTML", self)

    self.HTML.Paint = function(self, w, h)
        draw.Box(0, 0, w, h, color_white)
    end

    self.HTML:OpenURL('https://docs.google.com/document/d/1g0s7M92wKzdItOEwfLC8S2wzlpGX4yvmdcKyIOg0ZZE/edit?clckid=cfbeddcf&tab=t.0')
end

function PANEL:PerformLayout()
    self.HTML:SetPos(5, 5)
    self.HTML:SetSize(self:GetWide() - 10, self:GetTall() - 10)
end

vgui.Register('rp_rulespanel', PANEL, 'Panel')

