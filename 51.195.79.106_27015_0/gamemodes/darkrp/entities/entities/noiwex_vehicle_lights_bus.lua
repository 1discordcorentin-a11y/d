-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/noiwex_vehicle_lights_bus.lua
AddCSLuaFile()
DEFINE_BASECLASS("base_gmodentity")
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:Initialize()
	self:SetNotSolid(true)
	self.PhysgunDisabled = true

	if CLIENT then
		local ent = self:GetParent()
		if ent:IsValid() then
			self:SetRenderBounds(ent:GetRenderBounds())
		end
	end
end

function ENT:SetupDataTables()
end

function ENT:Light(pos, z)
	local dlight = DynamicLight(self:EntIndex() * z)

	if ( dlight ) then

		local pos = self:LocalToWorld(pos)
		dlight.Pos = pos
		--debugoverlay.Cross(pos, 16, 0.1, color_white, true)
		dlight.r = 255
		dlight.g = 255
		dlight.b = 150
		dlight.Brightness = 5
		dlight.Decay = 600 * 5
		dlight.Size = 600
		dlight.DieTime = CurTime() + 0.1
		dlight.noworld = true
		dlight.Style = 0

	end
end

function ENT:Draw()
	self:Light(Vector(0, 70, 140), 1)
	self:Light(Vector(0, -100, 140), -1)
	--[[
	self:Light(Vector(0, 70, 100), 1)
	self:Light(Vector(0, -100, 100), -1)
	]]
end

function ENT:DrawTranslucent()
end

if SERVER then
	function ENT:Think()
		local ent = self:GetParent()

		if not ent:IsValid() then
			return
		end

		ent.BusDoorF = Lerp(FrameTime() / 0.3, ent.BusDoorF or 0, ent.BusDoor or 0)
		ent:SetPoseParameter("doors_front", ent.BusDoorF)
		ent:SetPoseParameter("doors_rear", ent.BusDoorF)

		self:NextThink(CurTime())
		return true
	end
end
