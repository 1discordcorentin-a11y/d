-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/vgui/wardrobepreview_cl.lua
if not GAMEMODE then return end

local PANEL = {}

function PANEL:Init()
    self.Yaw = 12
    self.TargetYaw = 12
    self:SetFOV(32)
    self:SetCursor('sizewe')
    self:SetTooltip('Потяните мышью для поворота. Колесо меняет масштаб.')
    self:SetAmbientLight(Color(128, 129, 138))
    self:SetDirectionalLight(BOX_FRONT, Color(224, 216, 198))
    self:SetDirectionalLight(BOX_TOP, Color(168, 160, 146))
    self:SetDirectionalLight(BOX_RIGHT, Color(138, 150, 188))
    self:UpdatePlayer()
end

function PANEL:UpdatePlayer()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if self.PlayerModel ~= ply:GetModel() or not IsValid(self.Entity) then
        if IsValid(self.Entity) then vg.accessories.clearPreview(self.Entity) end
        self.PlayerModel = ply:GetModel()
        self:SetModel(self.PlayerModel)
        if not IsValid(self.Entity) then return end
        for _, pose in ipairs({'idle_all_01', 'idle_passive', 'pose_standing_01'}) do
            local seq = self.Entity:LookupSequence(pose)
            if seq >= 0 then
                self.Entity:ResetSequence(seq)
                break
            end
        end
        self.Entity.GetPlayerColor = function() return ply:GetPlayerColor() end
    end
    local ent = self.Entity
    if not IsValid(ent) then return end
    ent:SetSkin(ply:GetSkin())
    ent:SetColor(ply:GetColor())
    ent:SetMaterial(ply:GetMaterial())
    for i = 0, ply:GetNumBodyGroups() - 1 do
        ent:SetBodygroup(i, ply:GetBodygroup(i))
    end
end

function PANEL:Think()
    if (self.NextAppearance or 0) < RealTime() then
        self.NextAppearance = RealTime() + 0.5
        self:UpdatePlayer()
    end
end

function PANEL:LayoutEntity(ent)
    if self.DragX then
        local x = gui.MouseX()
        self.TargetYaw = self.TargetYaw + (x - self.DragX) * 0.65
        self.DragX = x
    end
    local t = 1 - math.exp(-RealFrameTime() * 14)
    self.Yaw = Lerp(t, self.Yaw, self.TargetYaw)
    ent:SetAngles(Angle(0, self.Yaw, 0))
    ent:FrameAdvance()
    ent:SetupBones()
    local mins, maxs = ent:GetModelBounds()
    local height = math.max(28, maxs.z - mins.z)
    local head = ent:LookupBone('ValveBiped.Bip01_Head1')
    local headMatrix = head and ent:GetBoneMatrix(head)
    local center, span = mins.z + height * 0.51, height * 1.2
    if self.CloseUp then
        local category = self.Item and self.Item.category
        if category == 'spine' then
            center, span = mins.z + height * 0.64, height * 0.66
        elseif category == 'pets' then
            center, span = mins.z + height * 0.81, height * 0.64
        elseif category == 'neck' then
            center = (headMatrix and headMatrix:GetTranslation().z or mins.z + height * 0.87) - height * 0.09
            span = height * 0.55
        else
            center = headMatrix and headMatrix:GetTranslation().z or mins.z + height * 0.87
            span = height * 0.49
            local hat = self.PreviewPiece
            local low, high
            if category == 'hats' and IsValid(hat) and hat:GetModel() == self.Item.model then
                low, high = vg.accessories.getSequenceBounds(hat)
            end
            if low then
                local up = hat:WorldToLocal(hat:GetPos() + vector_up)
                local top = hat:GetPos().z + (math.max(up.x * low.x, up.x * high.x)
                    + math.max(up.y * low.y, up.y * high.y) + math.max(up.z * low.z, up.z * high.z)) * hat:GetModelScale()
                local extra = math.Clamp(top + 3 - center - span * 0.44, 0, height * 0.6)
                center, span = center + extra * 0.5, span + extra
            end
        end
    end
    self.FocusZ = Lerp(t, self.FocusZ or center, center)
    self.Span = Lerp(t, self.Span or span, span * (self.ZoomScale or 1))
    local distance = self.Span * math.max(0.72, self:GetWide() / math.max(1, self:GetTall())) / (2 * math.tan(math.rad(16)))
    self:SetLookAt(Vector(0, 0, self.FocusZ))
    self:SetCamPos(Vector(distance, 0, self.FocusZ + 2))
end

function PANEL:PostDrawModel(ent)
    local a, ply, item = vg.accessories, LocalPlayer(), self.Item
    local selectedHat = item and item.legacy and rp.hats.List[item.legacyUID]
    if item and item.legacy and not selectedHat then item = nil end
    local slots = a.getSlots(ply)
    if selectedHat then
        local conflicts = rp.hats.VGCategories(selectedHat)
        local visibleSlots = {}
        for category, slot in pairs(slots) do
            if not conflicts[category] then visibleSlots[category] = slot end
        end
        slots = visibleSlots
    end
    for slot, uid in pairs(ply:GetApparel()) do
        local hat = rp.hats.List[uid]
        if hat and not (selectedHat and selectedHat.slots[slot]) then
            local visible = true
            for category in pairs(rp.hats.VGCategories(hat)) do
                if slots[category] or (item and not selectedHat and item.category == category) then visible = false break end
            end
            if visible then rp.hats.Render(ent, hat) end
        end
    end
    if selectedHat then
        a.drawPreview(ent, nil, nil, slots)
        self.PreviewPiece = rp.hats.Render(ent, selectedHat, self.EditingLegacy and item or nil)
    else
        self.PreviewPiece = a.drawPreview(ent, item, self.Offset, slots)
    end
end

function PANEL:OnMousePressed(button)
    if button ~= MOUSE_LEFT then return end
    self.DragX = gui.MouseX()
    self:MouseCapture(true)
end

function PANEL:OnMouseReleased()
    self.DragX = nil
    self:MouseCapture(false)
end

function PANEL:OnMouseWheeled(delta)
    self.ZoomScale = math.Clamp((self.ZoomScale or 1) * 0.9 ^ delta, 0.55, 1.65)
    return true
end

function PANEL:OnRemove()
    if IsValid(self.Entity) then
        vg.accessories.clearPreview(self.Entity)
        for _, hat in pairs(rp.hats.stored[self.Entity] or {}) do
            if IsValid(hat) then hat:Remove() end
        end
        rp.hats.stored[self.Entity] = nil
        self.Entity:Remove()
    end
end

vgui.Register('vg.f4.wardrobepreview', PANEL, 'DModelPanel')

