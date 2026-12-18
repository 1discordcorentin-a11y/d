-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/organizations/menu_cl.lua
-- Вкладка «Организации» в F4 FastRP (ui_tablist, скин SUP). Данные приходят по открытому разделу (runtime_sv O.snapshot).
-- Перерисовка с сервера не сбрасывает ввод: пока фокус в поле, render() откладывается; значения полей живут в forms.
local panel, nav, body, data, page, number, search, filter
local forms, pending, editing = {}, false, nil
local render
local col = ui.col
local L, C, R = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local cDanger, cOk, cDim = Color(190, 45, 45), Color(45, 150, 75), Color(255, 255, 255, 12)

local labels = {deposit="Взнос", withdraw="Снятие", adjust="Корректировка", join="Вступление", kick="Исключение",
    leave="Выход", invite="Приглашение", reject="Отказ", rank="Назначение", role="Ранг", removeRole="Удаление ранга",
    create="Создание", approve="Приём", transfer="Передача", reward="Награда", upgrade="Улучшение", policy="Дипломатия",
    put="На склад", take="Со склада", submit="Сдано", banner="Логотип", apply="Заявка", cancel="Отмена", edit="Изменения",
    dissolve="Роспуск"}
local modes = {open="Открытая", invite="По заявке", closed="Закрытая"}
local modeOrder = {"open", "invite", "closed"}
local relations = {alliance="Союз", enemy="Вражда", neutral="Нейтралитет", accept="принято", cancel="разорвано"}
local relationColor = {alliance=Color(45, 150, 75), enemy=Color(190, 45, 45), neutral=Color(120, 120, 120)}
local capNames = {members="Участники", ranks="Ранги", slots="Места на складе", weight="Вес склада, кг", treasury="Лимит казны"}
local rights = {{"invite","Приглашать и принимать"}, {"kick","Исключать"}, {"setRank","Назначать ранги"},
    {"motd","Менять объявление"}, {"deposit","Пополнять казну"}, {"withdraw","Снимать деньги"}, {"view","Видеть склад"},
    {"put","Класть на склад"}, {"take","Забирать со склада"}, {"upgrade","Покупать улучшения"}, {"policy","Дипломатия"},
    {"war","Управлять войнами (скоро)"}}
local palette = {"#568ac7", "#3380ff", "#36b9d6", "#2fb39a", "#3fae4e", "#8cc63f", "#e0c341", "#f0a030",
    "#f07830", "#e04848", "#d6336c", "#c04fd0", "#8a5cf0", "#7a8a99", "#c8c8c8", "#8b5a2b"}

-- ── утилиты ──────────────────────────────────────────────────────────────────
local function hex(s)
    if not isstring(s) then return end
    local r, g, b = s:match("^#?(%x%x)(%x%x)(%x%x)$")
    if r then return Color(tonumber(r, 16), tonumber(g, 16), tonumber(b, 16)) end
end
local function orgColor(s) return hex(s) or col.SUP end
local function accent() return data and data.me and orgColor(data.me.color) or col.SUP end
local function num(n) return string.Comma(math.floor(tonumber(n) or 0)) end
local function money(n) return rp.FormatMoney(tonumber(n) or 0) end
local function tagged(name, tag) return (tag and tag ~= "" and "["..tag.."] " or "")..(name or "") end
local function msk(t) return os.date("!%d.%m %H:%M", (tonumber(t) or 0) + 10800) end
local function can(k) return data.me and (data.me.owner or data.me.perms[k]) and true or false end
local function online(sid) return IsValid(player.GetBySteamID64(sid)) end

local function text(s, font, x, y, c, ax, ay)
    return draw.SimpleTextOutlined(tostring(s), font, x, y, c or col.White, ax or L, ay or C, 1, col.Black)
end
local function fit(s, font, w)
    s = tostring(s or "")
    surface.SetFont(font)
    if surface.GetTextSize(s) <= w then return s end
    while #s > 0 and surface.GetTextSize(s.."…") > w do
        s = s:gsub("[%z\1-\127\194-\244][\128-\191]*$", "")
    end
    return s.."…"
end
local function initial(s)
    return tostring(s or "?"):match("^[%z\1-\127\194-\244][\128-\191]*") or "?"
end
local function bar(x, y, w, h, frac, c)
    draw.OutlinedBox(x, y, w, h, col.Header, col.Outline)
    frac = math.Clamp(tonumber(frac) or 0, 0, 1)
    if frac > 0 then draw.Box(x + 1, y + 1, math.max(1, (w - 2) * frac), h - 2, c or col.SUP) end
end
local function logo(x, y, size, name, c)
    local mat = name and rp.orgs.GetBanner(name)
    if mat then
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(x, y, size, size)
    else
        draw.Box(x, y, size, size, ColorAlpha(c or col.SUP, 90))
        text(initial(name), size >= 64 and "ui.40" or size >= 40 and "ui.26" or "ui.20", x + size / 2, y + size / 2, col.White, C, C)
    end
    draw.Outline(x, y, size, size, col.Outline)
end

-- ── сеть ─────────────────────────────────────────────────────────────────────
local function send(k, args)
    args = args or {}
    args.action = k
    if data and data.me and k ~= "read" then args.orgId = data.me.id end
    net.Start("FastOrg.Action")
    net.WriteString(util.TableToJSON(args))
    net.SendToServer()
end
local function open(id, n)
    local nextPage = id or "overview"
    if nextPage ~= page then forms = {} end
    editing = nil
    page, number = nextPage, n or 1
    send("read", {page=page, number=number, search=search, filter=filter})
end
local function confirm(s, fn) ui.BoolRequest("Организации", s, function(ok) if ok then fn() end end) end

-- ── строительные блоки ───────────────────────────────────────────────────────
local function add(class, h, parent)
    local p = vgui.Create(class, parent or body)
    p:Dock(TOP) p:DockMargin(0, 0, 0, 6)
    if h then p:SetTall(h) end
    if class == "DPanel" then p.Paint = function() end end
    return p
end
local function card(h, paint)
    local p = add("DPanel", h)
    p.Paint = function(s, w, hh)
        draw.OutlinedBox(0, 0, w, hh, col.FlatBlack, col.Outline)
        if paint then paint(s, w, hh) end
    end
    return p
end
local function header(s, right)
    local p = add("DPanel", 34)
    p.Paint = function(_, w, h)
        draw.OutlinedBox(0, 0, w, h, col.Header, col.Outline)
        draw.Box(1, 1, 3, h - 2, accent())
        text(s, "ui.20", 14, h / 2)
        local r = isfunction(right) and right() or right
        if r then text(r, "ui.18", w - 12, h / 2, col.OffWhite, R) end
    end
    return p
end
local function empty(s) card(40, function(_, w, h) text(s, "ui.18", w / 2, h / 2, col.OffWhite, C) end) end
local function button(parent, s, fn, kind, w)
    local b = vgui.Create("DButton", parent)
    b:SetText(s) b:SetFont("ui.18") b.fontset = true
    surface.SetFont("ui.18")
    b:SetWide(w or (surface.GetTextSize(s) + 26))
    b:Dock(RIGHT) b:DockMargin(6, 0, 0, 0)
    if kind == "primary" then b.Active = true
    elseif kind == "danger" then b.Active, b.BackgroundColor = true, cDanger
    elseif kind == "ok" then b.Active, b.BackgroundColor = true, cOk end
    b.DoClick = function() if fn then fn(b) end end
    return b
end
local function inset(p, l, t, r, b) p:DockPadding(l or 8, t or 6, r or 8, b or 6) return p end
local function input(parent, key, default, placeholder, numeric)
    local e = vgui.Create("DTextEntry", parent)
    e:SetFont("ui.18")
    local v = forms[key]
    if v == nil then v = default end
    e:SetText(v ~= nil and tostring(v) or "")
    if placeholder then e:SetPlaceholderText(placeholder) end
    if numeric then e:SetNumeric(true) end
    e.OnChange = function(s) forms[key] = s:GetValue() end
    return e
end
local function caption(parent, s, w)
    local l = vgui.Create("DLabel", parent)
    l:Dock(LEFT) l:SetWide(w or 160) l:SetFont("ui.18") l:SetTextColor(col.OffWhite) l:SetText(s)
    return l
end
local function field(key, title, default, placeholder, h)
    local p = add("DPanel", h or 32)
    caption(p, title)
    local e = input(p, key, default, placeholder)
    e:Dock(FILL)
    if h and h > 40 then e:SetMultiline(true) end
    return e, p
end
local function combo(parent, key, order, names, selected, onSelect, w)
    local c = vgui.Create("DComboBox", parent)
    c:SetFont("ui.18") c:SetSortItems(false)
    if w then c:Dock(RIGHT) c:SetWide(w) c:DockMargin(6, 0, 0, 0) else c:Dock(FILL) end
    local current = forms[key] or selected
    for _, k in ipairs(order) do c:AddChoice(names[k] or k, k, k == current) end
    -- AddChoice(..., true) сам зовёт OnSelect, поэтому обработчик ставим после заполнения
    c.OnSelect = function(_, _, _, v) forms[key] = v if onSelect then onSelect(v) end end
    return c
end
local function toggle(parent, key, s, on)
    local c = vgui.Create("DCheckBoxLabel", parent)
    c:SetText(s) c:SetFont("ui.18") c:SetTextColor(col.White)
    local v = forms[key]
    if v == nil then v = on and true or false end
    c:SetValue(v and 1 or 0)
    c.OnChange = function(_, val) forms[key] = val end
    return c
end
local function wrapped(parent, s, color)
    local l = vgui.Create("DLabel", parent)
    l:Dock(TOP) l:SetFont("ui.18") l:SetTextColor(color or col.White)
    l:SetWrap(true) l:SetAutoStretchVertical(true)
    l:SetText(s)
    return l
end
-- Плитки: {значение|функция, подпись, доля для полоски|nil, цвет полоски|nil}
local function stats(list)
    local p = add("DPanel", 62)
    p.Paint = function(_, w, h)
        local n, gap = #list, 6
        local tw = math.floor((w - gap * (n - 1)) / n)
        for i, s in ipairs(list) do
            local x = (i - 1) * (tw + gap)
            draw.OutlinedBox(x, 0, tw, h, col.FlatBlack, col.Outline)
            local v = isfunction(s[1]) and s[1]() or s[1]
            text(fit(v, "ui.26", tw - 20), "ui.26", x + 10, 22)
            text(s[2], "ui.17", x + 10, h - 17, col.OffWhite)
            if s[3] then bar(x + 1, h - 5, tw - 2, 4, s[3], s[4] or accent()) end
        end
    end
    return p
end

local function rankIndex()
    local idx = {}
    for i, r in ipairs(data.ranks or {}) do idx[r.name] = i end
    return idx
end
local function nickOf(sid)
    if not sid then return "?" end
    local ply = player.GetBySteamID64(sid)
    if IsValid(ply) then return ply:Nick() end
    for _, r in ipairs(data.members or {}) do
        if r.SteamID == sid and r.nick and r.nick ~= "" then return r.nick end
    end
    return sid
end

-- ── страницы ─────────────────────────────────────────────────────────────────
local function swatches(parent, key, current, onPick)
    local row = vgui.Create("DPanel", parent)
    row:Dock(FILL) row.Paint = function() end
    local list = table.Copy(palette)
    if hex(current) and not table.HasValue(list, string.lower(current)) then table.insert(list, 1, string.lower(current)) end
    for _, h in ipairs(list) do
        local c = hex(h)
        local b = vgui.Create("DButton", row)
        b:Dock(LEFT) b:SetWide(26) b:DockMargin(0, 3, 4, 3) b:SetText("")
        b.Paint = function(s, w, hh)
            local selected = string.lower(forms[key] or current or "") == h
            draw.Box(0, 0, w, hh, c)
            draw.Outline(0, 0, w, hh, selected and col.White or s.Hovered and col.OffWhite or col.Outline, selected and 2 or 1)
        end
        b.DoClick = function() forms[key] = h if onPick then onPick(h) end end
    end
end

local function profile(m)
    local adding = not m
    local function value(k, default) local v = forms[k] if v == nil then return default end return v end
    if adding then
        header("Новая организация", "Стоимость "..money(data.cost))
    else
        header("Настройки", "#"..m.id)
    end
    local owner = adding or m.owner
    -- превью
    card(70, function(_, w, h)
        local c = orgColor(value("color", m and m.color or palette[1]))
        local name = value("name", m and m.name or "")
        if name == "" then name = "Название" end
        local tag = value("tag", m and m.tag or "")
        draw.Box(1, 1, 3, h - 2, c)
        logo(14, 9, 52, name, c)
        text(fit(tagged(name, tag), "ui.26", w - 90), "ui.26", 78, 24, c)
        text(modes[value("kind", m and m.kind or "invite")] or "", "ui.17", 78, 50, col.OffWhite)
    end)
    local box = inset(card(nil))
    box:SetTall(10)
    local function grow(p) box:SetTall(box:GetTall() + p:GetTall() + 6) end
    local function line(h) local p = add("DPanel", h or 32, box) grow(p) return p end
    if adding then
        local p = line() caption(p, "Название") local e = input(p, "name", "", "3–32 символа") e:Dock(FILL)
    end
    local hasTag = m and m.tag and m.tag ~= ""
    if owner and not hasTag then
        local p = line() caption(p, "Тег") local e = input(p, "tag", "", "2–8 символов, сменить нельзя") e:Dock(FILL)
    end
    if owner then
        local p = line(32) caption(p, "Цвет") swatches(p, "color", m and m.color or palette[1])
        p = line(64) caption(p, "Описание") local e = input(p, "description", m and m.description or "", "Чем занимается организация") e:Dock(FILL) e:SetMultiline(true)
    end
    if adding or can("motd") then
        local p = line(64) caption(p, "Объявление") local e = input(p, "motd", m and m.motd or "", "Видят только участники") e:Dock(FILL) e:SetMultiline(true)
    end
    if owner then
        local p = line() caption(p, "Набор") combo(p, "kind", modeOrder, modes, m and m.kind or "invite")
        p = line(24) local t = toggle(p, "hidden", "Скрыть казну от участников без права снятия", m and m.hidden) t:Dock(FILL) t:DockMargin(160, 0, 0, 0)
    end
    if adding or can("motd") then
        local p = add("DPanel", 34)
        button(p, adding and ("Создать за "..money(data.cost)) or "Сохранить", function()
            local args = {motd=value("motd", m and m.motd or "")}
            if adding then args.name = value("name", "") end
            if owner then
                args.kind = value("kind", m and m.kind or "invite")
                args.color = value("color", m and m.color or palette[1])
                args.description = value("description", m and m.description or "")
                args.hidden = value("hidden", m and m.hidden or false) and true or false
                if not hasTag then args.tag = value("tag", "") end
            end
            if adding then
                confirm("Создать «"..tagged(args.name, args.tag).."» за "..money(data.cost).."?", function() send("create", args) end)
            else send("edit", args) end
        end, "primary")
    end
    if adding then return end
    header("Управление")
    local p = add("DPanel", 34)
    if m.owner then
        button(p, "Распустить", function()
            ui.StringRequest("Роспуск", "Казна и склад будут удалены. Введите название организации.", "", function(v)
                send("dissolve", {confirm=v})
            end)
        end, "danger")
        button(p, "Редактор логотипа", function() rp.orgs.OpenOrgBannerEditor({Owner=true}) end)
    else
        button(p, "Покинуть организацию", function() confirm("Покинуть «"..m.name.."»?", function() send("leave") end) end, "danger")
    end
end

local function catalogRow(i, r, applied)
    local c = orgColor(r.Color)
    local ai = tonumber(r.ai)
    local p = add("DPanel", 52)
    if r.description and r.description ~= "" then p:SetTooltip(r.description) end
    inset(p, 0, 10, 10, 10)
    local rightW = 0
    if not data.me then
        local state = applied[ai]
        if state == 1 then
            button(p, "Вступить", function() send("join", {id=ai}) end, "ok")
        elseif state == 0 then
            button(p, "Отменить заявку", function() send("cancel", {id=ai}) end)
        elseif r.kind == "open" then
            button(p, "Вступить", function() send("join", {id=ai}) end, "primary")
        elseif r.kind == "invite" then
            button(p, "Подать заявку", function() send("join", {id=ai}) end, "primary")
        end
    elseif can("policy") and ai ~= data.me.id then
        button(p, "Отношения", function()
            local menu = ui.DermaMenu()
            for _, k in ipairs({"alliance", "neutral", "enemy"}) do
                menu:AddOption(relations[k], function()
                    local verb = ({alliance="Предложить союз", neutral="Предложить нейтралитет", enemy="Объявить вражду"})[k]
                    confirm(verb.." «"..r.Name.."»?", function() send("policy", {kind=k, other=ai}) end)
                end)
            end
            menu:Open()
        end)
    end
    p.PerformLayout = function(s)
        rightW = 0
        for _, ch in ipairs(s:GetChildren()) do rightW = rightW + ch:GetWide() + 6 end
    end
    local place = ((number or 1) - 1) * 20 + i
    local mine = data.me and ai == data.me.id
    p.Paint = function(s, w, h)
        local hovered = s:IsHovered() or s:IsChildHovered()
        draw.OutlinedBox(0, 0, w, h, mine and ColorAlpha(c, 45) or col.FlatBlack, hovered and col.White or col.Outline)
        draw.Box(1, 1, 3, h - 2, c)
        local medal = page == "top" and (place == 1 and col.Gold or place == 2 and col.OffWhite or place == 3 and Color(205, 127, 50))
        text(place, "ui.22", 24, h / 2, medal or col.White, C)
        logo(48, 6, h - 12, r.Name, c)
        local x = 48 + h - 12 + 10
        local scoreW = 110
        text(fit(tagged(r.Name, r.tag), "ui.22", w - x - rightW - scoreW - 10), "ui.22", x, h / 2 - 9)
        local sub = (modes[r.kind] or "?").." · "..num(r.total).." чел."
        if r.description and r.description ~= "" then sub = sub.." · "..r.description end
        text(fit(sub, "ui.17", w - x - rightW - scoreW - 10), "ui.17", x, h / 2 + 11, col.OffWhite)
        surface.SetFont("ui.17")
        local unitW = surface.GetTextSize("очк.")
        text("очк.", "ui.17", w - rightW - 10, h / 2 + 1, col.OffWhite, R)
        text(num(r.score), "ui.20", w - rightW - 14 - unitW, h / 2, col.White, R)
    end
end

local function catalog()
    header(page == "top" and "Рейтинг по очкам" or "Каталог организаций", "Страница "..(number or 1))
    local p = add("DPanel", 32)
    local function refresh() search = forms.search or search open(page) end
    button(p, "Найти", refresh, "primary")
    combo(p, "filter", {"all", "open", "invite", "closed"},
        {all="Все", open=modes.open, invite=modes.invite, closed=modes.closed}, filter or "all",
        function(v) filter = v refresh() end, 140)
    local q = input(p, "search", search or "", "Название или тег")
    q:Dock(FILL) q.OnEnter = refresh
    local applied = {}
    for _, r in ipairs(data.requests or {}) do if r.ai then applied[tonumber(r.ai)] = tonumber(r.invited) end end
    local rows = data.catalog or {}
    for i, r in ipairs(rows) do
        if i > 20 then break end
        catalogRow(i, r, applied)
    end
    if #rows == 0 then empty(search and search ~= "" and "Ничего не найдено" or "Организаций пока нет") end
    if #rows > 20 or (number or 1) > 1 then
        local pager = add("DPanel", 32)
        if #rows > 20 then button(pager, "Дальше →", function() open(page, number + 1) end) end
        if number > 1 then button(pager, "← Назад", function() open(page, number - 1) end) end
    end
end

local function invitations()
    header("Приглашения и заявки")
    local list = data.requests or {}
    for _, r in ipairs(list) do
        local invited = tonumber(r.invited) == 1
        local ai = tonumber(r.ai)
        local p = inset(card(44), 8, 8, 8, 8)
        button(p, "Отменить", function() send("cancel", {id=ai}) end)
        if invited then button(p, "Вступить", function() send("join", {id=ai}) end, "ok") end
        local paint = p.Paint
        p.Paint = function(s, w, h)
            paint(s, w, h)
            text(invited and "Приглашение" or "Заявка", "ui.17", 12, h / 2 - 9, invited and col.Gold or col.OffWhite)
            text(fit(r.Name, "ui.20", w - 240), "ui.20", 12, h / 2 + 9)
        end
    end
    if #list == 0 then empty("Нет приглашений и поданных заявок") end
end

-- Описание задания для подсказки «?»: что засчитывается, по типу события (progress_sv / runtime_sv O.record).
local itemNames = {ent_medpack="аптечки", base_food="еду"}
local function taskHint(t)
    local target = tonumber(t.target) or 0
    local how
    if t.event == "minutes" then
        how = "Просто играйте: каждая минута, которую любой участник проводит на сервере не в АФК, даёт +1."
            .."\nНужно "..num(target).." мин. на всю организацию (≈"..math.Round(target / 60, 1).." ч)."
    elseif t.event == "printer" then
        how = "Забирайте деньги из денежных принтеров: каждый снятый доллар идёт в прогресс."
    elseif t.event == "arrest" then
        how = "Арестовывайте нарушителей, играя за полицию: каждый арест участником даёт +1."
    elseif t.event == "salary" then
        how = "Получайте зарплату на любой профессии: каждая выплата участнику даёт +1."
    elseif t.event == "purchase" then
        how = "Покупайте товары в магазине F4: каждая покупка участником даёт +1."
    elseif t.event == "item" then
        local name = itemNames[t.item]
        if not name then
            for _, item in ipairs(data.bag or {}) do if item.class == t.item then name = "«"..item.label.."»" break end end
        end
        how = "Сдайте "..(name or "нужные предметы").." из инвентаря кнопкой «Сдать» на вкладке «Задания»."
            .."\nКнопка появляется, когда предмет есть в инвентаре."
    else
        how = t.label or "Задание организации"
    end
    return how.."\n\nПрогресс общий для всех участников."
        .."\nНаграда: "..money(t.money).." в казну и "..num(t.points).." очков организации."
end

local function taskCards(short)
    local period = data.period
    if not period then
        if not short then header("Задания") end
        empty("Сейчас нет активных заданий")
        return
    end
    header(short and "Задания организации" or "Задания", "до "..msk(period.ends).." МСК")
    local me = LocalPlayer():SteamID64()
    for _, t in ipairs(period.tasks or {}) do
        local v = (data.progress or {})[t.id] or (data.progress or {})[tostring(t.id)] or {total=0, by={}}
        local total, target = tonumber(v.total) or 0, tonumber(t.target) or 1
        local done = total >= target
        local p = inset(card(short and 46 or 66), 10, short and 8 or 10, 10, short and 8 or 24)
        if not short and t.event == "item" and not done then
            for _, item in ipairs(data.bag or {}) do
                if item.class == t.item then
                    button(p, "Сдать", function()
                        confirm("Сдать до "..math.min(target - total, item.count).." шт. «"..item.label.."»?", function()
                            send("submit", {code=t.id, class=item.class, index=item.index})
                        end)
                    end, "primary")
                    break
                end
            end
        end
        local help = vgui.Create("DPanel", p)
        help:SetSize(16, 16) help:SetMouseInputEnabled(true) help:SetCursor("hand")
        help:SetTooltip(taskHint(t))
        help.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and accent() or col.Outline)
            draw.SimpleText("?", "ui.17", w / 2, h / 2, col.White, C, C)
        end
        local paint = p.Paint
        p.Paint = function(s, w, h)
            paint(s, w, h)
            local right = 10
            for _, ch in ipairs(s:GetChildren()) do if ch ~= help then right = right + ch:GetWide() + 6 end end
            local label = fit(t.label, "ui.20", w - right - 140)
            text(label, "ui.20", 10, 14)
            surface.SetFont("ui.20")
            help:SetPos(10 + surface.GetTextSize(label) + 6, 6)
            text(num(math.min(total, target)).." / "..num(target), "ui.20", w - right, 14, done and col.Green or col.White, R)
            bar(10, 27, w - right - 10, 8, total / target, done and cOk or accent())
            if not short then
                local mine = (v.by or {})[me] or 0
                text("Награда: "..money(t.money).." + "..num(t.points).." очк.", "ui.17", 10, h - 14, col.OffWhite)
                text("Ваш вклад: "..num(mine), "ui.17", w - right, h - 14, col.OffWhite, R)
            end
        end
    end
end

local function overview(m)
    local c = orgColor(m.color)
    local hero = card(96, function(_, w, h)
        draw.Box(1, 1, 3, h - 2, c)
        logo(14, 12, 72, m.name, c)
        text(fit(tagged(m.name, m.tag), "ui.30", w - 220), "ui.30", 100, 30, c)
        text("Ваш ранг: "..m.role..((m.owner and m.role ~= "Владелец") and " · глава" or ""), "ui.18", 100, 58, col.White)
        text((modes[m.kind] or "").." · #"..m.id, "ui.17", 100, 78, col.OffWhite)
    end)
    if m.description and m.description ~= "" then hero:SetTooltip(m.description) end
    local members = data.members or {}
    local caps = m.caps or {}
    local tiles = {
        {function() local n = 0 for _, r in ipairs(members) do if online(r.SteamID) then n = n + 1 end end return n end, "в сети"},
        {#members.." / "..num(caps.members), "участники", #members / math.max(1, tonumber(caps.members) or 1)},
        {num(m.points), "очки"},
    }
    if m.money then table.insert(tiles, {money(m.money), "казна", (tonumber(m.money) or 0) / math.max(1, tonumber(caps.treasury) or 1)}) end
    stats(tiles)
    if can("invite") and #(data.requests or {}) > 0 then
        local n = 0
        for _, r in ipairs(data.requests) do if tonumber(r.invited) ~= 1 then n = n + 1 end end
        if n > 0 then
            local p = inset(card(40, function(_, w, h) text("Новых заявок: "..n, "ui.20", 12, h / 2, col.Gold) end), 8, 6, 8, 6)
            button(p, "Открыть состав", function() open("ranks") end, "primary")
        end
    end
    header("Объявление")
    local motd = inset(card(nil), 12, 8, 12, 10)
    local motdText = m.motd or ""
    wrapped(motd, motdText ~= "" and motdText or "Объявлений пока нет", motdText ~= "" and col.White or col.OffWhite)
    motd.PerformLayout = function(s) s:SizeToChildren(false, true) s:SetTall(s:GetTall() + 10) end
    taskCards(true)
end

local function editRole(old)
    editing = {kind="role", old=old}
    local key = "role:"..(old and old.name or "")
    body:Clear()
    local h = header(old and ("Ранг «"..old.name.."»") or "Новый ранг")
    inset(h, 0, 4, 4, 4)
    button(h, "← Назад", function() editing = nil forms = {} render() end)
    local box = inset(card(nil), 10, 8, 10, 8)
    local p = add("DPanel", 32, box)
    caption(p, "Название") local e = input(p, key..":name", old and old.name or "", "1–32 символа") e:Dock(FILL)
    local grid = add("DPanel", math.ceil(#rights / 2) * 28, box)
    grid.PerformLayout = function(s, w)
        for i, ch in ipairs(s:GetChildren()) do
            local col2 = (i - 1) % 2
            ch:SetPos(col2 * math.floor(w / 2), math.floor((i - 1) / 2) * 28 + 4)
            ch:SetWide(math.floor(w / 2) - 8)
        end
    end
    for _, r in ipairs(rights) do toggle(grid, key..":"..r[1], r[2], old and old[r[1]]) end
    box:SetTall(32 + grid:GetTall() + 6 + 22)
    local actions = add("DPanel", 34)
    button(actions, "Сохранить", function()
        local a = {name=forms[key..":name"] or (old and old.name or ""), old=old and old.name}
        for _, r in ipairs(rights) do
            local v = forms[key..":"..r[1]]
            if v == nil then v = old and old[r[1]] or false end
            a[r[1]] = v and true or false
        end
        editing = nil
        send("role", a)
    end, "primary")
    if old and old ~= data.ranks[1] then
        button(actions, "Удалить ранг", function()
            confirm("Удалить ранг «"..old.name.."»? Участники с ним получат начальный ранг.", function()
                editing = nil
                send("removeRole", {old=old.name})
            end)
        end, "danger")
    end
end

local function roster(m)
    local ranks = data.ranks or {}
    local idx = rankIndex()
    local myWeight = m.owner and 1000 or idx[m.role] or 0
    -- ранги
    header("Ранги", #ranks.." / "..num(m.caps.ranks))
    for i, r in ipairs(ranks) do
        local p = inset(card(36), 8, 4, 6, 4)
        if m.owner and i < #ranks then button(p, "Изменить", function() editRole(r) end) end
        local paint = p.Paint
        p.Paint = function(s, w, h)
            paint(s, w, h)
            text(i == #ranks and "★" or i, "ui.18", 18, h / 2, i == #ranks and col.Gold or col.OffWhite, C)
            local perms = {}
            for _, k in ipairs(rights) do if r[k[1]] then perms[#perms + 1] = k[2] end end
            text(r.name, "ui.20", 38, h / 2)
            surface.SetFont("ui.20")
            local nw = surface.GetTextSize(r.name)
            local note = i == #ranks and "все права" or (#perms > 0 and table.concat(perms, ", ") or "без прав")
            text(fit(note, "ui.17", w - 38 - nw - 130), "ui.17", 38 + nw + 12, h / 2, col.OffWhite)
        end
    end
    if m.owner and #ranks < (tonumber(m.caps.ranks) or 0) then
        local p = add("DPanel", 32)
        button(p, "+ Новый ранг", function() editRole() end, "primary")
    end
    -- приглашения
    if can("invite") then
        header("Пригласить")
        local p = add("DPanel", 32)
        button(p, "Пригласить", function()
            local sid = string.Trim(forms.inviteSid or "")
            if sid == "" then return end
            forms.inviteSid = nil
            send("invite", {sid=sid})
        end, "primary")
        button(p, "Игрок на сервере", function()
            local list = {}
            for _, pl in ipairs(player.GetHumans()) do
                if pl ~= LocalPlayer() and not pl:GetOrgID() then list[#list + 1] = pl end
            end
            if #list == 0 then notification.AddLegacy("Нет игроков без организации", NOTIFY_GENERIC, 3) return end
            ui.PlayerRequest(list, function(pl) if IsValid(pl) then send("invite", {sid=pl:SteamID64()}) end end)
        end)
        local e = input(p, "inviteSid", "", "SteamID64 игрока")
        e:Dock(FILL)
        local reqs = data.requests or {}
        if #reqs > 0 then
            header("Заявки и приглашения", tostring(#reqs))
            for _, r in ipairs(reqs) do
                local invited = tonumber(r.invited) == 1
                local q = inset(card(40), 8, 5, 6, 5)
                button(q, invited and "Отозвать" or "Отклонить", function() send("reject", {sid=r.sid}) end)
                if not invited then button(q, "Принять", function() send("approve", {sid=r.sid}) end, "ok") end
                local paint = q.Paint
                q.Paint = function(s, w, h)
                    paint(s, w, h)
                    draw.Box(10, h / 2 - 4, 8, 8, online(r.sid) and col.Green or col.Grey)
                    local who = r.nick and r.nick ~= "" and r.nick or r.sid
                    text(fit(who, "ui.20", w - 330), "ui.20", 26, h / 2)
                    text(invited and "приглашён" or "хочет вступить", "ui.17", w - 220, h / 2, invited and col.OffWhite or col.Gold, R)
                end
            end
        end
    end
    -- участники
    local members = table.Copy(data.members or {})
    for _, r in ipairs(members) do r.w = r.SteamID == m.leader and 1000 or idx[r.role] or 0 r.on = online(r.SteamID) end
    table.sort(members, function(a, b)
        if a.w ~= b.w then return a.w > b.w end
        if a.on ~= b.on then return a.on end
        return string.lower(a.nick or a.SteamID) < string.lower(b.nick or b.SteamID)
    end)
    header("Участники", #members.." / "..num(m.caps.members))
    local me = LocalPlayer():SteamID64()
    for _, r in ipairs(members) do
        local id = r.SteamID
        local p = inset(card(44), 48, 7, 6, 7)
        local av = vgui.Create("AvatarImage", p)
        av:SetPos(8, 6) av:SetSize(32, 32) av:SetSteamID(id, 32) av:SetMouseInputEnabled(false)
        local mayAct = id ~= m.leader and id ~= me and (m.owner or r.w < myWeight)
        if mayAct and (can("kick") or can("setRank") or m.owner) then
            button(p, "Действия", function()
                local menu = ui.DermaMenu()
                if can("setRank") then
                    local sub = menu:AddSubMenu("Назначить ранг")
                    for i, role in ipairs(ranks) do
                        if i < #ranks and role.name ~= r.role and (m.owner or i < myWeight) then
                            sub:AddOption(role.name, function() send("rank", {sid=id, role=role.name}) end)
                        end
                    end
                end
                if can("kick") then
                    menu:AddOption("Исключить", function() confirm("Исключить "..nickOf(id).."?", function() send("kick", {sid=id}) end) end)
                end
                if m.owner then
                    menu:AddOption("Передать руководство", function()
                        confirm("Передать организацию игроку "..nickOf(id).."? Вы станете обычным участником.", function() send("transfer", {sid=id}) end)
                    end)
                end
                menu:AddOption("Скопировать SteamID64", function() SetClipboardText(id) end)
                menu:Open()
            end)
        end
        local paint = p.Paint
        p.Paint = function(s, w, h)
            paint(s, w, h)
            draw.Box(34, 30, 8, 8, online(id) and col.Green or col.Grey)
            draw.Outline(34, 30, 8, 8, col.Black)
            local leader = id == m.leader
            text(fit(nickOf(id)..(id == me and " (вы)" or ""), "ui.20", w - 300), "ui.20", 50, h / 2)
            text(leader and "Владелец" or r.role, "ui.18", w - 110, h / 2, leader and col.Gold or col.OffWhite, R)
        end
    end
end

local function treasury(m)
    if not m.money then header("Казна") empty("Казна скрыта владельцем") return end
    local cap = tonumber(m.caps.treasury) or 1
    card(70, function(_, w, h)
        text(money(m.money), "ui.30", 14, 24)
        text("из "..money(cap), "ui.18", w - 14, 24, col.OffWhite, R)
        bar(14, 46, w - 28, 10, (tonumber(m.money) or 0) / math.max(1, cap), accent())
    end)
    if can("deposit") or can("withdraw") then
        local p = add("DPanel", 32)
        local amount = function() return tonumber(forms.amount) end
        if can("withdraw") then button(p, "Снять", function()
            local n = amount() if not n or n <= 0 then return end
            send("withdraw", {amount=n})
        end) end
        if can("deposit") then button(p, "Внести", function()
            local n = amount() if not n or n <= 0 then return end
            send("deposit", {amount=n})
        end, "primary") end
        local e = input(p, "amount", "", "Сумма", true)
        e:Dock(FILL)
        local quick = add("DPanel", 26)
        for _, v in ipairs({100000, 10000, 1000}) do
            local b = button(quick, "+"..num(v), function()
                forms.amount = tostring((tonumber(forms.amount) or 0) + v)
                if IsValid(e) then e:SetText(forms.amount) end
            end)
            b:SetFont("ui.17")
        end
        local all = button(quick, "Мой кошелёк", function()
            forms.amount = tostring(math.floor(data.testBalance or LocalPlayer():GetMoney() or 0))
            if IsValid(e) then e:SetText(forms.amount) end
        end)
        all:SetFont("ui.17")
    end
end

local function history(compact)
    header(compact and "Движение средств" or "Журнал")
    local logs = data.logs or {}
    if #logs == 0 then empty("Записей пока нет") return end
    local orgNames = {}
    for _, o in ipairs(data.orgs or {}) do orgNames[tostring(o.ai)] = tagged(o.Name, o.tag) end
    for _, r in ipairs(logs) do
        local details = tostring(r.details or "")
        details = details:gsub("%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d%d", nickOf)
        details = details:gsub("%a+", function(w) return relations[w] or nil end)
        if r.action == "policy" then details = details:gsub("#(%d+)", function(n) return orgNames[n] and "· "..orgNames[n] or nil end) end
        if (r.action == "deposit" or r.action == "withdraw") and tonumber(details) then
            details = (r.action == "deposit" and "+" or "−")..money(math.abs(tonumber(details)))
        end
        if r.action == "reward" then
            details = details:gsub("%+(%d+) / %+(%d+)$", function(cash, pts) return "· +"..money(cash).." · +"..num(pts).." очк." end)
        end
        local actor = r.actor and r.actor ~= "" and nickOf(r.actor) or "Система"
        card(30, function(_, w, h)
            text(msk(r.created), "ui.17", 10, h / 2, col.OffWhite)
            text(labels[r.action] or r.action, "ui.18", 100, h / 2, col.White)
            local who = fit(actor, "ui.17", 150)
            surface.SetFont("ui.17")
            text(who, "ui.17", w - 10, h / 2, col.OffWhite, R)
            text(fit(details, "ui.18", w - 230 - 26 - surface.GetTextSize(who)), "ui.18", 230, h / 2, col.White)
        end):SetTooltip(actor..": "..details)
    end
end

local function storage(m)
    local st = data.storage or {rows={}, grams=0, count=0}
    local slots, weight = tonumber(m.caps.slots) or 1, tonumber(m.caps.weight) or 1
    stats({
        {num(st.count).." / "..num(slots), "мест занято", st.count / math.max(1, slots)},
        {string.format("%.1f / %s", st.grams / 1000, num(weight)), "вес, кг", st.grams / 1000 / math.max(1, weight)},
    })
    for _, group in ipairs({{"take", "Склад организации", st.rows, "Забрать"}, {"put", "Ваш инвентарь", data.bag or {}, "Положить"}}) do
        if group[1] == "take" and can("view") or group[1] == "put" and can("put") then
            header(group[2], tostring(#group[3]))
            for _, item in ipairs(group[3]) do
                local p = inset(card(36), 8, 4, 6, 4)
                local usable = can(group[1]) and (group[1] == "take" or item.allowed)
                if usable then
                    button(p, group[4], function() send(group[1], {class=item.class, index=item.index, token=item.token}) end,
                        group[1] == "put" and "primary" or nil)
                end
                local paint = p.Paint
                p.Paint = function(s, w, h)
                    paint(s, w, h)
                    text(fit(item.label, "ui.20", w - 330), "ui.20", 12, h / 2, (group[1] == "put" and not item.allowed) and col.Grey or col.White)
                    text("× "..num(item.count), "ui.18", w - 220, h / 2, col.OffWhite, R)
                    text(string.format("%.2f кг", (tonumber(item.grams) or 0) / 1000), "ui.17", w - 120, h / 2, col.OffWhite, R)
                end
                if group[1] == "put" and not item.allowed then p:SetTooltip("Этот предмет нельзя хранить на складе") end
            end
            if #group[3] == 0 then empty(group[1] == "take" and "Склад пуст" or "В инвентаре нет предметов") end
        end
    end
end

local function upgrades(m)
    header("Улучшения", num(m.points).." очк."..(m.money and " · "..money(m.money) or ""))
    local list = data.upgrades or {}
    local names = {}
    local function label(u) return (tostring(u.label or u.id):gsub("%d%d%d%d+", function(d) return num(tonumber(d)) end)) end
    for _, u in ipairs(list) do names[u.id] = label(u) end
    for _, u in ipairs(list) do
        local bought = (data.bought or {})[u.id]
        local locked = u.requires and u.requires ~= "" and not (data.bought or {})[u.requires]
        local cash = m.money == nil or (tonumber(m.money) or 0) >= (tonumber(u.cost) or 0)
        local score = (tonumber(m.points) or 0) >= (tonumber(u.points) or 0)
        local p = inset(card(52), 8, 10, 8, 10)
        if bought then
            -- без кнопки
        elseif can("upgrade") and not locked then
            if cash and score then
                button(p, "Купить", function()
                    confirm("Купить «"..names[u.id].."» за "..money(u.cost).." и "..num(u.points).." очк.?", function() send("upgrade", {code=u.id}) end)
                end, "primary")
            else
                local b = button(p, "Купить")
                b:SetDisabled(true)
                b:SetTooltip(not cash and not score and "Не хватает денег в казне и очков" or not cash and "Не хватает денег в казне" or "Не хватает очков")
            end
        end
        local paint = p.Paint
        p.Paint = function(s, w, h)
            paint(s, w, h)
            if bought then draw.Box(1, 1, 3, h - 2, cOk) end
            text(fit(names[u.id], "ui.20", w - 330), "ui.20", 14, 16, locked and col.Grey or col.White)
            local cur = (m.caps or {})[u.kind]
            local what = (capNames[u.kind] or u.kind)..": "..(cur and num(cur) or "?").." → "..num(u.value)
            if locked then what = "Сначала: "..(names[u.requires] or u.requires) end
            text(what, "ui.17", 14, 36, col.OffWhite)
            if bought then text("Куплено", "ui.20", w - 14, h / 2, col.Green, R)
            else
                local right = 14
                for _, ch in ipairs(s:GetChildren()) do right = right + ch:GetWide() + 6 end
                text(money(u.cost), "ui.18", w - right, 16, (locked or cash) and col.White or col.Red, R)
                text(num(u.points).." очк.", "ui.17", w - right, 36, (locked or score) and col.OffWhite or col.Red, R)
            end
        end
    end
    if #list == 0 then empty("Улучшения не настроены") end
end

local function policy(m)
    if can("policy") then
        header("Новые отношения")
        local p = add("DPanel", 32)
        local orgs, names, order = data.orgs or {}, {}, {}
        for _, o in ipairs(orgs) do
            local k = tostring(o.ai)
            order[#order + 1] = k
            names[k] = tagged(o.Name, o.tag)
        end
        button(p, "Предложить", function()
            local other, kind = tonumber(forms.policyOrg), forms.policyKind or "alliance"
            if not other then notification.AddLegacy("Выберите организацию", NOTIFY_GENERIC, 3) return end
            local verb = ({alliance="Предложить союз", neutral="Предложить нейтралитет", enemy="Объявить вражду"})[kind] or relations[kind]
            confirm(verb.." «"..(names[tostring(other)] or other).."»?", function() send("policy", {kind=kind, other=other}) end)
        end, "primary")
        combo(p, "policyKind", {"alliance", "neutral", "enemy"}, relations, "alliance", nil, 150)
        local c = combo(p, "policyOrg", order, names, nil)
        if not forms.policyOrg then c:SetValue(#order > 0 and "Выберите организацию" or "Других организаций нет") end
    end
    local list = data.policy or {}
    header("Отношения", tostring(#list))
    for _, r in ipairs(list) do
        local pending = tonumber(r.accepted) == 0
        local incoming = pending and tonumber(r.target) == m.id
        local ai = tonumber(r.ai)
        local p = inset(card(40), 8, 5, 6, 5)
        if can("policy") then
            button(p, pending and not incoming and "Отозвать" or pending and "Отклонить" or "Разорвать", function()
                confirm("Отменить отношения с «"..r.Name.."»?", function() send("policy", {kind="cancel", other=ai}) end)
            end)
            if incoming then button(p, "Принять", function() send("policy", {kind="accept", other=ai}) end, "ok") end
        end
        local paint = p.Paint
        p.Paint = function(s, w, h)
            paint(s, w, h)
            draw.Box(1, 1, 3, h - 2, relationColor[r.kind] or col.Grey)
            text(fit(r.Name, "ui.20", w - 360), "ui.20", 14, h / 2)
            local state = relations[r.kind] or r.kind
            if pending then state = state..(incoming and " · входящий запрос" or " · ждёт ответа") end
            text(state, "ui.18", w - 200, h / 2, pending and col.Gold or col.OffWhite, R)
        end
    end
    if #list == 0 then empty("Ни с кем нет отношений") end
end

local map, mapState
local function territories()
    header("Территории", "скоро")
    if not map and mapState == nil then
        if file.Exists("fastorg_map.png", "DATA") then map = Material("../data/fastorg_map.png", "smooth")
        else
            mapState = "loading"
            http.Fetch("https://fastrp.ru/map/rp_bangclaw_fastrp.png", function(bytes, _, _, status)
                if status == 200 and bytes:sub(1, 8) == "\137PNG\r\n\26\n" then
                    file.Write("fastorg_map.png", bytes)
                    map, mapState = Material("../data/fastorg_map.png", "smooth"), nil
                else mapState = "fail" end
            end, function() mapState = "fail" end)
        end
    end
    local war = data.war or {grid=1, rows={}}
    local p = card(380)
    local accentColor = accent()
    p.Paint = function(_, w, h)
        draw.OutlinedBox(0, 0, w, h, col.FlatBlack, col.Outline)
        local size = math.min(w - 2, (h - 2) * 4096 / 2906)
        local x, y = (w - size) / 2, 1
        if map then surface.SetMaterial(map) surface.SetDrawColor(255, 255, 255) surface.DrawTexturedRect(x, y, size, size * 2906 / 4096)
        else text(mapState == "fail" and "Карта не загрузилась" or "Загрузка карты…", "ui.17", 12, h - 16, col.OffWhite) end
        local step = size / math.max(1, tonumber(war.grid) or 1)
        for _, zone in ipairs(war.rows or {}) do
            surface.SetDrawColor(accentColor.r, accentColor.g, accentColor.b, 110)
            surface.DrawRect(x + zone.x * step, y + zone.y * step, step, step)
            surface.SetDrawColor(255, 255, 255)
            surface.DrawOutlinedRect(x + zone.x * step, y + zone.y * step, step, step)
        end
    end
    for _, z in ipairs(war.rows or {}) do
        card(30, function(_, w, h)
            text(z.label, "ui.18", 12, h / 2)
            text("квадрат "..(z.x + 1)..":"..(z.y + 1), "ui.17", w - 12, h / 2, col.OffWhite, R)
        end)
    end
end

-- ── каркас ───────────────────────────────────────────────────────────────────
local memberTabs = {{"overview","Обзор"}, {"ranks","Состав"}, {"tasks","Задания"}, {"treasury","Казна"},
    {"storage","Хранилище"}, {"upgrades","Улучшения"}, {"policy","Дипломатия"},
    {"history","Журнал"}, {"top","Рейтинг"}, {"settings","Настройки"}}
local guestTabs = {{"catalog","Каталог"}, {"requests","Приглашения"}, {"create","Создать"}}

local function buildNav(m)
    nav = vgui.Create("DPanel", panel)
    nav:Dock(LEFT) nav:SetWide(170) nav:DockMargin(6, 6, 0, 6)
    nav.Paint = function() end
    local top = vgui.Create("DPanel", nav)
    top:Dock(TOP) top:SetTall(m and 64 or 48) top:DockMargin(0, 0, 0, 6)
    top.Paint = function(_, w, h)
        draw.OutlinedBox(0, 0, w, h, col.Header, col.Outline)
        if m then
            local c = orgColor(m.color)
            draw.Box(1, h - 3, w - 2, 2, c)
            logo(8, 8, 46, m.name, c)
            text(fit(m.name, "ui.18", w - 66), "ui.18", 60, 22, col.White)
            text(fit(m.role, "ui.17", w - 66), "ui.17", 60, 42, col.OffWhite)
        else
            text("Организации", "ui.20", w / 2, 16, col.White, C)
            text("вы не состоите", "ui.17", w / 2, 34, col.OffWhite, C)
        end
    end
    if m then top:SetTooltip(tagged(m.name, m.tag)) end
    for _, t in ipairs(m and memberTabs or guestTabs) do
        if t[1] ~= "storage" or can("view") or can("put") then
            local b = vgui.Create("DButton", nav)
            b:Dock(TOP) b:SetTall(34) b:DockMargin(0, 0, 0, 2)
            b:SetText(t[2]) b:SetFont("ui.24") b.fontset = true
            b.Active = t[1] == page
            b.Paint = function(btn, w, h) derma.SkinHook("Paint", "TabButton", btn, w, h) end
            b.DoClick = function() if page ~= t[1] or editing then open(t[1]) end end
        end
    end
end

function render()
    if not IsValid(panel) or not data then return end
    if editing then pending = true return end
    pending = false
    local scroll = IsValid(body) and body.page == page and body:GetVBar():GetScroll() or 0
    panel:Clear()
    local m = data.me
    if data.error then
        body = vgui.Create("DScrollPanel", panel)
        body:Dock(FILL) body:DockMargin(6, 6, 6, 6) body.Paint = function() end
        header("Организации")
        empty(data.error)
        local p = add("DPanel", 32)
        button(p, "Обновить", function() open(page) end, "primary")
        return
    end
    if not m and page ~= "create" and page ~= "requests" then page = "catalog" end
    if m and (page == "catalog" or page == "create" or page == "requests") then open() return end
    if m and page == "storage" and not (can("view") or can("put")) then open() return end
    if page == "territories" then open() return end -- вкладка скрыта, пока не готова
    buildNav(m)
    body = vgui.Create("DScrollPanel", panel)
    body:Dock(FILL) body:DockMargin(6, 6, 6, 6)
    body.Paint = function() end
    body.page = page
    local vbar = body:GetVBar()
    vbar:SetWide(6) vbar:DockMargin(4, 0, 0, 0)
    if data.testBalance then
        card(26, function(_, w, h)
            draw.Box(1, 1, 3, h - 2, col.Orange)
            text("Тестовый режим · баланс "..money(data.testBalance).." · предметы тестовые", "ui.17", 12, h / 2, col.Orange)
        end)
    end
    if page == "catalog" or page == "top" then catalog()
    elseif page == "create" then profile(nil)
    elseif page == "settings" then profile(m)
    elseif page == "requests" then invitations()
    elseif page == "ranks" then roster(m)
    elseif page == "overview" then overview(m)
    elseif page == "tasks" then taskCards(false)
    elseif page == "treasury" then treasury(m) if m.money then history(true) end
    elseif page == "history" then history(false)
    elseif page == "storage" then storage(m)
    elseif page == "upgrades" then upgrades(m)
    elseif page == "policy" then policy(m)
    elseif page == "territories" then territories()
    end
    if scroll > 0 then
        timer.Simple(0, function()
            if IsValid(body) and body.page == page then body:InvalidateLayout(true) body:GetVBar():SetScroll(scroll) end
        end)
    end
end

local function focusInside()
    local f = vgui.GetKeyboardFocus()
    return IsValid(f) and IsValid(panel) and f:HasParent(panel)
end

net.Receive("FastOrg.View", function()
    local bytes = net.ReadData(net.ReadUInt(16))
    local nextData = util.JSONToTable(util.Decompress(bytes) or "", true, true)
    if not nextData then return end
    if page == "catalog" and nextData.requested == "overview" and nextData.me then page = "overview" end
    if nextData.requested and nextData.requested ~= page and not (page == "catalog" and not nextData.me) then return end
    local sameOrg = data and data.me and nextData.me and data.me.id == nextData.me.id
    data = nextData
    if not sameOrg then editing = nil end
    -- ввод не сбрасываем: дорисуем, когда поле потеряет фокус
    if focusInside() or editing then pending = true return end
    render()
end)
net.Receive("FastOrg.Open", function() rp.OpenOrganizationTab() end)
hook("PopulateF4Tabs", "FastOrg", function(tabs, fr)
    tabs.orgTab = tabs:AddTab("Организации", function()
        panel = vgui.Create("DPanel", fr)
        panel.Paint = function() end
        panel.OnRemove = function(self) if self == panel then send("close") panel = nil end end
        panel.Think = function()
            if pending and not editing and not focusInside() then render() end
        end
        search, filter, forms, editing, pending = nil, nil, {}, nil, false
        open()
        return panel
    end)
end)

