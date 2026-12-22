-- oink.industries
-- lua source: addons/gmodrprec/lua/gmodrprec/vgui/cl_popup.lua
local COLOR_BACKGROUND = Color( 112, 137, 218 )
local COLOR_DARK = Color( 0, 0, 0, 85 )
local COLOR_SHADOW = Color( 0, 0, 0, 75 )

local COLOR_BUTTON_BASE = Color( 151, 207, 106 )
local COLOR_BUTTON_HOVER = Color( 124, 170, 86 )
local COLOR_BUTTON_DOWN = Color( 93, 128, 65 )

local PANEL = {}

AccessorFunc( PANEL, 'm_bDiscount', 'Discount', FORCE_BOOL )

function PANEL:Init()
    local configured = GetGlobalBool('gmodrp_subscription_configured', false)
    local termsUrl = GetGlobalString('gmodrp_subscription_terms_url', '')
    local requisitesUrl = GetGlobalString('gmodrp_subscription_requisites_url', '')
    self:SetSize( ScrW(), ScrH() )
    self:Center()
    self:MakePopup()
    self:SetAlpha( 0 )
    self:AlphaTo( 255, 0.2 )

    local bw, bh = mr.scale( 750 ), mr.scale( 460 )
    local tm = mr.scale( 64 )
    local cs = mr.scale( 32 )

    local pw = mr.scale( 1654 )
    local ph = mr.scale( 1169 )

    local body do
        body = vgui.Create( 'EditablePanel', self )
        body:SetSize( bw, bh )
        body:Center()

        body.Paint = function( s, w, h )
            if not s.PolyMask then
                s.PolyMask = mr.precache( 0, 0, w, h, 24, 24 )
            end

            mr.mask(
                function()
                    surface.SetDrawColor( color_white )
                    surface.DrawPoly( s.PolyMask )
                end,
                function()
                    draw.RoundedBox( 24, 0, 0, w, h, COLOR_BACKGROUND )
                    draw.RoundedBoxEx( 24, 0, 0, w, tm, COLOR_DARK, true, true, false, false )

                    surface.SetDrawColor( ColorAlpha( color_white, 20 ) )
                    surface.SetMaterial( mr.cfg.mat.popup.bg )
                    surface.DrawTexturedRect( ( w / 2 ) - ( pw / 2 ), ( h / 2 ) - ( ph / 2 ), pw, ph )

                    local title = self:GetDiscount() and 'Оформление пробного периода %sPlus' or 'Оформление %sPlus'
                    self:DrawText( string.format( title, mr.cfg.themes[mr.cfg.theme].text ), 'mr_text_28', tm / 2, tm / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                    self:DrawText( 'Я согласен с условиями пользовательского соглашения', 'mr_text_25', tm + ( cs * 1.5 ), ( tm * 3 ) + ( cs * 1.5 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                    self:DrawText( 'Я согласен с условиями реккурентных платежей', 'mr_text_25', tm + ( cs * 1.5 ), ( tm * 3 ) + ( cs * 3 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                    surface.SetFont( 'mr_text_25' )
                    local start = 'Я согласен с условиями '
                    local sw, sh = surface.GetTextSize( start )

                    local t1 = 'пользовательского соглашения'
                    local t2 = 'реккурентных платежей'

                    local tw1 = surface.GetTextSize( t1 )
                    local tw2 = surface.GetTextSize( t2 )

                    surface.SetDrawColor( color_white )
                    surface.DrawLine( tm + ( cs * 1.5 ) + sw, ( tm * 3 ) + ( cs * 1.5 ) + ( sh / 2 ), tm + ( cs * 1.5 ) + sw + tw1, ( tm * 3 ) + ( cs * 1.5 ) + ( sh / 2 ) )
                    surface.DrawLine( tm + ( cs * 1.5 ) + sw, ( tm * 3 ) + ( cs * 3 ) + ( sh / 2 ), tm + ( cs * 1.5 ) + sw + tw2, ( tm * 3 ) + ( cs * 3 ) + ( sh / 2 ) )
                end
            )
        end

        self.PnlBody = body
    end

    local email do
        email = vgui.Create( 'DTextEntry', body )
        email:SetFont( 'mr_text_28' )
        email:SetTextColor( color_white )
        email:SetCursorColor( color_white )
        email:SetPlaceholderColor( ColorAlpha( color_white, 120 ) )
        email:SetDrawBorder( false )
        email:SetPaintBackground( false )
        email:SetDrawLanguageID( false )
        email:SetTabbingDisabled( true )
        email:SetPlaceholderText( 'Адрес вашей электронной почты' )
        email:SetSize( bw - ( tm * 2 ), tm )
        email:SetPos( tm, tm * 2 )
        email:SetTextInset( 50, 0 )
        email:ApplySchemeSettings()

        local saved = cookie.GetString( 'tinkoff_email' )
        if saved ~= nil then
            email:SetText( saved )
        end

        email.Paint = function( s, w, h )
            draw.RoundedBox( 24, 0, 0, w, h, COLOR_DARK )
            derma.SkinHook( 'Paint', 'TextEntry', s, w, h )
        end
    end

    local terms do
        terms = vgui.Create( 'DButton', body )
        terms:SetText( '' )
        terms:SetSize( cs, cs )
        terms:SetPos( tm, ( tm * 3 ) + cs )

        terms.Paint = function( s, w, h )
            draw.RoundedBox( 12, 0, 0, w, h, s:IsHovered() and COLOR_SHADOW or COLOR_DARK )

            if s.Checked then
                self:DrawText(  '✓', 'mr_text_28', w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
        end

        terms.DoClick = function( s )
            s.Checked = not s.Checked
        end
    end

    local termsLink do
        local width = ( bw - tm ) / 2

        termsLink = vgui.Create( 'DButton', body )
        termsLink:SetText( '' )
        termsLink:SetSize( width, cs )
        termsLink:SetPos( bw - width - tm, ( tm * 3 ) + cs )

        termsLink.Paint = nil
        termsLink:SetEnabled(termsUrl ~= '')
        termsLink:SetTooltip(termsUrl ~= '' and termsUrl or 'Условия скоро')
        termsLink.DoClick = function()
            if termsUrl ~= '' then gui.OpenURL(termsUrl) end
        end
    end

    local recs do
        recs = vgui.Create( 'DButton', body )
        recs:SetText( '' )
        recs:SetSize( cs, cs )
        recs:SetPos( tm, ( tm * 3 ) + ( cs * 2.5 ) )

        recs.Paint = function( s, w, h )
            draw.RoundedBox( 12, 0, 0, w, h, s:IsHovered() and COLOR_SHADOW or COLOR_DARK )

            if s.Checked then
                self:DrawText(  '✓', 'mr_text_28', w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end
        end

        recs.DoClick = function( s )
            s.Checked = not s.Checked
        end
    end

    local recsLink do
        local width = ( bw - tm ) / 2

        recsLink = vgui.Create( 'DButton', body )
        recsLink:SetText( '' )
        recsLink:SetSize( width, cs )
        recsLink:SetPos( bw - width - tm, ( tm * 3 ) + ( cs * 2.5 ) )

        recsLink.Paint = nil
        recsLink:SetEnabled(requisitesUrl ~= '')
        recsLink:SetTooltip(requisitesUrl ~= '' and requisitesUrl or 'Условия скоро')
        recsLink.DoClick = function()
            if requisitesUrl ~= '' then gui.OpenURL(requisitesUrl) end
        end
    end

    local pay do
        pay = vgui.Create( 'DButton', body )
        pay:SetText( '' )
        pay:SetSize( bw - ( tm * 2 ), tm )
        pay:SetPos( tm, ( tm * 3 ) + ( cs * 2.5 ) + tm )
        pay:SetEnabled(configured)

        pay.Paint = function( s, w, h )
            local col = COLOR_BUTTON_BASE
            if s:IsDown() then
                col = COLOR_BUTTON_DOWN
            elseif s:IsHovered() then
                col = COLOR_BUTTON_HOVER
            end

            draw.RoundedBox( 24, 0, 0, w, h, col )
            self:DrawText( configured and string.format( 'Подключить за %s ₽', self:GetDiscount() and 1 or mr.cfg.price ) or 'Подписка ещё не подключена', 'mr_text_25', w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end

        pay.DoClick = function()
            if not configured then return end
            local emailText = string.Trim( email:GetText() )
            if not string.find(emailText, '@') then return end
            if not terms.Checked then return end
            if not recs.Checked then return end

            net.Start("PlayerRequestPayment")
                net.WriteString(emailText)
            net.SendToServer()

            cookie.Set("tinkoff_email", emailText)
        end

        self.BtnPay = pay
    end
end

net.Receive("PlayerReceivePaymentLink", function()
    local url = net.ReadString()
    if url and url ~= "" then
        gui.OpenURL(url)
    else
        chat.AddText(Color(255,0,0), "Ошибка при получении ссылки на оплату, повторите попытку позже.")
    end
end)

function PANEL:OnMousePressed( key )
    if key ~= MOUSE_LEFT then
        return
    end

    local body = self.PnlBody
    if not IsValid( body ) then
        return
    end

    local mx, my = gui.MousePos()
    local bx, by = body:GetPos()
    local bw, bh = body:GetSize()

    if ( mx < bx ) or ( mx > ( bx + bw ) ) or ( my < by ) or ( my > ( by + bh ) ) then
        self:Close()
    end
end

function PANEL:DrawText( text, font, x, y, col, alignx, aligny )
    draw.SimpleText( text, font .. '_s', x - 1, y - 1, COLOR_SHADOW, alignx, aligny )
    draw.SimpleText( text, font .. '_s', x, y, COLOR_SHADOW, alignx, aligny )
    draw.SimpleText( text, font .. '_s', x + 1, y + 1, COLOR_SHADOW, alignx, aligny )

    local tw, th = draw.SimpleText( text, font, x, y, col, alignx, aligny )
    return tw, th
end

function PANEL:Close()
    self:AlphaTo( 0, 0.2, 0, function()
        self:Remove()
    end )
end

function PANEL:Paint( w, h )
    Derma_DrawBackgroundBlur( self, self.StartTime )
end

function PANEL:PaintOver()
    local pay = self.BtnPay
    if not IsValid( pay ) then
        return
    end

    if not pay:IsEnabled() or not pay:IsHovered() then
        return
    end

    local x, y = input.GetCursorPos()
    y = y - mr.scale( 16 )

    surface.SetFont( 'mr_text_25' )
    local text = 'Первый день за 1 рубль, далее 99 р каждые 7 дней'
    local w, h = surface.GetTextSize( text )
    w = w + mr.scale( 16 )
    h = h + mr.scale( 8 )

    draw.RoundedBox( 24, x - ( w / 2 ), y - ( h / 2 ), w, h, ColorAlpha( color_black, 175 ) )
    self:DrawText( text, 'mr_text_25', x, y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

vgui.Register( 'MR_Popup', PANEL, 'EditablePanel' )

