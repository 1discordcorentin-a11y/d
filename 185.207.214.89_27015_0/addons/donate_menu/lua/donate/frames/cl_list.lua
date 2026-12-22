-- oink.industries
-- lua source: addons/donate_menu/lua/donate/frames/cl_list.lua
local cfg = donate.config

local base_page = {}

local lock_icon = WebMaterial('mcases/lock.png', 'smooth')

function IGS_RequestPurchases(uids)
    net.Start("IGS_PurchasesRequest")
    if istable(uids) and #uids > 0 then
        net.WriteUInt(#uids, 8)
        for i = 1, #uids do
            net.WriteString(uids[i])
        end
    else
        net.WriteUInt(0, 8)
    end
    net.SendToServer()
end

net.Receive("IGS_PurchasesSync", function()
    local ply = net.ReadEntity()
    if not IsValid(ply) then return end

    local n = net.ReadUInt(12)
    ply.igsPurchases = ply.igsPurchases or {}
    for i = 1, n do
        local uid = net.ReadString()
        local num = net.ReadUInt(32)
        ply.igsPurchases[uid] = num
    end

    hook.Run("IGS.PurchasesUpdated", ply)
end)

function base_page:Init()
    self:Dock(FILL)
    self:DockMargin(ww(96), hh(48), ww(96), hh(48))

    self.selected = self:Add('donate.page.buy')
    self.selected:Dock(RIGHT)

    self.selected:SetWide(ww(502))

    self.header = self:Add('Panel')
    self.header:Dock(TOP)
    self.header:SetTall(hh(72))


    local header = self.header
    do
        header.search = header:Add('donate.textentry')
        header.search:Dock(LEFT)
        header.search:SetWide(ww(382))

        function header.search.entry.Think(_)
            local entry = _
            local text = entry:GetValue()
            if _.old_text == text then return end

            _.old_text = text
            local vbar = self.scroll:GetVBar()
            if vbar then
                vbar:SetScroll(0)
            end
            self:UpdateList(text)
        end

        header.sort = header:Add('DButton')
        local sort = header.sort
        do
            sort:Dock(RIGHT)
            sort:SetWide(ww(330))
            sort:SetText('')
            self.steps = {
                { 'rarity_priority', true, 'по умолчанию' },
                { 'price', true, 'сначала дорогое' },
                { 'price', false, 'сначала дешевое' }
            }
            self.step_index = 1

            function sort.DoClick(_)
                self.step_index = self.step_index == #self.steps and 1 or self.step_index + 1
                self:UpdateList(header.search:GetText(), true)
            end

            function sort.Paint(_, w, h)
                local by_price = self.by_price
                draw.SimpleText(self.steps[self.step_index][3], 'donate.regular.20', w - ww(76), h / 2, cfg.clrs.passive,
                    TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

                surface.SetDrawColor(255, 255, 255, 50)
                surface.SetMaterial(cfg.mats.sort)
                local a, b = by_price and 1 or 0, by_price and 0 or 1
                surface.DrawTexturedRectUV(w - ww(45 + 14), h / 2 - hh(24) / 2, hh(24), hh(24), 0, a, 1, b)
            end
        end
    end
end

function base_page:Setup(name, class)
    self.name = name
    self.class = class
    self.scroll = self:Add('DScrollPanel')
    self.scroll:GetVBar():SetHideButtons(true)
    self.scroll:DockMargin(0, hh(48), ww(18), 0)
    self.scroll:Dock(FILL)

    function self.scroll:Paint(w, h)
        -- paint.startPanel(self, false, true)

        -- draw.RoundedBox(12, 0,0 ,w, h, color_white)
    end

    function self.scroll:PaintOver()
        -- paint.endPanel(false, true)
    end

    local vbar = self.scroll:GetVBar()

    function vbar:Paint(w, h)
        RNDX.Draw(2, ww(1), 0, ww(2), h, Color(77, 77, 77, 60))
    end

    vbar.btnGrip:SetCursor('hand')
    function vbar.btnGrip:Paint(w, h)
        RNDX.Draw(2, 0, 0, w, h, color_white:WithAlpha(0.3))
    end

    vbar.btnUp.Paint = nil

    vbar:SetWide(5)

    self.by_price = true
    self:UpdateList()
end

function base_page:UpdateList(text, ignore)
    local name = self.name
    local items = self:GetItems(text)[name] or {}
    if self.step_index == 1 then
        table.sort(items, function(a, b)
            if a.rarity_priority ~= b.rarity_priority then
                if self.name == 'Остальное' then return a.rarity_priority < b.rarity_priority end
                return a.rarity_priority > b.rarity_priority
            end

            if self.name == 'Остальное' then return a.price < b.price end
            return a.price > b.price
        end)
    else
        table.SortByMember(items, self.steps[self.step_index][1], ! self.steps[self.step_index][2])
    end
    if #(self.old_items or {}) == #items and not ignore then return end
    if ignore then
        self.header.search.entry:SetValue('')
    end
    self.old_items = items

    if IsValid(self.scroll.list) then self.scroll.list:Remove() end
    self.scroll.list = self.scroll:Add('DGrid')

    local item_list = self.scroll.list
    do
        item_list:Dock(FILL)
        item_list:SetCols(3)
        item_list:SetColWide(ww(402))
        item_list:SetRowHeight(hh(276))

        for k, obj in ipairs(items) do
            if k == 1 then self.selected:SetItem(obj) end
            local card = vgui.Create('donate.page.card')

            if ! obj or (obj and ! obj.name) then continue end
            card:SetTable(obj, self)
            item_list:AddItem(card)
        end
    end
    self.scroll:InvalidateLayout(false)
    self.scroll:InvalidateChildren(true)
end

local cyrillic_case_map = {
    ["А"] = "а",
    ["Б"] = "б",
    ["В"] = "в",
    ["Г"] = "г",
    ["Д"] = "д",
    ["Е"] = "е",
    ["Ё"] = "ё",
    ["Ж"] = "ж",
    ["З"] = "з",
    ["И"] = "и",
    ["Й"] = "й",
    ["К"] = "к",
    ["Л"] = "л",
    ["М"] = "м",
    ["Н"] = "н",
    ["О"] = "о",
    ["П"] = "п",
    ["Р"] = "р",
    ["С"] = "с",
    ["Т"] = "т",
    ["У"] = "у",
    ["Ф"] = "ф",
    ["Х"] = "х",
    ["Ц"] = "ц",
    ["Ч"] = "ч",
    ["Ш"] = "ш",
    ["Щ"] = "щ",
    ["Ъ"] = "ъ",
    ["Ы"] = "ы",
    ["Ь"] = "ь",
    ["Э"] = "э",
    ["Ю"] = "ю",
    ["Я"] = "я"
}

local function utf8_chars(str)
    local i = 1
    local len = #str
    return function()
        if i > len then return nil end
        local c = string.byte(str, i)
        local char_len = 1
        if c >= 0xF0 then
            char_len = 4
        elseif c >= 0xE0 then
            char_len = 3
        elseif c >= 0xC0 then
            char_len = 2
        end
        local char = string.sub(str, i, i + char_len - 1)
        i = i + char_len
        return char
    end
end

local function utf8_tolower(str)
    local result = {}
    for ch in utf8_chars(str) do
        table.insert(result, cyrillic_case_map[ch] or string.lower(ch))
    end
    return table.concat(result)
end

function base_page:GetItems(filter)
    filter = filter and utf8_tolower(filter)
    local tbl = {}
    for k, v in pairs(IGS.GetItems()) do
        if k != 0 and v.hidden != true then
            if filter and utf8_tolower(v.name):find(filter) == nil then
                continue
            end
            v.category = v.category or 'Остальное'
            v.rarity_priority = v.meta and v.meta.rarity_priority or 0
            tbl[v.category] = tbl[v.category] or {}
            tbl[v.category][#tbl[v.category] + 1] = v
        end
    end
    return tbl
end

function base_page:CreateAnim()

end

function base_page:CloseAnim(callback)
    self:Remove()
    callback()
end

vgui.Register('donate.page', base_page, 'EditablePanel')


-- ================================================================================================


local card = {}

local function GetPurchases(uid)
    local lp = LocalPlayer()
    if not IsValid(lp) then return 0 end
    local t = lp.igsPurchases
    if not t then return 0 end
    return t[uid] or 0
end

function card:Init()
    self:SetSize(ww(382), hh(256))
    self:SetText('')

    self:DockPadding(ww(28), hh(28), ww(28), hh(28))
    self._purchases = 0

    self._hookID = "donate.card.pupd." .. tostring(self)
    hook.Add("IGS.PurchasesUpdated", self._hookID, function(ply)
        if ply ~= LocalPlayer() then return end
        if not IsValid(self) then
            hook.Remove("IGS.PurchasesUpdated", self._hookID)
            return
        end
        if not self.uid then return end
        local new = GetPurchases(self.uid)
        if new ~= self._purchases then
            self._purchases = new
            self:InvalidateLayout(true)
            self:InvalidateParent(true)
        end
    end)
end

function card:OnRemove()
    if self._hookID then
        hook.Remove("IGS.PurchasesUpdated", self._hookID)
        self._hookID = nil
    end
end

function card:SetModel(path)
    self.icon = self:Add('donate.model')
    local mdl = self.icon
    mdl:DockMargin(ww(30), hh(60), 0, ww(40))
    mdl:SetModel(path)
    mdl.tbl = self.tbl
    mdl.selected_page = self.selected_page
    mdl.DoClick = self.DoClick
end

function card:SetTable(tbl, parent)
    self.tbl = tbl
    self.uid = tbl.uid
    self.selected_page = parent.selected
    self._purchases = GetPurchases(self.uid)

    if (tbl.icon.isModel or tbl.icon.mode) and not tbl.image_url then
        return self:SetModel(tbl.icon.icon)
    end

    if tbl.image_url then
        return self:SetIcon(tbl.image_url)
    end

    if tbl.icon.icon then
        return self:SetIcon(tbl.icon.icon)
    end
end

function card:SetIcon(url)
    self.icon = self:Add('donate.icon')
    self.icon:SetSize(ww(300), hh(170))
    self.icon:Center()
    self.icon:SetURL(url)
end

function card:DoClick()
    self.selected_page:SetItem(self.tbl)
end

function card:Paint(w, h)
    self.angle = self.angle or 0
    local tbl = self.tbl
    local angle = self.angle
    local clr = tbl.highlight or IGS.RARITY['rare'].clr
    local gradient = { clr:WithAlpha(0.5), cfg.clrs.tab_back:WithAlpha(0) }
    local gradient_dark = { clr:WithAlpha(0.125), cfg.clrs.tab_back:WithAlpha(0) }
    local x, y = self:LocalToScreen(0, 0)

    self.hover_scale = Lerp(RealFrameTime() * 6, self.hover_scale or 1,
        (self:IsHovered() or (self.icon and self.icon:IsHovered())) and 1.2 or 1)
    local hover = self.hover_scale


    surface.Mask(function()
        RNDX.Draw(16, 0, 0, w, h, cfg.clrs.tab_back)
    end, function()
        local size = h * 0.8
        size = size * hover
        RNDX.DrawMaterial(16, -w, -h / 4, w * 2, w * 2, color_white:WithAlpha(0.3), cfg.mats.spin)
        RNDX.DrawShadows(size / 2, -size / 2, h - size / 2, size * hover, size, clr:WithAlpha(0.5), 100, 300,
            RNDX.SHAPE_CIRCLE)
        RNDX.DrawShadows(size / 2, w - size / 2, -size / 2, size, size, clr:WithAlpha(0.5), 100, 300, RNDX.SHAPE_CIRCLE)

        if tbl.discounted_from then
            --     paint.roundedBoxes.roundedBox(hh(12), ww(308)+x, hh(25)+y, ww(50), hh(20), {HexColor('EB4B4B'), HexColor('FF6F6F'), HexColor('FF6F6F'), HexColor('EB4B4B')})
        end
    end)

    if true then
        RNDX.Draw(hh(10), ww(308), hh(25), ww(50), hh(20), HexToColor('FF5B5B'))
    end

    local x, y = ww(28), hh(204)

    draw.SimpleText(tbl.name, 'donate.bold.24', x, hh(43), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    x = x + ww(8) + draw.SimpleText(tbl.price, 'donate.bold.24', x, y, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText('₽', 'donate.bold.24', x, y, cfg.clrs.active:WithAlpha(1), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)


    local y2 = hh(30)

    if tbl.discounted_from then
        local w2, h2 = draw.SimpleText(tbl.discounted_from, 'donate.bold.16', ww(28), hh(180), color_white:WithAlpha(0.2),
            TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        surface.SetDrawColor(HexToColor('EB4B4B'):Unpack())
        surface.DrawLine(ww(28), hh(182) + h2 - 5, ww(30) + w2, hh(182))
        y2 = y2 + hh(30)
        local sale = 100 - math.Round(tbl.price / tbl.discounted_from * 100)
        draw.SimpleText('-' .. sale .. '%', 'donate.bold.16', ww(333), hh(35), clr_white, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER)
    end

    if tbl.termin and tbl.termin != 0 then
        RNDX.Draw(hh(10), ww(318), y, ww(40), hh(20), color_white:WithAlpha(0.07), RNDX.SHAPE_CIRCLE)
        draw.SimpleText(tbl.termin .. 'd', 'donate.bold.16', ww(338), y + hh(10), cfg.clrs.passive, TEXT_ALIGN_CENTER,
            TEXT_ALIGN_CENTER)
    end
end

function card:PaintOver(w, h)
    local lp = LocalPlayer()
    local tbl = self.tbl
    if not tbl or not tbl.uid then return end

    local limit = lp:GetNW2Int("IGS_" .. tbl.uid .. "_limit", 50)
    local cur = lp.igsPurchases and lp.igsPurchases[tbl.uid] or 0

    if (limit > 0 and cur >= limit) or limit == 0 then
        local mat_size = h * 0.5
        surface.SetDrawColor(20, 20, 20, 200)
        surface.DrawRect(0, 0, w, h)

        surface.SetDrawColor(200, 200, 200, 200)
        surface.SetMaterial(lock_icon)
        surface.DrawTexturedRect(w / 2 - mat_size / 2, h / 2 - mat_size / 2, mat_size, mat_size)
    end
end

vgui.Register('donate.page.card', card, 'DButton')



-- ================================================================================================


local buy = {}

function buy:BuildIcon()
    self.icon = self:Add('Panel')
    local icon = self.icon
    do
        icon:Dock(TOP)
        icon:DockMargin(0, hh(132), 0, 0)

        icon:SetTall(hh(226))
    end
end

function buy:Init()
    self.header = self:Add('Panel')
    self:DockPadding(ww(36), hh(36), ww(36), hh(36))

    local header = self.header
    do
        header:SetTall(hh(88))
        header:Dock(TOP)

        header.left = header:Add('Panel')
        header.left:Dock(FILL)
        -- header.left:SetWide(ww(300))

        function header.left.Paint(_, w, h)
            local tbl = self.tbl or {}
            draw.SimpleText(tbl.category or '', 'donate.bold.20', ww(32), hh(11), cfg.clrs.passive, TEXT_ALIGN_LEFT,
                TEXT_ALIGN_CENTER)
            draw.SimpleText(tbl.name or '', 'donate.bold.36', 0, hh(58), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    self.icon = self:Add('Panel')
    local icon = self.icon
    do
        icon:Dock(TOP)
        icon:DockMargin(0, hh(132), 0, 0)

        icon:SetTall(hh(226))
    end

    self.desc = self:Add('Panel')
    self.desc:Dock(TOP)
    self.desc:DockMargin(0, hh(48), 0, 0)
    self.desc:SetTall(hh(220))

    function self.desc:Paint(w, h)
        draw.DrawText(self.text or '', 'donate.regular.16', w / 2, 0, color_white:WithAlpha(.1), TEXT_ALIGN_CENTER)
    end

    function self.desc:SetText(text)
        self.text = text
    end

    self.bottom = self:Add('Panel')
    local bottom = self.bottom
    do
        bottom:Dock(BOTTOM)
        bottom:SetTall(hh(84))
        bottom:DockPadding(ww(30), hh(14), ww(14), hh(14))

        function bottom.Paint(_, w, h)
            if ! self.tbl then return end

            local tbl = self.tbl or {}

            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(cfg.mats.border)
            surface.DrawTexturedRect(0, 0, w, h)
            local x, y = ww(30), hh(31)
            RNDX.Draw(hh(10), x, y, ww(50), hh(21), cfg.clrs.red, RNDX.SHAPE_CIRCLE)
            paint.startPanel(_)
            -- paint.outlines.drawOutline(h / 2, 0, 0, w, h, HexColor('EAC159'), nil, 1)
            do
                local w, h = ww(50), hh(21)
                if true then
                    surface.Mask(function()
                        paint.roundedBoxes.roundedBox(h / 2, x, y, w, h, cfg.clrs.none)
                    end, function()
                        paint.circles.drawCircle(x + w * 1.7, y, w, w, { color_white, color_white:WithAlpha(0) })
                    end)
                end
            end

            paint.endPanel()
            if tbl.discounted_from and tbl.discounted_from > 0 then
                local sale = 100 - math.Round(tbl.price / tbl.discounted_from * 100)
                draw.SimpleText('-' .. (sale) .. '%', 'donate.bold.16', x + ww(50) / 2, h / 2, clr_white,
                    TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        bottom.info = bottom:Add('Panel')
        bottom.info:Dock(LEFT)
        bottom.info:SetWide(ww(215))

        function bottom.info.Paint(_, w, h)
            if ! self.tbl then return end

            local tbl = self.tbl

            local x = ww(64)
            x = x + ww(8) +
                draw.SimpleText(tbl.price or '', 'donate.bold.24', x, h / 2, color_white, TEXT_ALIGN_LEFT,
                    TEXT_ALIGN_CENTER)
            draw.SimpleText('₽', 'donate.bold.24', x, h / 2, HexToColor('EAC159'), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        bottom.btn = bottom:Add('DButton')
        local btn = bottom.btn
        do
            btn:Dock(RIGHT)
            btn:SetFont('donate.bold.24')
            btn:SetTextColor(HexToColor('#413619'))
            btn:SetText('Купить')
            btn:SizeToContentsX()
            btn:SetText('')
            btn:SetWide(ww(166))


            function btn.DoClick(pnl)
                IGS.BoolRequest('Покупка', ('Вы уверены что хотите купить %s?'):format(self.tbl.name), function(yes)
                    if yes then
                        IGS.Purchase(self.tbl.uid, function(error, id)
                            if (error) then
                                IGS.ShowNotify('Ошибка', 'Транзакция')
                                surface.PlaySound("ambient/voices/citizen_beaten1.wav")
                                return
                            end

                            IGS.ShowNotify('Спасибо за покупку! Ваш предмет был помещен в /donate инвентарь',
                                'Транзакция')
                        end)
                    end
                end)
            end

            function btn.Paint(_, w, h)
                if ! self.tbl then return end

                RNDX.Draw(h / 2, 0, 0, w, h, HexToColor('EAC159'):WithAlpha(1), RNDX.SHAPE_CIRCLE)
                paint.startPanel(_)
                surface.Mask(function()
                    paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, cfg.clrs.none)
                end, function()
                    paint.circles.drawCircle(w * 1.2 * 2, -h, w * 2, w * 2, { color_white, color_white:WithAlpha(0) })
                end)

                paint.endPanel()

                draw.SimpleText('Купить', 'donate.bold.24', w / 2, h / 2, HexToColor('#413619'), TEXT_ALIGN_CENTER,
                    TEXT_ALIGN_CENTER)
            end
        end
    end
end

function buy:SetItem(tbl)
    self.tbl = tbl
    self.desc:SetText(tbl.description)

    if IsValid(self.icon.content) then self.icon.content:Remove() end


    if (tbl.icon.isModel or tbl.icon.mode) and not tbl.image_url then
        if ! IsValid(self.icon.mdl) then
            self.icon.content = self.icon:Add('donate.model')
        end
        self.icon.content:SetFOV(60)
        self.icon.content:SetModel(tbl.icon.icon)
        self.icon.content:Dock(FILL)
        self.icon.content:SetTall(hh(226))
        return
    end

    if tbl.image_url then
        return self:SetIcon(tbl.image_url)
    end

    if tbl.icon.icon then
        return self:SetIcon(tbl.icon.icon)
    end
end

function buy:SetIcon(url)
    if ! IsValid(self.icon.content) then
        self.icon.content = self.icon:Add('donate.icon')
    end
    self.icon.icon = self.icon.content
    local icon = self.icon.icon
    local cf = 394 / 300
    icon:SetSize(ww(394), hh(170 * cf))
    icon:Center()
    icon:SetURL(url)
end

function buy:PerformLayout()
    if self.icon.icon then
        self.icon.icon:Center()
    end
end

function buy:Paint(w, h)
    local clr = self.tbl and self.tbl.highlight or IGS.RARITY['rare'].clr
    self.clr = self.clr or IGS.RARITY['rare'].clr

    self.clr = self.clr:Lerp(clr, FrameTime() * 8)
    local clr = self.clr

    local gradient = { clr:WithAlpha(0.2), cfg.clrs.tab_back:WithAlpha(0) }

    surface.Mask(function()
        RNDX.Draw(36, 0, 0, w, h, cfg.clrs.tab_back)
    end, function()
        RNDX.DrawShadows(h / 2, w - h / 2, -h / 2, h, h, clr:WithAlpha(1), 200, 1400, RNDX.SHAPE_CIRCLE)
        RNDX.DrawShadows(w / 2, 0, h - w / 2, w, w, HexToColor('EAC159'), 1, 700, RNDX.SHAPE_CIRCLE)
        RNDX.DrawMaterial(0, -w / 2.3, -w / 4, w * 2, w * 2, color_white:WithAlpha(0.2), cfg.mats.spin)
    end)
end

vgui.Register('donate.page.buy', buy, 'Panel')


local wmat = {}

function wmat:Init()
    self.wmat = self:Add('igs_wmat')
    self.wmat:Hide()

    self.btn = self:Add('DButton')
    self.btn:Dock(FILL)
    self.btn:SetText('')

    function self.btn:Paint() end

    function self.btn.DoClick()
        if IsValid(self:GetParent()) and self:GetParent().DoClick then
            self:GetParent():DoClick()
        end
    end
end

function wmat:PerformLayout(w, h)
    self.wmat:SetSize(w, h)
    self.wmat:SetURL(self.url)
end

function wmat:IsHovered()
    return self.btn:IsHovered()
end

function wmat:SetURL(url, bool)
    self.url = url
    if url:find('://') then
        self.wmat:SetURL(url, bool)
        self.wmat:Show()
    else
        self.icon = WebMaterial(url, 'smooth')
    end
end

function wmat:Paint(w, h)
    if self.icon then
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(self.icon)
        surface.DrawTexturedRect(0, 0, w, h)
    end
end

vgui.Register('donate.icon', wmat, 'Panel')

