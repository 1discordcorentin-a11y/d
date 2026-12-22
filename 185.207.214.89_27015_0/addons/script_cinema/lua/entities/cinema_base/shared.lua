-- oink.industries
-- lua source: addons/script_cinema/lua/entities/cinema_base/shared.lua
ENT.Type = 'anim'
ENT.Base = 'base_gmodentity'
ENT.Author = 'script_cinema'
ENT.Category = 'Cinema'
ENT.Spawnable = false

ENT.IsCinema = true

function ENT:SetupDataTables()
    self:NetworkVar('String', 0, 'VideoID')
    self:NetworkVar('String', 1, 'VideoTitle')
    self:NetworkVar('Int', 0, 'VideoDuration')
    self:NetworkVar('Float', 0, 'StartTime')
    self:NetworkVar('Float', 1, 'Volume')
    self:NetworkVar('Float', 2, 'PauseAt')
    self:NetworkVar('Bool', 0, 'Paused')

    self:NetworkVar('Entity', 0, 'owning_ent')
end

function ENT:PlayPosition()
    if self:GetVideoID() == '' then return 0 end
    if self:GetPaused() then return self:GetPauseAt() end

    return math.max(0, CurTime() - self:GetStartTime())
end

function ENT:CanManage(ply)
end
