-- oink.industries
-- lua source: addons/rp_accesories/lua/vgui/cl_accesories_main.lua
local PANEL = {}
PANEL.Selector = nil
PANEL.SlotModels = {}
PANEL.Equipped = {}
local light = Material("particle/particle_glow_04")

local function VectorOffset(pos, offset, ang)
    local newpos = Vector()
    newpos:Set(pos + ang:Forward() * offset.x + ang:Right() * offset.y + ang:Up() * offset.z)

    return newpos
end

local function AngleOffset(ang, offset)
    local newang = Angle()
    newang:Set(ang)
    newang:RotateAroundAxis(newang:Up(), offset.y)
    newang:RotateAroundAxis(newang:Right(), offset.p)
    newang:RotateAroundAxis(newang:Forward(), offset.r)

    return newang
end

function PANEL:SetupOffset(cs, scale)
    local offset = cs.Offset
    if (not offset or not IsValid(self.PM:GetEntity())) then return end
    local boneid = self.PM:GetEntity():LookupBone(offset.bone)
    local pos, ang

    if (boneid) then
        local mat = self.PM:GetEntity():GetBoneMatrix(boneid)

        if (not mat) then
            MsgN("[ACC] NO MATRIX")
        end

        pos, ang = mat:GetTranslation(), mat:GetAngles()
        -- Apply model specific bone offsets
        local offset2 = SH_ACC:GetModelOffset(offset.bone, self.PM:GetEntity())

        if (offset2) then
            if (offset2.pos) then
                pos = VectorOffset(pos, offset2.pos, ang)
            end

            if (offset2.ang) then
                ang = AngleOffset(ang, offset2.ang)
            end
        end
    else
        return
    end

    local newpos = VectorOffset(pos, offset.pos, ang)
    local newang = AngleOffset(ang, offset.ang)
    -- Apply adjustments if any
    local adjust = LocalPlayer().SH_AccessoryAdjust and LocalPlayer().SH_AccessoryAdjust[cs:GetModel()]
    if (adjust) then
        -- cache the offsets if need be
        if (not adjust.p) and (adjust.px or adjust.py or adjust.pz) then
            adjust.p = Vector(adjust.px or 0, adjust.py or 0, adjust.pz or 0)
        end

        if (not adjust.a) and (adjust.ax or adjust.ay or adjust.az) then
            adjust.a = Angle(adjust.ax or 0, adjust.ay or 0, adjust.az or 0)
        end

        if (not adjust.s) and (adjust.sx or adjust.sy or adjust.sz) then
            local mat = Matrix()
            mat:Scale(Vector(adjust.sx or 1, adjust.sy or 1, adjust.sz or 1))
            adjust.s = mat
            cs:EnableMatrix("RenderMultiply", mat)
        elseif (adjust.s) then
            local mat = Matrix()
            mat:Scale(Vector(adjust.sx or 1, adjust.sy or 1, adjust.sz or 1))
            adjust.s = mat
            cs:EnableMatrix("RenderMultiply", mat)
        end

        -- apply the offests
        if (adjust.p) then
            newpos = VectorOffset(newpos, adjust.p, newang)
        end

        if (adjust.a) then
            newang = AngleOffset(newang, adjust.a)
        end

        cs.m_bAppliedAdjustments = true
    else
        if (cs.m_bAppliedAdjustments) then
            cs.m_bAppliedAdjustments = nil
            cs:DisableMatrix("RenderMultiply")
        end
    end

    cs:SetModelScale(scale or 1)
    cs:SetPos(newpos)
    cs:SetAngles(newang)
    cs:SetRenderOrigin(newpos)
    cs:SetRenderAngles(newang)
    cs:SetupBones()
    cs:DrawModel()
end

function PANEL:Init()
    self:Dock(FILL)
    self.Equipped = {}
    SH_ACC.Panel = self
    self.PM = vgui.Create("DModelPanel", self)
    self.PM:SetModel(LocalPlayer():GetModel())
    if not IsValid(self.PM:GetEntity()) then
        self.PM:SetModel("models/player/alyx.mdl")
    else
        self.PM:GetEntity():SetSequence("pose_standing_02")
    end

    self.PM:MouseCapture(true)
    self.PM.IsDragging = false
    self.PM.MoveLimit = {-16, 32}
    self.PM.Offset = 0
    self.PM.Diff = 0
    self.PM.Lerped = 0
    self.PM.OnMouseReleased = function(s)
        s.IsDragging = false
        s.Diff = 0
    end
    self.PM.OnMousePressed = function(s)
        local x, y = s:ScreenToLocal(gui.MouseX(), gui.MouseY())
        s.Offset = x
        s.Diff = 0
        s.IsDragging = true
    end
    self.PM.LayoutEntity = function(s, ent)
        s:RunAnimation()
        if (not s.IsDragging) then return end
        if (s.IsDragging and not input.IsMouseDown(MOUSE_LEFT)) then
            s.IsDragging = false
            s.Diff = 0
            return
        end

        local x, y = s:ScreenToLocal(gui.MouseX(), gui.MouseY())
        s.Diff = s.Offset - x
        s.Lerped = s.Lerped + s.Diff / 150
        ent:SetLocalPos(Vector(0, 0, 0))
        ent:SetLocalAngles(Angle(0, -s.Lerped / 2, 0))
    end


    self.PM.PostDrawModel = function(s, ent)
        render.SetMaterial(light)
        render.DrawQuadEasy(ent:GetPos(), Vector(0, 0, 1), 64, 64, Color(0, 0, 0, 200), 0)

        for k, v in pairs(self.SlotModels) do
            if (istable(v)) then
                for _, sub in pairs(v) do
                    if IsValid(sub) then
                        self:SetupOffset(sub, sub.scale or 1)
                        sub:DrawModel()
                    end
                end
            elseif IsValid(v) then
                self:SetupOffset(v, v.scale or 1)
                v:DrawModel()
            end
        end
    end

    self:InvalidateParent(true)
    local tall = self:GetTall() - ((96 + 48) * 3)
    self:DockPadding(0, tall / 2, 0, tall / 2)
    self.LeftSlots = vgui.Create("DPanel", self)
    self.LeftSlots:Dock(LEFT)
    self.LeftSlots:SetWide(self:GetWide() * .33)
    self.LeftSlots:DockPadding(32, 16, 32, 16)
    self.LeftSlots.Paint = function() end
    self.RightSlot = vgui.Create("DPanel", self)
    self.RightSlot:Dock(RIGHT)
    self.RightSlot:DockPadding(32, 16, 32, 16)
    self.RightSlot:SetWide(self:GetWide() * .33)
    self.RightSlot.Paint = function() end
    self:GenerateSlots()

    timer.Simple(0, function()
        if IsValid(self) then
            self:ShowDefault()
        end
    end)
end

function PANEL:ShowDefault()
    for k, v in pairs(LocalPlayer().SH_AccessoryInfo.equipped) do
        local item = SH_ACC.List[k]

        if (item.slots == SH_SLOT_SHOES) then
            self.SlotModels[item.slots] = {}

            for k = 1, 2 do
                local path = string.sub(item.mdl, 1, #item.mdl - 5)
                self.SlotModels[item.slots][k] = ClientsideModel(path .. (k == 1 and "l" or "r") .. ".mdl")
                if not IsValid(self.SlotModels[item.slots][k]) then
                    continue
                end
                self.SlotModels[item.slots][k]:SetSkin(item.skin)
                self.SlotModels[item.slots][k]:SetMaterial(item.material)
                self.SlotModels[item.slots][k].scale = item.scale or 1
                self.SlotModels[item.slots][k].Offset = SH_ACC:GetOffset(path .. (k == 1 and "l" or "r") .. ".mdl", LocalPlayer())
            end
        else
            self.SlotModels[item.slots] = ClientsideModel(item.mdl)
            if not IsValid(self.SlotModels[item.slots]) then
                continue
            end
            self.SlotModels[item.slots]:SetSkin(item.skin)
            self.SlotModels[item.slots]:SetMaterial(item.material)
            self.SlotModels[item.slots].scale = item.scale or 1
            self.SlotModels[item.slots].Offset = SH_ACC:GetOffset(item.mdl, LocalPlayer())
        end
    end
end

function PANEL:GenerateSlots()
    self.Slots = {}

    for k, v in pairs(SH_ACC.ShopCategories) do
        local slot = vgui.Create("ASAP.Accesories.Slot", k < 4 and self.LeftSlots or self.RightSlot, "ACC_Slot_" .. v.slot)
        slot:Dock(TOP)
        slot.Slot = v.slot
        slot.IsLeft = k < 4
        slot.IDK = (k - 1) % 3
        slot:DockMargin(0, 0, 0, 48)
        slot:SetTall(96)
        slot.Father = self
        slot:Setup(v)
        table.insert(self.Slots, slot)
    end
end

function PANEL:ShowBadge(text, time)
    if IsValid(self.Badge) then
        self.Badge:Remove()
    end

    self:InvalidateParent(true)
    surface.SetFont("Trebuchet18")
    local tx, ty = surface.GetTextSize(text)
    self.Badge = vgui.Create("DPanel", self)
    self.Badge:SetPos(self:GetWide() / 2 - tx / 2 - 16, self:GetTall())
    self.Badge:SetSize(tx + 32, ty + 24)

    self.Badge.Paint = function(s, w, h)
        local x, y = s:LocalToScreen(0, 0)
        --BSHADOWS.BeginShadow()
        draw.RoundedBox(8, x, y, w, h, Color(26, 26, 26))
        --BSHADOWS.EndShadow(2, 2, 2)
        draw.SimpleText(text, "Trebuchet18", w / 2, h / 2, Color(200, 200, 200), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.Badge:MoveTo(self:GetWide() / 2 - tx / 2 - 16, self:GetTall() - 96, .2, 0, -.7, function()
        if IsValid(self.Badge) then
            timer.Simple(time, function()
                if IsValid(self.Badge) then
                    self.Badge:MoveTo(self:GetWide() / 2 - tx / 2 - 16, self:GetTall() + 64, .1, 0, -.7, function()
                        if IsValid(self.Badge) then
                            self.Badge:Remove()
                        end
                    end)
                end
            end)
        end
    end)
end

function PANEL:UpdateModel(slot, data)
    if IsValid(self.SlotModels[slot]) then
        self.SlotModels[slot]:Remove()
    end

    if (slot ~= SH_SLOT_SHOES) then
        self.SlotModels[slot] = ClientsideModel(data.mdl)
        self.SlotModels[slot]:SetSkin(data.skin)
        self.SlotModels[slot]:SetColor(data.color)
        self.SlotModels[slot]:SetMaterial(data.material)
        self.SlotModels[slot].scale = data.scale or 1
        self.SlotModels[slot].Offset = SH_ACC:GetOffset(data.mdl, LocalPlayer())
    else
        local model_path = string.sub(data.mdl, 1, #data.mdl - 5)
        self.SlotModels[slot] = {ClientsideModel(model_path .. "l.mdl"), ClientsideModel(model_path .. "r.mdl")}
        self.SlotModels[slot][1]:SetSkin(data.skin)
        self.SlotModels[slot][2]:SetSkin(data.skin)
        self.SlotModels[slot][1].scale = data.scale or 1
        self.SlotModels[slot][2].scale = data.scale or 1
        self.SlotModels[slot][1].Offset = SH_ACC:GetOffset(model_path .. "l.mdl", LocalPlayer())
        self.SlotModels[slot][2].Offset = SH_ACC:GetOffset(model_path .. "r.mdl", LocalPlayer())
    end

    self.PM:SetCamPos(Vector(110, 60, 40))
    self.PM:SetLookAt(Vector(-20, 22, 38))
    self.PM:SetFOV(50)
    self.InspectingShoes = false

    if slot == SH_SLOT_BACK then
        self.PM.Entity:SetAngles(Angle(0, 200 + self.PM.Lerped, 0))
        self.PM:SetFOV(60)
        self.PM:SetCamPos(Vector(40, 40, 48))
        self.PM:SetLookAt(Vector(0, 0, 48))
    elseif (slot == SH_SLOT_SHOES) then
        self.PM:SetFOV(35)
        self.PM:SetCamPos(Vector(40, 40, 8))
        self.PM:SetLookAt(Vector(0, 0, 8))
        self.InspectingShoes = true
    else
        self.PM.Entity:SetAngles(Angle(0, 10 + self.PM.Lerped, 0))
        self.PM:SetFOV(40)
        self.PM:SetCamPos(Vector(40, 40, 60))
        self.PM:SetLookAt(Vector(0, 0, 60))
    end
end

function PANEL:ClearCamera()
    self.PM:SetCamPos(Vector(90, 80, 40))
    self.PM:SetLookAt(Vector(0, 0, 38))
    self.PM:SetFOV(50)
    self.PM.Entity:SetAngles(Angle(0, self.PM.Lerped, 0))
    self.InspectingShoes = false
end

function PANEL:RevertModel(slot, data)
    self.PM:SetCamPos(Vector(90, 80, 40))
    self.PM:SetLookAt(Vector(0, 0, 38))
    self.PM:SetFOV(50)
    self.PM.Entity:SetAngles(Angle(0, self.PM.Lerped, 0))
    self.InspectingShoes = false
    local mdl_slot = self.SlotModels[slot]

    if istable(mdl_slot) then
        for k, v in pairs(mdl_slot) do
            v:Remove()
        end
    elseif IsValid(self.SlotModels[slot]) then
        self.SlotModels[slot]:Remove()
    end

    self.SlotModels[slot] = nil
end

local background = surface.GetTextureID("ui/background")

function PANEL:Paint(w, h)
    surface.SetDrawColor(color_white)
    surface.SetTexture(background)
    local minh = math.min(h, 1024)
    local scale = minh / 1024

    if (self.InspectingShoes) then
        scale = scale * 2.5
        minh = minh * 2
        surface.DrawTexturedRectRotated(w / 2, h / 2 - minh * .2, 2048 * scale, minh, 0)

        return
    end

    surface.DrawTexturedRectRotated(w / 2, h / 2, 2048 * scale, minh, 0)
end

function PANEL:PerformLayout(w, h)
    self.PM:SetSize(w * .66, h)
    self.PM:SetPos(w * .16, 0)
    self.PM:SetCamPos(Vector(90, 80, 40))
    self.PM:SetFOV(50)
    self.PM:SetLookAt(Vector(0, 0, 38))
    local tall = self:GetTall() - ((96 + 48) * 3)
    self:DockPadding(0, tall / 2, 0, tall / 2)
end

function PANEL:OnRemove()
    for k, v in pairs(self.SlotModels) do
        if (istable(v)) then
            for _, sub in pairs(v) do
                sub:Remove()
            end
        else
            v:Remove()
        end
    end
end

vgui.Register("ASAP.Accesories", PANEL, "DPanel")

