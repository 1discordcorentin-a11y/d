-- oink.industries
-- lua source: lua/weapons/pass_fbi.lua
local showMessage = "GmodRP.StaffBadge.Show"
local badgeScale = 0.5

if SERVER then
    AddCSLuaFile()
    util.AddNetworkString(showMessage)
end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Удостоверение"
SWEP.Author = "GmodRP"
SWEP.Instructions = "ЛКМ по игроку — предложить показать удостоверение."
SWEP.Category = "GmodRP"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.ViewModel = "models/gmodrp_identification/v_badge.mdl"
SWEP.WorldModel = "models/gmodrp_identification/badge.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = true
SWEP.Slot = 3
SWEP.SlotPos = 4
SWEP.DrawAmmo = false
SWEP.AutoSwitchTo = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType("pistol")
end

function SWEP:Deploy()
    self:SendWeaponAnim(ACT_VM_DRAW)
    self.IdleAt = CurTime() + self:SequenceDuration()
    return true
end

function SWEP:Think()
    if not self.IdleAt or CurTime() < self.IdleAt then return end

    self.IdleAt = nil
    self:SendWeaponAnim(ACT_VM_IDLE)
end

function SWEP:SecondaryAttack() end

function SWEP:Reload() end

function SWEP:ShouldDropOnDie()
    return false
end

local function getBadgeName(ply)
    return (ply:GetHidden("name") or ply:Name()):gsub("%c", " ")
end

if CLIENT then
    local icon = Material("entities/pass_fbi.png", "smooth")
    local faceWidth, faceHeight = 512, 1024
    local artWidth, artHeight = faceWidth * 2, faceWidth * 4 / 3
    local paperMaterial = "models/gmodrp_identification/printed"
    local badgeGripAngle = Angle(6.52, -2.27, -175.2)
    badgeGripAngle:RotateAroundAxis(badgeGripAngle:Up(), -90)
    local badgeGripPoint = LocalToWorld(Vector(3.25, 2.22, -1.36), angle_zero, Vector(4.284, -5.684, -3.888), badgeGripAngle)
    local paperCanvas = CreateMaterial("gmodrp_staff_badge_paper_canvas", "UnlitGeneric", {
        ["$basetexture"] = paperMaterial
    })
    local fieldScale = Matrix()
    fieldScale:Scale(Vector(1, faceHeight / artHeight, 1))
    local faceLimit = 6
    local faces, queued, paperSlots = {}, {}, {}

    local fingerAngles = {
        ["1"] = -34.4, ["11"] = 1.4, ["12"] = 6.5,
        ["2"] = -41.9, ["21"] = 1.4, ["22"] = 6.5,
        ["3"] = -41.9, ["31"] = 1.4, ["32"] = 6.5,
        ["4"] = -41.9, ["41"] = 1.4, ["42"] = 6.5
    }

    hook.Add("PrePlayerDraw", "GmodRP.StaffBadge.FingerGrip", function(owner)
        local pose = owner.StaffBadgeFingerGrip
        local weapon = owner:GetActiveWeapon()
        local holding = owner:Alive() and IsValid(weapon) and weapon:GetClass() == "pass_fbi"
        if not holding and not pose then return end

        local model = owner:GetModel()
        if pose and (not holding or pose.model ~= model) then
            local count = owner:GetBoneCount()
            for _, joint in ipairs(pose.joints) do
                if joint.bone < count and owner:GetManipulateBoneAngles(joint.bone) == joint.adjusted then
                    owner:ManipulateBoneAngles(joint.bone, joint.original, false)
                end
            end
            owner.StaffBadgeFingerGrip = nil
            pose = nil
        end
        if not holding then return end

        if not pose then
            pose = {model = model, joints = {}}
            for suffix, yaw in pairs(fingerAngles) do
                local bone = owner:LookupBone("ValveBiped.Bip01_R_Finger" .. suffix)
                if bone then
                    local original = owner:GetManipulateBoneAngles(bone)
                    local adjusted = Angle(original.p, original.y + yaw, original.r)
                    pose.joints[#pose.joints + 1] = {bone = bone, original = original, adjusted = adjusted}
                end
            end
            owner.StaffBadgeFingerGrip = pose
        end

        for _, joint in ipairs(pose.joints) do
            if owner:GetManipulateBoneAngles(joint.bone) == joint.original then
                owner:ManipulateBoneAngles(joint.bone, joint.adjusted, false)
            end
        end
    end)

    local function getPaperSlot(model)
        local modelName = model:GetModel()
        if paperSlots[modelName] then return paperSlots[modelName] end

        for index, name in ipairs(model:GetMaterials()) do
            if name == paperMaterial then
                paperSlots[modelName] = index - 1
                return index - 1
            end
        end
    end

    local function getBadgeFace(owner)
        if not IsValid(owner) or not owner:IsPlayer() then return end

        queued[owner] = true
        for _, face in ipairs(faces) do
            if face.owner == owner then return face.material end
        end
    end

    local function getFaceSlot(owner, selected)
        local reusable
        for _, face in ipairs(faces) do
            if face.owner == owner then return face end
            if not reusable and not selected[face.owner] then reusable = face end
        end
        return reusable
    end

    hook.Add("PostRender", "GmodRP.StaffBadge.HeldFace", function()
        local badge = GmodRPStaffBadge
        if not next(queued) or not badge or not badge.DrawFields or not badge.RequestPortrait then return end

        local visible = {}
        for owner in pairs(queued) do
            queued[owner] = nil
            if IsValid(owner) then visible[#visible + 1] = owner end
        end
        if #visible > faceLimit then
            local eye = EyePos()
            table.sort(visible, function(a, b)
                local distA, distB = eye:DistToSqr(a:EyePos()), eye:DistToSqr(b:EyePos())
                if distA == distB then return a:EntIndex() < b:EntIndex() end
                return distA < distB
            end)
        end

        local count = math.min(#visible, faceLimit)
        local selected = {}
        for index = 1, count do selected[visible[index]] = true end

        local now = RealTime()
        for index = 1, count do
            local owner = visible[index]
            local face = getFaceSlot(owner, selected)
            local name = getBadgeName(owner)
            local sameHolder = face and face.owner == owner and face.name == name
            if sameHolder and now < face.nextCheck then continue end

            local revision = badge.RequestPortrait(owner)
            if sameHolder and (face.revision == revision or revision == 0) then
                face.nextCheck = now + (revision == 0 and 0.15 or 0.75)
                continue
            end

            if not face then
                local tag = "gmodrp_staff_badge_face_" .. (#faces + 1)
                local target = GetRenderTargetEx(tag .. "_rt", faceWidth, faceHeight, RT_SIZE_LITERAL,
                    MATERIAL_RT_DEPTH_NONE, bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
                local material = CreateMaterial(tag, "UnlitGeneric", {
                    ["$model"] = "1",
                    ["$basetexture"] = target:GetName()
                })
                material:SetTexture("$basetexture", target)
                face = {target = target, material = "!" .. tag}
                faces[#faces + 1] = face
            end

            render.PushRenderTarget(face.target)
            render.OverrideAlphaWriteEnable(true, true)
            render.Clear(0, 0, 0, 255)
            cam.Start2D()
            local wasClipped = DisableClipping(true)
            surface.SetDrawColor(color_white)
            surface.SetMaterial(paperCanvas)
            surface.DrawTexturedRect(0, 0, faceWidth, faceHeight)
            cam.PushModelMatrix(fieldScale)
            face.revision = badge.DrawFields(owner, name, 0, 0, artWidth, artHeight)
            cam.PopModelMatrix()
            DisableClipping(wasClipped)
            cam.End2D()
            render.OverrideAlphaWriteEnable(false)
            render.PopRenderTarget()
            face.owner, face.name = owner, name
            face.nextCheck = now + (face.revision == 0 and 0.15 or 0.75)
        end
    end)

    function SWEP:GetViewModelPosition(pos, ang)
        return pos - ang:Right() * 1.5 + ang:Up() * 1.6, ang
    end

    function SWEP:PreDrawViewModel(vm, _, owner)
        local material = getBadgeFace(owner)
        if not material then return end

        local slot = getPaperSlot(vm)
        if not slot then return end

        self.BadgeViewSlot, self.BadgeViewMaterial = slot, vm:GetSubMaterial(slot)
        vm:SetSubMaterial(slot, material)
    end

    function SWEP:PostDrawViewModel(vm)
        if not self.BadgeViewSlot then return end

        vm:SetSubMaterial(self.BadgeViewSlot, self.BadgeViewMaterial)
        self.BadgeViewSlot, self.BadgeViewMaterial = nil, nil
    end

    function SWEP:DrawWorldModel(flags)
        local owner = self:GetOwner()
        if not IsValid(owner) then
            self:DrawModel(flags)
            return
        end
        if not owner:Alive() or owner:GetNoDraw() then return end

        if not IsValid(self.BadgeModel) then
            self.BadgeModel = ClientsideModel(self.WorldModel)
            if not IsValid(self.BadgeModel) then return end
            self.BadgeModel:SetNoDraw(true)
            self.BadgeWorldMaterial, self.BadgeWorldScale = nil, nil
        end

        local model = self.BadgeModel
        local scale = owner:GetModelScale()
        local handBone = owner:LookupBone("ValveBiped.Bip01_R_Hand")
        local hand = handBone and owner:GetBoneMatrix(handBone)
        if not hand then return end

        local modelScale = 1.7 * badgeScale * scale
        local pos, angle = LocalToWorld(badgeGripPoint * scale, badgeGripAngle, hand:GetTranslation(), hand:GetAngles())

        local nearby = EyePos():DistToSqr(pos) <= 256 ^ 2
        local material = nearby and getBadgeFace(owner) or nil
        local slot = getPaperSlot(model)
        if slot and self.BadgeWorldMaterial ~= material then
            model:SetSubMaterial(slot, material)
            self.BadgeWorldMaterial = material
        end

        if self.BadgeWorldScale ~= modelScale then
            model:SetModelScale(modelScale, 0)
            self.BadgeWorldScale = modelScale
        end
        model:SetPos(pos)
        model:SetRenderAngles(angle)
        model:SetupBones()
        model:DrawModel(flags)
    end

    function SWEP:OnRemove()
        if IsValid(self.BadgeModel) then self.BadgeModel:Remove() end
    end

    function SWEP:DrawWeaponSelection(x, y, w, h, alpha)
        local size = math.min(w, h)
        surface.SetDrawColor(255, 255, 255, alpha)
        surface.SetMaterial(icon)
        surface.DrawTexturedRect(x + (w - size) / 2, y + (h - size) / 2, size, size)
    end

    function SWEP:PrimaryAttack()
        self:SetNextPrimaryFire(CurTime() + 1)
    end

    return
end

local showRangeSqr = 160 ^ 2
local pending = {}
local requestNumber = 0

local function canShow(weapon, owner, target)
    if not IsValid(weapon) or not rp.CanUseStaffBadge(owner) or not owner:Alive() then return false end
    if weapon:GetOwner() ~= owner or owner:GetActiveWeapon() ~= weapon then return false end
    if not IsValid(target) or target == owner or not target:IsPlayer() or not target:Alive() then return false end

    local origin = owner:GetShootPos()
    return origin:DistToSqr(target:NearestPoint(origin)) <= showRangeSqr
end

function SWEP:Equip(owner)
    if not rp.CanUseStaffBadge(owner) then SafeRemoveEntityDelayed(self, 0) end
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1)

    local owner = self:GetOwner()
    if not rp.CanUseStaffBadge(owner) or self.BadgeRequest then return end

    local trace = owner:GetEyeTrace()
    local target = trace.Entity
    if not canShow(self, owner, target) or pending[target] then return end
    if owner:GetShootPos():DistToSqr(trace.HitPos) > showRangeSqr then return end

    requestNumber = requestNumber + 1
    local requestID = "gmodrp_staff_badge_" .. requestNumber .. "_" .. engine.TickCount()
    local name = getBadgeName(owner)
    self.BadgeRequest = requestID
    pending[target] = requestID

    GAMEMODE.ques:Create(name .. " хочет показать вам удостоверение", requestID, target, 15, function(accepted)
        if IsValid(self) and self.BadgeRequest == requestID then self.BadgeRequest = nil end
        if pending[target] == requestID then pending[target] = nil end
        if accepted ~= true or not canShow(self, owner, target) then return end

        net.Start(showMessage)
            net.WriteString(name)
            net.WriteEntity(owner)
        net.Send(target)
    end)
end

