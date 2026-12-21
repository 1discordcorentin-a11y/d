-- oink.industries
-- lua source: lua/entities/mediaplayer_base/shared.lua
















ENT.Type="anim"
ENT.Base="base_anim"

ENT.Spawnable=false

ENT.Model=Model("models/props_phx/rt_screen.mdl")

ENT.MediaPlayerType="entity"
ENT.IsMediaPlayerEntity=true

local ErrorModel="models/error.mdl"

function ENT:Initialize()
























self.PlayerConfig=self:GetMediaPlayerConfig()
end



























function ENT:SetupDataTables()
self:NetworkVar("String",0,"MediaPlayerID")
end

function ENT:OnRemove()
local mp=self:GetMediaPlayer()
if mp then
 mp:Remove()
end
end

function ENT:GetMediaPlayerConfig()
local model=self:GetModel()
local MPModelConfigs=list.Get("MediaPlayerModelConfigs")
local config=MPModelConfigs&&MPModelConfigs[model]||self.PlayerConfig
 return config
end
