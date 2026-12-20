-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/vgui/dpointshoppreview.lua
-- ============================================================================
-- IRONCLAD NEON POINTSHOP V5.1 - 3D-ПРЕВЬЮ ПРИМЕРКИ
--   - 0 автокручения (ЛКМ - вращать, Колёсико - зум ТОЧНО К ЛИЦУ, ПКМ - высота)
--   - 100% живая реакция на X/Y/Z/Поворот/Масштаб/Скин/RGB-цвет для ВСЕХ аксов
-- ============================================================================

local PANEL = {}

local C_PODIUM_BG  = Color(12, 17, 30, 245)
local C_PODIUM_BDR = Color(0, 218, 255, 95)
local C_HINT_BG    = Color(9, 13, 24, 210)
local C_HINT_TXT   = Color(155, 176, 210, 235)

function PANEL:Init()
    self:SetModel(LocalPlayer():GetModel())
    self.ZoomDist   = 1.0 -- 0.25 (крупный план лица) .. 1.65 (полный рост)
    self.ManualZOff = 0   -- ручной сдвиг высоты камеры ПКМ
    self.Angles     = Angle(0, 22, 0)
    self.Pressed    = false
    self.Panning    = false
    self:UpdateCamera()
end

function PANEL:GetFaceHeight(mins, maxs)
    if IsValid(self.Entity) then
        local attId = self.Entity:LookupAttachment("eyes")
        if attId and attId > 0 then
            local att = self.Entity:GetAttachment(attId)
            if att and att.Pos then
                return att.Pos.z - 1.5
            end
        end
    end
    return maxs.z - 8
end

function PANEL:UpdateCamera()
    if not IsValid(self.Entity) then return end
    local mins, maxs = self.Entity:GetRenderBounds()
    local dist = math.max(30, mins:Distance(maxs))
    local z = math.Clamp(self.ZoomDist or 1.0, 0.24, 1.65)

    -- При отдалении (z >= 1.0) смотрим на центр тела, при приближении (z -> 0.24) летим ТОЧНО В ЛИЦО!
    local bodyZ = (maxs.z + mins.z) * 0.52
    local faceZ = self:GetFaceHeight(mins, maxs)
    local tFace = math.Clamp((1.0 - z) / 0.72, 0, 1)
    local targetZ = Lerp(tFace, bodyZ, faceZ) + (self.ManualZOff or 0)

    local cx = (maxs.x + mins.x) * 0.5
    local cy = (maxs.y + mins.y) * 0.5
    local look = Vector(cx, cy, targetZ)

    -- Приближаем камеру прямо к лицу (почти фронтально с лёгким углом)
    local camDist = dist * 0.50 * z
    self:SetCamPos(look + Vector(camDist * 0.94, camDist * 0.30, camDist * 0.08))
    self:SetLookAt(look)
end

function PANEL:OnMouseWheeled(delta)
    self.ZoomDist = math.Clamp((self.ZoomDist or 1.0) - delta * 0.1, 0.24, 1.65)
    self:UpdateCamera()
    return true
end

function PANEL:OnMousePressed(code)
    self.PressX, self.PressY = gui.MousePos()
    if code == MOUSE_RIGHT then
        self.Panning = true
    else
        self.Pressed = true
    end
    self:MouseCapture(true)
end

function PANEL:OnMouseReleased(code)
    self.Pressed = false
    self.Panning = false
    self:MouseCapture(false)
end

function PANEL:LayoutEntity(ent)
    -- НИКАКОГО АВТОКРУЧЕНИЯ!
    if self.Pressed then
        local mx = gui.MousePos()
        self.Angles = self.Angles - Angle(0, ((self.PressX or mx) - mx) * 0.65, 0)
        self.PressX = mx
    elseif self.Panning then
        local _, my = gui.MousePos()
        self.ManualZOff = math.Clamp((self.ManualZOff or 0) + ((my - (self.PressY or my)) * 0.18), -32, 22)
        self.PressY = my
        self:UpdateCamera()
    end
    ent:SetAngles(self.Angles)
end

function PANEL:Paint(w, h)
    draw.RoundedBox(10, 0, 0, w, h, C_PODIUM_BG)
    surface.SetDrawColor(C_PODIUM_BDR)
    surface.DrawOutlinedRect(0, 0, w, h, 1)

    if not IsValid(self.Entity) then return end

    local x, y = self:LocalToScreen(0, 0)
    self:LayoutEntity(self.Entity)

    local ang = self.aLookAngle or (self.vLookatPos - self.vCamPos):Angle()

    cam.Start3D(self.vCamPos, ang, self.fFOV, x, y, w, h, 2, 4096)
    cam.IgnoreZ(true)

    render.SuppressEngineLighting(true)
    render.SetLightingOrigin(self.Entity:GetPos())
    render.ResetModelLighting(self.colAmbientLight.r / 200, self.colAmbientLight.g / 200, self.colAmbientLight.b / 200)
    render.SetColorModulation(self.colColor.r / 255, self.colColor.g / 255, self.colColor.b / 255)
    render.SetBlend(self.colColor.a / 255)

    for i = 0, 6 do
        local col = self.DirectionalLight[i]
        if col then
            render.SetModelLighting(i, col.r / 255, col.g / 255, col.b / 255)
        end
    end
    render.SetModelLighting(1, 0, 0.55, 1)
    render.SetModelLighting(2, 0.75, 0.25, 1)

    self.Entity:DrawModel()
    self:DrawOtherModels()

    render.SuppressEngineLighting(false)
    cam.IgnoreZ(false)
    cam.End3D()

    draw.RoundedBox(6, 8, h - 24, w - 16, 18, C_HINT_BG)
    draw.SimpleText("ЛКМ: крутить | Колёсико: к лицу | ПКМ: вверх/вниз", "PS_ItemText", w * 0.5, h - 15, C_HINT_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    self.LastPaint = RealTime()
end

function PANEL:DrawAccessoryModel(ply, ITEM, model)
    if not IsValid(model) or not ITEM then return end
    local pos, ang

    local gotTransform = false
    if ITEM.Attachment then
        local attach_id = self.Entity:LookupAttachment(ITEM.Attachment)
        if attach_id and attach_id > 0 then
            local attach = self.Entity:GetAttachment(attach_id)
            if attach then
                pos, ang = Vector(attach.Pos.x, attach.Pos.y, attach.Pos.z), Angle(attach.Ang.p, attach.Ang.y, attach.Ang.r)
                gotTransform = true
            end
        end
    end
    if not gotTransform and ITEM.Bone then
        local bone_id = self.Entity:LookupBone(ITEM.Bone)
        if bone_id then
            local bp, ba = self.Entity:GetBonePosition(bone_id)
            if bp and ba then
                pos, ang = Vector(bp.x, bp.y, bp.z), Angle(ba.p, ba.y, ba.r)
                gotTransform = true
            end
        end
    end
    if not gotTransform then return end

    -- Сбрасываем базовый масштаб/скин перед применением модификаторов
    model:SetModelScale(ITEM.BaseScale or 1.0, 0)
    model:SetSkin(ITEM.Skin or 0)

    if ITEM.ModifyClientsideModel then
        model, pos, ang = ITEM:ModifyClientsideModel(ply, model, pos, ang)
    end
    if not IsValid(model) then return end

    -- Гарантированно применяем живую подгонку / сохранённые модификаторы (X/Y/Z/Yaw/Scale/Skin/Color)!
    local mods = (PS.IronCore and PS.IronCore.GetActiveModifiers) and PS.IronCore.GetActiveModifiers(ply, ITEM.ID) or nil
    if mods then
        model, pos, ang = PS.IronCore.ApplyOffsetToModel(ITEM, ply, model, pos, ang, mods)
    end
    local col = (mods and istable(mods.color)) and mods.color or nil

    model:SetPos(pos)
    model:SetAngles(ang)
    model:SetRenderOrigin(pos)
    model:SetRenderAngles(ang)
    model:SetupBones()

    if col then
        render.SetColorModulation((col.r or 255) / 255, (col.g or 255) / 255, (col.b or 255) / 255)
        model:DrawModel()
        render.SetColorModulation(1, 1, 1)
    else
        model:DrawModel()
    end

    model:SetRenderOrigin()
    model:SetRenderAngles()
end

function PANEL:DrawOtherModels()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local drawnIDs = {}
    if PS.ClientsideModels and PS.ClientsideModels[ply] then
        for item_id, model in pairs(PS.ClientsideModels[ply]) do
            local ITEM = PS.Items[item_id]
            if ITEM and (ITEM.Attachment or ITEM.Bone) and IsValid(model) then
                self:DrawAccessoryModel(ply, ITEM, model)
                drawnIDs[item_id] = true
            end
        end
    end

    -- Живой предпросмотр выбранного для подгонки аксессуара (даже до покупки!)
    local live = PS.IronCore and PS.IronCore.LivePreviewMods
    if live and live.item_id and not drawnIDs[live.item_id] then
        local ITEM = PS.Items[live.item_id]
        if ITEM and ITEM.Model and (ITEM.Attachment or ITEM.Bone) then
            if not IsValid(self._LiveCSModel) or self._LiveCSPath ~= ITEM.Model then
                if IsValid(self._LiveCSModel) then self._LiveCSModel:Remove() end
                self._LiveCSModel = ClientsideModel(ITEM.Model, RENDERGROUP_OPAQUE)
                self._LiveCSPath = ITEM.Model
                if IsValid(self._LiveCSModel) then self._LiveCSModel:SetNoDraw(true) end
            end
            if IsValid(self._LiveCSModel) then
                self:DrawAccessoryModel(ply, ITEM, self._LiveCSModel)
                drawnIDs[live.item_id] = true
            end
        end
    end

    if PS.HoverModel and not drawnIDs[PS.HoverModel] then
        local ITEM = PS.Items[PS.HoverModel]
        if not ITEM or ITEM.NoPreview or ITEM.WeaponClass then return end

        if not ITEM.Attachment and not ITEM.Bone then
            self:SetModel(ITEM.Model)
            self:UpdateCamera()
        elseif IsValid(PS.HoverModelClientsideModel) then
            self:DrawAccessoryModel(ply, ITEM, PS.HoverModelClientsideModel)
        end
    else
        local curMdl = ply:GetModel()
        if self:GetModel() ~= curMdl then
            self:SetModel(curMdl)
            self:UpdateCamera()
        end
    end
end

function PANEL:OnRemove()
    if IsValid(self._LiveCSModel) then self._LiveCSModel:Remove() end
end

vgui.Register("DPointShopPreview", PANEL, "DModelPanel")

