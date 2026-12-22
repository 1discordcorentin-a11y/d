-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/gangs/core/territory/flag_sh.lua
local gangs = vg.addons.gangs
local config = gangs.config

local ENT = {}

ENT.Type = 'anim'
ENT.Base = 'base_gmodentity'
ENT.PrintName = 'Флаг территории'
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
    self:NetworkVar('Int', 0, 'Territory')
end

if SERVER then
    resource.AddWorkshop('2934223225')
    util.AddNetworkString('vg.gangs.territory.requestSync')
    net.Receive('vg.gangs.territory.requestSync', function(_, ply)
        if (ply.vg_flagNextSync or 0) > CurTime() then return end
        ply.vg_flagNextSync = CurTime() + 5

        gangs.syncAll(ply)
        gangs.territory.syncAll(ply)
    end)

    function ENT:Initialize()
        self:SetModel(config.territory.flagModel)
        self:SetModelScale(config.territory.flagScale)
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_VPHYSICS)
        self:DrawShadow(false)
        self:SetUseType(SIMPLE_USE)
        self:UpdateFlagAnimation()
        self:Activate()

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then
            phys:EnableMotion(false)
            phys:Sleep()
        end
    end

    function ENT:UpdateFlagAnimation()
        local zone = gangs.territory.get(self:GetTerritory())
        local raised = zone and zone.owner ~= nil and zone.owner > 0 or false
        local idle = raised and 'idle_up' or 'idle_down'

        if self.flagRaised == nil then
            self:ResetSequence(self:LookupSequence(idle))
            self:SetCycle(0)
        elseif self.flagRaised ~= raised then
            self:ResetSequence(self:LookupSequence(raised and 'up' or 'down'))
            self:SetCycle(0)
            self.flagAnimationEnd = CurTime() + self:SequenceDuration()
        elseif self.flagAnimationEnd and CurTime() >= self.flagAnimationEnd then
            self:ResetSequence(self:LookupSequence(idle))
            self:SetCycle(0)
            self.flagAnimationEnd = nil
        end

        self.flagRaised = raised
    end

    function ENT:Think()
        self:UpdateFlagAnimation()
        self:NextThink(CurTime())

        return true
    end

    function ENT:Use(activator)
        if not IsValid(activator) or not activator:IsPlayer() or not activator:Alive() then return end
        if (self.nextUse or 0) > CurTime() then return end

        self.nextUse = CurTime() + config.territory.flagUseCooldown

        gangs.territory.tryStartCapture(activator, self:GetTerritory())
    end

    function ENT:UpdateTransmitState()
        return TRANSMIT_ALWAYS
    end
end

if CLIENT then
    local materials, avatars = {}, {}
    local gangAvatars = setmetatable({}, { __mode = 'k' })
    local modelHeights = {}
    local labelOffset = Vector(0, 0, 0)
    local depthFlags = bit.bor(STUDIO_SHADOWDEPTHTEXTURE, STUDIO_SSAODEPTHTEXTURE)
    local whiteTexture
    local nextSync = 0

    local function getWhiteTexture()
        if whiteTexture then return whiteTexture end

        whiteTexture = GetRenderTarget('vg_gangs_flag_white_v2', 16, 16)
        render.PushRenderTarget(whiteTexture)
            render.Clear(255, 255, 255, 255)
        render.PopRenderTarget()

        return whiteTexture
    end

    local function getFlagMaterial(hex)
        if materials[hex] then return materials[hex] end

        local color = vg.color(hex)
        local texture = getWhiteTexture()
        local material = CreateMaterial('vg_gangs_flag_color_v2_' .. hex, 'VertexLitGeneric', {
            ['$basetexture'] = texture:GetName(),
            ['$model'] = 1,
            ['$color2'] = string.format('[%f %f %f]', color.r / 255, color.g / 255, color.b / 255),
        })
        material:SetTexture('$basetexture', texture)
        materials[hex] = material

        return materials[hex]
    end

    local function getAvatarEntry(rawURL)
        local url = gangs.normalizeAvatarURL(rawURL)
        if not url or url == '' then return end

        local cached = avatars[url]
        if cached then return cached end

        cached = {}
        avatars[url] = cached
        vg.PIXEL.GetImage(url, function(loaded)
            if not loaded or loaded:IsError() then return end

            local texture = loaded:GetTexture('$basetexture')
            if not texture or texture:IsError() then return end

            local material = CreateMaterial('vg_gangs_flag_avatar_v2_' .. util.CRC(url), 'VertexLitGeneric', {
                ['$basetexture'] = texture:GetName(),
                ['$model'] = 1,
                ['$color2'] = '[1 1 1]',
            })
            material:SetTexture('$basetexture', texture)
            cached.material = material
        end, 'smooth mips', gangs.isAvatarImage)

        return cached
    end

    local function getGangAvatarMaterial(gang)
        local raw = gang:GetAvatar()
        if not raw or raw == '' then return end
        local cached = gangAvatars[gang]
        if not cached or cached.raw ~= raw then
            cached = { raw = raw, entry = getAvatarEntry(raw) }
            gangAvatars[gang] = cached
        end
        return cached.entry and cached.entry.material
    end

    function ENT:Draw(flags)
        local territory = gangs.territory.get(self:GetTerritory())
        local gang = territory and territory:GetOwnerGang()
        if (not territory or territory.owner and not gang) and nextSync <= CurTime()
            and util.NetworkStringToID('vg.gangs.territory.requestSync') ~= 0 then
            nextSync = CurTime() + 10
            net.Start('vg.gangs.territory.requestSync')
            net.SendToServer()
        end

        local hex = gang and gang:GetColor() or territory and territory.color or config.territory.color
        local material = gang and getGangAvatarMaterial(gang) or getFlagMaterial(hex)
        self.flagMaterial = material

        render.MaterialOverrideByIndex(0, material)
            self:DrawModel(flags)
        render.MaterialOverrideByIndex(0)

        if not territory or not gangs.territory.drawLabel or flags and bit.band(flags, depthFlags) ~= 0 then return end

        local model = self:GetModel()
        local height = modelHeights[model]
        if not height then
            local _, maxs = self:GetModelBounds()
            height = maxs.z
            if model and height > 0 then modelHeights[model] = height end
        end
        labelOffset.z = height * self:GetModelScale() + config.territory.flagLabelGap
        gangs.territory.drawLabel(territory, self:LocalToWorld(labelOffset), gang, hex)
    end
end

scripted_ents.Register(ENT, 'vg_gangs_flag')

