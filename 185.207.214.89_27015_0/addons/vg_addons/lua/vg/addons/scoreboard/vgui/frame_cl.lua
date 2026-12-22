-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/scoreboard/vgui/frame_cl.lua
local sh = vg.screenScale

local PANEL = {}

function PANEL:Init()
    self:AddHeader()
    self:AddPlayers()
end

function PANEL:Paint()
end

local links = {
    {
        color = '2AABEE',
        link = 'https://t.me/gmod_rp',
        icon = vg.material('scoreboard/icon-park-outline_telegram')
    },
    {
        color = '0077FF',
        link = 'https://vk.ru/gmod_drp',
        icon = WebMaterial('gmodrpbot/vkontakte.png')
    },
    {
        color = '5865F2',
        link = 'https://discord.gg/6eGbSbnXvE',
        icon = vg.material('escape/akar-icons_discord-fill')
    },
}

function PANEL:AddHeader()
    local paddingY = sh(16)
    local header = self:Add('Panel')
    header:Dock(TOP)
    header:SetGap(sh(8))
    header:Padding(sh(24), paddingY, sh(24), paddingY)
    function header:Paint(w, h)
        local x, y = self:LocalToScreen(0, 0)
        vg.mask(function()
            vg.roundedBox(8, 0, 0, w, h, vg.color('1D1C1A', 98))
        end, function()
            vg.drawCircle(x + sh(118), y - sh(220), sh(216), sh(309), {vg.color('FAC567', 24), vg.color('FAC567', 0)})
        end)

        vg.mask(function()
            vg.drawOutline(8, 0, 0, w, h, vg.color('1D1C1A', 1))
        end, function()
            vg.drawCircle(x + sh(100), y, sh(60), sh(177), {vg.color('FAC567', 60), vg.color('FAC567', 0)})
        end)
    end

    local mainInfo = header:Add('Panel')
    mainInfo:Dock(FILL)

    local font = vg.font('GmodRP HUD', 'Bold', 26)
    local serverName = mainInfo:Add('vg.panel')
    serverName:Dock(TOP)
    serverName:SetTall(select(2, vg.getTextSize('GModRP', font)))
    serverName:SetInfo(vg.color('FAC567'), font, 'GModRP', color_white, font, ' x Micvol')

    local online = mainInfo:Add('vg.label')
    online:Dock(BOTTOM)
    online:SetInfo('Онлайн: ' .. player.GetCount() .. ' / ' .. game.MaxPlayers(), vg.font('GmodRP HUD', 'Medium', 18))
    online:SetColor(vg.color('FFFFFF', 50))
    header:SetTall(math.max(sh(94), serverName:GetTall() + online:GetTall() + paddingY * 2 + sh(4)))

    for k, v in ipairs(links) do
        local link = header:Add('vg.button')
        link:Dock(RIGHT)
        link:SetWide(sh(33))
        link:Margin(sh(6), sh(4), 0, sh(4))
        link:SetZPos(-k)

        link:SetInfo(v.icon, sh(15))
        link:SetAlignment(1)

        link:SetLerped({
            default = vg.color(v.color, 14),
            hovered = vg.color(v.color, 100)
        })

        function link:DoClick()
            gui.OpenURL(v.link)
        end
    end
end

function PANEL:AddPlayers()
    local main = self:Add('Panel')
    main:Dock(FILL)
    main:Padding(sh(16))
    function main:Paint(w, h)
        vg.roundedBox(8, 0, 0, w, h, vg.color('1D1C1A', 98))
    end

    local scroll = main:Add('vg.scrollPanel')
    scroll:Dock(FILL)
    scroll:SetGap(sh(5))

    function scroll:Paint()
        vg.paint.startPanel(self, false, true)
    end

    function scroll:PaintOver()
        vg.paint.endPanel(false, true)
    end

    local players = player.GetAll()
    table.sort(players, function(a, b)
        return a:GetJob() < b:GetJob()
    end)

    for _, ply in ipairs(players) do
        local playerPanel = scroll:Add('vg.scoreboard.player')
        playerPanel:Dock(TOP)
        playerPanel:SetGap(sh(6))
        playerPanel:SetPlayer(ply)
    end
end

vgui.Register('vg.scoreboard.frame', PANEL, 'vg.frame')

