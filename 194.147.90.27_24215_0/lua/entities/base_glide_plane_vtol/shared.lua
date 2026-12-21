-- oink.industries
-- lua source: lua/entities/base_glide_plane_vtol/shared.lua
ENT.Type="anim"
ENT.Base="base_glide_plane"

ENT.PrintName="Glide VTOL Plane"
ENT.Author="StyledStrike"
ENT.AdminOnly=false
ENT.AutomaticFrameAdvance=true


ENT.VTOLTransitionTime=4

DEFINE_BASECLASS("base_glide_plane")


function ENT:SetupDataTables()
BaseClass.SetupDataTables(self)

self:NetworkVar("Float","VerticalFlight")
end
