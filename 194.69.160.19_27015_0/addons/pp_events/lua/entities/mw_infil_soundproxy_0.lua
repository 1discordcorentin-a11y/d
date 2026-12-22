-- oink.industries
-- lua source: addons/pp_events/lua/entities/mw_infil_soundproxy.lua
AddCSLuaFile()
ENT.Base = "base_gmodentity"
ENT.Type = "anim"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:Initialize()
    self:SetModel("models/editor/axis_helper.mdl")
    if CLIENT then return end
    local parent=self:GetParent()
    if not IsValid(parent) then self:Remove() return end
    local bone=parent:LookupBone(self.Bone or "tag_origin")
    if bone then self:FollowBone(parent,bone) end
    local recipients=RecipientFilter()
    recipients:AddAllPlayers()
    self.PlayedSound=CreateSound(self,self.Sound,recipients)
    local cfg=PPMiniEvents and PPMiniEvents.Config and PPMiniEvents.Config.ReconDrone or {}
    if self.PlayedSound then self.PlayedSound:PlayEx(math.Clamp(tonumber(cfg.HelicopterVolume) or .65,0,1),100) end
    timer.Simple(math.max(.1,SoundDuration(self.Sound)),function() if IsValid(self) then self:Remove() end end)
end

function ENT:OnRemove()
    if self.PlayedSound then self.PlayedSound:Stop() end
end

function ENT:Draw()
end

