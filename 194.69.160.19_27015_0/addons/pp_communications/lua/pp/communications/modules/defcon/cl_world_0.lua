-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/defcon/cl_world.lua
local defcon = RDV.DEFCON
local worldConsole = CreateClientConVar("pp_defcon_world_console", "1", true, false)
local closedWidth, openWidth, baseHeight = 440, 740, 82
local edge, gap, rowHeight, detailHeight = 18, 9, 62, 52
local rowWidth = (openWidth - 2 * edge - gap) / 2
local openTime, closeTime = .22, .18
local active, closing
local consumedAttack, consumedUse = false, false
local titleSource, cachedTitle

local function interface()
    local ui = PP and PP.UI
    return ui and (ui.Modern or ui)
end

local function visibleFrom(ply, console, start, point)
    local trace = util.TraceLine({start = start, endpos = point, filter = {ply, console}})
    return trace ~= nil and not trace.Hit
end

local function projection(console, view)
    if not IsValid(console) or not console.StatusProjection then return end
    return console:StatusProjection(view or EyePos())
end

local function interactionOrigin(console, ply)
    if not IsValid(console) or not IsValid(ply) or not ply:Alive() or GetViewEntity() ~= ply then return end
    local start = ply:GetShootPos()
    if start:DistToSqr(console:NearestPoint(start)) > 160 * 160 then return end
    local origin, angle, scale, normal = projection(console, start)
    if origin then return start, origin, angle, scale, normal end
end

local function anotherMenu()
    return vgui.CursorVisible() or gui.IsGameUIVisible() or gui.IsConsoleVisible()
        or IsValid(vgui.GetKeyboardFocus())
end

local function interactionState(state, ply)
    local critical = PP_Core and PP_Core.Critical
    if not worldConsole:GetBool()
        or critical and state.actor and not critical.SameActor(critical.OwnActor, state.actor) then return end
    if critical and not state.actor then state.actor = critical.OwnActor end
    if IsValid(ply) and ply:Team() == state.team then return interactionOrigin(state.console, ply) end
end

local function progress(ui, state, now)
    if not state then return 0 end
    if ui.ReducedMotion and ui.ReducedMotion() then return state.closedAt and 0 or 1 end
    if state.closedAt then
        local remain = math.Clamp(1 - (now - state.closedAt) / closeTime, 0, 1)
        return state.closeProgress * remain * remain
    end
    local remaining = 1 - math.Clamp((now - state.openedAt) / openTime, 0, 1)
    return 1 - remaining * remaining
end

local function fullHeight(entries)
    return baseHeight + detailHeight + math.ceil(#entries / 2) * (rowHeight + gap) + edge
end

local function rowBounds(index, height)
    local column = (index - 1) % 2
    local row = math.floor((index - 1) / 2)
    return -openWidth / 2 + edge + column * (rowWidth + gap), -height + edge + row * (rowHeight + gap)
end

local function worldPoint(origin, angle, scale, x, y)
    -- Start3D2D flips local Y; its positive screen Y goes along Angle:Right().
    return origin + angle:Forward() * (x * scale) + angle:Right() * (y * scale)
end

function defcon.WorldConsoleRowCenter(console, index)
    if not active or active.console ~= console or not active.entries[index] then return end
    local origin, angle, scale = projection(console)
    if not origin then return end
    local x, y = rowBounds(index, active.height)
    return worldPoint(origin, angle, scale, x + rowWidth / 2, y + rowHeight / 2)
end

function defcon.WorldConsoleHoveredCode(console)
    local entry = active and active.console == console and active.entries[active.hover]
    return entry and entry.id or nil
end

function defcon.WorldConsolePointer(console)
    if active and active.console == console then return active.pointerX, active.pointerY end
end

function defcon.PaintWorldConsoleSurface(ui, x, y, width, height, now)
    local amber = ui.Themes.console.amber
    ui.OperationalPanel(x, y, width, height, "console")
    if ui.ReducedMotion and ui.ReducedMotion() then return end
    local lineY = y + 13 + (now * .22 % 1) * (height - 28)
    surface.SetDrawColor(amber.r, amber.g, amber.b, 30)
    surface.DrawLine(x + 13, lineY, x + width - 13, lineY)
    surface.SetDrawColor(amber.r, amber.g, amber.b, 12)
    surface.DrawLine(x + 13, lineY + 2, x + width - 13, lineY + 2)
end

local function identityScale(value)
    return value
end

local function fitLabel(ui, text, role, width)
    if ui.Measure(text, role) <= width then return text end
    local lines = ui.Wrap(text, role, width - ui.Measure("…", role))
    return lines[1] .. "…"
end

local function paintPointer(x, y)
    interface().DrawPointer(x, y, "crosshair", 28)
end

local function paintConsole(ui, state, amount, now)
    local amber, neutral = ui.Themes.console.amber, ui.Themes.console.secondary
    local height = state and Lerp(amount, baseHeight, state.height) or baseHeight
    local width = Lerp(amount, closedWidth, openWidth)
    defcon.PaintWorldConsoleSurface(ui, -width / 2, -height, width, height, now)
    local current = defcon.GetDefcon()
    local definition = defcon.LIST[current]
    local title = definition and definition.Name or "Statut indisponible"
    if titleSource ~= title then
        titleSource = title
        cachedTitle = fitLabel(ui, title, "worldTitle", closedWidth - 96)
    end
    local glyph = ui.Themes.Alert(current or 0, definition and IsColor(definition.Color) and definition.Color or neutral)
    ui.PaintAlertGlyph(-closedWidth / 2 + 20, -baseHeight + 18, glyph, 255, identityScale)
    ui.Text("ÉTAT OPÉRATIONNEL", "worldSmall", -closedWidth / 2 + 76, -baseHeight + 10, neutral)
    ui.Text(cachedTitle, "worldTitle", -closedWidth / 2 + 76, -baseHeight + 33, ui.Themes.console.text)
    if not state or amount == 0 then return end
    for index, entry in ipairs(state.entries) do
        local x, y = rowBounds(index, state.height)
        if y >= -height + 10 and x >= -width / 2 + 8 and x + rowWidth <= width / 2 - 8 then
            local chosen = entry.id == current
            local hovered = not state.closedAt and index == state.hover
            local text = ui.OperationalRow(x, y, rowWidth, rowHeight, chosen or hovered,
                state.pendingUntil ~= nil and not chosen)
            if hovered then
                surface.SetDrawColor(amber)
                surface.DrawOutlinedRect(x + 2, y + 2, rowWidth - 4, rowHeight - 4, 2)
            end
            ui.PaintAlertGlyph(x + 10, y + (rowHeight - 40) / 2, ui.Themes.Alert(entry.id, entry.color or neutral), 255, identityScale)
            ui.Text(entry.label, "worldBody", x + 57, y + rowHeight / 2, text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end
    if amount < 1 or state.closedAt then return end
    local entry = state.hover and state.entries[state.hover]
    local detail = state.message or entry and entry.detail
    if detail and detail ~= "" then
        if state.detailSource ~= detail then
            local detailWidth = openWidth - edge * 2
            local lines = ui.Wrap(detail, "worldSmall", detailWidth)
            state.detailSource = detail
            state.detailLines = lines
            if #lines > 2 then lines[2] = fitLabel(ui, lines[2] .. "…", "worldSmall", detailWidth) end
        end
        for index = 1, math.min(2, #state.detailLines) do
            ui.Text(state.detailLines[index], "worldSmall", -width / 2 + edge,
                -baseHeight - detailHeight + (index - 1) * 21, state.message and amber or neutral)
        end
    end
    if state.pointerX then paintPointer(state.pointerX, state.pointerY) end
end

local function sightTarget(ply, state, view, direction, origin, angle, scale, normal, shootPos)
    local angleToPlane = direction:Dot(normal)
    if angleToPlane >= -.001 then return end
    local distance = (origin - view):Dot(normal) / angleToPlane
    if distance <= 0 then return end
    local hit = view + direction * distance
    local delta = hit - origin
    local x, y = delta:Dot(angle:Forward()) / scale, delta:Dot(angle:Right()) / scale
    if x < -openWidth / 2 or x > openWidth / 2 or y < -state.height or y > 0 then return end
    if not visibleFrom(ply, state.console, shootPos, hit) then return end
    if view:DistToSqr(shootPos) > .25 and not visibleFrom(ply, state.console, view, hit) then return end
    for index in ipairs(state.entries) do
        local left, top = rowBounds(index, state.height)
        if x >= left and x <= left + rowWidth and y >= top and y <= top + rowHeight then
            return x, y, index
        end
    end
    return x, y
end

local function drawProjection(ui, console, state, now, amount)
    local view = EyePos()
    local origin, angle, scale, normal = projection(console, view)
    if state and state == active then
        state.pointerX, state.pointerY, state.hover = nil, nil, nil
        state.view, state.direction = nil, nil
        if origin and amount == 1 and not anotherMenu() then
            local ply = LocalPlayer()
            local shootPos = interactionState(state, ply)
            if shootPos then
                state.view, state.direction = view, EyeVector()
                state.pointerX, state.pointerY, state.hover = sightTarget(ply, state, view, state.direction,
                    origin, angle, scale, normal, shootPos)
            end
        end
    end
    if not origin then return end
    cam.Start3D2D(origin, angle, scale)
    local ok, err = pcall(paintConsole, ui, state, amount, now)
    cam.End3D2D()
    if not ok then
        if state and state == active then defcon.CloseWorldConsole(true) end
        if state and state == closing then closing = nil end
        ErrorNoHaltWithStack(err)
    end
end

function defcon.DrawWorldConsoleStandby(console)
    if active and active.console == console or closing and closing.console == console then return end
    local ui = interface()
    if ui and ui.OperationalPanel then drawProjection(ui, console, nil, RealTime(), 0) end
end

function defcon.IsWorldConsoleOpen(console)
    return active ~= nil and active.console == console
end

function defcon.CloseWorldConsole(immediate)
    local previous = active
    active = nil
    if immediate == true then closing = nil end
    if not previous then return end
    local ui = interface()
    if immediate == true or not ui then return end
    local now = RealTime()
    previous.closeProgress = progress(ui, previous, now)
    previous.closedAt = now
    previous.pointerX, previous.pointerY, previous.hover = nil, nil, nil
    closing = previous
end

function defcon.BeginWorldConsole(console, serial, entries, submit)
    local ui, ply = interface(), LocalPlayer()
    if not worldConsole:GetBool() or #entries == 0 or not ui or not ui.OperationalPanel
        or not interactionOrigin(console, ply) then return false end
    if active and active.console == console then
        -- A second reply must not reopen the surface or replace an in-flight selection.
        active.serial = serial
        return true
    end
    if anotherMenu() then return false end
    defcon.CloseWorldConsole()
    local critical = PP_Core and PP_Core.Critical
    for _, entry in ipairs(entries) do
        entry.label = fitLabel(ui, entry.name, "worldBody", rowWidth - 70)
        entry.detail = entry.label ~= entry.name and (entry.name .. " · " .. entry.description) or entry.description
    end
    if closing and closing.console == console then closing = nil end
    active = {console = console, serial = serial, entries = entries, submit = submit,
        height = fullHeight(entries), openedAt = RealTime(), attacking = true, using = true,
        team = ply:Team(), actor = critical and critical.OwnActor, request = 0}
    return true
end

function defcon.SetWorldConsoleResult(serial, request, message)
    if not active or active.pendingSerial ~= serial or active.request ~= request or not active.pendingUntil then return end
    active.pendingUntil, active.pendingSerial = nil, nil
    active.message = message
end

local function applyAimedCode(state, index, now)
    if state.pendingUntil or state.request >= 65535 then return end
    local entry = index and state.entries[index]
    if not entry or entry.id == defcon.GetDefcon() then return end
    state.request = state.request + 1
    state.pendingUntil, state.pendingSerial = now + 5, state.serial
    state.message = "Transmission…"
    state.submit(state.serial, entry.id, state.request)
end

hook.Add("Think", "PP.Defcon.ConsoleInput", function()
    local now = RealTime()
    local ui = (active or closing) and interface()
    if closing and (not ui or not IsValid(closing.console) or progress(ui, closing, now) == 0) then closing = nil end
    if not active then return end
    local ply = LocalPlayer()
    if not ui then defcon.CloseWorldConsole(true) return end
    local start, origin, angle, scale = interactionState(active, ply)
    if not start then
        defcon.CloseWorldConsole()
        return
    end
    if now >= (active.nextSight or 0) then
        active.nextSight = now + .1
        local center = worldPoint(origin, angle, scale, 0, -baseHeight / 2)
        if not visibleFrom(ply, active.console, start, center) then defcon.CloseWorldConsole() return end
    end
    if active.pendingUntil and active.pendingUntil <= now then
        active.pendingUntil, active.pendingSerial = nil, nil
        active.message = "Aucune réponse. Vérifiez le statut actuel."
    end
end)

hook.Add("CreateMove", "PP.Defcon.ConsoleInput", function(command)
    if not active and not consumedAttack and not consumedUse then return end
    local attack = command:KeyDown(IN_ATTACK) or input.IsMouseDown(MOUSE_LEFT)
    local use = command:KeyDown(IN_USE) or input.IsKeyDown(KEY_E)
    if command:CommandNumber() ~= 0 then
        if not attack then consumedAttack = false end
        if not use then consumedUse = false end
        if active then
            local pressedAttack, pressedUse = attack and not active.attacking, use and not active.using
            active.attacking, active.using = attack, use
            if (pressedAttack or pressedUse) and not anotherMenu() then
                local ui, ply, now = interface(), LocalPlayer(), RealTime()
                local shootPos, origin, angle, scale, normal = interactionState(active, ply)
                if shootPos then
                    -- While the projection is open, Use cannot reopen the physical entity below it.
                    consumedUse = consumedUse or pressedUse
                    local view, direction = active.view, active.direction
                    if view and direction and ui and progress(ui, active, now) == 1 then
                        local x, _, index = sightTarget(ply, active, view, direction,
                            origin, angle, scale, normal, shootPos)
                        if x then
                            consumedAttack = consumedAttack or pressedAttack
                            applyAimedCode(active, index, now)
                        end
                    end
                end
            end
        end
    end
    if attack and consumedAttack then command:RemoveKey(IN_ATTACK) end
    if use and consumedUse then command:RemoveKey(IN_USE) end
end)

hook.Add("PostDrawTranslucentRenderables", "PP.Defcon.WorldConsole", function(depth, _, skybox)
    if not active and not closing or depth or skybox or render.GetRenderTarget() ~= nil then return end
    local ui = interface()
    if not ui or not ui.OperationalPanel then return end
    local now = RealTime()
    if active then drawProjection(ui, active.console, active, now, progress(ui, active, now)) end
    if closing then drawProjection(ui, closing.console, closing, now, progress(ui, closing, now)) end
end)

for _, event in ipairs({"PreCleanupMap", "ShutDown", "PPChar_CharacterMenuOpened"}) do
    hook.Add(event, "PP.Defcon.ConsoleClose", function() defcon.CloseWorldConsole(true) end)
end

return true

