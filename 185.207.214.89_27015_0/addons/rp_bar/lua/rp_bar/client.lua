-- oink.industries
-- lua source: addons/rp_bar/lua/rp_bar/client.lua
local B = RPBar
if B.Close then B.Close() end
if B.RemoveParts then
    for ent in pairs(B.Parts or {}) do B.RemoveParts(ent) end
end
local session
local highlighted
local blockUse, escapeHeld
local accent = Color(234, 193, 89)
local panelColor = Color(0, 0, 0, 165)
local stream = Material("models/gmodrp/bar/stream")
local liquid = CreateMaterial("rp_bar_liquid", "VertexLitGeneric", {['$basetexture'] = "color/white", ['$model'] = "1", ['$phong'] = "1", ['$phongexponent'] = "55", ['$phongboost'] = ".25", ['$envmap'] = "env_cubemap", ['$envmaptint'] = "[.06 .06 .06]"})
local foam = Material("models/gmodrp/bar/beer_foam")
local beerMaterial = Material("models/gmodrp/bar/beer_tint")
local beerProfile = {{.6, 1.5}, {1.5, 1.53}, {2.4, 1.67}, {3.4, 1.93}, {4.5, 2.19}, {5.5, 2.32}, {6.5, 2.34}, {7.4, 2.27}}
B.Parts = B.Parts or setmetatable({}, {__mode = "k"})
local titleFont = "GmodRP.HUD.Text"
local hintFont = "GmodRP.HUD.Text"
surface.CreateFont("RPBar.Stock", {font = "GmodRP HUD Medium", size = 22, weight = 500, extended = true})
surface.CreateFont("RPBar.StockHint", {font = "GmodRP HUD Medium", size = 18, weight = 500, extended = true})

function B.DrawDrinkHint(name)
    local text = name .. "  ·  ЛКМ — выпить  ·  ПКМ — передать / поставить"
    surface.SetFont(hintFont)
    local w = surface.GetTextSize(text) + 32
    local y = ScrH() - math.max(110, ScrH() * .16)
    draw.RoundedBox(10, ScrW()/2-w/2, y, w, 40, panelColor)
    draw.SimpleText(text, hintFont, ScrW()/2, y+20, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function part(ent, key, model)
    ent.BarParts = ent.BarParts or {}
    local obj = ent.BarParts[key]
    if not IsValid(obj) or obj:GetModel() ~= model then
        if IsValid(obj) then obj:Remove() end
        obj = ClientsideModel(model, RENDERGROUP_BOTH)
        if not IsValid(obj) then return end
        obj:SetNoDraw(true)
        ent.BarParts[key] = obj
        B.Parts[ent] = true
    end
    return obj
end

function B.RemoveParts(ent)
    for _, obj in pairs(ent.BarParts or {}) do
        if IsValid(obj) then obj:Remove() end
    end
    ent.BarParts = nil
    B.Parts[ent] = nil
    if ent.BarSound then ent.BarSound:Stop() ent.BarSound = nil end
end

local function drawVolume(ent, key, pos, ang, radius, height, color, material)
    local obj = part(ent, key, B.Path .. "liquid.mdl")
    if not obj then return end
    local matrix = Matrix()
    matrix:Scale(Vector(radius, radius, math.max(.01, height)))
    obj:EnableMatrix("RenderMultiply", matrix)
    obj:SetPos(pos)
    obj:SetAngles(ang)
    obj:SetupBones()
    render.MaterialOverride(material)
    render.SetColorModulation(color.r/255, color.g/255, color.b/255)
    obj:DrawModel()
    render.SetColorModulation(1, 1, 1)
    render.MaterialOverride()
end

local function drawContents(ent, kind, fill, pos, ang, spill)
    local data = B.Types[kind]
    if not data or fill <= 0 then return end
    local height = data.height*math.Clamp(fill, 0, 1)
    local base = pos + ang:Up()*data.bottom
    if kind == "beer" then
        local level = data.bottom+height
        local radius = data.radius
        for i = 2, #beerProfile do
            local a, b = beerProfile[i-1], beerProfile[i]
            if level <= b[1] then
                radius = Lerp(math.Clamp((level-a[1])/(b[1]-a[1]), 0, 1), a[2], b[2])
                break
            end
        end
        local volume = part(ent, "beerVolume", B.Path .. "beer_liquid.mdl")
        if IsValid(volume) then
            volume:SetPos(pos)
            volume:SetAngles(ang)
            volume:SetupBones()
            local clipping = render.EnableClipping(true)
            render.PushCustomClipPlane(-ang:Up(), -ang:Up():Dot(pos+ang:Up()*level))
            render.MaterialOverride(beerMaterial)
            volume:DrawModel()
            render.SetColorModulation(1, 1, 1)
            render.MaterialOverride()
            render.PopCustomClipPlane()
            render.EnableClipping(clipping)
        end
        drawVolume(ent, "foam", base+ang:Up()*height, ang, radius+.015, .22+(spill or 0)*.25, color_white, foam)
    else
        if kind == "vodka" then render.SetBlend(.24) end
        drawVolume(ent, "liquid", base, ang, data.radius, height, data.color, liquid)
        render.SetBlend(1)
    end
end

function B.DrawGlass(cup)
    cup:SetupBones()
    cup:DrawModel()
end

function B.DrawDrink(ent, kind, fill)
    drawContents(ent, kind, fill, ent:GetPos(), ent:GetAngles())
    B.DrawGlass(ent)
end

function B.DrawHeldDrink(weapon, firstPerson)
    local owner = weapon:GetOwner()
    if not IsValid(owner) then return end
    local kind = B.Types[weapon:GetDrinkKind()] and weapon:GetDrinkKind() or "beer"
    local cup = part(weapon, "cup", B.Path .. kind .. "_cup.mdl")
    if not cup then return end
    local pos, ang
    if firstPerson then
        ang = EyeAngles()
        pos = EyePos()+ang:Forward()*18+ang:Right()*7-ang:Up()*8
        ang = Angle(0, ang.y-90, 0)
    else
        local bone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        local matrix = bone and owner:GetBoneMatrix(bone)
        if not matrix then return end
        pos, ang = matrix:GetTranslation(), Angle(0, owner:EyeAngles().y-90, 0)
    end
    cup:SetPos(pos)
    cup:SetAngles(ang)
    drawContents(weapon, kind, weapon:GetPortion(), pos, ang)
    B.DrawGlass(cup)
end

function B.DrawStock(ent, supply)
    if EyePos():DistToSqr(ent:GetPos()) > 450*450 or (session and session.ent == ent) then return end
    local data = B.Supplies[ent.DrinkKind]
    local capacity = supply and data.refill or data.capacity
    local stock = math.Clamp(ent:GetStock(), 0, capacity)
    local fraction = stock/capacity
    local color = stock <= 0 and Color(240, 134, 113) or accent
    local pos = ent:LocalToWorld(Vector(0, 0, supply and ent:OBBMaxs().z+8 or 70))
    cam.Start3D2D(pos, Angle(0, EyeAngles().y-90, 90), .12)
    draw.SimpleTextOutlined(supply and data.name or ent:BarConfig().station, "RPBar.Stock", 0, -34, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
    draw.SimpleTextOutlined(string.format("%d%%  ·  %.1f / %d порц.", math.Round(fraction*100), stock, capacity), "RPBar.Stock", 0, -9, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
    local hint = not supply and stock <= 0 and "Пусто"
    local ply = LocalPlayer()
    if IsValid(ply) and ent:Getowning_ent() == ply and B.CanWork(ply) and ply:Alive() and not ply:InVehicle() then
        hint = supply and "Физган — поднести к станции" or stock <= 0 and "Пусто · поднесите заправку" or "E — разливать"
    end
    if hint then draw.SimpleTextOutlined(hint, "RPBar.StockHint", 0, 16, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black) end
    cam.End3D2D()
end

local function drawBottleStock(ent, handle)
    local volume = part(ent, "bottleStock", B.Path .. ent.DrinkKind .. "_stock.mdl")
    if not volume then return end
    local fraction = math.Clamp(ent:GetStock()/B.Supplies[ent.DrinkKind].capacity, 0, 1)
    if fraction <= 0 then return end
    volume:SetPos(handle:GetPos())
    volume:SetAngles(handle:GetAngles())
    volume:SetupBones()
    local bottom = ent.DrinkKind == "whiskey" and -10.8 or -12.2
    local height = ent.DrinkKind == "whiskey" and 13.6 or 14
    local up = handle:GetUp()
    local clipping = render.EnableClipping(true)
    render.PushCustomClipPlane(-up, -up:Dot(handle:LocalToWorld(Vector(0, 0, bottom+height*fraction))))
    volume:DrawModel()
    render.PopCustomClipPlane()
    render.EnableClipping(clipping)
end

function B.DrawStation(ent)
    if EyePos():DistToSqr(ent:GetPos()) > 1600*1600 then return end
    local data = ent:BarConfig()
    local cup = part(ent, "cup", B.Path .. ent.DrinkKind .. "_cup.mdl")
    local handle = part(ent, "handle", B.Path .. (data.bottle and ent.DrinkKind .. "_shell" or data.part) .. ".mdl")
    if not cup or not handle then return end
    local own = session and session.ent == ent
    local cupPos = Vector(ent:GetCupX(), ent:GetCupY(), 37.2)
    if own and session.dragPos then cupPos = session.dragPos end
    cup:SetPos(ent:LocalToWorld(cupPos))
    cup:SetAngles(ent:GetAngles())
    local valve = own and session.held and session.valve or ent:GetValve()
    ent.BarVisualValve = Lerp(math.min(1, FrameTime()*14), ent.BarVisualValve or 0, valve)
    local ang = ent:LocalToWorldAngles(Angle(0, ent.DrinkKind == "wine" and ent.BarVisualValve*80 or 0, ent.DrinkKind ~= "wine" and ent.BarVisualValve*(data.bottle and 100 or 42) or 0))
    handle:SetPos(ent:LocalToWorld(data.pivot))
    handle:SetAngles(ang)
    handle:SetupBones()
    if data.bottle then drawBottleStock(ent, handle) end
    handle:DrawModel()
    drawContents(ent, ent.DrinkKind, ent:GetFill(), cup:GetPos(), cup:GetAngles(), ent:GetSpill())
    B.DrawGlass(cup)
    if ent:GetStock() > 0 and ent:GetValve() > .65 and ent:GetCupPlaced() then
        local start = data.bottle and handle:LocalToWorld(data.outlet) or ent:LocalToWorld(data.outlet)
        local finish = ent:LocalToWorld(Vector(0, data.y, 37.2+data.bottom+data.height*ent:GetFill()))
        render.SetMaterial(stream)
        local scroll = -CurTime()*2.5
        render.DrawBeam(start, finish, .65, scroll, scroll+2, data.color)
        render.DrawBeam(start+ent:GetRight()*.12, finish, .15, scroll*.7, scroll*.7+1, Color(255, 239, 202, 180))
        for i = 1, 3 do
            local t = (CurTime()*3+i*.3)%1
            local drop = finish + ent:GetRight()*math.sin(i*9)*t*.8 + ent:GetForward()*math.cos(i*7)*t*.8 + ent:GetUp()*math.sin(t*math.pi)*.65
            render.DrawSprite(drop, .2, .3, data.color)
        end
    end
end

local function send(action, x, y)
    if not session or not IsValid(session.ent) or not session.ready then return false end
    if util.NetworkStringToID("rp_bar_action") == 0 then return false end
    net.Start("rp_bar_action")
    net.WriteEntity(session.ent)
    net.WriteUInt(action, 2)
    net.WriteFloat(x or 0)
    net.WriteFloat(y or 0)
    net.SendToServer()
    return true
end

local function close()
    if not session then return end
    blockUse = input.IsKeyDown(KEY_E) or blockUse
    send(B.Actions.close)
    local panel = session.panel
    session = nil
    timer.Remove("RPBar.NetworkReady")
    if IsValid(panel) then panel:Remove() end
end
B.Close = close

function B.ConsumeEscape()
    if session then
        escapeHeld = true
        close()
    end
    return escapeHeld == true
end

hook.Add("OnPauseMenuShow", "RPBar.Exit", function()
    if B.ConsumeEscape() then return false end
end)

hook.Add("Think", "RPBar.Exit", function()
    if not input.IsKeyDown(KEY_ESCAPE) then escapeHeld = false end
end)

hook.Add("PlayerBindPress", "RPBar.Exit", function(_, bind, pressed)
    if session and bind == "+use" and pressed then
        blockUse = true
        close()
        return true
    end
end)

hook.Add("StartCommand", "RPBar.Input", function(ply, cmd)
    if ply ~= LocalPlayer() then return end
    if blockUse then
        cmd:RemoveKey(IN_USE)
        if not input.IsKeyDown(KEY_E) then blockUse = false end
    end
    if session then
        cmd:ClearMovement()
        cmd:ClearButtons()
    end
end)

local function project(ent, pos)
    return ent:LocalToWorld(pos):ToScreen()
end

local function cursorPoint()
    if not session or not session.view then return end
    local x, y = gui.MousePos()
    x, y = x-(session.grabX or 0), y-(session.grabY or 0)
    local view = session.view
    local dir = gui.ScreenToVector(x, y)
    local ent = session.ent
    local pos = util.IntersectRayWithPlane(view.origin, dir, ent:LocalToWorld(Vector(0, 0, 37.2+(session.grabHeight or 0))), ent:GetUp())
    if not pos then return end
    pos = ent:WorldToLocal(pos)
    return Vector(math.Clamp(pos.x, -17, 17), math.Clamp(pos.y, -12, 1), 37.2)
end

local function hit(pos, radius)
    local x, y = gui.MousePos()
    return pos.visible and (x-pos.x)^2+(y-pos.y)^2 < radius*radius
end

local function cupHit(ent)
    local data = ent:BarConfig()
    return hit(project(ent, Vector(ent:GetCupX(), ent:GetCupY(), 37.2+data.bottom+data.height*.5)), math.max(27, ScrH()*.045))
end

local function handleHit(ent)
    local data = ent:BarConfig()
    local point = data.pivot+Vector(0, data.bottle and -3 or 0, data.bottle and 0 or ent.DrinkKind == "wine" and 1.5 or 4)
    return hit(project(ent, point), math.max(30, ScrH()*(data.bottle and .095 or .055)))
end

local function open(ent)
    close()
    session = {ent = ent, started = RealTime(), valve = 0, nextSend = 0, useDown = input.IsKeyDown(KEY_E)}
    local current = session
    local panel = vgui.Create("DPanel")
    session.panel = panel
    panel:SetSize(ScrW(), ScrH())
    panel:MakePopup()
    panel:SetKeyboardInputEnabled(false)
    panel:SetCursor("arrow")
    panel.Paint = function(_, w, h)
        if not session or not IsValid(ent) then return end
        local data = ent:BarConfig()
        local fill = ent:GetFill()
        local title, hint
        if not session.ready then
            title, hint = "Подключаем станцию…", "Ожидание связи"
        elseif ent:GetStock() <= 0 and not B.CanServe(ent) then
            title, hint = "Алкоголь закончился", "Выйдите и поднесите заправку физганом к станции"
        elseif ent:GetStock() <= 0 and B.CanServe(ent) then
            title, hint = "Заберите остаток напитка", "Перетащите стакан на круг справа, затем заправьте станцию"
        elseif not ent:GetCupPlaced() then
            title, hint = "Поставьте посуду под носик", "Перетащите подсвеченный стакан к кругу"
        elseif session.held then
            title, hint = "Наливайте до отметки", data.bottle and "Тяните бутылку вниз и удерживайте ЛКМ" or "Опустите рычаг и удерживайте ЛКМ"
        elseif fill >= .8 then
            title, hint = "Напиток готов", "Перетащите стакан на круг справа"
        else
            title, hint = data.bottle and "Наклоните бутылку" or "Потяните за рычаг", "Зажмите ЛКМ и потяните вниз; отпустите, чтобы остановить"
        end
        surface.SetFont(hintFont)
        local stockText = string.format("%s · запас %.1f / %d", data.name, ent:GetStock(), B.Supplies[ent.DrinkKind].capacity)
        local exitText = "E / Esc / ПКМ — выйти"
        local headerWidth = surface.GetTextSize(stockText)+surface.GetTextSize(exitText)+56
        local boxWidth = math.min(w-32, math.max(520, headerWidth, surface.GetTextSize(hint)+40))
        local boxY = h-math.max(116, w/1920*150)-132
        local boxX = w/2-boxWidth/2
        draw.RoundedBox(10, boxX, boxY, boxWidth, 116, panelColor)
        draw.SimpleText(stockText, hintFont, boxX+16, boxY+14, accent)
        draw.SimpleText(exitText, hintFont, boxX+boxWidth-16, boxY+14, Color(218, 218, 218), TEXT_ALIGN_RIGHT)
        draw.SimpleText(title, titleFont, w/2, boxY+42, color_white, TEXT_ALIGN_CENTER)
        draw.SimpleText(hint, hintFont, w/2, boxY+73, Color(218, 218, 218), TEXT_ALIGN_CENTER)
        local stage = not ent:GetCupPlaced() and 1 or B.CanServe(ent) and 3 or 2
        for i = 1, 3 do
            draw.RoundedBox(2, w/2-35+(i-1)*25, boxY+104, 20, 3, i <= stage and accent or Color(255, 255, 255, 45))
        end
        if ent:GetCupPlaced() then
            local point = project(ent, Vector(ent:GetCupX()+4, ent:GetCupY(), 40))
            local height = 100
            surface.SetDrawColor(20, 23, 26, 220)
            surface.DrawRect(point.x, point.y-height, 8, height)
            surface.SetDrawColor(fill >= .8 and Color(133, 212, 172) or data.color)
            surface.DrawRect(point.x, point.y-height*fill, 8, height*fill)
            surface.SetDrawColor(230, 230, 210)
            surface.DrawRect(point.x-3, point.y-height*.8, 14, 2)
            if ent:GetSpill() > 0 then
                draw.SimpleText("Перелив — отпустите", hintFont, point.x+18, point.y-height, Color(255, 194, 120))
            end
        end
    end
    panel.OnMousePressed = function(_, button)
        if button == MOUSE_RIGHT then close() return end
        if button ~= MOUSE_LEFT or not session or not session.ready then return end
        if cupHit(ent) and ent:GetValve() == 0 then
            session.dragging = true
            session.grabHeight = ent:BarConfig().bottom+ent:BarConfig().height*.5
            local anchor = project(ent, Vector(ent:GetCupX(), ent:GetCupY(), 37.2+session.grabHeight))
            local x, y = gui.MousePos()
            session.grabX, session.grabY = x-anchor.x, y-anchor.y
            session.dragPos = Vector(ent:GetCupX(), ent:GetCupY(), 37.2)
            panel:MouseCapture(true)
        elseif ent:GetCupPlaced() and handleHit(ent) then
            session.held = true
            session.startY = select(2, gui.MousePos())
            session.valve = 0
            panel:MouseCapture(true)
        end
    end
    panel.OnMouseReleased = function(_, button)
        if button ~= MOUSE_LEFT or not session then return end
        panel:MouseCapture(false)
        if session.dragging and session.dragPos then
            local p = session.dragPos
            send(ent:GetFill() > 0 and B.Actions.serve or B.Actions.move, p.x, p.y)
        end
        if session.held then send(B.Actions.valve, 0) end
        session.dragging, session.dragPos, session.held, session.valve = nil, nil, nil, 0
    end
    panel.Think = function()
        if session ~= current then panel:Remove() return end
        if not IsValid(ent) or not LocalPlayer():Alive() or gui.IsGameUIVisible() or (ent:GetOperator() ~= LocalPlayer() and RealTime()-current.started > 1) then close() return end
        local down = input.IsKeyDown(KEY_E)
        if down and not session.useDown then close() return end
        session.useDown = down
        if session.dragging then session.dragPos = cursorPoint() or session.dragPos end
        if session.held then
            local _, y = gui.MousePos()
            session.valve = math.Clamp((y-session.startY)/(ScrH()*.12), 0, 1)
            if RealTime() >= session.nextSend then
                send(B.Actions.valve, session.valve)
                session.nextSend = RealTime()+.15
            end
        end
        if (session.held or session.dragging) and not input.IsMouseDown(MOUSE_LEFT) then panel:OnMouseReleased(MOUSE_LEFT) end
        panel:SetCursor((cupHit(ent) or (ent:GetCupPlaced() and handleHit(ent))) and "hand" or "arrow")
    end
    local deadline = RealTime()+8
    timer.Create("RPBar.NetworkReady", .05, 0, function()
        if session ~= current then timer.Remove("RPBar.NetworkReady") return end
        if util.NetworkStringToID("rp_bar_action") ~= 0 then
            session.ready = true
            timer.Remove("RPBar.NetworkReady")
        elseif RealTime() >= deadline then
            chat.AddText(Color(255, 190, 120), "Станция не ответила. Попробуйте открыть её снова.")
            close()
        end
    end)
end

net.Receive("rp_bar_open", function()
    local ent = net.ReadEntity()
    if IsValid(ent) and ent.IsBarStation then open(ent) end
end)

hook.Add("CalcView", "RPBar.Camera", function(ply, origin, angles, fov)
    if not session or not IsValid(session.ent) then return end
    local ent = session.ent
    local target = ent:LocalToWorld(Vector(0, 0, 47))
    local desired = ent:LocalToWorld(Vector(0, -36, 47))
    local trace = util.TraceHull({start = target, endpos = desired, mins = Vector(-2,-2,-2), maxs = Vector(2,2,2), filter = {ply, ent}})
    desired = trace.HitPos
    local blend = math.Clamp((RealTime()-session.started)/.3, 0, 1)
    blend = blend*blend*(3-2*blend)
    local view = {origin = LerpVector(blend, origin, desired), angles = LerpAngle(blend, angles, (target-desired):Angle()), fov = Lerp(blend, fov, 64), drawviewer = false, znear = 1}
    session.view = view
    return view
end)

hook.Add("PreDrawViewModel", "RPBar.HideWeapon", function()
    if session then return true end
end)

hook.Add("HUDShouldDraw", "RPBar.HUD", function(name)
    if session and (name == "CHudCrosshair" or name == "CHudWeaponSelection" or name == "CHudAmmo") then return false end
end)

hook.Add("PreDrawHalos", "RPBar.Guidance", function()
    if not session or not session.ready or not IsValid(session.ent) then return end
    local ent = session.ent
    local parts = ent.BarParts
    if not parts then return end
    local target = (not ent:GetCupPlaced() or (B.CanServe(ent) and not session.held)) and parts.cup or parts.handle
    if IsValid(target) then
        highlighted = target
        target:SetNoDraw(false)
        halo.Add({target}, Color(110, 175, 152), 2, 2, 1, true, false)
    end
end)

hook.Add("PreRender", "RPBar.Guidance", function()
    if IsValid(highlighted) then highlighted:SetNoDraw(true) end
    highlighted = nil
end)

hook.Add("PostDrawTranslucentRenderables", "RPBar.Target", function(depth, sky)
    if depth or sky or not session or not IsValid(session.ent) then return end
    local ent = session.ent
    if ent:GetCupPlaced() and not B.CanServe(ent) then return end
    local ready = B.CanServe(ent)
    local pos = ent:LocalToWorld(Vector(ready and 12 or 0, ready and -6 or ent:BarConfig().y, 37.25))
    local ang = ent:GetAngles()
    cam.Start3D2D(pos, ang, .1)
    surface.SetDrawColor(139, 217, 182, 90+math.sin(RealTime()*3)*25)
    for i = 0, 2 do surface.DrawCircle(0, 0, 32+i, 139, 217, 182, 140) end
    cam.End3D2D()
end)

hook.Add("PostDrawTranslucentRenderables", "RPBar.HeldDrink", function(depth, sky)
    if depth or sky or session then return end
    local ply = LocalPlayer()
    if not IsValid(ply) or ply:ShouldDrawLocalPlayer() then return end
    local weapon = ply:GetActiveWeapon()
    if IsValid(weapon) and weapon:GetClass() == "weapon_rp_bar_drink" then
        B.DrawHeldDrink(weapon, true)
    end
end)

local alcoholStrength = 0
hook.Add("RenderScreenspaceEffects", "RPBar.Alcohol", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    local level = B.GetDrunkLevel(ply)
    alcoholStrength = Lerp(math.min(1, FrameTime()*2), alcoholStrength, level)
    if alcoholStrength < .005 then return end
    DrawMotionBlur(Lerp(alcoholStrength, .25, .03), alcoholStrength*.9, 0)
    DrawColorModify({['$pp_colour_addr'] = alcoholStrength*.015, ['$pp_colour_addg'] = 0, ['$pp_colour_addb'] = 0, ['$pp_colour_brightness'] = 0, ['$pp_colour_contrast'] = 1-alcoholStrength*.12, ['$pp_colour_colour'] = 1-alcoholStrength*.25, ['$pp_colour_mulr'] = 0, ['$pp_colour_mulg'] = 0, ['$pp_colour_mulb'] = 0})
end)

hook.Add("EntityRemoved", "RPBar.Cleanup", function(ent)
    if B.Parts[ent] then B.RemoveParts(ent) end
    if ent.BarSound then ent.BarSound:Stop() end
    if session and session.ent == ent then close() end
end)

hook.Add("ShutDown", "RPBar.Cleanup", function()
    close()
    for ent in pairs(B.Parts) do B.RemoveParts(ent) end
end)

