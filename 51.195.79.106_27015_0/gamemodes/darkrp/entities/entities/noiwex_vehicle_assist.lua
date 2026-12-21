-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/noiwex_vehicle_assist.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Initialize()
	self:SetNotSolid(true)
	self.PhysgunDisabled = true

	if CLIENT then
		--self.PixVis = util.GetPixelVisibleHandle()

		local ent = self:GetParent()
		self:SetRenderBounds(ent:GetRenderBounds())
		ent.VehicleName = self:GetVehicleName()

		local d=list.Get("Vehicles")[ent.VehicleName]
		--table.Merge(d, MergeConf[ent.VehicleName] or {})
		self.Merged = d
	end
end

function ENT:SetupDataTables()
	self:NetworkVar("String", 0, "VehicleName")
end

function ENT:Draw()
end

local matLight 		= Material( "sprites/light_ignorez" )

function ENT:DrawTranslucent()
end
