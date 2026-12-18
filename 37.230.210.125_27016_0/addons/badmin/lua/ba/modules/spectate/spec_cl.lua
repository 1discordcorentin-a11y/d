-- oink.industries
-- lua source: addons/badmin/lua/ba/modules/spectate/spec_cl.lua
--CVARS
CreateClientConVar('TraceVis', '0', true)
CreateClientConVar('DownKeysVis', '0', true)
CreateClientConVar('SetDrawSpecDist', '0', true)
CreateClientConVar('ThirdpersonEnable', '0', false)
CreateClientConVar('FullBrightEnable', '0', false)
CreateClientConVar('SpecPanelPosX', '0', true)
CreateClientConVar('SpecPanelPosY', '0', true)

--FONTS
surface.CreateFont('SpecUI1', {
    size = 14,
    weight = 600,
    antialias = true,
    shadow = true,
    font = 'Tahoma'
})

surface.CreateFont('SpecUI2', {
    size = 12,
    weight = 800,
    antialias = true,
    shadow = true,
    font = 'Tahoma'
})

surface.CreateFont('SpecUI3', {
    size = 16,
    weight = 400,
    antialias = true,
    font = 'Tahoma'
})

--GLOBAL
local stopSpectating, startFreeRoam
isSpectating = false
roamPos = Vector(0)
local specEnt
local ply = LocalPlayer()
local thirdperson = true
local isRoaming = false
local roamVelocity = Vector(0)
local specMenu
local checkBoxMat = Material('materials/icon16/tick.png')

--TBLS
local down_keys = {}
local bulletTracers = {}
local view = {}
local keysDown = {}
local linesToDraw = {}
local visT = {}

--VARS
local thirdPersonDistance = 100
local drawDist = GetConVar('SetDrawSpecDist'):GetFloat() ~= 0 and GetConVar('SetDrawSpecDist'):GetFloat() or 3500 * 3500
local scrh = ScrH() / 2
local scrw = ScrW() / 2
local maxSymb = 19
local LineMat = Material('cable/new_cable_lit')
local tracerLineMat = Material('cable/redlaser')

--COLORS
local backColor = Color(14, 14, 24, 170)
local forgeColor = Color(255, 255, 255)
local red = Color(200, 0, 0, 180)

local function getSpecEnt()
    if isSpectating and not isRoaming then
        return IsValid(specEnt) and specEnt or nil
    else
        return nil
    end
end

local function specEntIsPlayer()
    return specEnt and specEnt:IsValid() and specEnt:IsPlayer()
end

local function spectatorIsNabor()
    return LocalPlayer():IsNabor()
end

local function spectatorIsAdmin()
    return LocalPlayer():HasFlag('x')
end

local function spectatorIsHeadStaff()
    return LocalPlayer():IsHeadStaff() or LocalPlayer():SteamID() == 'STEAM_0:1:237227945'
end

-- [fastrp] SteamID64 ботов-аккаунтов: приходит с сервера на старте слежки (spec_sv.lua),
-- скрыты от всех, включая рутов и старший состав.
local hiddenBots = {}
net.Receive('ba_SpecBots', function()
    hiddenBots = {}
    for _ = 1, net.ReadUInt(10) do hiddenBots[net.ReadString()] = true end
end)

local function targetIsHiddenBot(target)
    return IsValid(target) and target:IsPlayer() and hiddenBots[target:SteamID64()] == true
end

local function addDrawDist(pl, cmd, args)
    if pl then
        local dist = tonumber(args[1])
        local cnv = GetConVar('SetDrawSpecDist'):GetFloat()
        local num = math.Round(cnv * 0.04445 / 1000)
        if not (isnumber(dist)) then print(num, 'м') return end
        if args[2] then return end

        drawDist = dist * 1000
    else
        drawDist = drawDist * 1.5
    end

    local cnv = GetConVar('SetDrawSpecDist')
    cnv:SetFloat(drawDist)
end

local function decDrawDist(pl, cmd, args)
    drawDist = drawDist / 1.5

    local cnv = GetConVar('SetDrawSpecDist')
    cnv:SetFloat(drawDist)
end

local function getThirdPersonPos(ent)
    local aimvector = LocalPlayer():GetAimVector()
    local startPos = ent:IsPlayer() and ent:GetShootPos() or ent:LocalToWorld(ent:OBBCenter())
    local endpos = startPos - aimvector * thirdPersonDistance

    local tracer = {
        start = startPos,
        endpos = endpos,
        filter = specEnt
    }

    local trace = util.TraceLine(tracer)
    return trace.HitPos + trace.HitNormal * 10
end

local function getCalcView()
    if not isRoaming then
        if thirdperson then
            view.origin = getThirdPersonPos(specEnt)
            view.angles = LocalPlayer():EyeAngles()
        else
            view.origin = specEnt:IsPlayer() and specEnt:GetShootPos() or specEnt:LocalToWorld(specEnt:OBBCenter())
            view.angles = specEnt:IsPlayer() and specEnt:EyeAngles() or specEnt:GetAngles()
        end

        roamPos = view.origin
        view.drawviewer = false

        return view
    end

    view.origin = roamPos
    view.angles = LocalPlayer():EyeAngles()
    view.drawviewer = true

    return view
end

local function specCalcView(ply, origin, angles, fov)
    if not IsValid(specEnt) and not isRoaming then
        if not spectatorIsNabor() then stopSpectating() return end
        startFreeRoam()
        return
    end

    view = getCalcView()

    if IsValid(specEnt) then
        specEnt:SetNoDraw(not thirdperson)

        if specEnt:IsPlayer() then
            local activeWeapon = specEnt:GetActiveWeapon()
            if activeWeapon:IsValid() then activeWeapon:SetNoDraw(not thirdperson) end
        end
    end

    return view
end

local function findNearestObject()
    local aimvec = LocalPlayer():GetAimVector()
    local fromPos = not isRoaming and IsValid(specEnt) and specEnt:EyePos() or roamPos
    local lookingAt = util.QuickTrace(fromPos, aimvec * 5000, LocalPlayer())

    if IsValid(lookingAt.Entity) then
        local camPos = getCalcView().origin
        local visible = camPos:DistToSqr(lookingAt.Entity:GetPos()) < drawDist
        if not visible then return end
        if lookingAt.Entity:IsPlayer() and lookingAt.Entity:IsHeadStaff() and not spectatorIsHeadStaff() then return end
        if targetIsHiddenBot(lookingAt.Entity) then return end

        return lookingAt.Entity 
    end

    local foundPly, foundDot = nil, 0
    for _, ply in ipairs(player.GetAll()) do
        local camPos = getCalcView().origin
        local visible = camPos:DistToSqr(ply:GetPos()) < drawDist
        if not visible then continue end
        if ply == LocalPlayer() or ply:IsHeadStaff() and not spectatorIsHeadStaff() then continue end
        if targetIsHiddenBot(ply) then continue end

        local pos = ply:GetShootPos()
        local dot = (pos - fromPos):GetNormalized():Dot(aimvec)

        if dot < 0.97 then continue end
        if dot < foundDot then continue end

        local trace = util.QuickTrace(fromPos, pos - fromPos, ply)
        if trace.Hit then continue end

        foundPly, foundDot = ply, dot
    end

    return foundPly
end

local function spectateLookingAt()
    local obj = findNearestObject()
    if not IsValid(obj) then return end

    if obj:IsPlayer() then
        if targetIsHiddenBot(obj) then return end
        if obj:IsHeadStaff() and (not spectatorIsHeadStaff()) then
            return
        elseif obj:IsHeadStaff() and spectatorIsHeadStaff() then
            RunConsoleCommand('ba_SpecUpdate', obj:SteamID())
        elseif LocalPlayer():GetImmunity() >= obj:GetImmunity() then
            RunConsoleCommand('ba', 'spectate', obj:SteamID())
        else
            return
        end

        visT[obj] = true
    end

    specEnt = obj
    isRoaming = false

    if specMenu then specMenu:Remove() end
    specMenu = vgui.Create('ba_SpecMenuUI')
end

local allowBinds = {
    ['+showscores'] = true,
    ['+voicerecord'] = true,
    ['messagemode'] = true,
    ['gm_showspare1'] = true
}

local function specBinds(ply, bind, pressed)
    local key = input.LookupBinding(bind)
    local nabor = spectatorIsNabor()
    local admin = spectatorIsAdmin()
    local head = spectatorIsHeadStaff()

    if nabor then
        if key == 'b' and pressed then
            local cnv = GetConVar('TraceVis')
            local newValue = not cnv:GetBool()
            cnv:SetBool(newValue)

            return true 
        end

        if key == 'v' and pressed then
            local cnv = GetConVar('DownKeysVis')
            local newValue = not cnv:GetBool()
            cnv:SetBool(newValue)

            return true 
        end
    end

    if key == 'f' and pressed then
        if not admin then return end
        local cnv = GetConVar('FullBrightEnable')
        local newValue = not cnv:GetBool()
        cnv:SetBool(newValue)

        return true
    end

    if key == 'F2' and pressed then
        if specEntIsPlayer() then
            SetClipboardText(specEnt:SteamID())
            ply:ChatPrint('Скопирован STEAMID игрока — ' .. specEnt:Nick() ..' (' .. specEnt:SteamID() .. ')')
        end
    end

    if key == 'SPACE' then
        stopSpectating()

        return true
    end

    if key == 'r' then
        if specEntIsPlayer() then
            RunConsoleCommand('ba', 'goto', specEnt:SteamID())
            stopSpectating()
        else
            if not head then return end
            RunConsoleCommand('ba_SpecTpToPos')
            stopSpectating()
        end
    end

    if key == 'MOUSE1' and pressed then
        if nabor then
            if not isRoaming then
                startFreeRoam()
            else
                spectateLookingAt()
            end
        end

        return true 
    end

    if key == 'MOUSE2' and pressed then
        if isRoaming then
            roamPos = roamPos + LocalPlayer():GetAimVector() * 500
            return true
        end
        
        local cnv = GetConVar('ThirdpersonEnable')
        local newValue = not cnv:GetBool()
        cnv:SetBool(newValue)
        thirdperson = not thirdperson

        return true
    end

    if isRoaming or specEnt then
        if allowBinds[bind] then return end

        -- [fastrp] у команды может не быть клавиши: LookupBinding вернёт nil
        if key then keysDown[key] = pressed end
        return true
    end

    if not isRoaming and thirdperson and (key == 'MWHEELDOWN' or key == 'MWHEELUP') then
        thirdPersonDistance = thirdPersonDistance + 10 * (key == 'MWHEELDOWN' and 1 or -1)
    end
end

local function lookingLines()
    if not (linesToDraw[0] or linesToDraw) then return end

    render.SetMaterial(LineMat)

    cam.Start3D(view.origin, view.angles)
        for i = 0, #linesToDraw, 3 do
            if not linesToDraw[i] then continue end
            render.DrawBeam(linesToDraw[i], linesToDraw[i + 1], 4, 0.01, 10, linesToDraw[i + 2])
        end
    cam.End3D()
end

local function gunpos(ply)
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return ply:EyePos() end

    local att = wep:GetAttachment(1)
    if not att then return ply:EyePos() end

    return att.Pos
end

local function specThink()
    local ply = LocalPlayer()

    local pls = player.GetAll()
    local lastPly = 0
    local skip = 0
    for i = 0, #pls - 1 do
        local p = pls[i + 1]
        if not visT[p] then continue end
        if not isRoaming and p == specEnt and not thirdperson then skip = skip + 3 continue end

        local tr = p:GetEyeTrace()
        local sp = gunpos(p)

        local pos = i * 3 - skip

        linesToDraw[pos] = tr.HitPos
        linesToDraw[pos + 1] = sp
        linesToDraw[pos + 2] = team.GetColor(p:Team())
        lastPly = i
    end

    for i = #linesToDraw, lastPly * 3 + 3, -1 do linesToDraw[i] = nil end

    local roamSpeed = 1000
    local aimVec = ply:GetAimVector()
    local direction
    local frametime = RealFrameTime()

    if keysDown['w'] then
        direction = aimVec
    elseif keysDown['s'] then
        direction = -aimVec
    end

    if keysDown['a'] then
        local right = aimVec:Angle():Right()
        direction = direction and (direction - right):GetNormalized() or -right
    elseif keysDown['d'] then
        local right = aimVec:Angle():Right()
        direction = direction and (direction + right):GetNormalized() or right
    end


    if keysDown['SHIFT'] then
        roamSpeed = 2500
    elseif keysDown['ALT'] or keysDown['CTRL'] then
        roamSpeed = 300
    end 

    roamVelocity = (direction or Vector(0, 0, 0)) * roamSpeed
    roamPos = roamPos + roamVelocity * frametime
end

net.Receive('ba_SpecInfoButtonDown', function()
    down_keys = net.ReadTable()
end)

local function DrawKeyButton(text, key, x, y, w, h)
    local rainbow_col = HSVToColor((CurTime() * 50) % 360, 1, 1)
    local color_white = Color(255, 255, 255)
    local color_black = Color(20, 20, 20)
    local color_gray = Color(30, 30, 30)
    local isKeyDown = down_keys and down_keys[key]

    surface.SetDrawColor(isKeyDown and rainbow_col or color_gray)
    surface.DrawRect(x, y, w, h)

    local textWidth, textHeight = surface.GetTextSize(text)
    draw.SimpleText('' .. text .. '', 'SpecUI3', x + (w - textWidth) / 2, y + (h - textHeight) / 2, isKeyDown and color_black or color_white)
end

local function AddKeySquare(text, key, x, y, w, h)
    DrawKeyButton(text, key, x, y, w, h)
end

local function AddKeyRectangle(text, key, x, y)
    DrawKeyButton(text, key, x, y, 24, 24)
end

local function AddKeyRectangleMouse(text, key, x, y, w, h)
    DrawKeyButton(text, key, x, y, w, h)
end

local function DrawPlayerInfo(ply, pos, targ)
    local teamColor = team.GetColor(ply:Team())

    local nick = ply:Nick()
    nick = #nick > maxSymb and nick:sub(1, maxSymb) or nick
    local stm = ply:SteamID():sub(7)
    local health = ply:Health()
    local armor = ply:Armor()
    local group = ply:GetUserGroup():upper()
    local activeWeapon = ply:GetActiveWeapon()
    local weapon = activeWeapon:IsValid() and activeWeapon:GetPrintName() or 'Нету'
    draw.RoundedBox(8, pos.x + 17, pos.y - 120, 125, 75, backColor)

    draw.SimpleText(nick, 'SpecUI2', pos.x + 22, pos.y - 118, forgeColor)
    draw.SimpleText('(' .. stm .. ')', 'SpecUI2', pos.x + 20, pos.y - 105, forgeColor)
    draw.SimpleText(group, 'SpecUI2', pos.x + 22, pos.y - 92, forgeColor)

    draw.SimpleText(health, 'SpecUI2', pos.x + 21, pos.y - 80, Color(200, 12, 12))
    draw.SimpleText(' ХП | ', 'SpecUI2', pos.x + 21 + surface.GetTextSize(health), pos.y - 80, Color(200, 12, 12))

    draw.SimpleText(armor, 'SpecUI2', pos.x + 21 + surface.GetTextSize(health .. ' ХП | '), pos.y - 80, Color(45, 117, 224))
    draw.SimpleText(' БР', 'SpecUI2', pos.x + 21 + surface.GetTextSize(health .. ' ХП | ' .. armor), pos.y - 80, Color(45, 117, 224))

    draw.SimpleText(weapon, 'SpecUI2', pos.x + 22, pos.y - 68, forgeColor)

    draw.RoundedBoxEx(8, pos.x + 17, pos.y - 52, 125, 7, Color(teamColor.r, teamColor.g, teamColor.b, 150), false, false, true, true)
end

local function DrawClick(target)
    local center = target:LocalToWorld(target:OBBCenter())
    local eyeAng = EyeAngles()
    local rightUp = eyeAng:Right() * 16 + eyeAng:Up() * 36
    local topRight = (center + rightUp):ToScreen()
    local bottomLeft = (center - rightUp):ToScreen()

    draw.RoundedBox(8, bottomLeft.x, bottomLeft.y + 12, 86, 20, backColor)
    draw.SimpleText('ЛКМ - следить', 'SpecUI2', bottomLeft.x + 5, bottomLeft.y + 15, forgeColor)
end

local function drawSpec()
    if not isRoaming and specEntIsPlayer() then
        if spectatorIsNabor() then
            local cnv = GetConVar('DownKeysVis')
            if cnv:GetBool() then
                AddKeyRectangle('W', IN_FORWARD, scrw - 180, scrh * 1.83)
                AddKeyRectangle('A', IN_MOVELEFT, scrw - 204, scrh * 1.83  + 24)
                AddKeyRectangle('S', IN_BACK, scrw - 180, scrh * 1.83  + 24)
                AddKeyRectangle('D', IN_MOVERIGHT, scrw - 156, scrh * 1.83  + 24)
                AddKeySquare('SHIFT', IN_SPEED, scrw - 115, scrh * 1.83, 63, 24)
                AddKeySquare('CTRL', IN_DUCK, scrw - 115, scrh * 1.83 + 24, 42, 24)
                AddKeySquare('SPACE', IN_JUMP, scrw - 73, scrh * 1.83 + 24, 100, 24)
                AddKeyRectangleMouse('LMB', IN_ATTACK, scrw + 44, scrh * 1.83 + 24, 37, 24)
                AddKeyRectangleMouse('RMB', IN_ATTACK2, scrw + 81, scrh * 1.83 + 24, 37, 24)
            end
        end
    end

    local target = findNearestObject()
    local pls = player.GetAll()

    for i = 1, #pls do
        local player = pls[i]
        if not isRoaming and player == specEnt then continue end
        if player:IsHeadStaff() and not LocalPlayer():IsHeadStaff() then continue end
        if targetIsHiddenBot(player) then continue end

        local pos = player:GetShootPos():ToScreen()
        if not pos.visible then continue end
        local camPos = getCalcView().origin
        local visible = camPos:DistToSqr(player:GetPos()) <= drawDist

        if visible then
            DrawPlayerInfo(player, pos)
            visT[player] = true
        else
            visT[player] = false
        end
    end

    if target and isRoaming then DrawClick(target) end
end

local function drawTracerLines()
    if not (isSpectating and spectatorIsNabor()) then return end

    for i, data in pairs(bulletTracers) do
        if CurTime() - bulletTracers[i].time > 3 then bulletTracers[i] = nil end
        render.SetMaterial(tracerLineMat)
        render.DrawBeam(data.startPos, data.hitPos, 5, 0, 12, Color(255, 0, 0))
    end 
end

local function fullBrightOn()
    if not spectatorIsAdmin() then return end
    local cnv = GetConVar('FullBrightEnable')
    if not cnv:GetBool() then return end

    render.SetLightingMode(1)
end

local function fullBrightOff()
    render.SetLightingMode(0)
end

local function getTacerPos()
    local cnv = GetConVar('TraceVis'):GetBool()
    if not cnv then return end

    local hitPos = net.ReadVector()
    local startPos = net.ReadVector()

    table.insert(bulletTracers, {
        startPos = startPos,
        hitPos = hitPos,
        time = CurTime()
    })
end

function startFreeRoam()
    if specEntIsPlayer() then
        roamPos = thirdperson and getThirdPersonPos(specEnt) or specEnt:GetShootPos()
        specEnt:SetNoDraw(false)
        visT[specEnt] = false
    else
        if IsValid(specEnt) then specEnt:SetNoDraw(false) end
        roamPos = isSpectating and roamPos or LocalPlayer():GetShootPos()
    end

    specEnt = nil
    isRoaming = true
    keysDown = {}
    if specMenu then specMenu:Remove() end
    specMenu = vgui.Create('ba_SpecMenuUI')
end

function startSpectate()
    isRoaming = net.ReadBool()
    specEnt = net.ReadEntity()
    specEnt = IsValid(specEnt) and specEnt or nil

    if isRoaming then startFreeRoam() end

    keysDown = {}

    hook.Add('CalcView', 'ba_SpecCalcView', specCalcView)
    hook.Add('PlayerBindPress', 'ba_SpecPlayerBindPress', specBinds)
    hook.Add('ShouldDrawLocalPlayer', 'ba_SpecShouldDraw', function() return isRoaming or thirdperson end)
    hook.Add('Think', 'ba_SpecThink', specThink)
    hook.Add('HUDPaint', 'ba_SpecDrawHelp', drawSpec)
    hook.Add('RenderScreenspaceEffects', 'ba_SpecDrawLines', lookingLines)
    hook.Add('PostDrawOpaqueRenderables', 'ba_DrawBulletTracers', drawTracerLines)
    hook.Add('PreRender', 'ba_SpecFullBright', fullBrightOn)

    timer.Create('ba_SpecPosUpdate', 0.5, 0, function()
        if not isRoaming then return end

        RunConsoleCommand('ba_SpecPosUpdate', roamPos.x, roamPos.y, roamPos.z)
    end)

    -- [fastrp] новая цель во время слежки (ba spec из свободного полёта): старое меню
    -- собрано под другую цель, без полей игрока — пересоздаём
    if specEnt and not isRoaming then
        if IsValid(specMenu) then specMenu:Remove() end
        specMenu = vgui.Create('ba_SpecMenuUI')
    end
    isSpectating = true
end

net.Receive('ba_SpecStart', startSpectate)
net.Receive('ba_SpecBulletTracer', getTacerPos)

function stopSpectating()
    hook.Remove('CalcView', 'ba_SpecCalcView')
    hook.Remove('PlayerBindPress', 'ba_SpecPlayerBindPress')
    hook.Remove('ShouldDrawLocalPlayer', 'ba_SpecShouldDraw')
    hook.Remove('Think', 'ba_SpecThink')
    hook.Remove('HUDPaint', 'ba_SpecDrawHelp')
    hook.Remove('RenderScreenspaceEffects', 'ba_SpecDrawLines')
    hook.Remove('PreDrawOpaqueRenderables', 'ba_DrawBulletTracers')
    hook.Remove('PreRender', 'ba_SpecFullBright')

    hook.Add('PostRender', fullBrightOff)
    hook.Add('PreDrawHUD', fullBrightOff)

    if IsValid(specEnt) then specEnt:SetNoDraw(false) end

    isSpectating = false
    down_keys = {}
    visT = {}

    RunConsoleCommand('ba_SpecStop')
    timer.Remove('ba_SpecPosUpdate')

    if specMenu then specMenu:Remove() end
end

local PANEL = {}
function PANEL:Init()
    self.buttonspace = 3
    self.buttonxpos = 4
    self.isPanelDragging = false
    self.trAct = GetConVar('TraceVis')
    self.klAct = GetConVar('DownKeysVis')
    self.thEn = GetConVar('ThirdpersonEnable')
    self.thEn:SetBool(false)
    self.fbEn = GetConVar('FullBrightEnable')
    self.fbEn:SetBool(false)
    self.IsNabor = spectatorIsNabor()
    self.IsAdmin = spectatorIsAdmin()
    self.IsHead = spectatorIsHeadStaff()

    self.hSize = (specEntIsPlayer() and (self.IsNabor and 150 or 145)) or 83
    self.xPos = GetConVar('SpecPanelPosX'):GetString() ~= '0' and GetConVar('SpecPanelPosX'):GetString() or ScrW() / 2 + 230
    self.yPos = GetConVar('SpecPanelPosY'):GetString() ~= '0' and GetConVar('SpecPanelPosY'):GetString() or ScrH() - 119

    self:SetSize(225, self.hSize)
    self:SetPos(self.xPos - self:GetWide() / 2, self.yPos - self:GetTall() / 2)
    self:SetTitle('')
    self:ShowCloseButton(false)

    if specEntIsPlayer() then
        self:CreatePanelNickSteamID()
        self:CreatePanelOthers()
        self:AddCheckBox('1-е', self.IsNabor and 3 or 1, self.thEn, 'ХОТКЕЙ (ПКМ)', true)

        if self.IsNabor then
            self:AddCheckBox('ТР', 1, self.trAct, 'ХОТКЕЙ (B)')
            self:AddCheckBox('КЛ', 2, self.klAct, 'ХОТКЕЙ (V)')
            self:CreateButton('➥', function() startFreeRoam() end, 40)
        end

        if self.IsAdmin then
            self:AddCheckBox('ФБ', 4, self.fbEn, 'ХОТКЕЙ (F)')
        end

        self:CreatePlayerButtons()
        self:CreateButton('✛', function() self.isPanelDragging = not self.isPanelDragging end, specEntIsPlayer() and spectatorIsNabor() and 28 or nil)
    elseif specEnt or isRoaming then
        self:CreateSpectatorInfo()
    end

    self:CreateButtonsDrawSpec()
    self:CreateCloseButton()
end

function PANEL:CreatePlayerButtons()
    self:CreateButton('SID (F2)', function() LocalPlayer():ChatPrint('Скопирован STEAMID игрока — ' .. specEnt:Nick() ..' (' .. specEnt:SteamID() .. ')') SetClipboardText(specEnt:SteamID()) end)
    self:CreateButton('ТП (R)', function() RunConsoleCommand('ba', 'goto', specEnt:SteamID()) end)
end

function PANEL:CreateSpectatorInfo()
    local yoffset = 22
    local info1 = self:CreateLabel(self, 5, yoffset, 'SpecUI1', Color(255, 255, 255))
    info1:SetText('ПКМ: вперед')
    info1:SizeToContents()
    yoffset = yoffset + 20

    local info2 = self:CreateLabel(self, 5, yoffset, 'SpecUI1', Color(255, 255, 255))
    info2:SetText('SPACE: остановить слежку')
    info2:SizeToContents()
    yoffset = yoffset + 20

    if self.IsHead then
        self:CreateButton('✛', function() self.isPanelDragging = not self.isPanelDragging end, 20)
        self:CreateButton('ТП (R)', function() RunConsoleCommand('ba_SpecTpToPos') end) 
        self:CreateButton('ФБ (F)', function() local newValue = not self.fbEn:GetBool() self.fbEn:SetBool(newValue) end, 84)
    elseif self.IsAdmin then
        self:CreateButton('✛', function() self.isPanelDragging = not self.isPanelDragging end, 20)
        self:CreateButton('ФБ (F)', function() local newValue = not self.fbEn:GetBool() self.fbEn:SetBool(newValue) end, self:GetWide() - 31)
    else
        self:CreateButton('✛', function() self.isPanelDragging = not self.isPanelDragging end)
    end
end

function PANEL:CreateCloseButton()
    self.btnClose = self:Add('DButton')
    self.btnClose:SetSize(2, 2)
    self.btnClose:SetPos(self:GetWide() - 35, self:GetTall() / 2)
    self.btnClose:SetText('')
    self.btnClose.Paint = function(pnl, w, h)
        draw.SimpleText('X', 'Default', w / 2 + 5, h / 2 - 3, Color(255, 11, 11), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.btnClose.DoClick = function()
        stopSpectating()
        self:Remove()
    end
end

function PANEL:CreatePanelNickSteamID()
    self.dpanelNickSteamID = self:AddPanel(5, self.IsNabor and self:GetTall() / 4 - 35 or self:GetTall() / 4 - 32, self:GetWide() - 10, self.IsNabor and self:GetTall() / 4 - 7 or self:GetTall() / 4)
    self.lblNick = self:CreateLabel(self.dpanelNickSteamID, 0, 0, 'SpecUI1', Color(255, 255, 255))
    self.lblSteamID = self:CreateLabel(self.dpanelNickSteamID, -1, self.lblNick:GetTall() / 2 + 7, 'SpecUI1', Color(255, 255, 255))
end

function PANEL:CreatePanelOthers()
    self.dpanelOthers = self:AddPanel(5, self:GetTall() / 4 + 4, self:GetWide() - 10, self:GetTall() - 45)
    self.lblGroup = self:CreateLabel(self.dpanelOthers, 0, -3, 'SpecUI1', Color(255, 255, 255))
    self.lblWeapon = self:CreateLabel(self.dpanelOthers, 0, 29, 'SpecUI1', Color(255, 255, 255))
    self.lblHealth = self:CreateInfo(self.dpanelOthers, '', 0, 15, Color(200, 12, 12))
    self.lblArmor = self:CreateInfo(self.dpanelOthers, '', self.dpanelOthers:GetWide() / 5 + 20, 13, Color(45, 117, 224))
    self.lblSpeed = self:CreateInfo(self.dpanelOthers, '', self.dpanelOthers:GetWide() / 2 + 5, 13, Color(12, 178, 12))
    self.lblTeam = self:CreateLabel(self.dpanelOthers, 0, 45, 'SpecUI1', Color(255, 255, 255))
end

function PANEL:CreateButtonsDrawSpec()
    local x = self:GetWide() - 36
    local y = self:GetTall() / 3.5
    self.btnAdd = self:Add('DButton')
    self.btnAdd:SetSize(14, 14)
    self.btnAdd:SetPos(x, y)
    self.btnAdd:SetText('')
    self.btnAdd.Paint = function(pnl, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(100, 96, 165))
        draw.SimpleText('+', 'SpecUI1', 3, -1, Color(255, 255, 255))
        self.btnAdd:SetTooltip('Увеличить дальность прорисовки: ' .. math.Round(drawDist * 0.04445 / 1000) .. ' м')
    end

    self.btnAdd.DoClick = function()
        addDrawDist()
    end

    local x2 = self:GetWide() - 18
    local y2 = self:GetTall() / 3.5
    self.btnDec = self:Add('DButton')
    self.btnDec:SetSize(14, 14)
    self.btnDec:SetPos(x2, y2)
    self.btnDec:SetText('')
    self.btnDec.Paint = function(pnl, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(100, 96, 165))
        draw.SimpleText('-', 'SpecUI1', 5, -1, Color(255, 255, 255))
        self.btnDec:SetTooltip('Уменьшить дальность прорисовки: ' .. math.Round(drawDist * 0.04445 / 1000) .. ' м')
    end

    self.btnDec.DoClick = function()
        decDrawDist()
    end
end

function PANEL:CreateInfo(p, text, x, y, color)
    local label = vgui.Create('DLabel', p)
    label:SetPos(x, y)
    label:SetFont('SpecUI1')
    label:SetTextColor(color)
    label:SetText(text)
    label:SizeToContents()
    return label
end

function PANEL:CreateButton(text, cback, w, h)
    local sizetoW = w or (specEntIsPlayer() and self:GetWide() / 4 + 14) or (not spectatorIsHeadStaff() and self:GetWide() - 8) or (self:GetWide() / 2 - 5)
    local sizetoH = (specEntIsPlayer() and (self.IsNabor and self:GetTall() / 6 - 7 or self:GetTall() / 6 - 4.5)) or (self:GetTall() / 4 - 5)

    local button = self:Add('DButton')
    button:SetSize(sizetoW, sizetoH)
    button:SetPos(self.buttonxpos, self:GetTall() - 23)
    button:SetText('')
    button.Paint = function(self, w, h)
        local hover = self:IsHovered()
        draw.RoundedBox(4, 0, 0, w, h, hover and Color(111, 114, 205) or Color(100, 96, 165))
        draw.SimpleText(text, 'SpecUI1', w / 2, h / 2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    button.DoClick = function()
        cback()
    end

    self.buttonxpos = self.buttonxpos + button:GetWide() + self.buttonspace
    return button
end

function PANEL:AddCheckBox(text, index, cvar, tooltip, en)
    local w = 16
    local space = 30
    local x = (index - 1) * (w + space)
    local y = self:GetTall() / 4 + 6

    local checkBox = vgui.Create('DCheckBox', self)
    checkBox:SetPos(xPos or 4 + x, yPos or self:GetTall() - y)
    checkBox:SetValue(cvar and cvar:GetBool() or false)
    checkBox:SetSize(w, w)
    checkBox:SetTooltip(tooltip)
    checkBox.Paint = function(box, w, h)
        local checkboxColor = Color(62, 64, 113)
        local isBool = cvar and cvar:GetBool() or bool

        if isBool then
            checkboxColor = Color(111, 114, 205, 120)
            surface.SetDrawColor(Color(255, 255, 255))
            surface.SetMaterial(checkBoxMat)
            surface.DrawTexturedRect(4, 4, w - 8, h - 8)
        end 

        draw.RoundedBox(4, 0, 0, w, h, checkboxColor)
    end

    checkBox.OnChange = function(self, bool)
        if cvar and not en then 
            return cvar:SetBool(bool)
        elseif cvar and en then
            thirdperson = not thirdperson
            return cvar:SetBool(bool)
        end
    end

    local checkLabel = self:CreateLabel(self, xPos or x + w + 7, yPos or self:GetTall() - y, 'SpecUI1', Color(255, 255, 255))
    checkLabel:SetText(text)
    checkLabel:SizeToContents()
    return checkBox
end

function PANEL:AddPanel(x, y, w, h)
    local panel = vgui.Create('DPanel', self)
    panel:SetPos(x, y)
    panel:SetSize(w, h)
    panel.Paint = nil
    return panel
end

function PANEL:CreateLabel(p, x, y, font, color)
    local label = vgui.Create('DLabel', p)
    label:SetPos(x, y)
    label:SetFont(font)
    label:SetTextColor(color)
    label:SizeToContents()
    return label
end

function PANEL:Paint(w, h)
    draw.RoundedBox(8, 0, 0, w, h, Color(14, 14, 24, 250))
    draw.RoundedBoxEx(8, 0, 0, w, self.IsNabor and h / 4 - 4 or h / 4 + 2, Color(45, 46, 74, 250), true, true, false, false)
end

function PANEL:UpdateLabels()
    if specEntIsPlayer() and self.lblNick then
        local nick = specEnt:Nick()
        nick = #nick > maxSymb and nick:sub(1, maxSymb) or nick
        local health = specEnt:Health()
        local armor = specEnt:Armor()
        local activeWeapon = specEnt:GetActiveWeapon()
        local weapon = activeWeapon:IsValid() and activeWeapon:GetPrintName() or 'Нету'
        local speed = math.Round(specEnt:GetVelocity():Length())
        local stm = specEnt:SteamID():sub(7)
        local group = specEnt:GetUserGroup():upper()
        local team = specEnt:GetJobName()

        self.lblNick:SetText(nick)
        self.lblNick:SizeToContents()

        self.lblSteamID:SetText('(' .. stm .. ')')
        self.lblSteamID:SizeToContents()

        self.lblHealth:SetText(health .. ' ХП |')
        self.lblHealth:SizeToContents()

        self.lblArmor:SetText(armor .. ' БР |')
        self.lblArmor:SizeToContents()

        self.lblGroup:SetText(group)
        self.lblGroup:SizeToContents()

        self.lblSpeed:SetText(speed .. ' С')
        self.lblSpeed:SizeToContents()

        self.lblWeapon:SetText(weapon)
        self.lblWeapon:SizeToContents()

        self.lblTeam:SetText(team)
        self.lblTeam:SizeToContents()

        local xoffset = 0
        for _, label in ipairs({self.lblHealth, self.lblArmor, self.lblSpeed}) do
            label:SetPos(xoffset, 13)
            xoffset = xoffset + label:GetWide() + 5
        end
    end
end

function PANEL:Think()
    self.trAct = GetConVar('TraceVis')
    self.klAct = GetConVar('DownKeysVis')
    self.thEn = GetConVar('ThirdpersonEnable')
    self.fbEn = GetConVar('FullBrightEnable')

    if self.isPanelDragging then
        if input.IsMouseDown(MOUSE_LEFT) then
            local x, y = GetConVar('SpecPanelPosX'), GetConVar('SpecPanelPosY')
            local mouseX, mouseY = input.GetCursorPos()
            x:SetString(mouseX)
            y:SetString(mouseY)

            self.isPanelDragging = false
            return 
        end

        local x, y = input.GetCursorPos()
        self:SetPos(x - self:GetWide() / 2, y - self:GetTall() / 2)
    end

    self:UpdateLabels()
end

vgui.Register('ba_SpecMenuUI', PANEL, 'DFrame')
concommand.Add('ba_SpecDrawDist', addDrawDist)
