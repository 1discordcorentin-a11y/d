-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ent_police_drone/cl_init.lua
include("shared.lua")

local PROPELLER_MODEL = "models/dronesrewrite/flower_propeller/flower_propeller.mdl"
local PROPELLER_SCALE = 0.8
local PROPELLER_OFFSETS = {
	Vector(4.5, 7.2, 1.5),
	Vector(-5.5, -7.2, 1.5),
	Vector(-5.5, 7.2, 1.5),
	Vector(4.5, -7.2, 1.5),
}

function ENT:Draw()
	self:DrawModel()

	self.PropModels = self.PropModels or {}
	local spin = (CurTime() * 3000) % 360

	for i, offset in ipairs(PROPELLER_OFFSETS) do
		local prop = self.PropModels[i]
		if not IsValid(prop) then
			prop = ClientsideModel(PROPELLER_MODEL)
			if not IsValid(prop) then return end
			prop:SetNoDraw(true)
			prop:SetModelScale(PROPELLER_SCALE, 0)
			self.PropModels[i] = prop
		end

		local ang = self:GetAngles()
		ang:RotateAroundAxis(ang:Up(), i % 2 == 0 and spin or -spin)

		prop:SetPos(self:LocalToWorld(offset))
		prop:SetAngles(ang)
		prop:DrawModel()
	end
end

function ENT:OnRemove()
	for _, prop in ipairs(self.PropModels or {}) do
		if IsValid(prop) then
			prop:Remove()
		end
	end
end

