-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_hospitality.lua
local UI = PP.UI.Modern
local G, theme = UI.Graphite, UI.Themes.service
local center, left, right = TEXT_ALIGN_CENTER, TEXT_ALIGN_LEFT, TEXT_ALIGN_RIGHT
local lower = PP_UTF8Lower or string.lower
local current
local pageSize = 5
local digitKeys = {"1","2","3","4","5","6","7","8","9","Effacer","0","Retour"}

local function slice(text, first, last)
    if last and last < first then return "" end
    return utf8.sub(text, first, last or -1)
end

local function fit(text, role, width)
    text = tostring(text or "")
    if UI.Measure(text, role) <= width then return text end
    local low, high = 0, utf8.len(text) or 0
    while low < high do
        local mid = math.ceil((low + high) / 2)
        if UI.Measure(slice(text, 1, mid) .. "…", role) <= width then low = mid else high = mid - 1 end
    end
    return slice(text, 1, low) .. "…"
end

local function label(text, x, y, role, color, side, width)
    role = role or "worldCaption"
    if width then text = fit(text, role, width) end
    UI.Text(text, role, x, y, color or theme.text, side or left, center)
end

local function glass(x, y, w, h, active, emphasis, tint)
    G.Glass(x, y, w, h, active and theme.hover or theme.raised, tint or theme.line,
        active and .9 or emphasis or 0, tint or theme.cyan, true)
end

local function button(b, id, text, x, y, w, h, selected, disabled, icon, signal)
    local hover = not disabled and b:Inside(x, y, w, h)
    if hover then b.hover = id end
    local hot = not disabled and (selected or hover)
    local color = disabled and theme.muted or hot and theme.ink or theme.text
    glass(x, y, w, h, hot, nil, signal)
    if icon then UI.DrawIcon(icon, x + 15, y + (h - 28) / 2, 28, disabled and theme.muted or signal or theme.accent) end
    if text then
        local middle = x + w / 2 + (icon and 16 or 0)
        local available = w - (icon and 66 or 20)
        local role = UI.Measure(text, "worldBody") <= available and "worldBody" or "worldCaption"
        label(text, middle, y + h / 2, role, color, center, available)
    end
    return hover
end

local function pick(b, item)
    if item == b.selected then return end
    b.selected, b.input.PPSelected = item, item
    if IsValid(b.model) then b.model:Remove() end
    b.model, b.detail, b.lastScale = nil, nil, nil
    if not item then return end
    b.detail, b.lineHeight = UI.Wrap(item.description or item.detail or "", "worldCaption", 318)
    if not item.model or not util.IsValidModel(item.model) then return end
    local model = ClientsideModel(item.model, RENDERGROUP_OTHER)
    if not IsValid(model) then return end
    model:SetNoDraw(true)
    b.model = model
    local mins, maxs = model:GetModelBounds()
    b.center, b.extent = (mins + maxs) * .5, math.max(1, (maxs - mins):Length())
end

-- Le plat ou la bouteille reste dans le même repère que le texte projeté.
local function preview(b, origin, angle, scale)
    local model = b.model
    if not IsValid(model) or b.people then return end
    local factor = 144 * scale / b.extent
    local pose = Angle(12, angle.y - 42, -8)
    local offset = b.center * factor
    offset:Rotate(pose)
    local position = origin + (angle:Forward() * 715 + angle:Right() * 227 + angle:Up() * 61) * scale
    if math.abs((b.lastScale or 0) - factor) > .001 then
        model:SetModelScale(factor, 0)
        b.lastScale = factor
    end
    model:SetPos(position - offset)
    model:SetAngles(pose)
    model:SetupBones()
    model:DrawModel()
end

local function filter(b)
    b.hover = nil
    local query = b.mode == "kitchen" and lower(string.Trim(b.value)) or ""
    local list, chosen = {}
    for _, item in ipairs(b.options.items) do
        if query == "" or string.find(lower(item.name .. " " .. (item.description or "")), query, 1, true) then
            list[#list + 1] = item
            if b.selected == item then chosen = item end
        end
    end
    b.list, b.first = list, 1
    pick(b, chosen or list[1])
end

local function setValue(b, value, fromTyping)
    if b.options.locked then return end
    if b.mode == "tpe" then
        if not value:match("^%d*$") or #value > 10 then value = b.value end
    else
        value = slice(value:gsub("[%c]", ""), 1, b.options.maxName or 48)
    end
    b.edited = true
    if b.value ~= value then
        b.value = value
        if b.mode == "kitchen" then filter(b) end
    end
    if not fromTyping or b.editor:GetValue() ~= value then
        b.sync = true
        b.editor:SetText(value)
        b.editor:SetCaretPos(utf8.len(value) or 0)
        b.sync = nil
    end
    b.input:Refresh(true)
end

local function activateInput(b, all)
    if b.options.locked then return end
    b.people = false
    b.editor:RequestFocus()
    if all then b.editor:SelectAllText(true) end
end

local function turnPage(b, delta)
    local count = #(b.people and b.options.recipients or b.list)
    local key = b.people and "personStart" or "first"
    b[key] = math.Clamp((b[key] or 1) + delta, 1, math.max(1, count - pageSize + 1))
    b.hover = nil
end

local function press(id, b)
    local options = b.options
    if not IsValid(options.entity) then return end
    if options.valid and not options.valid() then return end
    if id == "value" then activateInput(b, true)
    elseif id == "people" then
        b.people = not b.people
        b.editor:KillFocus()
    elseif id == "prev" or id == "next" then turnPage(b, id == "prev" and -pageSize or pageSize)
    elseif id == "send" then
        b.input:Refresh(true)
        if not b.canSubmit or b.people then return end
        options.submit(b.mode == "kitchen" and b.selected.id or b.value)
        if IsValid(b.input) then b.input:Refresh(true) end
    elseif b.mode == "tpe" then
        if options.locked then return end
        if id == "Effacer" then setValue(b, "")
        elseif id == "Retour" then setValue(b, b.value:sub(1, -2))
        elseif id:match("^%d$") then setValue(b, (b.edited and b.value or "") .. id) end
    else
        local op, n = id:match("^(%a+)(%d+)$")
        n = tonumber(n)
        if not n then return end
        if op == "who" and b.people then
            local recipient = options.recipients[n]
            if not recipient or n > 1 and not IsValid(recipient.value) then return end
            b.person, b.people = n, false
            options.recipient(recipient.value)
        elseif not b.people then
            local item = b.list[n]
            if not item then return end
            pick(b, item)
            if b.mode == "bar" and (op == "less" or op == "more") then
                options.adjust(item.id, op == "more" and 1 or -1)
            end
        end
    end
    b.hover = nil
    if IsValid(b.input) then b.input:Refresh(true) end
    UI.Sound("select")
end

local function showValue(b, x, y, w, placeholder)
    local focused = b.editor:HasFocus()
    local value = b.value
    if focused then
        local split = math.Clamp(b.editor:GetCaretPos(), 0, utf8.len(value) or 0)
        local prefix = split == 0 and "" or slice(value, 1, split)
        local suffix = slice(value, split + 1)
        local blink = UI.ReducedMotion() or RealTime() % 1 < .62
        while #prefix > 0 and UI.Measure(prefix, "worldCaption") > w - 80 do prefix = slice(prefix, 2) end
        value = prefix .. (blink and "│" or " ") .. suffix
    end
    if b.mode == "tpe" then value = (value ~= "" and value or "0") .. " PR" end
    button(b, "value", nil, x, y, w, 60, focused, b.options.locked)
    label(value ~= "" and value or placeholder, x + 17, y + 30, b.mode == "tpe" and "worldBody" or "worldCaption",
        value == "" and theme.muted or theme.text, left, w - 35)
end

local function drawPayment(b)
    local s, locked = b.state, b.options.locked
    showValue(b, 28, 88, 444, "Montant")
    label(s.valid and s.detail or s.label, 250, 178, "worldCaption", s.valid and theme.secondary or theme.danger, center, 442)
    if not locked then
        for index, key in ipairs(digitKeys) do
            local x, y = 28 + (index - 1) % 3 * 150, 210 + math.floor((index - 1) / 3) * 70
            button(b, key, key, x, y, 142, 62)
        end
    else
        UI.DrawIcon("payment", 211, 251, 78, theme.accent)
        label("Transaction en attente", 250, 369, "worldBody", theme.text, center)
        label("Seul le vendeur peut l’annuler.", 250, 414, "worldCaption", theme.secondary, center)
    end
    button(b, "send", locked and "Annuler la transaction" or "Présenter le montant", 28, 510, 444, 68,
        b.canSubmit, not b.canSubmit, locked and "close" or "payment", locked and theme.danger or theme.cyan)
end

local function drawProducts(b)
    local options = b.options
    local bar, people = b.mode == "bar", b.people
    local first = people and b.personStart or b.first
    local list = people and options.recipients or b.list
    local rowW = people and 888 or 510
    if people then
        label("Choisir un destinataire", 30, 116, "worldBody")
        button(b, "people", "Revenir", 708, 86, 206, 60)
    else
        showValue(b, 26, 86, 510, bar and "Nom du cocktail" or "Rechercher un plat")
        local who = options.recipients[b.person]
        button(b, "people", who.label, 552, 86, 362, 60, false, false, "person")
    end
    local y = 160
    if #list == 0 then label("Aucun résultat", 40, 201, "worldCaption", theme.muted) end
    for n = first, math.min(#list, first + pageSize - 1) do
        local item = list[n]
        if people then
            button(b, "who" .. n, item.label, 26, y, rowW, 58, n == b.person, n > 1 and not IsValid(item.value), "person")
        elseif bar then
            local amount, canAdd = options.quantity(item.id)
            button(b, "item" .. n, nil, 26, y, 312, 58, b.selected == item)
            label(item.name, 43, y + 18, "worldCaption", theme.text, left, 283)
            label(item.detail, 43, y + 42, "worldSmall", theme.secondary, left, 283)
            button(b, "less" .. n, "−", 346, y, 59, 58, false, amount == 0)
            label(amount, 438, y + 30, "worldBody", amount > 0 and theme.accent or theme.muted, center)
            button(b, "more" .. n, "+", 477, y, 59, 58, false, not canAdd)
        else
            button(b, "item" .. n, item.name, 26, y, 510, 58, b.selected == item, false, "food")
        end
        y = y + 65
    end
    button(b, "prev", "Précédent", 26, 490, 158, 50, false, first <= 1)
    label(#list == 0 and "0" or string.format("%d–%d / %d", first, math.min(#list, first + 4), #list),
        26 + rowW / 2, 515, "worldSmall", theme.secondary, center)
    button(b, "next", "Suivant", 26 + rowW - 158, 490, 158, 50, false, first + 4 >= #list)
    if people then return end

    local chosen, state = b.selected, b.state
    if not IsValid(b.model) then UI.DrawIcon(bar and "glass" or "food", 672, 184, 86, theme.accent) end
    label(chosen and chosen.name or "Sélection", 733, 330, "worldBody", theme.text, center, 342)
    if b.detail then
        for i = 1, math.min(4, #b.detail) do
            label(b.detail[i], 733, 362 + (i - 1) * b.lineHeight, "worldCaption", theme.secondary, center, 342)
        end
    end
    if bar then
        label(state.error or state.label, 733, 440, "worldSmall", state.error and theme.danger or theme.text, center, 354)
        label(b.quantity .. " / " .. options.limit .. " doses", 733, 491, "worldCaption", theme.accent, center)
    else
        label(options.status(), 733, 492, "worldSmall", theme.accent, center, 346)
    end
    label(bar and state.detail or "Choisissez un plat, puis son destinataire.", 28, 592, "worldSmall", theme.secondary, left, 505)
    button(b, "send", bar and state.action or "Préparer et servir", 552, 556, 362, 70, b.canSubmit,
        not b.canSubmit, bar and "glass" or "food")
end

local function paintStation(b)
    glass(0, 0, b.width, b.height, false, .18)
    draw.RoundedBox(20, 2, 2, b.width - 4, b.height - 4, UI.Color(theme.background, 223))
    local icon = b.mode == "tpe" and "payment" or b.mode == "bar" and "glass" or "food"
    UI.DrawIcon(icon, 31, 23, 36, theme.accent)
    label(b.options.title, 84, 42, "worldBody", theme.text, left, b.width - 171)
    button(b, "close", nil, b.width - 70, 16, 48, 48)
    UI.DrawIcon("close", b.width - 58, 28, 24, theme.text)
    surface.SetDrawColor(theme.line)
    surface.DrawRect(27, 73, b.width - 54, 2)
    if b.mode == "tpe" then drawPayment(b) else drawProducts(b) end
end

local function anchoredPoint(b, eye, origin)
    if not IsValid(b.entity) then return end
    local p = b.entity:LocalToWorld(b.localAnchor)
    local towards = p - eye
    local distance = towards:Length()
    if distance < 8 then return origin end
    local fov = math.Clamp(LocalPlayer():GetFOV(), 35, 115)
    b.zoom = math.Clamp(math.tan(math.rad(fov * .5)), .36, 1.17) * .97
    return p + Vector(0, 0, math.min(5, distance * .065))
end

local function open(options, mode)
    if IsValid(current) then current:Close() end
    local ent = options.entity
    if not IsValid(ent) then return end
    local terminal = mode == "tpe"
    local b = UI.WorldChallenge(ent)
    local frame
    local function close() if IsValid(frame) then frame:Remove() end end
    frame = b:Input(close, press)
    current = frame
    b.options, b.mode = options, mode
    b.width, b.height = terminal and 500 or 940, terminal and 608 or 648
    b.first, b.person, b.personStart = 1, 1, 1
    b.value = terminal and tostring(options.amount or "") or options.name or ""
    b.PaintSurface, b.anchorPoint, b.modelPass = paintStation, anchoredPoint, preview
    local trace = LocalPlayer():GetEyeTrace()
    local point = trace.Entity == ent and trace.HitPos or ent:NearestPoint(EyePos())
    b.localAnchor, b.inset = ent:WorldToLocal(point), .18
    frame.PPBoard = b
    frame.Close = close
    frame:SetKeyboardInputEnabled(true)
    local editor = vgui.Create("DTextEntry", frame)
    b.editor = editor
    editor:SetSize(1,1)
    editor:SetPos(-4,-4)
    editor:SetMouseInputEnabled(false)
    editor:SetText(b.value)
    editor:SetAllowNonAsciiCharacters(true)
    editor:SetUpdateOnType(true)
    editor.Paint = function() return true end
    editor.OnChange = function(p)
        if not b.sync then setValue(b, p:GetValue(), true) end
    end
    editor.OnEnter = function()
        if terminal and not options.locked then press("send", b) else editor:KillFocus() end
    end
    frame.OnMouseWheeled = function(_, delta)
        if not terminal then turnPage(b, -delta) end
        return true
    end
    frame.OnRemove = function()
        hook.Remove("PostDrawTranslucentRenderables", frame)
        if IsValid(b.model) then b.model:Remove() end
        if current == frame then current = nil end
    end
    function frame:Refresh(force)
        local now = CurTime()
        if not force and now < (b.nextRefresh or 0) then return end
        b.nextRefresh = now + .1
        if terminal then
            b.state = options.state(b.value)
            b.canSubmit = b.state.valid
        elseif mode == "bar" then
            b.state = options.state(b.value)
            b.quantity = 0
            for _, item in ipairs(options.items) do b.quantity = b.quantity + options.quantity(item.id) end
            b.canSubmit = b.state.ready
        else
            b.canSubmit = b.selected ~= nil and options.ready()
        end
        if not terminal and b.person > 1 and not IsValid(options.recipients[b.person].value) then
            b.person = 1
            options.recipient(NULL)
        end
    end
    if not terminal then filter(b) else activateInput(b, true) end
    frame:Refresh(true)
    return frame
end

function UI.MixtureMenu(options) return open(options, "bar") end
function UI.ServingCatalog(options) return open(options, "kitchen") end
function UI.PaymentMenu(options) return open(options, "tpe") end

local lastHint
function UI.ServicePrompt(ent, data)
    if not IsValid(ent) or IsValid(current) then return end
    local eye = EyePos()
    local point = ent:WorldSpaceCenter()
    local ray = point - eye
    local dist = ray:Length()
    if dist < 6 or dist > 380 then return end
    local dir = ray / dist
    if dir:Dot(EyeAngles():Forward()) < .42 then return end
    local ang = dir:Angle():Right():AngleEx(-dir)
    local key = data.title .. "|" .. data.detail .. "|" .. data.hint
    if not lastHint or key ~= lastHint.key then
        local rows = {}
        local height = 17
        for n, value in ipairs({data.title,data.detail,data.hint}) do
            if value ~= "" then
                local role = n == 1 and "worldBody" or "worldCaption"
                local lines, h = UI.Wrap(value, role, 545)
                for _, text in ipairs(lines) do
                    rows[#rows + 1] = {text, height + h * .5, role, n}
                    height = height + h
                end
            end
        end
        lastHint = {key=key,rows=rows,h=height+20}
    end
    local scale = math.Clamp(dist * .00068, .019, .070)
    local origin = point - dir * math.min(13, dist * .26) - ang:Right() * (lastHint.h * scale + 3)
    cam.Start3D2D(origin, ang, scale)
    draw.RoundedBox(16, -324, 0, 648, lastHint.h, UI.Color(theme.background, 232))
    UI.DrawIcon(data.icon, -302, 18, 38, theme.accent)
    for _, row in ipairs(lastHint.rows) do
        label(row[1], -246, row[2], row[3], row[4] == 1 and theme.text or row[4] == 2 and theme.secondary or theme.accent)
    end
    if data.progress ~= nil then
        draw.RoundedBox(3, -246, lastHint.h - 11, 541, 5, theme.line)
        draw.RoundedBox(3, -246, lastHint.h - 11, 541 * data.progress, 5, theme.success)
    end
    cam.End3D2D()
end


local UI = PP.UI
local H,S = UI.HUD,UI.Scale
function H.Intoxication(label,kind)
    local compass=H.GetRect("compass")
    local y=compass and compass.y+compass.h+S(9) or S(94)
    local color=kind=="coma" and "danger" or kind=="treatment" and "amber" or "secondary"
    local width=math.min(S(560),ScrW()-S(64))
    local lines,lh=UI.Wrap(label,"caption",width-S(30))
    local textWidth=0 for _,line in ipairs(lines) do textWidth=math.max(textWidth,UI.Measure(line,"caption")) end
    local x=(ScrW()-textWidth)/2
    UI.DrawIcon(kind=="treatment" and "health" or "glass",x-S(27),y,S(17),UI.Color(color))
    for i,line in ipairs(lines) do H.Text(line,"caption",x,y+(i-1)*lh,color) end
    return {x=x-S(27),y=y,w=textWidth+S(27),h=#lines*lh}
end
function UI.Vision.Intoxication(level,coma)
    if coma then
        DrawColorModify({["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,
            ["$pp_colour_brightness"]=-.85,["$pp_colour_contrast"]=.2,["$pp_colour_colour"]=0,
            ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0})
        return
    end
    DrawMotionBlur(.12,math.min(level*.7,.7),.025)
    DrawColorModify({["$pp_colour_addr"]=.02*level,["$pp_colour_addg"]=0,["$pp_colour_addb"]=0,
        ["$pp_colour_brightness"]=0,["$pp_colour_contrast"]=1-level*.12,["$pp_colour_colour"]=1-level*.35,
        ["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0})
end

