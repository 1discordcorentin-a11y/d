-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/br_airdrop/shared.lua
ENT.Type = "anim"
ENT.Base = "br_lootcrate"
ENT.PrintName = "Airdrop"
ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
ENT.GravGunPunt = false
ENT.GravGunPickup = false
ENT.Model = "models/donial/nx/airdrop.mdl"
ENT.DescentSpeed = 120

if not CLIENT then return end

local airdrops = {}

function ENT:Think()
	if not table.iHasValue(airdrops, self) then table.insert(airdrops, self) end

	local bodygroup = self:GetBodygroup(1)
	if self.lastChuteBodygroup == bodygroup then return end

	self.lastChuteBodygroup = bodygroup
	self:UpdateShadow()
end

function ENT:OnRemove()
	table.iRemoveByValue(airdrops, self)
	if IsValid(self.skyModel) then self.skyModel:Remove() end
	self.skyModel = nil
end

function ENT:DrawSkybox(skybox)
	if not IsValid(self.skyModel) then
		self.skyModel = ClientsideModel(self:GetModel())

		if IsValid(self.skyModel) then
			self.skyModel:SetNoDraw(true)
			self.skyModel:DrawShadow(false)
		end
	end

	local model = self.skyModel
	if not IsValid(model) then return end

	model:SetPos(skybox.origin + self:GetPos() / skybox.scale)
	model:SetAngles(self:GetAngles())
	model:SetModelScale(self:GetModelScale() / skybox.scale, 0)
	model:SetSkin(self:GetSkin())
	model:SetBodygroup(1, self:GetBodygroup(1))
	model:SetupBones()
	model:DrawModel()
end

hook.Add("PostDrawOpaqueRenderables", "br_airdrop_sky", function(drawingDepth, _, drawing3DSkybox)
	if drawingDepth or not drawing3DSkybox or #airdrops == 0 then return end

	local skybox = game.Get3DSkyboxInfo()
	if not skybox or skybox.scale <= 0 then return end

	local view = render.GetViewSetup()
	local clipNormal = view.angles:Forward()
	-- Only draw the skybox copy beyond the main world's far plane.
	local clipPos = skybox.origin + (view.origin + clipNormal * view.zfar) / skybox.scale
	local previousClipping = render.EnableClipping(true)
	render.PushCustomClipPlane(clipNormal, clipNormal:Dot(clipPos))

	local success, reason = xpcall(function()
		for entId, ent in backipairs(airdrops) do
			if IsValid(ent) then
				ent:DrawSkybox(skybox)
			else
				table.remove(airdrops, entId)
			end
		end
	end, debug.traceback)

	render.PopCustomClipPlane()
	render.EnableClipping(previousClipping)
	if not success then ErrorNoHalt("Failed to draw airdrop skybox: " .. tostring(reason) .. "\n") end
end)

