-- oink.industries
-- lua source: addons/gmodrpbot/lua/gmodrpbot/bonuses/vgui/cl_frame.lua
local function createFonts()
    surface.CreateFont( 'mb_title', { font = 'VK Sans Display', size = mb.scale( 26 ), weight = 800, extended = true, antialias = true } )
    surface.CreateFont( 'mb_title_sd', { font = 'VK Sans Display', size = mb.scale( 26 ), blursize = 3, weight = 800, extended = true, antialias = true } )

    surface.CreateFont( 'mb_bonus', { font = 'VK Sans Display', size = mb.scale( 22 ), weight = 800, extended = true, antialias = true } )
    surface.CreateFont( 'mb_bonus_sd', { font = 'VK Sans Display', size = mb.scale( 22 ), blursize = 3, weight = 800, extended = true, antialias = true } )

    surface.CreateFont( 'mb_help', { font = 'VK Sans Display', size = mb.scale( 20 ), weight = 400, extended = true, antialias = true } )
    surface.CreateFont( 'mb_help_sd', { font = 'VK Sans Display', size = mb.scale( 20 ), blursize = 3, weight = 400, extended = true, antialias = true } )

    surface.CreateFont( 'mb_reward', { font = 'VK Sans Display', size = mb.scale( 21 ), weight = 800, extended = true, antialias = true } )
    surface.CreateFont( 'mb_reward_sd', { font = 'VK Sans Display', size = mb.scale( 21 ), blursize = 3, weight = 800, extended = true, antialias = true } )
end

createFonts()
hook.Add( 'OnScreenSizeChanged', 'MB_FrameFonts', createFonts )

local FRAME_WIDTH
local FRAME_HEIGHT
local TOP_HEIGHT
local BONUS_HEIGHT
local CODE_SIZE
local MARGIN_ALL
local MARGIN_BONUS

local MAT_CLOSE = WebMaterial( 'gmodrpbot/close.png', 'smooth mips noclamp' )
local MAT_GO = WebMaterial( 'gmodrpbot/go.png', 'smooth mips noclamp' )
local MAT_BACK = WebMaterial( 'gmodrpbot/back.png', 'smooth mips noclamp' )
local MAT_COIN = WebMaterial( 'gmodrpbot/coin.png', 'smooth mips noclamp' )
local MAT_GRAD = Material( 'vgui/gradient-r' )

local COL_TITLE = Color( 249, 163, 22 )
local COL_MISC = Color( 168, 168, 168 )
local COL_BACKGROUND = Color( 0, 0, 0, 240 )
local COL_SHADOW = Color( 0, 0, 0, 190 )

local INFO_TEXT = {
    'Отсканируйте QR-код слева',
    'Откройте приложение и перейдите в профиль',
    'Выберите нужную соц. сеть и выполните условия',
    'Нажмите "Проверить" в боте, а затем в игре'
}

local INFO_SECRET = {
    'Отсканируйте QR-код слева',
    'Откройте приложение и перейдите в профиль',
    'Выполните условия всех соц. сетей',
    'Нажмите "Проверить"'
}

local WINDOW
net.Receive( 'MB_ValidateBonus', function()
    local social = net.ReadString()
    if not social then
        return
    end

    local bonuses = net.ReadTable()
    if not bonuses then
        return
    end

    if not IsValid( WINDOW ) then
        return
    end

    WINDOW:ValidateBonus( social )

    timer.Simple( 0.5, function()
        if not IsValid( WINDOW ) then
            return
        end

        WINDOW:SetBonuses( bonuses )
    end )
end )

local BONUS_LINKS = {
    {
        tag = 'telegram',
        title = 'Наш Telegram канал',
        text = 'Будь в курсе всех новостей',
        reward = mb.cfg.bonuses.telegram,
        color = Color( 28, 156, 221 ),
        image = WebMaterial( 'gmodrpbot/telegram.png', 'smooth mips noclamp' )
    },
    {
        tag = 'vkontakte',
        title = 'Наша группа ВКонтакте',
        text = 'Мемы, новости и тех. поддержка',
        reward = mb.cfg.bonuses.vkontakte,
        color = Color( 0, 119, 255 ),
        image = WebMaterial( 'gmodrpbot/vkontakte.png', 'smooth mips noclamp' )
    },
    {
        tag = 'discord',
        title = 'Наш Discord сервер',
        text = 'Отдыхай вместе с друзьями',
        reward = mb.cfg.bonuses.discord,
        color = Color( 88, 101, 242 ),
        image = WebMaterial( 'gmodrpbot/discord.png', 'smooth mips noclamp' )
    },
    {
        tag = 'secret',
        title = 'Секретный бонус',
        text = 'Достаточно подписаться на все соц. сети ;)',
        reward = mb.cfg.bonuses.secret,
        secret = true,
        color = Color( 255, 182, 46 )
    }
}

local PANEL = {}

function PANEL:Init()
    FRAME_WIDTH = mb.scale( 850 )
    FRAME_HEIGHT = mb.scale( 500 )
    TOP_HEIGHT = mb.scale( 80 )
    BONUS_HEIGHT = mb.scale( 90 )
    CODE_SIZE = mb.scale( 340 )
    MARGIN_ALL = mb.scale( 30 )
    MARGIN_BONUS = mb.scale( 10 )

    self:SetSize( FRAME_WIDTH, FRAME_HEIGHT )
    self:Center()
    self:MakePopup()

    self:SetAlpha( 0 )
    self:AlphaTo( 255, 0.2 )

    self.Bonuses = LocalPlayer():GetNetVar( 'mb_bonuses' )

    local top do
        top = vgui.Create( 'EditablePanel', self )
        top:Dock( TOP )
        top:SetTall( TOP_HEIGHT )

        self.PnlTop = top
    end

    local close do
        local size = mb.scale( 16 )

        close = vgui.Create( 'DButton', top )
        close:SetText( '' )
        close:SetSize( size, size )
        close:SetPos( FRAME_WIDTH - MARGIN_ALL - ( size / 2 ), ( top:GetTall() / 2 ) - ( size / 2 ) )

        close.Paint = function( s, w, h )
            surface.SetMaterial( MAT_CLOSE )
            surface.SetDrawColor( ColorAlpha( COL_MISC, s:IsHovered() and 150 or 255 ) )
            surface.DrawTexturedRect( 0, 0, w, h )
        end

        close.DoClick = function()
            self:Close()
        end

        self.BtnClose = close
    end

    local back do
        local size = mb.scale( 20 )

        back = vgui.Create( 'DButton', top )
        back:SetText( '' )
        back:SetSize( size, size )
        back:SetPos( MARGIN_ALL, ( top:GetTall() / 2 ) - ( size / 2 ) )
        back:SetVisible( false )

        back.Paint = function( s, w, h )
            surface.SetMaterial( MAT_BACK )
            surface.SetDrawColor( ColorAlpha( COL_MISC, s:IsHovered() and 150 or 255 ) )
            surface.DrawTexturedRect( 0, 0, w, h )
        end

        back.DoClick = function()
            self:CloseSocial()
        end

        self.BtnBack = back
    end

    local all do
        all = vgui.Create( 'EditablePanel', self )
        all:Dock( FILL )
        all:DockMargin( MARGIN_ALL, 0, MARGIN_ALL, MARGIN_BONUS )

        self.PnlAll = all
    end

    local certain do
        certain = vgui.Create( 'EditablePanel', self )
        certain:Dock( FILL )
        certain:DockMargin( MARGIN_ALL, 0, MARGIN_ALL, MARGIN_BONUS )
        certain:SetVisible( false )

        local link do
            link = vgui.Create( 'DButton', certain )
            link:SetText( '' )
            link:SetSize( CODE_SIZE, CODE_SIZE )
            link:SetPos( 0, 0 )
            link:SetEnabled( IGS.IsConfigured() and mb.theme().url ~= nil )
            link.Paint = function( _, w, h )
                if not mb.theme().code then
                    local text = mb.theme().url and 'Открыть Telegram-бота' or 'Соцсети ещё не подключены'
                    draw.SimpleText( text, 'mb_help', w / 2, h / 2, COL_MISC, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                end
            end

            link.DoClick = function()
                local url = mb.theme().url
                if not isstring( url ) or url == '' then return end
                surface.PlaySound( 'ui/buttonclick.wav' )
                gui.OpenURL( url )
            end
        end

        local check do
            local сh = MARGIN_ALL * 2
            local сw = FRAME_WIDTH - CODE_SIZE - ( MARGIN_ALL * 3 )
            local x = FRAME_WIDTH - ( MARGIN_ALL * 2 ) - сw
            local y = FRAME_HEIGHT - ( MARGIN_ALL * 5 ) - сh

            check = vgui.Create( 'DButton', certain )
            check:SetText( '' )
            check:SetEnabled( IGS.IsConfigured() and mb.theme().url ~= nil )
            check:SetSize( сw, сh )
            check:SetPos( x, y )

            check.Paint = function( s, w, h )
                draw.RoundedBox( 16, 0, 0, w, h, ColorAlpha( color_white, s:IsHovered() and 30 or 15 ) )

                draw.SimpleText( 'Проверить', 'mb_title_sd', w / 2, h / 2, COL_SHADOW, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
                draw.SimpleText( 'Проверить', 'mb_title', w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
            end

            check.DoClick = function()
                net.Start( 'MB_CheckBonus' )
                    net.WriteString( certain.Social )
                net.SendToServer()
            end
        end

        certain.Paint = function( _, _, h )
            local code = mb.theme().code
            local size = mb.scale( 340 )
            if code then
                surface.SetMaterial( code )
                surface.SetDrawColor( color_white )
                surface.DrawTexturedRect( ( CODE_SIZE / 2 ) - ( size / 2 ), ( h / 2 ) - ( size / 2 ) - MARGIN_ALL, size, size )
            end

            draw.SimpleText( 'Как получить бонус', 'mb_title_sd', CODE_SIZE + MARGIN_ALL, MARGIN_BONUS, COL_SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
            draw.SimpleText( 'Как получить бонус', 'mb_title', CODE_SIZE + MARGIN_ALL, MARGIN_BONUS, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )

            for i, text in ipairs( certain.Secret and INFO_SECRET or INFO_TEXT ) do
                local formatted = string.format( '%s. %s', i, text )
                local y = MARGIN_ALL * ( 1 + ( i + 1 ) ) + 8

                draw.SimpleText( formatted, 'mb_help_sd', CODE_SIZE + MARGIN_ALL, y, COL_SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
                draw.SimpleText( formatted, 'mb_help', CODE_SIZE + MARGIN_ALL, y, COL_MISC, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP )
            end
        end

        self.PnlCertain = certain
    end

    WINDOW = self
end

function PANEL:Close()
    self:SetKeyboardInputEnabled( false )
    self:SetMouseInputEnabled( false )

    self:AlphaTo( 0, 0.2, 0, function()
        self:Remove()
    end )
end

function PANEL:ValidateBonus( social )
    local btn = self.Socials[social].btn
    if IsValid( btn ) then
        btn:Remove()
        self.Socials[social].btn = nil
    end

    self:CloseSocial()
end

function PANEL:IsRewarded( social )
    local valid = self.Bonuses
    if not valid then
        return false
    end

    valid = valid[social]
    if not valid then
        return false
    end

    valid = valid.taken
    if istable( valid ) then
        return tobool( valid[mb.server()] )
    end

    return valid
end

function PANEL:CloseSocial()
    local all = self.PnlAll
    local certain = self.PnlCertain
    local back = self.BtnBack

    certain:AlphaTo( 0, 0.2, 0, function()
        if ( not IsValid( all ) ) or ( not IsValid( certain ) ) then
            return
        end

        certain:SetVisible( false )
        back:SetVisible( false )
        all:SetVisible( true )
        all:AlphaTo( 255, 0.2, 0 )
    end )
end

function PANEL:OpenSocial( tag, secret )
    local all = self.PnlAll
    local certain = self.PnlCertain
    local back = self.BtnBack

    certain.Social = tag
    certain.Secret = secret

    all:AlphaTo( 0, 0.2, 0, function()
        if ( not IsValid( all ) ) or ( not IsValid( certain ) ) then
            return
        end

        all:SetVisible( false )
        back:SetVisible( true )
        certain:SetVisible( true )
        certain:AlphaTo( 255, 0.2, 0 )
    end )
end

function PANEL:SetBonuses( tbl )
    self.Bonuses = tbl
end

function PANEL:Fill()
    local body = self.PnlAll
    local bwidth = MARGIN_ALL * 1.25
    local csize = mb.scale( 16 )

    self.Socials = {}

    for _, info in ipairs( BONUS_LINKS ) do
        local pan = vgui.Create( 'EditablePanel', body )
        pan:SetTall( BONUS_HEIGHT )
        pan:Dock( TOP )
        pan:DockMargin( 0, 0, 0, MARGIN_BONUS )

        surface.SetFont( 'mb_reward' )
        local reward = IGS.IsConfigured() and string.format( '%s руб', info.reward ) or 'Ещё не подключено'
        local rwidth = surface.GetTextSize( reward )

        self.Socials[info.tag] = {
            pan = pan
        }

        pan.Paint = function( s, w, h )
            if not s.PolyMask then
                s.PolyMask = mb.precache( 0, 0, w, h, 16, 16 )
            end

            mb.mask(
                function()
                    surface.SetDrawColor( color_white )
                    surface.DrawPoly( s.PolyMask )
                end,
                function()
                    draw.RoundedBox( 16, 0, 0, w, h, ColorAlpha( color_white, 2 ) )

                    surface.SetDrawColor( ColorAlpha( info.color, 25 ) )
                    surface.SetMaterial( MAT_GRAD )
                    surface.DrawTexturedRect( 0, 0, w, h )

                    local img = info.image
                    if img then
                        local iw, ih = mb.scale( 256 ), mb.scale( 128 )
                        local x = ( w / 2 ) - ( iw / 2 )
                        local y = ( h / 2 ) - ( ih / 2 )

                        surface.SetDrawColor( color_white )
                        surface.SetMaterial( img )
                        surface.DrawTexturedRect( x, y, iw, ih )
                    end

                    draw.SimpleText( info.title, 'mb_bonus_sd', MARGIN_ALL, ( h / 2 ) - ( MARGIN_BONUS * 1.5 ), COL_SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                    draw.SimpleText( info.title, 'mb_bonus', MARGIN_ALL, ( h / 2 ) - ( MARGIN_BONUS * 1.5 ), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                    draw.SimpleText( info.text, 'mb_help_sd', MARGIN_ALL, ( h / 2 ) + ( MARGIN_BONUS * 1.5 ), COL_SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
                    draw.SimpleText( info.text, 'mb_help', MARGIN_ALL, ( h / 2 ) + ( MARGIN_BONUS * 1.5 ), COL_MISC, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

                    if not self:IsRewarded( info.tag ) then
                        surface.SetDrawColor( color_white )
                        surface.SetMaterial( MAT_COIN )
                        surface.DrawTexturedRect( w - ( MARGIN_ALL * 1.5 ) - bwidth - rwidth - ( csize * 1.5 ), ( h / 2 ) - ( csize / 2 ), csize, csize )

                        draw.SimpleText( reward, 'mb_reward_sd', w - ( MARGIN_ALL * 1.5 ) - bwidth, h / 2, COL_SHADOW, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                        draw.SimpleText( reward, 'mb_reward', w - ( MARGIN_ALL * 1.5 ) - bwidth, h / 2, COL_TITLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    else
                        draw.SimpleText( 'Выполнено', 'mb_bonus_sd', w - ( MARGIN_ALL * 1.5 ), h / 2, COL_SHADOW, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                        draw.SimpleText( 'Выполнено', 'mb_bonus', w - ( MARGIN_ALL * 1.5 ), h / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
                    end
                end
            )
        end

        if self:IsRewarded( info.tag ) then
            continue
        end

        local btn do
            btn = vgui.Create( 'DButton', pan )
            btn:SetText( '' )
            btn:SetEnabled( IGS.IsConfigured() and mb.theme().url ~= nil )
            btn:SetWide( bwidth )
            btn:Dock( RIGHT )
            btn:DockMargin( MARGIN_BONUS, MARGIN_BONUS, MARGIN_BONUS, MARGIN_BONUS )

            local size = mb.scale( 16 )
            btn.Paint = function( s, w, h )
                draw.RoundedBox( 16, 0, 0, w, h, ColorAlpha( color_white, s:IsHovered() and 30 or 15 ) )

                surface.SetMaterial( MAT_GO )
                surface.SetDrawColor( color_white )
                surface.DrawTexturedRect( ( w / 2 ) - ( size / 2 ), ( h / 2 ) - ( size / 2 ), size, size )
            end

            btn.DoClick = function()
                self:OpenSocial( info.tag, info.secret or false )
            end
        end

        self.Socials[info.tag].btn = btn
    end
end

function PANEL:Paint( w, h )
    if not self.PolyMask then
        self.PolyMask = mb.precache( 0, 0, w, h, 16, 16 )
    end

    mb.mask(
        function()
            surface.SetDrawColor( color_white )
            surface.DrawPoly( self.PolyMask )
        end,
        function()
            mb.blur( self, 3 )
            draw.RoundedBox( 16, 0, 0, w, h, COL_BACKGROUND )

            local y = self.PnlTop:GetTall() / 2

            local certain = self.PnlCertain
            if IsValid( certain ) and certain:IsVisible() then
                return
            end

            local title = IGS.IsConfigured() and 'Бонусы ' or 'Соцбонусы ещё не подключены'
            local tw = draw.SimpleText( title, 'mb_title_sd', MARGIN_ALL, y, COL_SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            draw.SimpleText( title, 'mb_title', MARGIN_ALL, y, COL_TITLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )

            if not IGS.IsConfigured() then return end
            draw.SimpleText( 'за подписку', 'mb_title_sd', MARGIN_ALL + tw, y, COL_SHADOW, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            draw.SimpleText( 'за подписку', 'mb_title', MARGIN_ALL + tw, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        end
    )
end

vgui.Register( 'MB_Frame', PANEL, 'EditablePanel' )
