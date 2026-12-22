-- oink.industries
-- lua source: addons/pp_events/lua/entities/pp_minievent_vj_crew/shared.lua
ENT.Base = "base_gmodentity"
ENT.Type = "anim"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.PrintName = "Équipage du mini-événement"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

ENT.ChiefSkeleton = "models/marv/infil/heli/chiefl.mdl"
ENT.PilotSkeleton = "models/player/urban.mdl"
ENT.FadeTime = 1.7

local function decodeBodygroups(raw)
    local decoded = util.JSONToTable(tostring(raw or ""))
    return istable(decoded) and decoded or {}
end

local function applyVisual(ent, skin, bodygroups)
    if not IsValid(ent) then return end
    ent:SetSkin(math.max(0, tonumber(skin) or 0))
    for groupID, value in pairs(bodygroups or {}) do
        groupID = tonumber(groupID)
        value = tonumber(value)
        if groupID and value then ent:SetBodygroup(groupID, value) end
    end
end

function ENT:UpdateTransmitState()
    return TRANSMIT_ALWAYS
end

function ENT:SetupRoleAnimation()
    local role = self:GetNWString("PPMiniEventCrewRole", "")
    if role == "" or self.PPMiniEventVisualRole == role then return role end
    self.PPMiniEventVisualRole = role
    self:UseClientSideAnimation()

    if role == "pilot" then
        local sequence = -1
        for _, name in ipairs({ "sit_rollercoaster", "sit", "idle_all_01" }) do
            sequence = self:LookupSequence(name)
            if sequence and sequence >= 0 then break end
        end
        if sequence and sequence >= 0 then self:ResetSequence(sequence) end
    else
        self:ResetSequence(self:LookupSequence("spawn"))
        if CLIENT then self:SetPlaybackRate(0) end
    end
    return role
end

function ENT:Initialize()
    local role = self:GetNWString("PPMiniEventCrewRole", "chief")
    if SERVER then
        self:SetModel(role == "pilot" and self.PilotSkeleton or self.ChiefSkeleton)
    else
        self:SetRenderBounds(Vector(-12000, -12000, -4096), Vector(12000, 12000, 4096))
    end
    self:SetupRoleAnimation()

    if SERVER then
        local lifetime = role == "pilot" and 36.6 or 12
        timer.Simple(lifetime, function()
            if IsValid(self) then self:Remove() end
        end)
    end
end

function ENT:EnsureFakeNPC()
    if SERVER or IsValid(self.FakeNPC) then return self.FakeNPC end
    local model = string.Trim(self:GetNWString("PPMiniEventCrewModel", ""))
    if model == "" then return nil end

    local fake = ClientsideModel(model, RENDERGROUP_TRANSLUCENT)
    if not IsValid(fake) then return nil end
    fake:SetNoDraw(true)
    fake:SetParent(self)
    fake:AddEffects(EF_BONEMERGE)
    applyVisual(
        fake,
        self:GetNWInt("PPMiniEventCrewSkin", 0),
        decodeBodygroups(self:GetNWString("PPMiniEventCrewBodygroups", "{}"))
    )
    local tag = self:GetNWString("PPMiniEventCrewVisualRole","")
    if tag ~= "" and PP_PNJ and PP_PNJ.Appearance then
        local groups = {}
        for id,value in pairs(decodeBodygroups(self:GetNWString("PPMiniEventCrewBodygroups", "{}"))) do
            groups[tonumber(id)+1] = tonumber(value)
        end
        fake.PPRole, fake.PPAppearance = tag, {role=tag,groups=groups,variant = model:match("/goc_([bp][lmh])%.mdl$"), skin=fake:GetSkin()}
        PP_PNJ.Appearance.Apply(fake)
    end
    self.FakeNPC = fake
    return fake
end

function ENT:UpdatePilotTransform(parent)
    if SERVER or not IsValid(parent) then return end
    local deployment = ((PPMiniEvents or {}).Config or {}).ReconDrone
    deployment = deployment and deployment.Deployment or {}
    local bone = parent:LookupBone(tostring(deployment.PilotBodyBone or "body_animate_jnt"))
    if bone == nil then return end
    if isfunction(parent.SetupBones) then parent:SetupBones() end
    local matrix = parent:GetBoneMatrix(bone)
    if not matrix then return end

    local position, angles = LocalToWorld(
        deployment.PilotLocalPosition or Vector(118, -27, -122),
        deployment.PilotLocalAngle or angle_zero,
        matrix:GetTranslation(),
        matrix:GetAngles()
    )
    self:SetPos(position)
    self:SetAngles(angles)
end

function ENT:UpdateClientVisual()
    if SERVER then return end
    local parent = self:GetParent()
    local role = self:SetupRoleAnimation()
    if role == "" or not IsValid(parent) or not parent.PPFlightTime then return end
    local elapsed = parent:PPFlightTime()
    if not elapsed or elapsed < 0 then return end
    if role == "chief" then
        self:SetCycle(math.Clamp(elapsed / 15, 0, .99999))
    elseif role == "pilot" then
        self:UpdatePilotTransform(parent)
    end

    local fake = self:EnsureFakeNPC()
    if not IsValid(fake) then return end
    local lifetime = role == "pilot" and 36.6 or 12
    local alpha = math.floor(math.Clamp((lifetime - elapsed) / self.FadeTime, 0, 1) * 255)
    if fake:GetParent() ~= self then fake:SetParent(self) end
    local previousAlpha = fake.PPMiniEventFadeAlpha
    if previousAlpha ~= alpha then
        if previousAlpha == nil then fake:SetRenderMode(RENDERMODE_TRANSALPHA) end
        fake:SetColor(Color(255, 255, 255, alpha))
        fake.PPMiniEventFadeAlpha = alpha
    end
    if alpha > 0 then return fake end
end

function ENT:DrawTranslucent(flags)
    local fake = self:UpdateClientVisual()
    if not IsValid(fake) then return end
    self:SetupBones()
    local uniform = PPChar and PPChar.Uniform
    if uniform and uniform.Before then uniform.Before(fake, false) end
    fake:SetupBones()
    fake:DrawModel(flags)
    if uniform and uniform.After then uniform.After(fake, false, flags) end
end

function ENT:OnRemove()
    if CLIENT and IsValid(self.FakeNPC) then self.FakeNPC:Remove() end
end

