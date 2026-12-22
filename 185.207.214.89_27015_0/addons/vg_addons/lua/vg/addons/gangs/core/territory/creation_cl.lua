-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/territory/creation_cl.lua
local gangs = vg.addons.gangs
local config = gangs.config
local territory = gangs.territory

local sh = vg.screenScale

local roundedBox = vg.roundedBox

territory.points = territory.points or {}

function territory.addPoint()
    if IsValid(territory.menu) then return end

    local trace = LocalPlayer():GetEyeTrace()
    if not trace.Hit then return end

    if territory.placingFlag then
        territory.flag = trace.HitPos

        return
    end

    if #territory.points >= config.territory.maxPoints then return end

    territory.points[#territory.points + 1] = trace.HitPos
end

function territory.removePoint()
    if IsValid(territory.menu) then return end

    if territory.placingFlag then
        territory.placingFlag = false
        territory.movingZone = nil
        territory.flag = nil

        return
    end

    local count = #territory.points
    if count == 0 then return end

    territory.points[count] = nil
end

function territory.clearPoints()
    if IsValid(territory.menu) then return end

    territory.points = {}
    territory.flag = nil
    territory.placingFlag = false
    territory.movingZone = nil
end

local function zoneToMove()
    local ply = LocalPlayer()

    local ent = ply:GetEyeTrace().Entity
    if IsValid(ent) and ent:GetClass() == 'vg_gangs_flag' then
        return territory.get(ent:GetTerritory())
    end

    local pos = ply:GetPos()

    for _, zone in pairs(territory.list) do
        if #zone.points < 3 or not zone:IsInside(pos) then continue end

        return zone
    end
end

function territory.startFlagMove()
    local zone = zoneToMove()
    if not zone then return end

    territory.movingZone = zone.id
    territory.placingFlag = true
    territory.flag = zone:GetFlagPos()
end

function territory.saveFlag()
    local id = territory.movingZone
    local flag = territory.flag

    territory.movingZone = nil
    territory.placingFlag = false
    territory.flag = nil

    if not id or not flag then return end

    net.Start('vg.gangs.territory.flag')
        net.WriteUInt(id, 11)
        net.WriteVector(flag)
    net.SendToServer()
end

function territory.finish()
    if IsValid(territory.menu) then return end

    if territory.movingZone then
        territory.saveFlag()

        return
    end

    if #territory.points == 0 then
        territory.startFlagMove()

        return
    end

    if #territory.points < 3 then return end

    if not territory.placingFlag then
        local trace = LocalPlayer():GetEyeTrace()
        if not trace.Hit then return end

        territory.placingFlag = true
        territory.flag = trace.HitPos

        return
    end

    territory.openMenu()
end

function territory.openMenu()
    local points = {}
    for i = 1, #territory.points do
        points[i] = territory.points[i]
    end

    local flag = territory.flag or points[1]

    local mainFrame = vgui.Create('EditablePanel')
    mainFrame:SetSize(ScrW(), ScrH())
    mainFrame:SetAlpha(0)
    mainFrame:AlphaTo(255, 0.2)
    mainFrame:MakePopup()

    territory.menu = mainFrame

    function mainFrame:Paint(w, h)
        roundedBox(0, 0, 0, w, h, vg.color('000000', 30))
    end

    function mainFrame:OnKeyCodeReleased(key)
        if key == KEY_ESCAPE then
            self:Close()
        end
    end

    function mainFrame:Close()
        self:AlphaTo(0, 0.2, 0, function(_, self)
            self:Remove()
        end)
    end

    local frame = mainFrame:Add('vg.frame')
    frame:SetSize(sh(468), sh(330))
    frame:SetRounded(14)
    frame:SetBlur(true)
    frame:SetOutlineWidth(1)
    frame:SetColors({
        default = vg.color('202020', 94),
        circle = { vg.color('34AAFF', 18), vg.color('202020', 0) },
        outline = vg.color('FFFFFF', 6)
    })
    frame:RunAnimation()
    frame:Padding(sh(28))

    function frame:Close()
        mainFrame:Close()
        self:MoveTo(self:GetX(), ScrH(), 0.2)
        self:AlphaTo(0, 0.2)
    end

    local title = frame:Add('vg.label')
    title:Dock(TOP)
    title:SetInfo('Новая территория', vg.font('Actay Wide', 'Bd', 22))
    title:SetGap(sh(6))

    local font = vg.font('Actay', 'Light', 14)
    local lines = vg.wrap(font, 'Задайте название района, доход в очках и цвет незанятой зоны.', sh(410))

    for i = 1, #lines do
        local line = frame:Add('vg.label')
        line:Dock(TOP)
        line:SetInfo(lines[i], font)
        line:SetColor(vg.color('FFFFFF', 50))

        if i == #lines then
            line:SetGap(sh(18))
        end
    end

    local panel = frame:Add('Panel')
    panel:Dock(TOP)
    panel:SetTall(sh(62))
    panel:SetGap(sh(8))
    panel:Padding(sh(16), sh(10), sh(16), sh(12))
    function panel:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local label = panel:Add('vg.label')
    label:Dock(TOP)
    label:SetInfo('Название района', vg.font('Actay', 'Light', 12))
    label:SetColor(vg.color('FFFFFF', 50))

    local zone = panel:Add('vg.textEntry')
    zone:Dock(FILL)
    zone:SetInfo('Криминальный район', vg.font('Actay Wide', 'Bd', 16), 0, color_white)
    function zone:Paint() end

    local panel = frame:Add('Panel')
    panel:Dock(TOP)
    panel:SetTall(sh(62))
    panel:SetGap(sh(8))
    panel:Padding(sh(16), sh(10), sh(16), sh(12))
    function panel:Paint(w, h)
        roundedBox(8, 0, 0, w, h, vg.color('FFFFFF', 3))
    end

    local label = panel:Add('vg.label')
    label:Dock(TOP)
    label:SetInfo('Очки банды за выплату', vg.font('Actay', 'Light', 12))
    label:SetColor(vg.color('FFFFFF', 50))

    local income = panel:Add('vg.textEntry')
    income:Dock(FILL)
    income:SetInfo(tostring(config.territory.defaultIncome), vg.font('Actay Wide', 'Bd', 16), 0, color_white)
    function income:Paint() end

    income.textEntry:SetNumeric(true)

    local create = frame:Add('vg.button')
    create:Dock(BOTTOM)
    create:SetTall(sh(52))
    create:SetRounded(8)
    create:SetAlignment(vg.ALIGN_PANEL_CENTER)
    create:SetInfo(vg.font('Actay Wide', 'Bd', 15), 'Создать территорию')
    create:SetLerped({
        default = vg.color('34AAFF', 10),
        hovered = vg.color('34AAFF')
    })
    create:SetLerped({
        default = vg.color('34AAFF'),
        hovered = vg.color('1E1E1E')
    }, 'info')
    create:HandleAppearance(false)

    function create:DoClick()
        net.Start('vg.gangs.territory.create')
            net.WriteString(zone:GetValue())
            net.WriteUInt(math.floor(tonumber(income:GetValue()) or 0), 32)
            net.WriteVector(flag)
            net.WriteUInt(#points, 5)

            for i = 1, #points do
                net.WriteVector(points[i])
            end
        net.SendToServer()

        territory.points = {}
        territory.flag = nil
        territory.placingFlag = false

        frame:Close()
    end
end

concommand.Add('gangs_territory_pos', function()
    local pos = LocalPlayer():GetPos()

    MsgN(string.format('[gangs] map corner: X=%.0f Y=%.0f Z=%.0f', pos.x, pos.y, pos.z))
end)

