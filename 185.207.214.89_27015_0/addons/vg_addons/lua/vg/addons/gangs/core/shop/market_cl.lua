-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/shop/market_cl.lua
local gangs = vg.addons.gangs

local background = Color(25, 27, 30)
local rowColor = Color(38, 41, 45)
local textColor = Color(245, 245, 245)
local mutedColor = Color(170, 174, 180)
local accent = Color(231, 49, 13)

function gangs.openBlackMarket()
    local ply = LocalPlayer()
    if not IsValid(ply) or not ply:HasGangBlackMarket() then return end

    if IsValid(gangs.marketFrame) then
        gangs.marketFrame:Remove()
    end

    local frame = vgui.Create('DFrame')
    gangs.marketFrame = frame
    frame:SetSize(math.min(ScrW() - 40, 590), math.min(ScrH() - 40, 510))
    frame:Center()
    frame:SetTitle('')
    frame:ShowCloseButton(false)
    frame:MakePopup()
    function frame:Paint(w, h)
        draw.RoundedBox(14, 0, 0, w, h, background)
        draw.SimpleText('Чёрный рынок', 'DermaLarge', 26, 27, textColor)
        draw.SimpleText('Боеприпасы за игровую валюту', 'DermaDefault', 26, 64, mutedColor)
    end

    local close = frame:Add('DButton')
    close:SetPos(frame:GetWide() - 52, 22)
    close:SetSize(30, 30)
    close:SetText('×')
    close:SetTextColor(textColor)
    function close:Paint(w, h)
        draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and accent or rowColor)
    end
    function close:DoClick() frame:Close() end

    local list = frame:Add('DScrollPanel')
    list:SetPos(20, 95)
    list:SetSize(frame:GetWide() - 40, frame:GetTall() - 115)

    local items = gangs.getMarketAmmo()
    for _, ammo in ipairs(items) do
        local row = list:Add('DPanel')
        row:Dock(TOP)
        row:DockMargin(0, 0, 0, 10)
        row:SetTall(82)
        function row:Paint(w, h)
            draw.RoundedBox(10, 0, 0, w, h, rowColor)
            draw.SimpleText(ammo.name, 'DermaDefaultBold', 18, 18, textColor)
            draw.SimpleText((ammo.amountGiven or 1) .. ' шт. • ' .. rp.FormatMoney(ammo.price),
                'DermaDefault', 18, 43, mutedColor)
        end

        local buy = row:Add('DButton')
        buy:Dock(RIGHT)
        buy:DockMargin(0, 17, 18, 17)
        buy:SetWide(115)
        buy:SetText('Купить')
        buy:SetTextColor(textColor)
        function buy:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and Color(250, 79, 43) or accent)
        end
        function buy:DoClick()
            if not LocalPlayer():HasGangBlackMarket() then
                frame:Close()
                return
            end
            RunConsoleCommand('rp', 'buyammo', ammo.ammoType)
        end
    end

    if #items == 0 then
        local empty = list:Add('DLabel')
        empty:Dock(TOP)
        empty:SetTall(50)
        empty:SetText('Боеприпасы пока недоступны. Попробуйте позже.')
        empty:SetTextColor(mutedColor)
    end

    return frame
end

