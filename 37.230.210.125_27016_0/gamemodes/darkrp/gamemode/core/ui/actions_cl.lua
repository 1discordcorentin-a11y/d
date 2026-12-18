-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/actions_cl.lua
local Menu = Menu or {}
C_CONFIG_POSITION = "left" // left, right, top or bottom

C_LANGUAGE_MONEY = "Дать денег игроку под прицелом"
C_LANGUAGE_MONEY_DESCRIPTION = "Сколько вы хотите дать ему денег?"

C_LANGUAGE_DEMOTE = "Уволить"
C_LANGUAGE_DEMOTE_DESCRIPTION = "Почему вы хотите уволить игрока?"

C_LANGUAGE_WANTED = "Подать в розыск"
C_LANGUAGE_WANTED_DESCRIPTION = "Почему вы хотите подать этого человека в розыск?"

C_LANGUAGE_UNWANTED = "Убрать из розыска"

C_LANGUAGE_WARRANT = "Запрос на обыск"
C_LANGUAGE_WARRANT_DESCRIPTION = "По какой причине вы хотите обыскать этого человека?"

C_LANGUAGE_WARRANT_PROP = "Запрос на обыск"

C_LANGUAGE_GIVE_LICENSE = "Дать лицензию"

C_LANGUAGE_MONEY_DROP = "Выкинуть деньги"
C_LANGUAGE_MONEY_DROP_DESCRIPTION = "Сколько вы хотите выкинуть денег?"

C_LANGUAGE_MONEY_GIVE = "Дать денег игроку под прицелом"
C_LANGUAGE_MONEY_GIVE_DESCRIPTION = "Сколько вы хотите дать ему денег?"

C_LANGUAGE_DROP = "Выкинуть оружие"

C_LANGUAGE_LOTTERY = "Лотерея"
C_LANGUAGE_LOTTERY_AMOUNT = "Введите сумму лотереи | От $30 до $50.000 |"


C_LANGUAGE_points = "PointShop"
C_LANGUAGE_orgm = "Меню организации"

C_LANGUAGE_UNOWN_ALL = "Продать все двери"
C_LANGUAGE_UNOWN_AAA = "Донат"

C_LANGUAGE_DONATE = "Донат"

C_LANGUAGE_NAME = "Изменить имя"

C_LANGUAGE_LOCKDOWN = "Комендантский час"
C_LANGUAGE_UNLOCKDOWN = "Убрать комендантский час"

C_LANGUAGE_MAYORMENU = "Экономика"

C_LANGUAGE_AGENDA = "Set agenda"
C_LANGUAGE_AGENDA_DESCRIPTION = "Enter new agenda"

C_LANGUAGE_CUSTOM_JOB = "Set custom job"
C_LANGUAGE_CUSTOM_JOB_DESCRIPTION = "Enter new custom job"

C_LANGUAGE_RPNAME = "Поменять имя"
C_LANGUAGE_RPNAME_DESCRIPTION = "Введите имя"


local function Option(title, icon, cmd, check)
    table.insert(Menu, {title = title, icon = icon, cmd = cmd, check = check})
end
 
local function SubMenu(title, icon, func, check)
    table.insert(Menu, {title = title, icon = icon, func = func, check = check})
end
 
local function Spacer(check)
    table.insert(Menu, {check = check})
end
 
local function Request(title, text, func)
    return function()
        Derma_StringRequest(title,text, nil, function(s)
            func(s)
        end)
    end
end
 
local function isCP()
    return LocalPlayer():IsCP()
end
 
local function isMayor()
    return LocalPlayer():isMayor()
end
 
 
local function add(t)
    table.insert(Menu, t)
end
  
/* YOU CAN EDIT STUFF BELOW THIS POINT */
 
 
Option(C_LANGUAGE_MONEY_DROP, "icon16/money_delete.png", Request(C_LANGUAGE_MONEY_DROP, C_LANGUAGE_MONEY_DROP_DESCRIPTION, function(s)
    cmd.Run('dropmoney', tostring(s))
end))
  
Option(C_LANGUAGE_MONEY_GIVE, "icon16/money.png", Request(C_LANGUAGE_MONEY_GIVE, C_LANGUAGE_MONEY_GIVE_DESCRIPTION, function(s)
    cmd.Run('give', tostring(s))
end))

Option("Купить патроны на текущее оружие", "icon16/application.png", function(s)
    if LocalPlayer():GetAmmoCount(wep:GetPrimaryAmmoType()) > 0 then
        RunConsoleCommand("rp", "buyammo", LocalPlayer():GetActiveWeapon().Primary.Ammo)
    end
end)
 

Spacer()
 
Option(C_LANGUAGE_DROP, "icon16/gun.png", function()
    cmd.Run('drop')
end)


Option("Маскировка", "icon16/arrow_out.png", function()

    rp.DisguiseMenu()

end, function() return LocalPlayer():GetTeamTable().candisguise end)

Option("Снять маскировку", "icon16/arrow_out.png", function()

     RunConsoleCommand("rp", "undis")

end, function() return LocalPlayer():IsDisguised() end)
Spacer()

Option("Предложить игру в рулетку", "icon16/money.png", Request("Укажите сумму на которую хотите сыграть", "Cтавка", function(s)
    local target = LocalPlayer():GetEyeTrace().Entity
	if !target:IsPlayer() then LocalPlayer():ChatPrint( "Вы должны смотреть на игрока" ) return end
    RunConsoleCommand("ba", "roll", target:SteamID(), tostring(s))
end))

Option("Бросить кубики", "icon16/controller.png", function()
    RunConsoleCommand("rp", "dice")
end)

Option("Вытащить карту", "icon16/controller.png", function()
    RunConsoleCommand("rp", "cards")
end)

Option("Играть в рулетку", "icon16/controller.png", function()
    RunConsoleCommand("rp", "rolln")
end)

Option("Играть в монетку", "icon16/controller.png", function()
    RunConsoleCommand("rp", "coins")
end)

SubMenu("Жесты", "icon16/thumb_up.png", function(self)
    for k, v in ipairs({'cheer', 'laugh', 'muscle', 'zombie', 'robot', 'dance', 'agree', 'becon', 'disagree', 'salute', 'wave', 'forward', 'pers'}) do
            self:AddOption(v, function()
           
		  RunConsoleCommand('act', v)
            
			end)
    end
end)

Spacer()

Option("Радио", "icon16/sound.png",
    Request("Оповещение городу", "Введите сообщение", function(s)
        RunConsoleCommand("say", "/radiobrodact " .. s)
    end),
function() return LocalPlayer():Team() == TEAM_RADIO end)

Spacer()




SubMenu(C_LANGUAGE_DEMOTE, "icon16/user_delete.png", function(self)
    for k, v in pairs(player.GetAll()) do
        if v == LocalPlayer() then continue end
        self:AddOption(v:Name(), Request(C_LANGUAGE_DEMOTE, C_LANGUAGE_DEMOTE_DESCRIPTION, function(s)
            if IsValid(v) then 
               RunConsoleCommand("rp", "demote", v:SteamID(), s)
            end
        end)):SetColor(v:GetJobColor())
    end
end)
 
Option(C_LANGUAGE_UNOWN_ALL, "icon16/door.png", function()
    RunConsoleCommand("rp", "sellall")
end)
 
Option("Вызвать полицию", "icon16/bell.png", function()
   RunConsoleCommand("call911")
end)
 

 
Spacer(isCP)
 
SubMenu("Повесить розыск", "icon16/flag_red.png", function(self)
    for k, v in pairs(player.GetAll()) do
        if v == LocalPlayer() then continue end
        if !v:IsWanted() then
            self:AddOption(v:Name(), Request(C_LANGUAGE_WANTED, C_LANGUAGE_WANTED_DESCRIPTION, function(s)
                RunConsoleCommand("rp", "want" , v:SteamID(), s)
            end)):SetColor(v:GetJobColor())
        end
    end
end, isCP)
 
SubMenu("Снять розыск", "icon16/flag_green.png", function(self)
    for k, v in pairs(player.GetAll()) do
        if v:IsWanted() then
            self:AddOption(v:Name(), function(s)
            RunConsoleCommand("rp", "unwant" , v:SteamID(), s)
            end):SetColor(v:GetJobColor())
        end
    end
end, isCP)
 
SubMenu("Запросить ордер", "icon16/door_in.png", function(self)
    for k, v in pairs(player.GetAll()) do
        if v == LocalPlayer() then continue end
        self:AddOption(v:Name(), Request(C_LANGUAGE_WARRANT, C_LANGUAGE_WARRANT_DESCRIPTION, function(s)
            RunConsoleCommand("rp", "warrant" , v:SteamID(), s)
        end)):SetColor(v:GetJobColor())
    end
end, isCP)
 

Spacer(function() return LocalPlayer():Team() == TEAM_MAYOR end)
 
 

--[[Option(C_LANGUAGE_LOCKDOWN, "icon16/stop.png",
    Request("Комендантский час", "Укажите причину", function(s)
        RunConsoleCommand("rp", "lockdown", s)
    end),
function() return LocalPlayer():Team() == TEAM_MAYOR && !nw.GetGlobal('lockdown')end) 
]]--
 
Option(C_LANGUAGE_LOCKDOWN, "icon16/stop.png", function(s)
    RunConsoleCommand("lockdown")
end, function() return LocalPlayer():Team() == TEAM_MAYOR && !nw.GetGlobal('lockdown') end) 
 
Option(C_LANGUAGE_UNLOCKDOWN, "icon16/stop.png", function(s)
    RunConsoleCommand("rp", "unlockdown")
end, function() return LocalPlayer():Team() == TEAM_MAYOR && nw.GetGlobal('lockdown') end)
 

Option("Запустить лотерею", "icon16/money_dollar.png",
    Request("Запустить лотерею", "Введите сумму вложения для запуска лотереи ("..rp.cfg.MinLotto .. "-" ..rp.cfg.MaxLotto..")", function(s)
        RunConsoleCommand("rp", "lottery", s)
        --LocalPlayer():ChatPrint("Вы запустили лотерею на " .. s .."$")
    end),
function() return LocalPlayer():Team() == TEAM_MAYOR end)


Option(C_LANGUAGE_MAYORMENU, "icon16/thumb_up.png", function(s)
    MAYOR_MayorMenuOpen()
        MayorMenuIsOpen = true
end, function() return LocalPlayer():Team() == TEAM_MAYOR end)

Option("Оповещение городу", "icon16/sound.png",
    Request("Оповещение городу", "Введите сообщение", function(s)
        RunConsoleCommand("say", "/broadcast " .. s)
    end),
function() return LocalPlayer():Team() == TEAM_MAYOR end)

Option("Купить Лицензию(200$)", "icon16/application.png", function(s)
    RunConsoleCommand("say", "/buylic")
end, function() return LocalPlayer():Team() == TEAM_MAYOR end)
 
 Option("Изнасиловать", "icon16/thumb_up.png", function(s)
    RunConsoleCommand("say", "/rape")
end, function() return LocalPlayer():Team() == TEAM_RAPIST end)
 
Option("Изменить Законы", "icon16/application_add.png", function(s)
    RunConsoleCommand("LawEditor")
end, function() return LocalPlayer():Team() == TEAM_MAYOR end)
 
 
Spacer()
 
 Option("Законы Города", "icon16/application.png", function()
	RunConsoleCommand("Lawmenu")
end)

Spacer() 

Option("Меню организации", "icon16/arrow_out.png", function()

    RunConsoleCommand("rp", "orgmenu")

end)



Option("Логи", "icon16/arrow_out.png", function()
	RunConsoleCommand("ba", "logs")
end, function() return LocalPlayer():IsAdmin() or LocalPlayer():HasAccess('m') end)

Option("АдминМод", "icon16/arrow_out.png", function()
	RunConsoleCommand("ba", "adminmode")
end, function() return LocalPlayer():HasAccess('h') end)

Option("Скопировать Steamid ", "icon16/arrow_out.png", function()
	RunConsoleCommand("ba", "cid")
end, function() return LocalPlayer():HasAccess('m') end) 
 
Option("Позвать администратора", "icon16/shield.png", Request("Позвать администратора", "Опишите причину", function(s)
    RunConsoleCommand("say", "@ " .. s)
end))
  
Option('Включить/выключить отображение зон NLR', 'icon16/world_delete.png', function()
    local pl = LocalPlayer()
    local nlrs = pl:GetNetVar('NLR')
    if not nlrs then return end
    pl:SetVar('ShowNLRSphere', not pl:GetVar('ShowNLRSphere'))
end)

SubMenu('NLR зоны', 'icon16/layers.png', function(self)
    local pl = LocalPlayer()
    local nlrs = pl:GetNetVar('NLR')
    if not nlrs then return end

    for k, v in pairs(nlrs) do
        local col = v.On and Color(240, 0, 0) or Color(66, 135, 55)
        self:AddOption(k .. (v.On and '- отображение выключено' or ' - отображение включено'), function()
            v.On = not v.On
        end):SetColor(col)
    end
end)   

Option("Выдать доступ к пропам", "icon16/plugin_add.png", function()

   rp.pp.SharePropMenu()

end)  


fdfdf = {
['rement'] 	= {'Очистить энтити'},
['remprop'] 	= {'Очистить пропы'},
['remhp'] 	= {'Очистить хилки'},
}
SubMenu("Очистить", "icon16/cross.png", function(self)
    for k, v in pairs(fdfdf) do
			self:AddOption(v[1], function()
			 RunConsoleCommand(k)
			 end)
		end
end)


/* DO NOT EDIT STUFF BELOW THIS POINT UNLESS YOU KNOW WHAT YOU ARE DOING */


hook.Add("OnContextMenuOpen", "CMenuOnContextMenuOpen", function()
    if not g_ContextMenu:IsVisible() then
        local orig = g_ContextMenu.Open
        g_ContextMenu.Open = function(self, ...)
            self.Open = orig
            orig(self, ...)
 
            LocalPlayer().menu = vgui.Create("CMenuExtension")
            LocalPlayer().menu:SetDrawOnTop(false)
            for k, v in pairs(Menu) do
                if not v.check or v.check() then
                    if v.cmd then
                        LocalPlayer().menu:AddOption(v.title, isfunction(v.cmd) and v.cmd or function() RunConsoleCommand(v.cmd) end):SetImage(v.icon)
                    elseif v.func then
                        local m, s = LocalPlayer().menu:AddSubMenu(v.title)
                        s:SetImage(v.icon)
                        v.func(m)
                    else
                        LocalPlayer().menu:AddSpacer()
                    end
                end
            end
 
            LocalPlayer().menu:Open()
            if C_CONFIG_POSITION == "bottom" then
                LocalPlayer().menu:CenterHorizontal()
                LocalPlayer().menu.y = ScrH()
                LocalPlayer().menu:MoveTo(LocalPlayer().menu.x, ScrH() - LocalPlayer().menu:GetTall() - 8, .1, 0)
            elseif C_CONFIG_POSITION == "right" then
                LocalPlayer().menu:CenterVertical()
                LocalPlayer().menu.x = ScrW()
                LocalPlayer().menu:MoveTo(ScrW() - LocalPlayer().menu:GetWide() - 8, LocalPlayer().menu.y, .1, 0)
            elseif C_CONFIG_POSITION == "left" then
                LocalPlayer().menu:CenterVertical()
                LocalPlayer().menu.x = - LocalPlayer().menu:GetWide()
                LocalPlayer().menu:MoveTo(8, LocalPlayer().menu.y, .1, 0)
            else
                LocalPlayer().menu:CenterHorizontal()
                LocalPlayer().menu.y = - LocalPlayer().menu:GetTall()
                LocalPlayer().menu:MoveTo(LocalPlayer().menu.x, 30 + 8, .1, 0)
            end
 
 
            --menu:MakePopup()
        end
    end
end)
 
hook.Add( "CloseDermaMenus", "CMenuCloseDermaMenus", function()
    if IsValid(LocalPlayer().menu) then 
        if LocalPlayer().menu && LocalPlayer().menu:IsValid() then
            LocalPlayer().menu:MakePopup()
        end
    end
end)
 
hook.Add("OnContextMenuClose", "CMenuOnContextMenuClose", function()
    if IsValid(LocalPlayer().menu) then 
        -- [fastrp] сначала спрятать: Remove отложен до конца кадра, и пункт под
        -- курсором ловит OnCursorEntered без меню (dmenuoption.lua:49 OpenSubMenu nil)
        LocalPlayer().menu:SetVisible(false)
        LocalPlayer().menu:SetMouseInputEnabled(false)
        LocalPlayer().menu:Remove()
    end 
end)
 

 
local PANEL = {}
 
AccessorFunc( PANEL, "m_bBorder",           "DrawBorder" )
AccessorFunc( PANEL, "m_bDeleteSelf",       "DeleteSelf" )
AccessorFunc( PANEL, "m_iMinimumWidth",     "MinimumWidth" )
AccessorFunc( PANEL, "m_bDrawColumn",       "DrawColumn" )
AccessorFunc( PANEL, "m_iMaxHeight",        "MaxHeight" )
 
AccessorFunc( PANEL, "m_pOpenSubMenu",      "OpenSubMenu" )
 
 
--[[---------------------------------------------------------
    Init
-----------------------------------------------------------]]
function PANEL:Init()
 
    self:SetIsMenu( true )
    self:SetDrawBorder( true )
    self:SetDrawBackground( true )
    self:SetMinimumWidth( 100 )
    self:SetDrawOnTop( true )
    self:SetMaxHeight( ScrH() * 0.9 )
    self:SetDeleteSelf( true )
       
    self:SetPadding( 0 )
   
end
 
--[[---------------------------------------------------------
    AddPanel
-----------------------------------------------------------]]
function PANEL:AddPanel( pnl )
 
    self:AddItem( pnl )
    pnl.ParentMenu = self
   
end
 
--[[---------------------------------------------------------
    AddOption
-----------------------------------------------------------]]
function PANEL:AddOption( strText, funcFunction )
 
    local pnl = vgui.Create( "DMenuOption", self )
    pnl:SetMenu( self )
    pnl:SetText( strText )
    if ( funcFunction ) then pnl.DoClick = funcFunction end
   
    self:AddPanel( pnl )
   
    return pnl
 
end
 
--[[---------------------------------------------------------
    AddCVar
-----------------------------------------------------------]]
function PANEL:AddCVar( strText, convar, on, off, funcFunction )
 
    local pnl = vgui.Create( "DMenuOptionCVar", self )
    pnl:SetMenu( self )
    pnl:SetText( strText )
    if ( funcFunction ) then pnl.DoClick = funcFunction end
   
    pnl:SetConVar( convar )
    pnl:SetValueOn( on )
    pnl:SetValueOff( off )
   
    self:AddPanel( pnl )
   
    return pnl
 
end
 
--[[---------------------------------------------------------
    AddSpacer
-----------------------------------------------------------]]
function PANEL:AddSpacer( strText, funcFunction )
 
    local pnl = vgui.Create( "DPanel", self )
    pnl.Paint = function( p, w, h )
        surface.SetDrawColor( Color( 0, 0, 0, 100 ) )
        surface.DrawRect( 0, 0, w, h )
    end
   
    pnl:SetTall( 1 )  
    self:AddPanel( pnl )
   
    return pnl
 
end
 
--[[---------------------------------------------------------
    AddSubMenu
-----------------------------------------------------------]]
function PANEL:AddSubMenu( strText, funcFunction )
 
    local pnl = vgui.Create( "DMenuOption", self )
    local SubMenu = pnl:AddSubMenu( strText, funcFunction )
 
    pnl:SetText( strText )
    if ( funcFunction ) then pnl.DoClick = funcFunction end
 
    self:AddPanel( pnl )
 
    return SubMenu, pnl
 
end
 
--[[---------------------------------------------------------
    Hide
-----------------------------------------------------------]]
function PANEL:Hide()
 
    local openmenu = self:GetOpenSubMenu()
    if ( openmenu ) then
        openmenu:Hide()
    end
   
    self:SetVisible( false )
    self:SetOpenSubMenu( nil )
   
end
 
--[[---------------------------------------------------------
    OpenSubMenu
-----------------------------------------------------------]]
function PANEL:OpenSubMenu( item, menu )
 
    -- Do we already have a menu open?
    local openmenu = self:GetOpenSubMenu()
    if ( IsValid( openmenu ) ) then
   
        -- Don't open it again!
        if ( menu && openmenu == menu ) then return end
   
        -- Close it!
        self:CloseSubMenu( openmenu )
   
    end
   
    if ( !IsValid( menu ) ) then return end
 
    local x, y = item:LocalToScreen( self:GetWide(), 0 )
    menu:Open( x-3, y, false, item )
   
    self:SetOpenSubMenu( menu )
 
end
 
 
--[[---------------------------------------------------------
    CloseSubMenu
-----------------------------------------------------------]]
function PANEL:CloseSubMenu( menu )
 
    menu:Hide()
    self:SetOpenSubMenu( nil )
 
end
 
--[[---------------------------------------------------------
    Paint
-----------------------------------------------------------]]
function PANEL:Paint( w, h )
 
    if ( !self:GetDrawBackground() ) then return end
 
    derma.SkinHook( "Paint", "Menu", self, w, h )
    return true
 
end
 
function PANEL:ChildCount()
    return #self:GetCanvas():GetChildren()
end
 
function PANEL:GetChild( num )
    return self:GetCanvas():GetChildren()[ num ]
end
 
--[[---------------------------------------------------------
    PerformLayout
-----------------------------------------------------------]]
function PANEL:PerformLayout()
 
    local w = self:GetMinimumWidth()
   
    -- Find the widest one
    for k, pnl in pairs( self:GetCanvas():GetChildren() ) do
   
        pnl:PerformLayout()
        w = math.max( w, pnl:GetWide() )
   
    end
 
    self:SetWide( w )
   
    local y = 0 -- for padding
   
    for k, pnl in pairs( self:GetCanvas():GetChildren() ) do
   
        pnl:SetWide( w )
        pnl:SetPos( 0, y )
        pnl:InvalidateLayout( true )
       
        y = y + pnl:GetTall()
   
    end
   
    y = math.min( y, self:GetMaxHeight() )
   
    self:SetTall( y )
 
    derma.SkinHook( "Layout", "Menu", self )
   
    DScrollPanel.PerformLayout( self )
 
end
 
 
--[[---------------------------------------------------------
    Open - Opens the menu.
    x and y are optional, if they're not provided the menu
        will appear at the cursor.
-----------------------------------------------------------]]
function PANEL:Open( x, y, skipanimation, ownerpanel )
 
    local maunal = x and y
 
    x = x or gui.MouseX()
    y = y or gui.MouseY()
   
    local OwnerHeight = 0
    local OwnerWidth = 0
   
    if ( ownerpanel ) then
        OwnerWidth, OwnerHeight = ownerpanel:GetSize()
    end
       
    self:PerformLayout()
       
    local w = self:GetWide()
    local h = self:GetTall()
   
    self:SetSize( w, h )
   
   
    if ( y + h > ScrH() ) then y = ((maunal and ScrH()) or (y + OwnerHeight)) - h end
    if ( x + w > ScrW() ) then x = ((maunal and ScrW()) or x) - w end
    if ( y < 1 ) then y = 1 end
    if ( x < 1 ) then x = 1 end
   
    self:SetPos( x, y )
   
    -- Popup!
    self:MakePopup()
   
    -- Make sure it's visible!
    self:SetVisible( true )
   
    -- Keep the mouse active while the menu is visible.
    self:SetKeyboardInputEnabled( false )
   
end
 
--
-- Called by DMenuOption
--
function PANEL:OptionSelectedInternal( option )
 
    self:OptionSelected( option, option:GetText() )
 
end
 
function PANEL:OptionSelected( option, text )
 
    -- For override
 
end
 
function PANEL:ClearHighlights()
 
    for k, pnl in pairs( self:GetCanvas():GetChildren() ) do
        pnl.Highlight = nil
    end
 
end
 
function PANEL:HighlightItem( item )
 
    for k, pnl in pairs( self:GetCanvas():GetChildren() ) do
        if ( pnl == item ) then
            pnl.Highlight = true
        end
    end
 
end
 
--[[---------------------------------------------------------
   Name: GenerateExample
-----------------------------------------------------------]]
function PANEL:GenerateExample( ClassName, PropertySheet, Width, Height )
 
 
end
 
derma.DefineControl( "CMenuExtension", "A Menu", PANEL, "DScrollPanel" )
