-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/whk_tv/cl_init.lua
include("shared.lua")

local PLAY_DIST_SQR = 35000

local registry = WHK_TV_REGISTRY or {}
WHK_TV_REGISTRY = registry

function ENT:Draw()
    self:DrawModel()

    if !Cloud.Media.IsEnabled() then
        return
    end

    local dist = self:GetPos():DistToSqr(LocalPlayer():GetPos())
    if dist > PLAY_DIST_SQR then return end

    if IsValid(self.mediaclip) then
        local mw = 860
        cam.Start3D2D(self:LocalToWorld(Vector(6.2, 0, 19)), self:LocalToWorldAngles(Angle(0, 90, 90)), 0.065)
            self.mediaclip:draw(-mw/2, -256, mw, 512)
        cam.End3D2D()
    end
end

function ENT:StopSong()
    if self.mediaclip then
        pcall(self.mediaclip.stop, self.mediaclip)
    end
    self.mediaclip = nil
    self.Playing = false
end

function ENT:PlaySong()
    if self.Playing then return end
    local service = medialib.load("media").guessService(self:GetURL())
    if !service then return end
    self.mediaclip = service:load(self:GetURL(), {use3D = true, ent3D = self})
    self.mediaclip:play()
    self.mediaclip:seek(CurTime() - self:GetCurrentTime())
    self.mediaclip:setVolume(Cloud.Media.GetVolume() || 0.5)
    self.Playing = true
end

function ENT:Initialize()
    registry[self] = true
end

function ENT:OnRemove()
    registry[self] = nil
    self:StopSong()
end

-- Catch any TVs that already existed before this file (re)loaded.
timer.Simple(2, function()
    for _, ent in ipairs(ents.FindByClass("whk_tv")) do
        registry[ent] = true
    end
end)

timer.Create("Cloud.Media.WHKTV.Manage", 15, 0, function()
    local ply = LocalPlayer()
    if !IsValid(ply) then return end

    local playerPos = ply:GetPos()
    local mediaEnabled = Cloud.Media.IsEnabled()

    for ent in pairs(registry) do
        if !IsValid(ent) then
            registry[ent] = nil
            continue
        end

        local distSqr = ent:GetPos():DistToSqr(playerPos)
        local outOfRange = distSqr > PLAY_DIST_SQR
        local urlChanged = IsValid(ent.mediaclip) and ent:GetURL() != ent.mediaclip:getUrl()
        local shouldNotBePlaying = outOfRange or !mediaEnabled or urlChanged

        if ent.Playing then
            if shouldNotBePlaying then
                ent:StopSong()
            end
        elseif !shouldNotBePlaying and ent:GetURL() != "" then
            ent:PlaySong()
        end
    end
end)

