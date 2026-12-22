-- oink.industries
-- lua source: addons/daily_bonuses/lua/autorun/client/cl_main.lua
local function CreateFont(name, font_name, size, weight)
    surface.CreateFont('donate.'..font_name..'.'..size, {
        size = hh(size),
        font = name,
        size = size,
        weight = weight,
        antialias = true,
        extended = true
    })
end  

local function LoadFonts()
    for _, v in ipairs({
        {'Actay Light', 'regular', 14, 400},
        {'Actay Light', 'regular', 15, 400},
        {'Actay Wide Bd', 'bold', 21, 400},
        {'Actay Wide Bd', 'bold', 17, 400},
        {'Actay Wide Bd', 'bold', 27, 400},

    }) do 
        CreateFont(v[1], v[2], v[3])
    end 
end

LoadFonts()

local path = 'daily_bonus/'

local mats = {
    back = WebMaterial(path..'back.png', 'smooth'),
    prize = WebMaterial(path..'prize.png', 'smooth'),
    claimed = WebMaterial(path..'claimed.png', 'smooth')
}

--------------------------------------------------------------------------------

local back_color = Color(0, 0, 0):WithAlpha(0.9)
local cfg = donate.config

local frame = {}

function frame:Init()
    self:SetSize(ww(1018), hh(604))
    self:Center()
    self:MakePopup()
    self:DockPadding(ww(30), hh(24), ww(30), hh(35))

    self.header = self:Add('Panel')
    local header = self.header do
        header:Dock(TOP)
        header:SetTall(hh(30)) 

        header.title = header:Add('DLabel')
        header.title:Dock(LEFT)
        header.title:SetText('Ежедневный бонус')
        header.title:SetTextColor(color_white)
        header.title:SetFont('donate.bold.16')
        header.title:SizeToContentsX()


        header.close = header:Add('DButton')
        header.close:Dock(RIGHT)
        header.close:SetText('')

        function header.close:PerformLayout()
            self:SetWide(self:GetTall())
        end
        -- header.close:SetWide()
        -- header.close:DockMargin(0, hh(6), 0, )

        function header.close.DoClick(_)
            self:CloseAnim()
        end

        function header.close:Paint(w, h)
            self.clr = (self.clr or cfg.clrs.none):Lerp(self:IsHovered() and HexColor('FF3939'):WithAlpha(0.05) or color_black:WithAlpha(0), FrameTime()*8)
                self.clr2 = (self.clr2 or cfg.clrs.none):Lerp(self:IsHovered() and HexColor('FF3939'):WithAlpha(0.15) or cfg.clrs.passive, FrameTime()*8)
                surface.SetDrawColor(self.clr2) 
                surface.SetMaterial(cfg.mats.close)  
                local _w, _h = ww(18), hh(18)  
                surface.DrawTexturedRect(w/2-_w/2, h/2-_h/2, _w, _h)   
                     
    
                paint.startPanel(self) 
                    paint.circles.drawCircle(w/2, h/2, w/2, h/2, self.clr)
                paint.endPanel()  
        end

        function header.Paint(_, w, h)
            -- draw.RoundedBox(12, 0, 0, w, h, color_black)
            local data = self.data
            -- local to_claim = self.data.to_claim
            local _, y = draw.SimpleText('Следующая награда', 'donate.regular.14', w-ww(258+18), 0, cfg.clrs.passive, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            local time = string.FormattedTime(isnumber(data.to_claim) and data.to_claim or 0) or {}
            draw.SimpleText(data.can_claim and 'Заберите награду' or ('%s Ч %s М'):format(time.h, time.m), 'donate.bold.16', w-ww(258+18), y+hh(3), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
    end

    self.content = self:Add('Panel')
    local content = self.content do 
        content:Dock(FILL)
        content:DockMargin(0, hh(21), 0, hh(26))

        content.list = content:Add('DIconLayout')
        content.list:Dock(LEFT)
        content.list:SetWide(ww(682))
        content.list:SetSpaceX(ww(20))
        content.list:SetSpaceY(hh(20))

        function content.list.CloseAnim()
            self:CloseAnim()
        end

        local awards = DAILY_BONUSES:GetAwards()
        for k, v in ipairs(awards) do 
            if k == 7 then continue end 
            local card = content.list:Add('daily.card')
            card.index = k
            card:SetTable(v)
        end

        content.main = content:Add('DButton')
        local main = content.main do 
            main:SetText('')
            main:Dock(RIGHT)
            main:SetWide(ww(256))
            
            local icon = WebMaterial(awards[7].icon, 'smooth')
            local text = awards[7].name

            function main.DoClick()
                if self.data.day != 7 then return end
                net.Start('daily.take')
                net.SendToServer()
                self:CloseAnim()
            end

            timer.Simple(0.2, function()
                if self.data.day != 7 then 
                    main:SetCursor('arrow')
                end
            end)

            function main:Anim()
                local anim = self:NewAnimation(2, 0, 1, function()
                    self:Anim()
                end)
        
                anim.Think = function(_, _, frac)
                    self.scale = 0.1 * math.sin(math.rad(frac*360))
                end
            end
            main:Anim()

            function main.Paint(_, w, h)
                local hovered = self.data.can_claim and self.data.day == 7 and _:IsHovered()
                local scale = self.data.can_claim and self.data.day == 7 and _.scale or 0
                _.clr = (_.clr or color_white):Lerp(hovered and Color(255, 231, 154) or color_white, FrameTime()*8)
                surface.SetMaterial(mats.back)
                surface.SetDrawColor(_.clr)
                surface.DrawTexturedRect(0, 0, w, h)

                surface.SetMaterial(icon)
                local w1, h1 = w*(1+scale), h*(1+scale)
                surface.DrawTexturedRect(w/2-w1/2, h/2-h1/2, w1, h1)

    
                draw.SimpleText('День 7', 'donate.bold.17', ww(24), hh(24), HexColor('2F2200'), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                local y = hh(365)

                local text1, text2 = text[1], text[2]

                if hovered then 
                    text1 = 'Забери'
                    text2 = 'меня'
                end

                local __, y1 = draw.SimpleText(text1, 'donate.bold.27', w/2, y, HexColor('2F2200'), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                y = y1 + y
                draw.SimpleText(text2, 'donate.bold.27', w/2, y, HexColor('2F2200'), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

            end
        end
    end

    self.footer = self:Add('Panel')
    local footer = self.footer do 
        footer:Dock(BOTTOM)
        footer.text = footer:Add('DButton')
        footer.text:Dock(FILL)
        footer.text:SetFont('donate.regular.14')
        footer.text:SetTextColor(cfg.clrs.passive)
        footer.text:SetText('Призы обновляются и становятся доступны каждый день. Если вы пропустите хотя бы один день, то вам придётся начинать всё сначала!')
        footer.text:SizeToContents()
        function footer.text:Paint() end
        
        footer:SizeToChildren(false, true)
    end

    self:startAnim()
end

function frame:SetupData(data)
    data.can_claim = data.to_claim == true and true or false
    self.data = data 
    self.content.list.day = data.day
    self.content.list.can_claim = data.can_claim
end

function frame:startAnim()
    local x, y = self:GetPos()
    self:SetPos(x, y*5)
    self:MoveTo(x, y, 0.3, 0, 1)
    local anim = self:NewAnimation(0.3, 0, 1, function() end)
    
    anim.Think = function(_, _, frac)
        self.alpha = frac
        self:SetAlpha(255*frac)
    end
end

function frame:CloseAnim()
    local x, y = self:GetPos()
    self:SetKeyboardInputEnabled(false)
    self:SetMouseInputEnabled(false)

    self:MoveTo(x, y*5, 0.3, 0, 1, function()
        self:Remove()
    end)
    -- self:Remove()
end

function frame:Paint(w, h)
    draw.RoundedBox(12, 0, 0, w, h, back_color)
end

vgui.Register('daily.frame', frame, 'EditablePanel')


------------------------------------------------------------------------------------------


local card = {}

function card:Init()
    self:SetSize(ww(214), hh(214))
    
    self.icon = self:Add('Panel')
    self.icon:SetSize(hh(214), hh(179))
    self.icon:SetPos(0, hh(14))

    self.icon.icon = Material('error')

    self.claim = self:Add('DButton')
    local claim = self.claim do 
        claim:SetText('Забрать')
        claim:SetTextColor(HexColor('2F2200'))
        claim:SetFont('donate.bold.16')
        claim:SetSize(ww(118), hh(46))
        claim:SetPos(ww(48), hh(81))
        claim:Hide()

        function claim:Paint(w, h)
            draw.RoundedBox(8, 0, 0, w, h, HexColor('EAC159'))
        end

        function claim.DoClick(_)
            self.claim:Hide()
            local parent = self:GetParent():GetParent():GetParent()
            parent.data.day = parent.data.day + 1
            parent.data.can_clime = false 
            self:GetParent().ignore_day = true 
            parent:SetupData(parent.data)

            net.Start('daily.take')
            net.SendToServer()

            self:GetParent():CloseAnim()
        end
    end

 

    function self.icon.Paint(_, w, h)
        local alpha = 1 
        if self.index < self:GetParent().day then 
            alpha = 0.15
        end

        surface.SetDrawColor(color_white:WithAlpha(alpha))
        surface.SetMaterial(_.icon or Material(',,'))
        surface.DrawTexturedRect(0, 0, w, h)
    end
end

function card:SetTable(tbl)
    self.tbl = tbl
    self.icon.icon = WebMaterial(tbl.icon, 'smooth')
end

function card:Paint(w, h)
    local tbl = self.tbl
    self.back = color_white:WithAlpha(0.01)
    draw.RoundedBox(12, 0, 0, w, h, self.back)
    local text_color = color_white
    local alpha = 1

    if self.index == self:GetParent().day and self:GetParent().can_claim == true and self:GetParent().ignore_day != true then 
        text_color = HexColor('EAC159')
        if !self.claim:IsVisible() then self.claim:Show() end 
        draw.RoundedBox(12, 0, 0, w, h, HexColor('EAC159'):WithAlpha(0.04))

    elseif self.index < self:GetParent().day then 
        alpha = 0.15
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(mats.claimed)
        surface.DrawTexturedRect(w/2-ww(26)/2, h/2-ww(18)/2, ww(26), ww(18))
    end

    draw.SimpleText('День '..self.index, 'donate.bold.17', ww(24), hh(24), text_color:WithAlpha(alpha))

    surface.SetFont('donate.bold.20')
    local x = surface.GetTextSize(tbl.name[1]..' '..tbl.name[2])
    x = w/2-x/2
    local x1 = draw.SimpleText(tbl.name[1], 'donate.bold.20', x, h-hh(24), color_white:WithAlpha(alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    x = x1 + x + ww(3)
    draw.SimpleText(tbl.name[2], 'donate.bold.20', x, h-hh(24), HexColor('97CF6A'):WithAlpha(alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
end

vgui.Register('daily.card', card, 'Panel')


if IsValid(_G.BONUS_FRAME) then 
    _G.BONUS_FRAME:Remove()

end

net.Start('daily.menu')
net.SendToServer()

net.Receive('daily.menu', function()
    _G.BONUS_FRAME = vgui.Create('daily.frame')
    _G.BONUS_FRAME:SetupData(net.ReadTable())
end)


