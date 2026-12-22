-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/scoreboard/scoreboard_cl.lua
if vg and vg.addons.scoreboard then return end

if SERVER then return end

local blur = Material("pp/blurscreen")

local function DrawBlur( p, a, d )


    local x, y = p:LocalToScreen(0, 0)

    surface.SetDrawColor( 255, 255, 255 )

    surface.SetMaterial( blur )

    for i = 1, d do


        blur:SetFloat( "$blur", (i / d ) * ( a ) )

        blur:Recompute()

        render.UpdateScreenEffectTexture()

        surface.DrawTexturedRect( x * -1, y * -1, ScrW(), ScrH() )


    end


end

local function OpenProfilePage( id )
    gui.OpenURL('http://steamcommunity.com/profiles/' .. (id))
end

local function CleanUTF8(text)
    if not text or text == "" then return "" end
    
    local result = {}
    local i = 1
    local len = #text
    
    while i <= len do
        local byte = string.byte(text, i)
        
        if byte < 128 then
            table.insert(result, string.char(byte))
            i = i + 1
        elseif byte >= 194 and byte <= 223 then
            if i + 1 <= len then
                local byte2 = string.byte(text, i + 1)
                if byte2 >= 128 and byte2 <= 191 then
                    table.insert(result, string.sub(text, i, i + 1))
                    i = i + 2
                else
                    i = i + 1
                end
            else
                i = i + 1
            end
        elseif byte >= 224 and byte <= 239 then
            if i + 2 <= len then
                local byte2 = string.byte(text, i + 1)
                local byte3 = string.byte(text, i + 2)
                if byte2 >= 128 and byte2 <= 191 and byte3 >= 128 and byte3 <= 191 then
                    table.insert(result, string.sub(text, i, i + 2))
                    i = i + 3
                else
                    i = i + 1
                end
            else
                i = i + 1
            end
        elseif byte >= 240 and byte <= 244 then
            if i + 3 <= len then
                local byte2 = string.byte(text, i + 1)
                local byte3 = string.byte(text, i + 2)
                local byte4 = string.byte(text, i + 3)
                if byte2 >= 128 and byte2 <= 191 and byte3 >= 128 and byte3 <= 191 and byte4 >= 128 and byte4 <= 191 then
                    table.insert(result, string.sub(text, i, i + 3))
                    i = i + 4
                else
                    i = i + 1
                end
            else
                i = i + 1
            end
        else
            i = i + 1
        end
    end
    
    return table.concat(result)
end



local function drawRainbowText( text, font, x, y )
    surface.SetFont( font )
    surface.SetTextPos( x, y )

    local len = string.utf8len( CleanUTF8(text) )
    for i = 1, len do
        surface.SetTextColor( HSVToColor( ((CurTime() + i) * 40) % 360, 1, 1) )
        surface.DrawText( string.utf8sub( CleanUTF8(text), i, i ) )
    end
end

local function drawMagicText( text, font, x, y )
    surface.SetFont( font )
    surface.SetTextPos( x, y )

    local len = string.utf8len( CleanUTF8(text) )
    for i = 1, len do
        surface.SetTextColor( HSVToColor( 185, math.abs( math.sin( RealTime() * 6 ) ), 1), 1, 1)
        surface.DrawText( string.utf8sub( CleanUTF8(text), i, i ) )
    end
end

    local ScoreboardMenuInit = {}

    function ScoreboardMenuInit:Init()
        self.avatarImage = ui.Create('AvatarImage', self)
        self.avatarImage:SetPaintedManually(true)
        self.Button = ui.Create('DButton', self)
        self.Button:SetText('')

        self.Button.DoClick = function()
            self:DoClick()
        end

        self.Button.OnCursorEntered = function()
            self.Hovered = true
        end

        self.Button.OnCursorExited = function()
            self.Hovered = false
        end

        self.Button.PaintOver = function(d, e, f)
            derma.SkinHook('Paint', 'AvatarImage', self, e, f)
        end

        self.Button.Paint = function() end
        self:PerformLayout()
    end

    function ScoreboardMenuInit:DoClick()
        if IsValid(self.Player) and !self.UseSteamIDInstead then
            self.Player:ShowProfile()
        else
            gui.OpenURL('http://steamcommunity.com/profiles/' .. self.SteamID64)
        end
    end

    function ScoreboardMenuInit:SetPlayer(g, h, sid)
        if sid then
            self.avatarImage:SetSteamID(sid, h or 128)
            self.UseSteamIDInstead = true
        else
            self.avatarImage:SetPlayer(g, h)
        end
        self.SteamID64 = sid or g:SteamID64()
        self.Player = g
    end

    function ScoreboardMenuInit:PerformLayout()
        --local e, f = self:GetSize()
        self.avatarImage:SetSize(20, 20)
        --self.circle = {}
        --local i = 36
       -- local j = math.pi * 2 / i
        --local k = e * 0.5

        --[[for l = 1, i do
            table.insert(self.circle, {
                x = math.cos(l * j) * k + k,
                y = math.sin(l * j) * k + k
            })
        end]]

        self.Button:SetPos(0, 0)
        self.Button:SetSize(ScrW() / 2, 20)
    end

    function ScoreboardMenuInit:Paint(e, f)
        --[[render.SetStencilEnable(true)
        render.ClearStencil()
        render.SetStencilWriteMask(1)
        render.SetStencilTestMask(1)
        render.SetStencilReferenceValue(1)
        render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)
        surface.SetDrawColor(0, 0, 0, 255)
        draw.NoTexture()
        surface.DrawPoly(self.circle)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilPassOperation(STENCIL_KEEP)
        render.SetStencilFailOperation(STENCIL_KEEP)
        render.SetStencilZFailOperation(STENCIL_KEEP)]]
        self.avatarImage:SetPaintedManually(false)
        self.avatarImage:PaintManual()
        self.avatarImage:SetPaintedManually(true)
        self.Button:SetPaintedManually(false)
        self.Button:PaintManual()
        self.Button:SetPaintedManually(true)
        --render.SetStencilEnable(false)
    end

    vgui.Register('ScoreboardMenuInit', ScoreboardMenuInit)

    surface.CreateFont('esc_btn_font', {
        font = 'Roboto',
        size = 18 * 1.5,
        weight = 1000
    })

    surface.CreateFont('esc_name_font', {
        font = 'Roboto',
        size = 22 * 1.5,
        weight = 1000
    })

    surface.CreateFont('ScoreboardFont_Header', {
        font = 'Codec Pro ExtraBold',
        extended = true,
        size = 44,
       -- weight = 500
    })

    surface.CreateFont('ScoreboardFont_SubHeader', {
        font = 'Codec Pro',
        extended = true,
        size = 22,
       -- weight = 400
    })

    surface.CreateFont('ScoreboardFont_VKDiscord', {
        font = 'Codec Pro',
        extended = true,
        size = 15,
        --weight = 500
    })

    surface.CreateFont('ScoreboardFont_PlayerText', {
        font = 'Codec Pro',
        extended = true,
        size = 14,
        --weight = 250
    })

    surface.CreateFont('ScoreboardFont_Footer', {
        font = 'Codec Pro News',
        extended = true,
        size = 16,
        --weight = 250
    })


local badges = {
    ['user'] = 'icon16/user.png',
--    ['*'] = 'icon16/new.png',
    ['superadmin'] = 'icon16/tux.png',
    ['vip'] = 'icon16/star.png',
    ["qmenu"] = "icon16/coins.png",
    ["qmenu+"] = "icon16/coins_add.png",
    ["dmoderator"] = 'icon16/shield.png',
    ["dadmin"] = 'icon16/shield.png',
    ["helper"] = 'icon16/shield.png',
    ["dsadmin"] = 'icon16/shield.png',
    ["moder"] = 'icon16/shield.png',
    ["curator"] = 'icon16/shield_add.png',
    ["sponsor"] = 'icon16/shield_add.png',
    ["admin"] = 'icon16/shield_add.png',
    ["sadmin"] = 'icon16/award_star_add.png',
    ["stadmin"] = 'icon16/award_star_gold_3.png',
    ["operator"] = 'icon16/award_star_gold_2.png',
    ["support"] = 'icon16/award_star_gold_1.png',
    ["gladmin"] = 'icon16/medal_gold_2.png',
    ["stcurator"] = 'icon16/lightning.png',
    ["gl.curator"] = 'icon16/lightning_add.png',
    ["spectator"] = 'icon16/asterisk_yellow.png',
    ["sudoroot"] = 'icon16/ruby.png',
    ["root"] = 'icon16/ruby_add.png',
    ["superadmin-d"] = 'icon16/money_dollar.png',
    ["qqvx"] = 'icon16/user.png',
    ["globalelite"] = 'icon16/world.png',
    ["thenotorious"] = 'icon16/money.png',

}

    local a
    local c
    local d = 25 * 0.7
    local e = 25 * 0.3 - 1
    local f = 25 * 0.4
    local g = 25 * 0.6 - 2

    local function h(i, j)
        draw.Box(i - 46, d, 5, e, ui.col.Red)
    end

    local function k(i, j)
        draw.Box(i - 46, d, 5, e, ui.col.Orange)
        draw.Box(i - 39, self.BarHeight2, 5, g, ui.col.Orange)
    end

    local function l(i, j)
        draw.Box(i - 46, d, 5, e, ui.col.Green)
        draw.Box(i - 39, f, 5, g, ui.col.Green)
        draw.Box(i - 32, 2, 5, j - 4, ui.col.Green)
    end

    local discordmat = Material( "infinityrp/scoreboard/discord.png", "smooth" )
    local vkmat = Material( "infinityrp/scoreboard/vk.png", "smooth" )

    local function m()
        a = ui.Create('ui_frame', function(self)
            local w, h = self:GetSize()
            self:SetSize( ScrW() / 1.92, ScrH() / 1.15384615385 )
            self:Center()
            self:MakePopup()
            self:ShowCloseButton(false)
            self:SetTitle('')
            self:SetKeyBoardInputEnabled( false )

            self.Paint = function(self, i, j)
                surface.SetDrawColor(255, 255, 255)
                --draw.OutlinedBox(0, 0, i, j, Color(20, 20, 20, 220), Color(55, 55, 55, 220))
                draw.RoundedBox( 0, 0, 0, i, j, Color(35, 0, 35, 220) )
                DrawBlur( self, 2, 3 )
                draw.SimpleText('GmodRP', 'ui.40', self:GetWide() / 2, h * 1.3, Color(255, 255, 255, 255), 1, 1)

                draw.SimpleText('С Е Р В Е Р  # 1', 'ui.20', self:GetWide() / 2, h * 2.5, Color(255, 216, 0, 255), 1, 1)

                draw.SimpleText('Наш Discord -', 'ui.15', self:GetWide() * 0.1, h * 1.5, Color(140, 158, 255, 255))
                draw.SimpleText(mb.GetSocialURL('discord') or 'Скоро', 'ui.15', self:GetWide() * 0.1 - 16, h * 2, Color(255, 255, 255, 255))
                //surface.SetMaterial( discordmat )
                //surface.DrawTexturedRect( self:GetWide() * 0.1 - 16, h * 2 + 4, 12, 8 )
                draw.SimpleText('Наш ВКонтакте -', 'ui.15', self:GetWide() * 0.8, h * 1.5, Color(79, 120, 163, 255))
                draw.SimpleText(mb.GetSocialURL('vkontakte') or 'Скоро', 'ui.15', self:GetWide() * 0.8 - 16, h * 2, Color(255, 255, 255, 255))
               //surface.SetMaterial( vkmat )
               //surface.DrawTexturedRect( self:GetWide() * 0.8 - 16, h * 2 + 4, 12, 8 )
                draw.SimpleText('Никнейм', 'ScoreboardFont_PlayerText', self:GetWide() * .1, h * 3.3, Color(255, 255, 255, 255), 1, 1)
                draw.SimpleText('Подписка', 'ScoreboardFont_PlayerText', self:GetWide() / 4, h * 3.3, Color(255, 255, 255, 255), 1, 1)
                draw.SimpleText('Профессия', 'ScoreboardFont_PlayerText', self:GetWide() / 2.45, h * 3.3, Color(255, 255, 255, 255), 1, 1)
                draw.SimpleText('Банда', 'ScoreboardFont_PlayerText', self:GetWide() / 1.65, h * 3.3, Color(255, 255, 255, 255), 1, 1)
                draw.SimpleText('Онлайн', 'ScoreboardFont_PlayerText', self:GetWide() / 1.22, h * 3.3, Color(255, 255, 255, 255), 1, 1)
                draw.SimpleText('Уровень', 'ScoreboardFont_PlayerText', self:GetWide() / 1.035, h * 3.3, Color(255, 255, 255, 255), 1, 1)

                local players = player.GetAll()
                local total_staff = 0
                for k, v in ipairs(players) do
                    if v:IsAdmin() then
                        total_staff = total_staff + 1
                    end
                end
                draw.SimpleText( total_staff, 'ScoreboardFont_Footer', self:GetWide() / 1.02, ScrH() / 1.15384615385 - 15, Color(255, 216, 0, 255), 2, 1)
                draw.SimpleText('Администраторы онлайн: ', 'ScoreboardFont_Footer', self:GetWide() / 1.02 - surface.GetTextSize(total_staff), ScrH() / 1.15384615385 - 15, Color(255, 255, 255, 255), 2, 1)

                local playertime = ba.str.FormatTime(LocalPlayer():GetPlayTime())
                draw.SimpleText(playertime, 'ScoreboardFont_Footer', self:GetWide() / 2.145 + surface.GetTextSize('Ваш онлайн: '), ScrH() / 1.15384615385 - 15, Color(255, 216, 0, 255), 2, 1)
                draw.SimpleText('Ваш онлайн: ', 'ScoreboardFont_Footer', self:GetWide() / 2.145 - surface.GetTextSize(playertime), ScrH() / 1.15384615385 - 15, Color(255, 255, 255, 255), 0, 1)

                local players = player.GetCount() .. ' из ' .. game.MaxPlayers()
                draw.SimpleText(players, 'ScoreboardFont_Footer', self:GetWide() * 0.08 + surface.GetTextSize('Онлайн '), ScrH() / 1.15384615385 - 15, Color(255, 216, 0, 255), 2, 1)
                draw.SimpleText('Онлайн ', 'ScoreboardFont_Footer', self:GetWide() * 0.08 - surface.GetTextSize(players), ScrH() / 1.15384615385 - 15, Color(255, 255, 255, 255), 0, 1)
            end
        end)

        local n = ui.Create('DScrollPanel', function(self)
            local w, h = a:GetSize()
            //self:SetSpacing(1)
            self:SetPos( w * 0.021, h * 0.142 )
            self:SetSize( ScrW() / 2 + 10, a:GetTall() / 1.25 )
            self:GetVBar():SetWide(0)

            self.Paint = function() end
        end, a)

        local o = {}

        for p, q in pairs(player.GetAll()) do
            if IsValid(q) then
                table.insert(o, q)
            end
        end

        table.sort(o, function(r, s) return r:GetJob() < s:GetJob() end)

        for p, q in pairs(o) do
            local t = true
            local u
            local v
            local w = q:GetJobColor()
            local x = w:Copy()
            x.a = 200
            local y, z, A, B, C = q:Name(), q:GetJobName(), q, q:SteamID(), q:SteamID64()
            local D = n:GetCanvas()
            local rank = A:GetRankTable( true )
            local fake_data = A:GetHidden()
            local steamid = A:SteamID()--fake_data and fake_data['sid'] or 
            local steamid64 = util.SteamIDTo64(steamid)
            

            local G = rank:IsRoot() and 'icon16/application_osx_terminal.png' or rank:HasFlag("o") and 'icon16/ruby.png' or rank:HasFlag("s") and 'icon16/world.png' or rank:HasFlag("a") and 'icon16/flag_red.png' or rank:HasFlag("m") and 'icon16/shield.png' or rank:IsVIP() and 'icon16/star.png' or 'icon16/user.png'

            local E = ui.Create('DButton', function(self)
                self:SetText('')
                self.IsOpened = false
                self.IsAnimEna = false
                self:SetSize(ScrW() / 2, 25)
                self:Dock(TOP)
                self:DockMargin(0, 2, 0, 0)
                local sizex, sizey = self:GetSize()

                self.Paint = function(self, i, j)
                    if self:IsHovered() then
                        draw.OutlinedBox(0, 0, i, j, w, w)
                    end

                    draw.OutlinedBox(0, 0, i, j, x, w)
                    //draw.SimpleText(IsValid(A) and y or y .. ' ', 'ui.20', 40, 0, IsValid( q ) and q:GetPlayTime() > 60 * 60 * 300 and Color( 255, 227, 25 ) or color_white)
                    if IsValid( q ) then
                        if q:GetNetVar( 'GmodRPPlus' ) then
                            drawRainbowText( y, 'ui.20', 45, 4 )
                        elseif q:GetPlayTime( ) > 60 * 60 * 1000 then
                            draw.SimpleText( y, 'ui.20', 45, 4, Color( 255, 102, 102 ) )
                        elseif q:GetPlayTime( ) > 60 * 60 * 300 then
                            draw.SimpleText( y, 'ui.20', 45, 4, Color( 255, 227, 25 ) )
                        else
                            draw.SimpleText( y, 'ui.20', 45, 4, color_white )
                        end
                    else
                        draw.SimpleText( y .. ' ', 'ui.20', 45, 4, color_white )
                    end

                    if IsValid(A) then
                        draw.SimpleText(A:GetLevel(), 'ui.20', sizex - ScrW() * 0.0075, 10, color_white, 1, 1)

                        if A:GetNetVar( 'GmodRPPlus' ) then
                            drawMagicText( 'GmodRP+', 'ui.20', i * .21, 4 )
                        end
                    end

                    if not self.IsOpened then
                        draw.SimpleText(z, 'ui.20', i * .4, 10, color_white, 1, 1)
                    end

                    if not self.IsOpened then
                        local gang = q.GetGangName and q:GetGangName()

                        draw.SimpleText(gang or "", 'ui.20', i * .6, 10, gang and q:GetGangColor() or color_white, 1, 1)
                    end
                end

                self.DoClick = function()
                    self.opened = !self.opened or false
                    self:SizeTo(self:GetWide(), self.opened and 105 or 25, .2, 0, -1, nil)
                end

                self.OnCursorEntered = function()
                    surface.PlaySound( 'UI/buttonrollover.wav' )
                end

                n:AddItem(self)
            end)

            butfon = ui.Create("EditablePanel", function(self)
                self:Dock(FILL)
                self:DockMargin(0, 25, 0, 0)
                self.Paint = function(s, w, h)
                    surface.SetDrawColor(200, 200, 200, 100)
                    surface.DrawRect(0, 0, w, h)
                end
            end, E)

            but1 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(3, 25)
                self:SetTextColor(color_white)

                local prods = q:GetNetVar("mb_products") or {}
                local exts = q:GetNetVar("mb_extensions") or {}

                local add = ""
                if prods["qmenu+"] or exts["qmenu+"] then
                    add = " с qmenu+"
                elseif prods["qmenu"] or exts["qmenu"] then
                    add = " с qmenu"
                end

                self:SetText("Ранг: "..(rank:GetName() == "*" and "" or rank:GetName() .. add))

                self.DoClick = function()
                    SetClipboardText( rank:GetName() )
                end
            end, E)

            but2 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(3, 52)
                self:SetTextColor(color_white)
                self:SetText("Открыть профиль")

                self.DoClick = function()
                   OpenProfilePage(steamid64)
                end
            end, E)

            but3 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(3, 79)
                self:SetTextColor(color_white)
                self:SetText(steamid)

                self.DoClick = function()
                    SetClipboardText( steamid )
                end
            end, E)

            but4 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(E:GetWide()/3+5, 25)
                self:SetTextColor(color_white)
                self:SetText("Невидимка")

                self.DoClick = function()
                    RunConsoleCommand("ba", "cloak")
                end
            end, E)

            but5 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(E:GetWide()/3+5, 52)
                self:SetTextColor(color_white)
                self:SetText("Выдать оружие")

                self.DoClick = function()
                    if LocalPlayer():HasFlag("i") or (LocalPlayer():GetNetVar('mb_products') or {})['qmenu+'] or (LocalPlayer():GetNetVar('mb_extensions') or {})['qmenu+'] then
                        OpenGiveWeapon()
                        return
                    end

                    chat.AddText(color_white, 'Это меню доступно владельцам qmenu+.')
                end

            end, E)

            but6 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(E:GetWide()/3+5, 79)
                self:SetTextColor(color_white)
                self:SetText("Следить")

                self.DoClick = function()
                    RunConsoleCommand("ba", "spectate", steamid)
                end
            end, E)

            but7 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(E:GetWide()/1.5+7, 25)
                self:SetTextColor(color_white)
                self:SetText("Телепортировать")

                self.DoClick = function()
                    RunConsoleCommand("ba", "tp", steamid)
                end
            end, E)

            but8 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(E:GetWide()/1.5+7, 52)
                self:SetTextColor(color_white)
                self:SetText("Телепортироваться")

                self.DoClick = function()
                    RunConsoleCommand("ba", "goto", steamid)
                end
            end, E)

            but9 = ui.Create("ui_button", function(self)
                self:SetSize(E:GetWide()/3, 25)
                self:SetPos(E:GetWide()/1.5+7, 79)
                self:SetTextColor(color_white)
                self:SetText("Выдать блокировку")

                self.DoClick = function()
                    ui.StringRequest('Бан', 'По какой причине вы хотите выдать блокировку ' .. q:Name() .. '\'s ?', '', function(a)
                        ui.StringRequest('Время блокировки', 'Используйте единицы: mi (минуты), h (часы), d (дни), w (недели), mo (месяца)', '', function(b)
                            RunConsoleCommand("ba", "ban", steamid, b, a)
                        end)
                    end)
                end
            end, E)

            local F = ui.Create('ScoreboardMenuInit', function(self)
                self:SetPlayer(A, nil, steamid64)
                self:SetSize(25, 25)
                self:SetPos(0, 2)
            end, E)

            local H = ui.Create('DImageButton', function(self)
                self:SetImage(badges[rank:GetName()])
                self:SetSize(16, 16)
                self:SetPos(25, 4)
            end, E)

            local D = n:GetCanvas()

            local I = ui.Create('DLabel', function(self)
                self:SetText(ba.str.FormatTime(q:GetPlayTime()))

                self.Think = function()
                    if not self.PlayerUpdate or self.PlayerUpdate < CurTime() then
                        self:SetText(ba.str.FormatTime(q:GetPlayTime()))
                        self.PlayerUpdate = CurTime() + 1
                    end
                end

                self:SetPos(ScrW() * .40, 0)
                self:SizeToContents()
                self:SetFont("ui.20")
            end, E)
        end
    end

    local function J()
        if IsValid(c) then
            c:Remove()
        end

        if IsValid(a) then
            a:MoveTo(a:GetPos(), 500, .25, 0)

            timer.Simple(.25, function()
                if IsValid(a) then
                    a:Remove()
                end
            end)
        end
    end

    if rp.HideScoreboard then
        rp.HideScoreboard( )
    end


    rp.HideScoreboard = function( )
        if IsValid(a) then
            J()
        end
    end

    local GM = GM or GAMEMODE

    function GM:ScoreboardShow()
        if not IsValid(a) then
            m()
        end
    end

    GM.ScoreboardHide = rp.HideScoreboard

