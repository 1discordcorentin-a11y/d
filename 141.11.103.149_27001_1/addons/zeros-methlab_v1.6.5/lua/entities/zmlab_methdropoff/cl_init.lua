-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/entities/zmlab_methdropoff/cl_init.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

include("shared.lua")

ZMLAB_SHAFTS = ZMLAB_SHAFTS or {}

function ENT:Initialize()
	self.Closed = true
	self.RenderStencil = false
	self:CreateClientSideModel()
	ZMLAB_SHAFTS[self:EntIndex()] = self
end

function ENT:CreateClientSideModel()
	self.csModel = ClientsideModel("models/zerochain/zmlab/zmlab_dropoffshaft_shaft.mdl")
	self.csModel:SetPos(self:GetPos())
	self.csModel:SetAngles(self:GetAngles())
	self.csModel:SetParent(self)
	self.csModel:SetNoDraw(true)
end

function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Think()

	if IsValid(self.csModel) then
		self.csModel:SetPos(self:GetPos())
		self.csModel:SetAngles(self:GetAngles())
	end

	local closed  = self:GetIsClosed()

	if self.Closed ~= closed then
		self.Closed = closed

		if self.Closed then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864

			zmlab.f.ClientAnim(self, "close", 2)
			self:EmitSound("DropOffSpawn")

			timer.Simple(2,function()
				if IsValid(self) then
					self.RenderStencil = false
				end
			end)
		else
			self.RenderStencil = true
			zmlab.f.ClientAnim(self, "open", 1)
			self:EmitSound("DropOffSpawn")
		end
	end

	self:SetNextClientThink(CurTime())
	return true
end




function ENT:OnRemove()
	self.csModel:Remove()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590864


hook.Add("PreDrawTranslucentRenderables", "a_zmlab_DrawDropOff", function(depth, skybox)
	if skybox then return end
	if depth then return end

	for k, s in pairs(ZMLAB_SHAFTS) do
		if not IsValid(s) then continue end
		if (s.RenderStencil == false) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

		render.ClearStencil()
		render.SetStencilEnable(true)
		render.SetStencilWriteMask(255)
		render.SetStencilTestMask(255)
		render.SetStencilReferenceValue(57)
		render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_ALWAYS)
		render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
		render.SetStencilFailOperation(STENCIL_ZERO)
		render.SetStencilZFailOperation(STENCIL_ZERO)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

		cam.Start3D2D(s:GetPos() + s:GetUp() * 1, s:GetAngles(), 0.5)
			draw.RoundedBox(0, -45, -45, 90, 90, zmlab.default_colors["white02"])
		cam.End3D2D()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

		render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
		render.SuppressEngineLighting(true)
		render.DepthRange(0, 0.8)

		if (IsValid(s.csModel)) then
			s.csModel:DrawModel()
		else
			s:CreateClientSideModel()
		end

		render.SuppressEngineLighting(false)
		render.SetStencilEnable(false)
		render.DepthRange(0, 1)
	end
end)

