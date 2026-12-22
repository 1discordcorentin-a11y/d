-- oink.industries
-- lua source: addons/gmodrprec/lua/gmodrprec/vgui/cl_frame.lua
local COLOR_GRAD = Color( 255, 190, 65, 35 )

local COLOR_SHADOW = Color( 0, 0, 0, 75 )
local COLOR_RED = Color( 255, 0, 0 )
local COLOR_GRAY = Color( 129, 129, 129, 150 )
local COLOR_HIGHLIGHT = Color( 216, 216, 216, 150 )

local COLOR_BUTTON_BASE = Color( 151, 207, 106 )
local COLOR_BUTTON_HOVER = Color( 124, 170, 86 )
local COLOR_BUTTON_DOWN = Color( 93, 128, 65 )

local PANEL = {}

AccessorFunc( PANEL, 'm_bDiscount', 'Discount', FORCE_BOOL )

function PANEL:Init()
    self:SetSize( ScrW(), ScrH() )
    self:Center()
    self:MakePopup()
    self:SetAlpha( 0 )
    self:AlphaTo( 255, 0.2 )
    self.StartTime = SysTime()

    local scroll do
        scroll = self:Add( 'DScrollPanel' )
        scroll:Dock( FILL )

        self.PnlScroll = scroll
    end

    local vbar do
        vbar = scroll:GetVBar()
        vbar:SetWide( 0 )

        vbar.Paint = function() end
        vbar.btnUp.Paint = function() end
        vbar.btnDown.Paint = function() end
        vbar.btnGrip.Paint = function() end
    end
end

function PANEL:DrawText( text, font, x, y, col, alignx, aligny )
    draw.SimpleText( text, font .. '_s', x - 1, y - 1, COLOR_SHADOW, alignx, aligny )
    draw.SimpleText( text, font .. '_s', x, y, COLOR_SHADOW, alignx, aligny )
    draw.SimpleText( text, font .. '_s', x + 1, y + 1, COLOR_SHADOW, alignx, aligny )

    local tw, th = draw.SimpleText( text, font, x, y, col, alignx, aligny )
    return tw, th
end

function PANEL:MakeBlocks()
    local scroll = self.PnlScroll

    local lt do
        local iw, im = mr.scale( 178 ), mr.scale( 25 )
        local bw, bh = mr.scale( 546 ), mr.scale( 228 )
        local bx, by = mr.scale( 96 ), mr.scale( 145 )

        lt = vgui.Create( 'EditablePanel', scroll )
        lt:SetSize( bw, bh )
        lt:SetPos( bx, by )

        lt.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.lt.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.lt.icon )
            surface.DrawTexturedRect( im, ( h / 2 ) - ( iw / 2 ) + ( im / 2 ), iw, iw )

            local tx = iw + ( im * 2 )
            local ty = mr.scale( 80 )

            local _, th = self:DrawText( 'до +30% бонус', 'mr_text_36', tx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
            ty = ty + th

            self:DrawText( 'к пополнению', 'mr_text_36', tx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end
    end

    local lc do
        local bw, bh = mr.scale( 546 ), mr.scale( 256 )
        local bx, by = mr.scale( 96 ), mr.scale( 393 )

        lc = vgui.Create( 'EditablePanel', scroll )
        lc:SetSize( bw, bh )
        lc:SetPos( bx, by )

        lc.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.lc.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            local tx = w / 2
            local ty = mr.scale( 75 )

            local _, th = self:DrawText( '+20% к шансу на', 'mr_text_45', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 20 )
            self:DrawText( 'успех крафта', 'mr_text_45', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
        end
    end

    local lb do
        local iw, ih, im = mr.scale( 188 ), mr.scale( 180 ), mr.scale( 25 )
        local bw, bh = mr.scale( 546 ), mr.scale( 228 )
        local bx, by = mr.scale( 96 ), mr.scale( 669 )

        lb = vgui.Create( 'EditablePanel', scroll )
        lb:SetSize( bw, bh )
        lb:SetPos( bx, by )

        lb.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.lb.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.lb.icon )
            surface.DrawTexturedRect( im, ( h / 2 ) - ( ih / 2 ) + ( im / 2 ), iw, ih )

            local tx = iw + ( im * 2 )
            local ty = mr.scale( 60 )

            local _, th = self:DrawText( 'Скидка -15%', 'mr_text_36', tx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 20 )
            _, th = self:DrawText( 'За каждое создание', 'mr_text_25', tx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 10 )
            self:DrawText( 'предмета в крафте', 'mr_text_25', tx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end
    end

    local ct do
        local iw, ih = mr.scale( 520 ), mr.scale( 347 )
        local bw, bh = mr.scale( 596 ), mr.scale( 504 )
        local bx, by = mr.scale( 662 ), mr.scale( 145 )

        ct = vgui.Create( 'EditablePanel', scroll )
        ct:SetSize( bw, bh )
        ct:SetPos( bx, by )

        ct.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.ct.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.ct.icon )
            surface.DrawTexturedRect( ( w / 2 ) - ( iw / 2 ), 0, iw, ih )

            local tx = w / 2
            local ty = ih - mr.scale( 50 )

            local _, th = self:DrawText( '2400 RUB в день', 'mr_text_45', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 20 )
            _, th = self:DrawText( 'Получай 50 рублей за каждые 30 минут,', 'mr_text_25', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 10 )
            self:DrawText( 'проведённый на сервере', 'mr_text_25', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
        end
    end

    local cb do
        local mx, my = mr.scale( 210 ), mr.scale( 60 )
        local bw, bh = mr.scale( 596 ), mr.scale( 228 )
        local bx, by = mr.scale( 662 ), mr.scale( 669 )

        cb = vgui.Create( 'EditablePanel', scroll )
        cb:SetSize( bw, bh )
        cb:SetPos( bx, by )

        cb.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.cb.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            local ty = my
            local _, th = self:DrawText( 'В 2 раза быстрее', 'mr_text_36', mx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 20 )
            _, th = self:DrawText( 'Время наказания в тюрьме и', 'mr_text_25', mx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 10 )
            self:DrawText( 'в бане проходит на 50% быстрее', 'mr_text_25', mx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end
    end

    local rtl do
        local bw, bh = mr.scale( 263 ), mr.scale( 256 )
        local bx, by = mr.scale( 1278 ), mr.scale( 145 )

        rtl = vgui.Create( 'EditablePanel', scroll )
        rtl:SetSize( bw, bh )
        rtl:SetPos( bx, by )

        rtl.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.rtl.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            local tx = w / 2
            local ty = mr.scale( 70 )

            local _, th = self:DrawText(  'Радужный', 'mr_text_36', tx, ty, HSVToColor(  ( CurTime() * 50 ) % 360, 1, 1 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 20 )
            _, th = self:DrawText( 'Никнейм в чате и', 'mr_text_25', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 10 )
            self:DrawText( 'таблице игроков', 'mr_text_25', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
        end
    end

    local rtr do
        local bw, bh = mr.scale( 263 ), mr.scale( 256 )
        local bx, by = mr.scale( 1561 ), mr.scale( 145 )

        rtr = vgui.Create( 'EditablePanel', scroll )
        rtr:SetSize( bw, bh )
        rtr:SetPos( bx, by )

        rtr.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.rtr.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            local tx = w / 2
            local ty = mr.scale( 50 )

            local _, th = self:DrawText( '0%', 'mr_text_75', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 20 )
            _, th = self:DrawText( 'Больше никакой', 'mr_text_25', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 10 )
            self:DrawText( 'комиссии', 'mr_text_25', tx, ty, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP )
        end
    end

    local rc do
        local is = mr.scale( 228 )
        local bw, bh = mr.scale( 546 ), mr.scale( 228 )
        local bx, by = mr.scale( 1278 ), mr.scale( 421 )

        rc = vgui.Create( 'EditablePanel', scroll )
        rc:SetSize( bw, bh )
        rc:SetPos( bx, by )

        rc.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.rc.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.rc.icon )
            surface.DrawTexturedRect( 0, 0, is, is )

            local ty = mr.scale( 60 )
            local _, th = self:DrawText( 'Два кейса', 'mr_text_36', is, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 20 )
            _, th = self:DrawText( '+1 открытие ежедневного', 'mr_text_25', is, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            ty = ty + th + mr.scale( 10 )
            self:DrawText( 'кейса в день', 'mr_text_25', is, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end
    end

    local rb do
        local iw, ih, im = mr.scale( 100 ), mr.scale( 100 ), mr.scale( 70 )
        local bw, bh = mr.scale( 546 ), mr.scale( 228 )
        local bx, by = mr.scale( 1278 ), mr.scale( 669 )

        rb = vgui.Create( 'EditablePanel', scroll )
        rb:SetSize( bw, bh )
        rb:SetPos( bx, by )

        rb.Paint = function( _, w, h )
            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.rb.bg )
            surface.DrawTexturedRect( 0, 0, w, h )

            surface.SetDrawColor( color_white )
            surface.SetMaterial( mr.cfg.mat.rb.icon )
            surface.DrawTexturedRect( im, ( h / 2 ) - ( ih / 2 ), iw, ih )

            local tm = iw + im + ( im / 2 )
            local ty = mr.scale( 60 )
            local _, th = self:DrawText( 'Приоритет в', 'mr_text_45', tm, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            ty = ty + th
            self:DrawText( 'разборе жалоб', 'mr_text_45', tm, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
        end
    end

    local btn do
        local bw, bh = mr.scale( 1728 ), mr.scale( 103 )
        local bx, by = mr.scale( 96 ), mr.scale( 917 )

        btn = vgui.Create( 'DButton', scroll )
        btn:SetText( '' )
        btn:SetSize( bw, bh )
        btn:SetPos( bx, by )

        btn.Paint = function( s, w, h )
            local col = COLOR_BUTTON_BASE
            if s:IsDown() then
                col = COLOR_BUTTON_DOWN
            elseif s:IsHovered() then
                col = COLOR_BUTTON_HOVER
            end

            if not s.PolyMask then
                s.PolyMask = mr.precache( 0, 0, w, h, 24, 24 )
            end

            mr.mask(
                function()
                    surface.SetDrawColor( color_white )
                    surface.DrawPoly( s.PolyMask )
                end,
                function()
                    draw.RoundedBox( 24, 0, 0, w, h, col )

                    local time = SysTime() * 150 % w
                    surface.SetDrawColor( ColorAlpha( color_white, 200 ) )
                    surface.SetMaterial( mr.cfg.mat.btn.bg )
                    surface.DrawTexturedRect( -time, 0, w, h )
                    surface.DrawTexturedRect( -time + w, 0, w, h )

                    if self:GetDiscount() then
                        surface.SetFont( 'mr_text_28' )
                        local text = 'Подключить за 1 ₽'
                        local tw = surface.GetTextSize( text )
                        self:DrawText( text, 'mr_text_28', ( w / 2 ) - ( tw / 4 ), h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

                        local price = mr.cfg.price .. ' ₽'
                        local pw = surface.GetTextSize( price )
                        self:DrawText( price, 'mr_text_28', ( w / 2 ) + ( tw / 2 ), h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )

                        surface.SetDrawColor( COLOR_RED )
                        surface.DrawRect( ( w / 2 ) + ( tw / 2 ) - ( pw / 2 ), h / 2, pw, 3 )
                    else
                        local text = string.format( 'Подключить за %s ₽', mr.cfg.price )
                        self:DrawText( text, 'mr_text_28', w / 2 , h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                    end
                end
            )
        end

        btn.DoClick = function()
            if IsValid( mr.popup ) then
                return
            end

            local popup = vgui.Create( 'MR_Popup' )
            popup:SetDiscount( self:GetDiscount() )

            mr.popup = popup
        end
    end
end

function PANEL:Close()
    self:AlphaTo( 0, 0.2, 0, function()
        self:Remove()
    end )
end

function PANEL:Paint( w, h )
    surface.SetDrawColor( ColorAlpha( color_black, 255 * 0.7 ) )
    surface.DrawRect( 0, 0, w, h )

    surface.SetDrawColor( COLOR_GRAD )
    surface.SetMaterial( mr.cfg.mat.grad )
    surface.DrawTexturedRect( 0, 0, w, h )

    Derma_DrawBackgroundBlur( self, self.StartTime )

    local theme = mr.cfg.themes[mr.cfg.theme]

    local tx = mr.scale( 156 )
    local ty = mr.scale( 72 )
    local tw = self:DrawText( theme.text, 'mr_text_45', tx, ty, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    self:DrawText( 'Plus', 'mr_text_45', tx + tw, ty, theme.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

    tx = w - ( tx * 3 )
    local text = 'Нажмите ESC чтобы закрыть'
    local parts = string.Explode('ESC', text)

    tw = self:DrawText( parts[1], 'mr_text_25', tx, ty, COLOR_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    tw = tw + self:DrawText( 'ESC', 'mr_text_25', tx + tw, ty, COLOR_HIGHLIGHT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
    self:DrawText( parts[2], 'mr_text_25', tx + tw, ty, COLOR_GRAY, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
end


vgui.Register( 'MR_Frame', PANEL, 'EditablePanel' )


