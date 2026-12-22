-- oink.industries
-- lua source: addons/donate_menu/lua/donate/frames/cl_inventory.lua
local cfg = donate.config

local a = {}

function a:Init()
    self:DockMargin(ww(96), hh(48), ww(96), hh(48))
    self.header:Remove()
    self.selected:Remove()

    self:DockPadding(ww(52), 0, ww(45), 0)

    self.scroll = self:Add('DScrollPanel')

    self.scroll:Dock(FILL)


    local vbar = self.scroll:GetVBar()
    vbar:SetHideButtons(true)
    vbar:SetWide(5)
    vbar.btnGrip:SetCursor('hand')

    function vbar:Paint(w, h)
        RNDX.Draw(2, ww(1), 0, ww(2), h, Color(77, 77, 77, 60))
    end

    function vbar.btnGrip:Paint(w, h)
        RNDX.Draw(2, 0, 0, w, h, color_white:WithAlpha(0.1))
    end

    self.scroll.list = self.scroll:Add('DGrid')
    local item_list = self.scroll.list
    do
        item_list:Dock(LEFT)
        item_list:SetWide(ww(1594))


        function item_list.Paint(_, w, h)
            RNDX.Draw(12, 0, 0, w, h, color_white)
        end
    end
end

function a:UpdateList(store_data)
    if not store_data then return end
    if IsValid(self.scroll.list) then self.scroll.list:Remove() end

    local name = self.name

    local data = {}
    local allow_db = LocalPlayer():GetNetVar('igs_gos') or {}
    for k, v in pairs(self:GetItems()) do
        for i = 1, #v do
            local v = v[i]
            local is_activated = LocalPlayer():HasPurchase(IGS.GetItemByUID(v.uid):UID())
            if is_activated and v.swep then
                --v.activated = LocalPlayer():GetNWBool("igs.gos." .. v.id)
                v.activated = allow_db[v.uid] or false
                data[#data + 1] = {
                    id = v.id,
                    item = v
                }
            end
        end
    end

    for k, v in pairs(store_data) do
        v = table.Copy(v) // lua moment. Если убрать, то будет херово отображать
        v.item.activated = nil
        data[#data + 1] = v
    end

    self.scroll.list = self.scroll:Add('DGrid')

    local item_list = self.scroll.list
    do
        item_list:Dock(FILL)
        item_list:SetCols(4)
        item_list:SetColWide(ww(404))
        item_list:SetRowHeight(hh(276))


        local items = {}
        for k, v in ipairs(data) do
            v.item.transaction_id = v.id
            items[#items + 1] = v.item
        end

        for i = 1, #data do
            v = data[i].item
            local card = vgui.Create('donate.inv.card')
            card:SetTable(v, self)
            item_list:AddItem(card)
        end
    end
end

function a:CreateAnim()

end

function a:CloseAnim()
    self:Remove()
end

vgui.Register('donate.pages.inventory', a, 'donate.page')


local inv_card = {}

function inv_card:Init()
    self:SetSize(ww(382), hh(256))
    self.tbl = {}
end

function inv_card:SetTable(tbl)
    self.tbl = tbl

    if (tbl.icon.isModel or tbl.icon.mode) and not tbl.image_url then
        self:SetModel(tbl.icon.icon)
    elseif tbl.image_url then
        self:SetIcon(tbl.image_url)
    elseif tbl.icon.icon then
        self:SetIcon(tbl.icon.icon)
    end


    local function createBtn(text, clr1, clr2, callback)
        local btn = vgui.Create('DButton', self)
        btn:SetTextColor(clr1)
        btn:SetFont('donate.bold.18')
        btn:SetText(text)
        -- btn:SizeToContentsX(hh(32))
        -- btn:SizeToContentsY(hh(32))
        btn:SetSize(ww(140), hh(42))
        btn:SetZPos(100)
        btn.DoClick = callback

        function btn:Paint(w, h)
            draw.RoundedBox(512, 0, 0, w, h, clr2)
            paint.startPanel(self)
            surface.Mask(function()
                paint.roundedBoxes.roundedBox(h / 2, 0, 0, w, h, cfg.clrs.none)
            end, function()
                paint.circles.drawCircle(w + h, -h * 2, h * 3, h * 3, { color_white, color_white:WithAlpha(0) })
            end)
            paint.endPanel()
        end

        return btn
    end

    local insertInTransaction = function(func)
        if not IsValid(self) then return end

        local root = self
        for _ = 1, 5 do
            root = root:GetParent()
            if not IsValid(root) then return end
        end

        local header = root.header
        if not IsValid(header) then return end

        header.active = inventory

        if func then func() end

        IGS.GetInventory(function(data)
            if not IsValid(header) or not IsValid(header.tabs) then return end

            local builded_data = {}

            for i = 1, #data do
                v = data[i]
                builded_data[v.id] = v
            end
            local f = header.tabs:SetTab('inventory', 'donate.pages.inventory')
            f:UpdateList(builded_data)
        end)
    end
    --PrintTable(tbl)
    if tbl.activated == nil then
        createBtn('Выбросить', color_white, HexToColor('FF2D30'), function(_)
            insertInTransaction(function() IGS.DropItem(tbl.transaction_id) end)
        end):SetPos(ww(24), hh(190))

        local b = createBtn('Активировать', HexToColor('413619'), HexToColor('EAC159'), function()
            // Активация тут

            -- local ITEM = IGS.GetItem(tbl.id)
            IGS.ProcessActivate(tbl.transaction_id, function(ok)
                if not ok then return end
                insertInTransaction()
            end)
        end)
        local w = ww(382)
        b:SizeToContentsX(ww(10))
        b:SetPos(w - b:GetWide() - ww(24), hh(190))
    else
        self.switcher = self:Add('donate.inventory.switcher')
        if tbl.activated then
            self.switcher:Switch()
        end

        function self.switcher:OnSwitch()
            local bool = self.enable

            local ITEM = IGS.GetItem(tbl.id)
            net.Start("IGS.GiveOnSpawnWep")
            net.WriteIGSItem(ITEM)
            net.WriteBool(bool)
            net.SendToServer()
        end

        -- self.switcher:Choise()

        -- end
        self.switcher:SetPos(ww(288), hh(190))
    end
end

function inv_card:SetIcon(url)
    self.icon = self:Add('donate.icon')
    self.icon:SetSize(ww(260), hh(104))
    self.icon:Center()
    self.icon:SetURL(url)
end

function inv_card:SetModel(path)
    self.model = self:Add('donate.model')
    local mdl = self.model
    mdl:DockMargin(ww(30), hh(60), 0, ww(40))
    mdl:SetModel(path)
    mdl.tbl = self.tbl
end

function inv_card:Paint(w, h)
    self.angle = self.angle or 0
    local tbl = self.tbl
    local angle = self.angle
    local clr = tbl.highlight or IGS.RARITY['rare'].clr
    local gradient = { clr:WithAlpha(0.5), cfg.clrs.tab_back:WithAlpha(0) }
    local gradient_dark = { clr:WithAlpha(0.125), cfg.clrs.tab_back:WithAlpha(0) }
    local x, y = self:LocalToScreen(0, 0)

    paint.startPanel(self, false, true)
    surface.Mask(function()
        paint.roundedBoxes.roundedBox(16, x, y, w, h, cfg.clrs.tab_back)
    end, function()
        paint.rects.drawRect(-w + x, -h / 4 + y, w * 2, w * 2, color_white:WithAlpha(0.3), cfg.mats.spin)
        paint.circles.drawCircle(-w / 1.8 + x, h + y, w, h, gradient) // нижний слева
        paint.circles.drawCircle(w + w / 1.8 + x, y, w, h, gradient)  // верхний справа

        w = w * 2
        paint.circles.drawCircle(-w + w / 3 + x, h + h / 3 + y, w, w, gradient_dark)
        paint.circles.drawCircle(w + w / 7 + x, 0 + y, w, w, gradient_dark)
    end)

    paint.endPanel(false, true)

    draw.SimpleText(tbl.name, 'donate.bold.24', ww(28), hh(28), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

vgui.Register('donate.inv.card', inv_card, 'Panel')


local switcher = {}

function switcher:Init()
    self:SetWide(ww(70))
    self:SetText('')
    self:SetTall(hh(42))
    self.enable = false
end

function switcher:OnSwitch()

end

function switcher:DoClick()
    self.enable = ! self.enable
    self:OnSwitch()
end

function switcher:Switch()
    self:DoClick()
end

local enable, disable = HexToColor('AAEA59'), HexToColor('EB4B4B')

function switcher:Paint(w, h)
    local size = ww(28)
    self._x = Lerp(FrameTime() * 8, self._x or ww(7), self.enable and ww(35) or ww(7))
    self.clr = (self.clr or disable):Lerp(self.enable and enable or disable, FrameTime() * 8)

    RNDX.Draw(h / 2, 0, 0, w, h, color_black:WithAlpha(0.5), RNDX.SHAPE_CIRCLE)
    RNDX.DrawOutlined(h / 2, 0, 0, w, h, cfg.clrs.tab_border, 1, RNDX.SHAPE_CIRCLE)
    RNDX.Draw(h / 2, self._x, h / 2 - size / 2, size, size, self.clr, RNDX.SHAPE_CIRCLE)
end

vgui.Register('donate.inventory.switcher', switcher, 'DButton')

