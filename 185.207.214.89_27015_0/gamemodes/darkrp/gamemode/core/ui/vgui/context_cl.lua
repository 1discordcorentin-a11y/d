-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/context_cl.lua
if vg and vg.addons.contextmenu then return end

local Menu = {}
local context_menu_pos = "left"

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


C_LANGUAGE_UNOWN_ALL = "Продать все двери"
C_LANGUAGE_UNOWN_AAA = "Донат"

C_LANGUAGE_DONATE = "Донат"

C_LANGUAGE_NAME = "Изменить имя"

C_LANGUAGE_LOCKDOWN = "Комендантский час"
C_LANGUAGE_UNLOCKDOWN = "Убрать комендантский час"

C_LANGUAGE_AGENDA = "Set agenda"
C_LANGUAGE_AGENDA_DESCRIPTION = "Enter new agenda"

C_LANGUAGE_CUSTOM_JOB = "Set custom job"
C_LANGUAGE_CUSTOM_JOB_DESCRIPTION = "Enter new custom job"

C_LANGUAGE_RPNAME = "Поменять имя"
C_LANGUAGE_RPNAME_DESCRIPTION = "Введите имя"


local function FindNearestEntity(className, pos)
    local nearest_ent, last_distance
    for _, ent in pairs(ents.FindByClass(className)) do
        local distance = pos:Distance(ent:GetPos())

        if not last_distance then
            last_distance = distance
            nearest_ent = ent
            continue
        end

        if distance < last_distance then
            last_distance = distance
            nearest_ent = ent
        end
    end

    return nearest_ent;
end

function DrawPosInfo(icon, pos, text)
    local d = math.floor(LocalPlayer():GetPos():Distance(pos) / 100)
    local pos = pos:ToScreen()
    local x, y = math.Clamp(pos.x, 0, ScrW() - 26), math.Clamp(pos.y, 0, ScrH() - 26)

    if pos.x > 0 and pos.x < ScrW() and pos.y > 0 and pos.y < ScrH() then
        local h = select(2, draw.SimpleText(text, 'ui.22', pos.x + 30, pos.y, Color(255, 255, 255), 0, 0))

        draw.SimpleText("Дистанция: " .. d .. "m", 'ui.22', pos.x + 30, pos.y + h, Color(255, 255, 255), 0, 0)
    end

    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(WebMaterial(icon))
    surface.DrawTexturedRect(x, y, 21, 21)
end

local gpspos = {}
function AddGPSPos(pos, time, text, icon)
    local key = text
    gpspos[key] = { p = pos, i = icon }

    timer.Simple(time, function()
        if gpspos[key] ~= nil then
            gpspos[key] = nil
        end
    end)
end

hook.Add("HUDPaint", "sup.gps", function()
    for k, v in pairs(gpspos) do
        DrawPosInfo(v.i, v.p, k)

        if LocalPlayer():GetPos():DistToSqr(v.p) <= 90000 then
            if gpspos[k] ~= nil then
                gpspos[k] = nil
                chat.AddText(Color(0, 255, 128), "[GPS] ", Color(255, 255, 255), "Вы пришли к месту назначения!")
                EmitSound(Sound("garrysmod/balloon_pop_cute.wav"), LocalPlayer():GetPos(), 1, CHAN_AUTO, 1, 75, 0, 100)
            end
        end
    end
end)

local gps = {
    ["Скупщик героина"] = { Vector(47.776630, 1203.029297, 136.031250), "sup/entities/druglab.png", Color(80, 80, 80) },
    --    ["Полицейский участок"] = {Vector(-1405.500000, 101.750000, -139.968750), "sup/entities/npcs/copshop.png", Color(128,128,255)},
    //["Скупщик крэка"] = {Vector(5526.218750, -1645.843750, 72.031250), "sup/entities/npcs/krek.png", Color(80,80,80)},
    ["Скупщик мета"] = { Vector(5104.318848, -4366.061523, 142.231827), "sup/entities/npcs/mef.png", Color(115, 140, 145) },
    --["Скупщик шмали"] = {Vector(5084.187500, -4333.718750, 72.031250), "sup/entities/npcs/jerome.png", Color(70, 69, 55)},
    ["Скупщик таблеток"] = { Vector(3950.375000, -3109.250000, 72.031250), "sup/entities/genome.png", Color(70, 69, 55) },
    ["Наркобарон"] = { Vector(67.000000, 1224.000000, 72.031250), "sup/entities/druglab.png", Color(70, 69, 55) },
    // ["Экспорт сигарет"] = {Vector(1644.312500, -438.468750, 73.125000), "sup/entities/npcs/cigarette.png", Color(55,255,55)},
    --    ["Мэрия"] = {Vector(-1405.500000, 101.750000, -139.968750), "sup/entities/npcs/mayor.png", Color(94,94,94)},
    // ["Кофемашина"] = {Vector(-362.156250, -791.250000, 120.406250), "sup/entities/npcs/coffe.png", Color(94,94,94)},
}
local playersgps_points = {}
hook.Add("LocalPlayerLoad", "LoadGPSPoints", function()
    net.Start("FlameRP.SendMyGpsPoint")
    net.SendToServer()
end)

net.Receive("FlameRP.SendMyGpsPoint", function(len)
    local newgps = net.ReadTable() or {}
    playersgps_points = newgps
end)

local function Option(title, icon, cmd, check)
    table.insert(Menu, { title = title, icon = icon, cmd = cmd, check = check })
end

local function SubMenu(title, icon, func, check)
    table.insert(Menu, { title = title, icon = icon, func = func, check = check })
end

local function Spacer(check)
    table.insert(Menu, { check = check })
end

local function Request(title, text, func)
    return function()
        ui.StringRequest(title, text, nil, function(s)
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

local paint1 = Color(36, 36, 36, 0)

local paint2 = Color(255, 55, 55)


SubMenu("Денежные операции", "icon16/money.png", function(self)
    self:AddOption("Бросить деньги", Request("Бросить деньги", "Сколько хотите бросить денег?", function(s)
        RunConsoleCommand("rp", "dropmoney", s)
    end)):SetImage("icon16/money_delete.png")

    self:AddOption("Дать денег тому, на кого смотрите", Request("Дать денег тому, на кого смотрите", "Сколько хотите дать денег", function(s)
        RunConsoleCommand("rp", "give", s)
    end)):SetImage("icon16/money.png")
end)


Option("Купить патроны на текущее оружие", "icon16/application.png", function(s)
    local wep = LocalPlayer():GetActiveWeapon()
    if not IsValid(wep) or not wep.Primary or not wep.Primary.Ammo then
        chat.AddText(Color(255,0,0), "[Ошибка] Нельзя купить патроны для этого оружия!")
        return
    end
    RunConsoleCommand("rp", "buyammo", wep.Primary.Ammo)
end)

Spacer()

//Option("Магазин Дубликатов", "icon16/money_dollar.png", function()
//  RunConsoleCommand('rp', 'shopad')
//end)
//Option("Аукцион", "icon16/money_dollar.png", function()
//  RunConsoleCommand('rp', 'auction')
//end)


SubMenu("GPS", "icon16/zoom.png", function(self)
    for k, v in pairs(gps) do
        self:AddOption(k, function()
            AddGPSPos(v[1],450,k,v[2])
        end, v[2], v[3])
    end

    self:AddSpacer()

    for k, v in ipairs(player.GetAll()) do
        if v:Team() == TEAM_COOK or v:Team() == TEAM_DOCTOR or v:Team() == TEAM_GUN then
            self:AddOption(v:GetJobName() .. " (" .. v:Name() .. ")", function()
                rp.RequestJobGPS(v, AddGPSPos)
            end, "icon16/user_red.png", v:GetJobColor())
        end
    end
end)

Spacer()

Option(C_LANGUAGE_DROP, "icon16/gun.png", function()
    RunConsoleCommand("rp", "drop")
end)

Option("Вызвать полицию", "icon16/phone_sound.png", function(self)
    if LocalPlayer():IsCP() then chat.AddText(Color(255,125,125), "Вы не можете вызвать полицию!") return end
  ui.StringRequest("Вызов полиции", "Сообщение полиции?", "", function(text)
        net.Start("rp.GovernmentRequare")
            net.WriteString(text)
        net.SendToServer()
    end)
end)

Option("Банда", "icon16/group.png", function(self)
    RunConsoleCommand("gangs")
end)


Option("Маскировка", "icon16/arrow_out.png", function()

    rp.DisguiseMenu()

end, function() return LocalPlayer():GetTeamTable().candisguise end)
Spacer()

local randd = {
    {'dice', 'Бросить кубики'},
    {'cards', 'Вытащить карту'},
    {'roll', 'Играть в рулетку'}
}

SubMenu("Рандом", "icon16/controller.png", function(self)
    for k, v in ipairs(randd) do
            self:AddOption(v[2], function()

          RunConsoleCommand('rp', v[1])

            end)
    end
end)

SubMenu("Жесты", "icon16/thumb_up.png", function(self)
    for k, v in ipairs(rp.Gestures) do
            self:AddOption(v[2], function()

          RunConsoleCommand('act', v[1])

            end)
    end
end, function() return rp.paid.Has(LocalPlayer(), 'emotes') end)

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
        end)):SetColor(team.GetColor(v:Team()))
    end
end)

Option(C_LANGUAGE_UNOWN_ALL, "icon16/door.png", function()
    RunConsoleCommand("rp", "sellall")
end)

Option("Снег", "icon16/cursor.png", function()
    RunConsoleCommand("enable_snow")
end, function() return cvar.GetTable.enable_snow ~= nil end)



Spacer(isCP)

SubMenu("Повесить розыск", "icon16/flag_red.png", function(self)
    for k, v in pairs(player.GetAll()) do
        if v == LocalPlayer() then continue end
        if !v:IsWanted() then
            self:AddOption(v:Name(), Request(C_LANGUAGE_WANTED, C_LANGUAGE_WANTED_DESCRIPTION, function(s)
                RunConsoleCommand("rp", "want" , v:SteamID(), s)
            end)):SetColor(team.GetColor(v:Team()))
        end
    end
end, isCP)

SubMenu("Снять розыск", "icon16/flag_green.png", function(self)
    for k, v in pairs(player.GetAll()) do
        if v:IsWanted() then
            self:AddOption(v:Name(), function(s)
            RunConsoleCommand("rp", "unwant" , v:SteamID(), s)
            end):SetColor(team.GetColor(v:Team()))
        end
    end
end, isCP)

SubMenu("Запросить ордер", "icon16/door_in.png", function(self)
    for k, v in pairs(player.GetAll()) do
        if v == LocalPlayer() then continue end
        self:AddOption(v:Name(), Request(C_LANGUAGE_WARRANT, C_LANGUAGE_WARRANT_DESCRIPTION, function(s)
            RunConsoleCommand("rp", "warrant" , v:SteamID(), s)
        end)):SetColor(team.GetColor(v:Team()))
    end
end, isCP)


Spacer(function() return LocalPlayer():Team() == TEAM_MAYOR end)



Option(C_LANGUAGE_LOCKDOWN, "icon16/stop.png",
    Request("Комендантский час", "Укажите причину", function(s)
        RunConsoleCommand("rp", "lockdown", s)
    end),
function() return LocalPlayer():Team() == TEAM_MAYOR && !GetGlobalBool('lockdown') && !timer.Exists("spamlock") end)


Option(C_LANGUAGE_UNLOCKDOWN, "icon16/stop.png", function(s)
    RunConsoleCommand("rp", "unlockdown")
end, function() return LocalPlayer():Team() == TEAM_MAYOR && GetGlobalBool('lockdown') end)


Option("Запустить лотерею", "icon16/money_dollar.png",
    Request("Запустить лотерею", "Введите сумму вложения для запуска лотереи ($1,000 - $1,000,000)", function(s)
        RunConsoleCommand("rp", "lottery", s)
    end),
function() return LocalPlayer():Team() == TEAM_MAYOR end)


Option("Оповещение городу", "icon16/sound.png",
    Request("Оповещение городу", "Введите сообщение", function(s)
        RunConsoleCommand("say", "/broadcast " .. s)
    end),
function() return LocalPlayer():Team() == TEAM_MAYOR end)

Option("Выдать лицензию (2000$)", "icon16/application.png", function(s)
    RunConsoleCommand("say", "/givelicense")
end, function() return LocalPlayer():Team() == TEAM_MAYOR end)

Option("Изменить законы", "icon16/application_add.png", function(s)
    RunConsoleCommand("LawEditor")
end, function() return LocalPlayer():Team() == TEAM_MAYOR end)


Spacer()

Option("Админ-мод", "icon16/shield.png", function()
    RunConsoleCommand("ba", "adminmode")
end, function() return LocalPlayer():HasAccess('h') end)

local adminmenu = {
    {'logs', 'Логи'},
    {'menu', 'Админ-панель'},
    {'sit', 'Админ-зона'}

}

SubMenu("Админ-меню", "icon16/shield_go.png", function(self)
    for k, v in ipairs(adminmenu) do
            self:AddOption(v[2], function()

          RunConsoleCommand('ba', v[1])
            end)
    end
end, function() return LocalPlayer():IsAdmin() or LocalPlayer():HasAccess('m') end)

Option("Позвать администратора", "icon16/flag_red.png", Request("Позвать администратора", "Опишите причину", function(s)
    RunConsoleCommand("say", "/report " .. s)
end))

Option("Меню анимаций", "icon16/user_add.png", function(s)
    MoodMenu()
end, function() return LocalPlayer():HasMCraftsItem("anim_set") end)

Option("Меню моделей", "icon16/user_add.png", function(s)
    MCrafts.OpenModelMenu()
end)

Option("Меню эффектов", "icon16/user_add.png", function(s)
    RunConsoleCommand( 'mae', 'menu' )
end)

Option("Меню питомцев", "icon16/user_add.png", function(s)
    MCrafts.OpenPetMenu()
end)

Option("Выдать доступ к пропам", "icon16/plugin_add.png", function()

   rp.pp.SharePropMenu()

end)

Spacer()



Spacer()

Option("Меню уровней", "icon16/ruby.png", function()
    RunConsoleCommand("levels_menu")
end)

/* DO NOT EDIT STUFF BELOW THIS POINT UNLESS YOU KNOW WHAT YOU ARE DOING */

local menu
local cmenu_enabled = false
hook.Add("OnContextMenuOpen", "CMenuOnContextMenuOpen", function()
    if not g_ContextMenu:IsVisible() then
        local orig = g_ContextMenu.Open
        g_ContextMenu.Open = function(self, ...)
            self.Open = orig
            orig(self, ...)

            if not cmenu_enabled then
                hook.Run("CMenuOnContextMenuOpen")
                return
            end

            menu = vgui.Create("CMenuExtension")
            menu:SetDrawOnTop(false)
            if LocalPlayer():IsBanned() or LocalPlayer():IsJailed() then return end

            for k, v in pairs(Menu) do
                if not v.check or v.check() then
                    if v.cmd then
                        menu:AddOption(v.title, isfunction(v.cmd) and v.cmd or function() RunConsoleCommand(v.cmd) end)
                            :SetImage(v.icon)
                    elseif v.func then
                        local m, s = menu:AddSubMenu(v.title)
                        s:SetImage(v.icon)
                        v.func(m)
                    else
                        menu:AddSpacer()
                    end
                end
            end

            menu:Open()
            if context_menu_pos == "bot" then
                menu:CenterHorizontal()
                menu.y = ScrH()
                menu:MoveTo(menu.x, ScrH() - menu:GetTall() - 8, .1, 0)
            elseif context_menu_pos == "right" then
                menu:CenterVertical()
                menu.x = ScrW()
                menu:MoveTo(ScrW() - menu:GetWide() - 8, menu.y, .1, 0)
            elseif context_menu_pos == "left" then
                menu:CenterVertical()
                menu.x = -menu:GetWide()
                menu:MoveTo(8, menu.y, .1, 0)
            else
                menu:CenterHorizontal()
                menu.y = -menu:GetTall()
                menu:MoveTo(menu.x, 30 + 8, .1, 0)
            end


            menu:MakePopup()
            hook.Run("CMenuOnContextMenuOpen")
        end
    end
end)

hook.Add("CloseDermaMenus", "CMenuCloseDermaMenus", function()
    if menu && menu:IsValid() then
        menu:MakePopup()
    end
end)

hook.Add("OnContextMenuClose", "CMenuOnContextMenuClose", function()
    if not IsValid(menu) then return end
    menu:Remove()
end)



local f = RegisterDermaMenuForClose

local PANEL = {}

AccessorFunc(PANEL, "m_bBorder", "DrawBorder")
AccessorFunc(PANEL, "m_bDeleteSelf", "DeleteSelf")
AccessorFunc(PANEL, "m_iMinimumWidth", "MinimumWidth")
AccessorFunc(PANEL, "m_bDrawColumn", "DrawColumn")
AccessorFunc(PANEL, "m_iMaxHeight", "MaxHeight")

AccessorFunc(PANEL, "m_pOpenSubMenu", "OpenSubMenu")



function PANEL:Init()
    self:SetIsMenu(true)
    self:SetDrawBorder(true)
    self:SetDrawBackground(true)
    -- self:SetMinimumWidth(100)
    self:SetMinimumWidth(ww(336))
    self:SetDrawOnTop(true)
    -- self:SetWide(ww(336))
    -- self:SetMaxWidth(ww(336))
    self:SetMaxHeight(ScrH() * 0.9)
    self:SetDeleteSelf(true)

    self:SetPadding(0)
end

function PANEL:AddPanel(pnl)
    self:AddItem(pnl)
    pnl.ParentMenu = self
end

function PANEL:AddOption(strText, funcFunction)
    local pnl = vgui.Create("CMenuOption", self)
    pnl:SetMenu(self)
    pnl:SetText(strText)
    pnl:SetTextColor(Color(255, 255, 255, 255))
    pnl:SetFont("donate.regular.16")
    if (funcFunction) then pnl.DoClick = funcFunction end

    self:AddPanel(pnl)

    return pnl
end

function PANEL:AddCVar(strText, convar, on, off, funcFunction)
    local pnl = vgui.Create("DMenuOptionCVar", self)
    pnl:SetMenu(self)
    pnl:SetText(strText)
    pnl:SetTextColor(Color(255, 255, 255, 255))
    pnl:SetFont("contextmenu")
    if (funcFunction) then pnl.DoClick = funcFunction end

    pnl:SetConVar(convar)
    pnl:SetValueOn(on)
    pnl:SetValueOff(off)

    self:AddPanel(pnl)

    return pnl
end

function PANEL:AddSpacer(strText, funcFunction)
    local pnl = vgui.Create("DPanel", self)
    pnl.Paint = function(p, w, h)
        surface.SetDrawColor(color_white:WithAlpha(0.12))
        surface.DrawRect(0, 0, w, h)
    end

    pnl:SetTall(1)
    self:AddPanel(pnl)

    return pnl
end

function PANEL:AddSubMenu(strText, funcFunction)
    local pnl = vgui.Create("CMenuOption", self)
    local SubMenu = pnl:AddSubMenu(strText, funcFunction)

    pnl:SetText(strText)
    pnl:SetTextColor(Color(255, 255, 255, 255))
    pnl:SetFont("donate.regular.16")
    if (funcFunction) then pnl.DoClick = funcFunction end

    self:AddPanel(pnl)

    return SubMenu, pnl
end

function PANEL:Hide()
    local openmenu = self:GetOpenSubMenu()
    if (openmenu) then
        openmenu:Hide()
    end

    self:SetVisible(false)
    self:SetOpenSubMenu(nil)
end

function PANEL:OpenSubMenu(item, menu)
    local openmenu = self:GetOpenSubMenu()
    if (IsValid(openmenu)) then
        if (menu && openmenu == menu) then return end

        self:CloseSubMenu(openmenu)
    end

    if (! IsValid(menu)) then return end

    local x, y = item:LocalToScreen(self:GetWide(), 0)
    menu:Open(x - 3, y, false, item)

    self:SetOpenSubMenu(menu)
end

function PANEL:CloseSubMenu(menu)
    menu:Hide()
    self:SetOpenSubMenu(nil)
end

function PANEL:Paint(w, h)
    -- if (! self:GetDrawBackground()) then return end
    RNDX.Draw(8, 0, 0, w, h, nil, RNDX.BLUR + RNDX.SHAPE_FIGMA)
    RNDX.Draw(8, 0, 0, w, h, HexColor('#2020207A'):WithAlpha(0.48), RNDX.SHAPE_FIGMA)
    RNDX.DrawOutlined(8, 0, 0, w, h, color_white:WithAlpha(0.24), 1, RNDX.SHAPE_FIGMA)

    -- draw.OutlinedBox(0, 0, w, h, paint1, color_white:WithAlpha(0.24))
end

function PANEL:ChildCount()
    return #self:GetCanvas():GetChildren()
end

function PANEL:GetChild(num)
    return self:GetCanvas():GetChildren()[num]
end

function PANEL:PerformLayout()
    local w = self:GetMinimumWidth()

    for k, pnl in pairs(self:GetCanvas():GetChildren()) do
        pnl:PerformLayout()
        w = math.max(w, pnl:GetWide())
    end

    self:SetWide(w)

    local y = 0

    for k, pnl in pairs(self:GetCanvas():GetChildren()) do
        pnl:SetWide(w)
        pnl:SetPos(0, y)
        pnl:InvalidateLayout(true)

        y = y + pnl:GetTall()
    end

    y = math.min(y, self:GetMaxHeight())

    self:SetTall(y)

    derma.SkinHook("Layout", "Menu", self)

    DScrollPanel.PerformLayout(self)
end

function PANEL:Open(x, y, skipanimation, ownerpanel)
    local maunal = x and y

    x = x or gui.MouseX()
    y = y or gui.MouseY()

    local OwnerHeight = 0
    local OwnerWidth = 0

    if (ownerpanel) then
        OwnerWidth, OwnerHeight = ownerpanel:GetSize()
    end

    self:PerformLayout()

    local w = self:GetWide()
    local h = self:GetTall()

    self:SetSize(w, h)


    if (y + h > ScrH()) then y = ((maunal and ScrH()) or (y + OwnerHeight)) - h end
    if (x + w > ScrW()) then x = ((maunal and ScrW()) or x) - w end
    if (y < 1) then y = 1 end
    if (x < 1) then x = 1 end

    -- self:SetPos(x, y) // old
    self:SetPos(ww(358), y)
    self:MakePopup()
    self:SetVisible(true)

    self:SetKeyboardInputEnabled(false)
end

function PANEL:OptionSelectedInternal(option)
    self:OptionSelected(option, option:GetText())
end

function PANEL:OptionSelected(option, text)

end

function PANEL:ClearHighlights()
    for k, pnl in pairs(self:GetCanvas():GetChildren()) do
        pnl.Highlight = nil
    end
end

function PANEL:HighlightItem(item)
    for k, pnl in pairs(self:GetCanvas():GetChildren()) do
        if (pnl == item) then
            pnl.Highlight = true
        end
    end
end

function PANEL:GenerateExample(ClassName, PropertySheet, Width, Height)

end

derma.DefineControl("CMenuExtension", "ContxtMenuC", PANEL, "DScrollPanel")

local PANEL = {}

AccessorFunc(PANEL, "m_pMenu", "Menu")
AccessorFunc(PANEL, "m_bChecked", "Checked")
AccessorFunc(PANEL, "m_bCheckable", "IsCheckable")

function PANEL:Init()
    self:SetContentAlignment(4)
    self:SetTextInset(30, 0)
    self:SetTextColor(Color(0, 0, 0))
    self:SetChecked(false)
end

function PANEL:SetSubMenu(menu)
    self.SubMenu = menu

    if (! self.SubMenuArrow) then
        self.SubMenuArrow = vgui.Create("DPanel", self)
        self.SubMenuArrow.Paint = function(panel, w, h)
            local rightarrow = {
                { x = 5,     y = 3 },
                { x = w - 5, y = h / 2 },
                { x = 5,     y = h - 3 }
            }
            surface.SetDrawColor(255, 255, 255, 255)
            draw.NoTexture()
            surface.DrawPoly(rightarrow)
        end
    end
end

function PANEL:AddSubMenu()
    if (! self) then CloseDermaMenus() end
    local SubMenu = vgui.Create("CMenuExtension", self)
    SubMenu:SetVisible(false)
    SubMenu:SetParent(self)
    SubMenu.Paint = function(p, w, h)
        RNDX.Draw(8, 0, 0, w, h, nil, RNDX.BLUR + RNDX.SHAPE_FIGMA)
        RNDX.Draw(8, 0, 0, w, h, HexColor('#2020207A'):WithAlpha(0.48), RNDX.SHAPE_FIGMA)
        RNDX.DrawOutlined(8, 0, 0, w, h, color_white:WithAlpha(0.24), 1, RNDX.SHAPE_FIGMA)
        -- draw.OutlinedBox(0, 0, w, h, paint1, color_white:WithAlpha(0.24))
    end

    self:SetSubMenu(SubMenu)

    return SubMenu
end

function PANEL:OnCursorEntered()
    if (IsValid(self.ParentMenu)) then
        self.ParentMenu:OpenSubMenu(self, self.SubMenu)
        return
    end

    if ! IsValid(self:GetParent()) then return end
    if ! self:GetParent().OpenSubMenu then return end

    self:GetParent():OpenSubMenu(self, self.SubMenu)
end

function PANEL:OnCursorExited()
end

function PANEL:Paint(w, h)
    if self:IsHovered() then
        RNDX.Draw(8, 0, 0, w, h, color_white:WithAlpha(0.12), RNDX.SHAPE_FIGMA)
        -- draw.OutlinedBox(0, 0, w, h, paint1, color_white:WithAlpha(0.24))
    end
    return false
end

function PANEL:OnMousePressed(mousecode)
    self.m_MenuClicking = true

    DButton.OnMousePressed(self, mousecode)
end

function PANEL:OnMouseReleased(mousecode)
    DButton.OnMouseReleased(self, mousecode)

    if (self.m_MenuClicking && mousecode == MOUSE_LEFT) then
        self.m_MenuClicking = false
        CloseDermaMenus()
    end
end

function PANEL:DoRightClick()
    if (self:GetIsCheckable()) then
        self:ToggleCheck()
    end
end

function PANEL:DoClickInternal()
    if (self:GetIsCheckable()) then
        self:ToggleCheck()
    end

    if (self.m_pMenu) then
        self.m_pMenu:OptionSelectedInternal(self)
    end
end

function PANEL:ToggleCheck()
    self:SetChecked(! self:GetChecked())
    self:OnChecked(self:GetChecked())
end

function PANEL:OnChecked(b)
end

function PANEL:PerformLayout()
    self:SizeToContents()
    self:SetWide(self:GetWide() + 30)

    local w = math.max(self:GetParent():GetWide(), self:GetWide())

    self:SetSize(w, hh(26))

    if (self.SubMenuArrow) then
        self.SubMenuArrow:SetSize(15, 15)
        self.SubMenuArrow:CenterVertical()
        self.SubMenuArrow:AlignRight(4)
    end

    DButton.PerformLayout(self)
end

function PANEL:GenerateExample()

end

derma.DefineControl("CMenuOption", "ContxtMenuD", PANEL, "DButton")


