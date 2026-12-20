-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/vgui/dpointshopitem.lua
-- ============================================================================
-- IRONCLAD NEON POINTSHOP ITEM CARD V5.0 ULTIMATE
-- Психологическая редкость по цвету, живые бейджи, 0 GC в Paint, Рынок, SuperAdmin
-- ============================================================================

local PANEL = {}

local C_BG       = Color(18, 26, 46, 248)
local C_BG_HOV   = Color(28, 40, 70, 255)
local C_BAR      = Color(10, 14, 26, 232)
local C_CYAN     = Color(0, 218, 255, 255)
local C_GREEN    = Color(42, 232, 138, 255)
local C_GOLD     = Color(255, 198, 48, 255)
local C_RED      = Color(255, 72, 92, 255)
local C_PURPLE   = Color(195, 95, 255, 255)
local C_BORDER   = Color(48, 66, 108, 190)
local C_TXT      = Color(242, 246, 255, 255)
local C_DARK     = Color(10, 14, 26, 255)

local function GetRarityColor(item)
    if not item then return C_CYAN end
    local pr = tonumber(item.Price) or 0
    if pr <= 0 then return C_PURPLE end
    if pr >= 15000 then return C_GOLD end
    if pr >= 7000 then return C_PURPLE end
    return C_CYAN
end

function PANEL:Init()
    self.Info = ""
    self.InfoHeight = 16
end

function PANEL:DoClick()
    local lp = LocalPlayer()
    local item = self.Data
    if not item then return end

    -- Автовыбор аксессуара для живой подгонки (даже до покупки!)
    if (item.Attachment or item.Bone) and PS.IronCore and PS.IronCore.SelectForFitting then
        PS.IronCore.SelectForFitting(item.ID)
    end

    local isSA = PS.IronCore and PS.IronCore.IsSuperAdmin(lp)
    local hasItem = lp:PS_HasItem(item.ID)
    local points = PS.Config.CalculateBuyPrice(lp, item)
    local rawPrice = tonumber(item.Price) or 0

    local menu = DermaMenu(self)

    if not hasItem then
        if rawPrice <= 0 then
            local opt = menu:AddOption("Не продаётся (только выдача SuperAdmin)")
            opt:SetIcon("icon16/lock.png")
        elseif item.IronDisabled and not isSA then
            local opt = menu:AddOption("Снято с продажи")
            opt:SetIcon("icon16/cross.png")
        else
            local opt = menu:AddOption("Купить за " .. PS.IronCore.FormatPoints(points), function()
                if not lp:PS_HasPoints(points) then
                    notification.AddLegacy("Недостаточно поинтов!", NOTIFY_ERROR, 4)
                    surface.PlaySound("buttons/button10.wav")
                    return
                end
                Derma_Query("Купить «" .. item.Name .. "» за " .. PS.IronCore.FormatPoints(points) .. "?",
                    "Покупка предмета", "Да, купить", function() lp:PS_BuyItem(item.ID) end, "Отмена")
            end)
            opt:SetIcon("icon16/money_add.png")
        end
    else
        if lp:PS_HasItemEquipped(item.ID) then
            local opt = menu:AddOption("Снять предмет", function() lp:PS_HolsterItem(item.ID) end)
            opt:SetIcon("icon16/eye.png")
        else
            local opt = menu:AddOption("Надеть предмет", function() lp:PS_EquipItem(item.ID) end)
            opt:SetIcon("icon16/tick.png")
        end

        if item.Attachment or item.Bone then
            local optFit = menu:AddOption("Подогнать посадку / цвет (справа)", function()
                if PS.IronCore and PS.IronCore.SelectForFitting then
                    PS.IronCore.SelectForFitting(item.ID)
                end
            end)
            optFit:SetIcon("icon16/wrench.png")
        end

        if item.Attachment or item.Bone or item.Model then
            local curMods = (lp.PS_Items and lp.PS_Items[item.ID] and lp.PS_Items[item.ID].Modifiers) or {}
            local isHid = (curMods.hidden == true)
            local optHide = menu:AddOption(isHid and "Показать модель на себе" or "Скрыть модель на себе (бонус останется)", function()
                local nextHid = not isHid
                local sendMods = table.Copy(curMods)
                sendMods.hidden = nextHid
                if lp.PS_Items and lp.PS_Items[item.ID] then
                    lp.PS_Items[item.ID].Modifiers = sendMods
                end
                PS:SendModifications(item.ID, sendMods)
                chat.AddText(C_CYAN, "[PointShop] ", nextHid and C_GOLD or C_GREEN,
                    nextHid and ("Модель «" .. item.Name .. "» скрыта на тебе (бонус усиления активен!).") or ("Модель «" .. item.Name .. "» снова видна на тебе."))
            end)
            optHide:SetIcon(isHid and "icon16/eye.png" or "icon16/shading.png")
        end

        if item.Modify then
            local optMod = menu:AddOption("Изменить цвет / свойства...", function()
                item:Modify(lp.PS_Items[item.ID].Modifiers)
            end)
            optMod:SetIcon("icon16/palette.png")
        end

        menu:AddSpacer()

        local optMkt = menu:AddOption("Выставить на Рынок игроков...", function()
            Derma_StringRequest("Продажа на Рынке игроков", "Укажи свою цену (в поинтах) за «" .. item.Name .. "» (лимит 3 лота):",
                tostring(math.max(100, rawPrice)), function(s)
                    local v = tonumber(s)
                    if v and v >= 1 and PS.IronCore and PS.IronCore.SendMarketAction then
                        PS.IronCore.SendMarketAction({ act = "list_item", item_id = item.ID, price = math.floor(v) })
                    end
                end)
        end)
        optMkt:SetIcon("icon16/cart_put.png")

        local sellPrice = PS.Config.CalculateSellPrice(lp, item)
        local optSell = menu:AddOption("Продать серверу за " .. PS.IronCore.FormatPoints(sellPrice), function()
            Derma_Query("Продать «" .. item.Name .. "» серверу за " .. PS.IronCore.FormatPoints(sellPrice) .. "?",
                "Продажа предмета", "Да, продать", function() lp:PS_SellItem(item.ID) end, "Отмена")
        end)
        optSell:SetIcon("icon16/money_delete.png")
    end

    -- Быстрые инструменты SuperAdmin прямо по клику на карточку!
    if isSA and PS.IronCore and PS.IronCore.SendAdminAction then
        menu:AddSpacer()
        local sa = menu:AddSubMenu("[SuperAdmin] Управление предметом")
        local oPrice = sa:AddOption("Изменить цену (0 = только выдача)...", function()
            Derma_StringRequest("Цена предмета", "Новая цена для «" .. item.Name .. "» (0 = НЕ ПРОДАЁТСЯ, только выдача SuperAdmin):",
                tostring(rawPrice), function(s)
                    local v = tonumber(s)
                    if v and v >= 0 then
                        PS.IronCore.SendAdminAction({ act = "set_price", id = item.ID, price = math.floor(v) })
                    end
                end)
        end)
        oPrice:SetIcon("icon16/coins.png")

        local oZero = sa:AddOption("Сделать «Только выдача SuperAdmin» (цена 0)", function()
            PS.IronCore.SendAdminAction({ act = "set_price", id = item.ID, price = 0 })
        end)
        oZero:SetIcon("icon16/lock.png")

        local oDis = sa:AddOption(item.IronDisabled and "Вернуть в продажу" or "Убрать из продажи (скрыть)", function()
            PS.IronCore.SendAdminAction({ act = "toggle_disabled", id = item.ID })
        end)
        oDis:SetIcon(item.IronDisabled and "icon16/accept.png" or "icon16/delete.png")
    end

    menu:Open()
end

function PANEL:SetData(data)
    self.Data = data
    self.Info = data.Name or "Предмет"

    -- Сначала проверяем кастомную иконку/материал (включая разноцветные скины из «Специальные оружия»!)
    local mat = data.Material
    if not mat and data.WeaponClass then
        local test = Material("vgui/entities/" .. tostring(data.WeaponClass))
        if test and not test:IsError() then
            mat = test
        end
    end

    if mat then
        local DImageButton = vgui.Create("DImageButton", self)
        DImageButton:SetMaterial(mat)
        DImageButton:Dock(FILL)
        DImageButton:DockMargin(8, 22, 8, 26)
        function DImageButton:DoClick() self:GetParent():DoClick() end
        function DImageButton:OnCursorEntered() self:GetParent():OnCursorEntered() end
        function DImageButton:OnCursorExited() self:GetParent():OnCursorExited() end
    elseif data.Model then
        local DModelPanel = vgui.Create("DModelPanel", self)
        DModelPanel:SetModel(data.Model)
        DModelPanel:Dock(FILL)
        DModelPanel:DockMargin(4, 18, 4, 24)

        if IsValid(DModelPanel.Entity) then
            if data.Skin then DModelPanel.Entity:SetSkin(data.Skin) end
            local PrevMins, PrevMaxs = DModelPanel.Entity:GetRenderBounds()
            local dist = (PrevMins and PrevMaxs) and PrevMins:Distance(PrevMaxs) or 0
            if dist > 0 then
                DModelPanel:SetCamPos(dist * Vector(0.55, 0.55, 0.45))
                DModelPanel:SetLookAt((PrevMaxs + PrevMins) * 0.5)
                DModelPanel:SetFOV(dist > 45 and 48 or 42)
            else
                DModelPanel:SetCamPos(Vector(40, 40, 40))
                DModelPanel:SetLookAt(Vector(0, 0, 0))
            end
        end

        function DModelPanel:LayoutEntity(ent)
            if not IsValid(ent) then return end
            if self:GetParent().Hovered then
                ent:SetAngles(Angle(0, ent:GetAngles().y + (RealFrameTime() * 70), 0))
            end
        end

        function DModelPanel:DoClick() self:GetParent():DoClick() end
        function DModelPanel:OnCursorEntered() self:GetParent():OnCursorEntered() end
        function DModelPanel:OnCursorExited() self:GetParent():OnCursorExited() end
    end

    local desc = (PS.IronCore and PS.IronCore.GetItemDescription) and PS.IronCore.GetItemDescription(data) or ""
    local tip = tostring(data.Name or "Предмет") .. "\n" .. desc
    if (tonumber(data.Price) or 0) <= 0 then
        tip = tip .. "\n[Эксклюзив: выдаётся только SuperAdmin]"
    end
    self:SetTooltip(tip)
end

function PANEL:Paint(w, h)
    local item = self.Data
    if not item then return end
    local lp = LocalPlayer()
    local has = lp:PS_HasItem(item.ID)
    local eq  = has and lp:PS_HasItemEquipped(item.ID)
    local rareCol = GetRarityColor(item)
    local borderCol = eq and C_GREEN or (self.Hovered and C_CYAN or (has and C_GOLD or rareCol))

    draw.RoundedBox(8, 0, 0, w, h, self.Hovered and C_BG_HOV or C_BG)
    -- Верхняя неоновая полоса редкости
    draw.RoundedBoxEx(8, 0, 0, w, 3, borderCol, true, true, false, false)
    surface.SetDrawColor(self.Hovered and borderCol or C_BORDER)
    surface.DrawOutlinedRect(0, 0, w, h, 1)

    -- Нижняя плашка названия + цены
    draw.RoundedBoxEx(8, 1, h - 24, w - 2, 23, C_BAR, false, false, true, true)
    local labelTxt = self.Hovered and self.Info or (item.Name or "")
    if string.len(labelTxt) > 19 then labelTxt = string.sub(labelTxt, 1, 18) .. "." end
    draw.SimpleText(labelTxt, "PS_ItemText", w * 0.5, h - 12, self.Hovered and C_CYAN or C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    -- Верхний бейдж статуса / цены
    local rawPrice = tonumber(item.Price) or 0
    if item.IronDisabled then
        draw.RoundedBox(4, 4, 5, w - 8, 15, C_RED)
        draw.SimpleText("СКРЫТО", "PS_ItemText", w * 0.5, 12, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif eq then
        local eqHidden = istable(lp.PS_Items) and istable(lp.PS_Items[item.ID]) and istable(lp.PS_Items[item.ID].Modifiers) and (lp.PS_Items[item.ID].Modifiers.hidden == true)
        if eqHidden then
            draw.RoundedBox(4, 4, 5, w - 8, 15, C_CYAN)
            draw.SimpleText("НАДЕТО (СКРЫТ)", "PS_ItemText", w * 0.5, 12, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.RoundedBox(4, 4, 5, 62, 15, C_GREEN)
            draw.SimpleText("НАДЕТО", "PS_ItemText", 35, 12, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    elseif has then
        draw.RoundedBox(4, 4, 5, 68, 15, C_GOLD)
        draw.SimpleText("КУПЛЕНО", "PS_ItemText", 38, 12, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif rawPrice <= 0 then
        draw.RoundedBox(4, 4, 5, w - 8, 15, C_PURPLE)
        draw.SimpleText("ТОЛЬКО ВЫДАЧА", "PS_ItemText", w * 0.5, 12, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    else
        draw.SimpleText(PS.IronCore.FormatPoints(PS.Config.CalculateBuyPrice(lp, item)), "PS_ItemText", w - 6, 12, rareCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
end

function PANEL:OnCursorEntered()
    self.Hovered = true
    if not self.Data then return end
    if LocalPlayer():PS_HasItem(self.Data.ID) then
        self.Info = "Клик: опции"
    elseif (tonumber(self.Data.Price) or 0) <= 0 then
        self.Info = "Только выдача"
    else
        self.Info = "Купить: " .. tostring(PS.Config.CalculateBuyPrice(LocalPlayer(), self.Data))
    end
    PS:SetHoverItem(self.Data.ID)
end

function PANEL:OnCursorExited()
    self.Hovered = false
    if self.Data then self.Info = self.Data.Name end
    PS:RemoveHoverItem()
end

vgui.Register("DPointShopItem", PANEL, "DPanel")
