-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_bitminer_power_windturbine/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Wind Turbine"
ENT.Author = "Crap-Head"
ENT.Category = "Bitminers 2 by Crap-Head"

ENT.Spawnable = true
ENT.AdminSpawnable = true

ENT.RenderGroup = RENDERGROUP_TRANSLUCENT
ENT.AutomaticFrameAdvance = true

function ENT:SetupDataTables()
	self:NetworkVar( "Float", 0, "WattsGenerated" )
	
	self:NetworkVar( "Int", 1, "WindLevel" )
	
	self:NetworkVar( "Entity", 0, "owning_ent" ) -- darkrp owner support
end

function ENT:SkyTrace()
    local sky = {}
    sky.start = self:GetPos()
    sky.endpos = self:GetPos() + Vector( 0, 0, 100000 )
    sky.filter = self
	
    local tsky = util.TraceLine( sky )
	
    return tsky.HitSky
end
