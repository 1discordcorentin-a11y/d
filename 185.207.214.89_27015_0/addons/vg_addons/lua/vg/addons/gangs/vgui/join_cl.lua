-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/vgui/join_cl.lua
local gangs = vg.addons.gangs

local sh = vg.screenScale

local roundedBox = vg.roundedBox

local lock = vg.material('gangs/uim_lock')

local PANEL = {}

function PANEL:Init()
    self.scroll = self:Add('vg.scrollPanel')
    self.scroll:Dock(FILL)
    self.scroll:SetGap(sh(8))

    hook.Add('vg.gangs.refresh', self, function()
        self:Populate()
    end)

    self:Populate()
end

function PANEL:OnRemove()
    hook.Remove('vg.gangs.refresh', self)
end

function PANEL:OnRefresh()
    self:Populate()
end

function PANEL:Populate()
    self.scroll.canvas:Clear()

    local list = {}
    for _, gang in pairs(gangs.list) do
        list[#list + 1] = gang
    end

    if #list == 0 then
        local empty = self.scroll:Add('vg.label')
        empty:Dock(TOP)
        empty:SetInfo('Сейчас нет ни одной банды.', vg.font('Actay', 'Light', 16))
        empty:SetColor(vg.color('FFFFFF', 40))
        empty:Margin(sh(4), sh(20))

        return
    end

    table.sort(list, function(a, b) return a:GetName() < b:GetName() end)

    for i = 1, #list do
        self:AddRow(list[i])
    end
end

function PANEL:AddRow(gang)
    local hex = gang:GetColor()
    local open = gang:GetOpen() and not gang:IsFull()

    local panel = self.scroll:Add('Panel')
    panel:Dock(TOP)
    panel:SetTall(sh(58))
    panel:Margin(0, 0, 0, sh(10))
    panel:Padding(sh(10), sh(10), sh(12), sh(10))
    function panel:Paint(w, h)
        roundedBox(12, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local mat
    local url = gangs.normalizeAvatarURL(gang:GetAvatar())
    if url and url ~= '' then
        vg.PIXEL.GetImage(url, function(loaded)
            if loaded and not loaded:IsError() then mat = loaded end
        end, nil, gangs.isAvatarImage)
    end

    local logo = panel:Add('Panel')
    logo:Dock(LEFT)
    logo:SetWide(sh(38))
    logo:Margin(0, 0, sh(14))
    function logo:Paint(w, h)
        if not mat then
            roundedBox(6, 0, 0, w, h, vg.color('D9D9D9', 6))
            draw.SimpleText('?', vg.font('Actay Wide', 'Bd', 18), w * 0.5, h * 0.5, vg.color(hex), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            return
        end

        vg.mask(function()
            roundedBox(6, 0, 0, w, h, vg.color('FFFFFF', 6))
        end, function()
            surface.SetMaterial(mat)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawTexturedRect(0, 0, w, h)
        end)
    end

    if not gang:GetOpen() then
        local closed = panel:Add('vg.icon')
        closed:Dock(LEFT)
        closed:SetWide(sh(18))
        closed:Margin(0, sh(10), sh(10), sh(10))
        closed:SetIcon(lock)
        closed:SetColor(vg.color('FFFFFF', 50))
    end

    local name = panel:Add('vg.label')
    name:Dock(LEFT)
    name:CenterVertical()
    name:SetInfo(gang:GetName(), vg.font('Actay Wide', 'Bd', 16))

    local count = panel:Add('vg.label')
    count:Dock(LEFT)
    count:CenterVertical()
    count:Margin(sh(8))
    count:SetInfo('(' .. gang:GetMemberCount() .. ' / ' .. gang:GetLimit() .. ')', vg.font('Actay', 'Light', 14))
    count:SetColor(vg.color('FFFFFF', 50))

    local join = panel:Add('vg.button')
    join:Dock(RIGHT)
    join:SetWide(sh(108))
    join:Margin(0, sh(2), 0, sh(2))
    join:SetRounded(6)
    join:SetAlignment(vg.ALIGN_PANEL_CENTER)
    join:SetInfo(vg.font('Actay Wide', 'Bd', 14), 'Вступить')

    if not open then
        join:SetLerped({
            default = vg.color('D9D9D9', 6),
            hovered = vg.color('D9D9D9', 6)
        })
        join:SetLerped({
            default = vg.color('FFFFFF', 50),
            hovered = vg.color('FFFFFF', 50)
        }, 'info')
        join:HandleAppearance(false)

        return
    end

    join:SetLerped({
        default = vg.color('D9D9D9', 6),
        hovered = vg.color('34AAFF')
    })
    join:SetLerped({
        default = vg.color('FFFFFF', 50),
        hovered = color_white
    }, 'info')
    join:HandleAppearance(false)

    function join:DoClick()
        net.Start('vg.gangs.join')
            net.WriteUInt(gang.id, 11)
        net.SendToServer()
    end
end

vgui.Register('vg.gangs.join', PANEL, 'Panel')

