-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/cinema_screen/cl_init.lua
include("shared.lua")

local PLAY_DIST_SQR = 300000

local registry = CINEMA_SCREEN_REGISTRY or {}
CINEMA_SCREEN_REGISTRY = registry

local announcedFor = {}

function ENT:Draw()
    if !Cloud.Media.IsEnabled() then
        return
    end

    local Pos = self:GetPos()
    local dist = Pos:DistToSqr(LocalPlayer():GetPos())
    if dist > PLAY_DIST_SQR then
        return
    end
    if IsValid(self.mediaclip) then
        cam.Start3D2D(Pos - Vector(210, -30, -140), self:LocalToWorldAngles(Angle(0, 90, 90)), 0.065)
            draw.RoundedBox(0, 0, 0, 7000, 4450, color_white)
            self.mediaclip:draw(0, 0, 7000, 4450)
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
    announcedFor[self:EntIndex()] = nil
    self:StopSong()
end

timer.Simple(2, function()
    for _, ent in ipairs(ents.FindByClass("cinema_screen")) do
        registry[ent] = true
    end
end)

timer.Create("Cloud.Media.CinemaScreen.Manage", 15, 0, function()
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

            local idx = ent:EntIndex()
            if !announcedFor[idx] then
                announcedFor[idx] = true
                chat.AddText(Color(200, 100, 50), "Cinema | ", color_white, "Type !cinema to modify settings.")
            end
        end
    end
end)

