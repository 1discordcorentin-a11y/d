-- oink.industries
-- lua source: lua/entities/restvideo_crt/cl_init.lua
include("shared.lua")

local staticMaterial = Material("theater/STATIC")
local crtGradients = {
	Material("vgui/gradient-l"), Material("vgui/gradient-r"),
	Material("vgui/gradient-u"), (Material("vgui/gradient-d")),
}

function ENT:CreateCRTMesh()
	local parts, bones = util.GetModelMeshes(self:GetModel(), 0, 0)
	if not parts or not bones[0] then return end

	local vertices = {}
	local bind = bones[0].matrix
	for _, part in ipairs(parts) do
		for index = 1, #part.triangles, 3 do
			local selected = true
			for vertexId = index, index + 2 do
				local vertex = part.triangles[vertexId]
				-- This model has one atlas: only the glass occupies this UV island.
				if vertex.u >= .25 or vertex.v >= .35 then selected = false break end
			end

			if selected then
				for vertexId = index, index + 2 do
					local vertex = part.triangles[vertexId]
					table.insert(vertices, {
						pos = bind * (vertex.pos + vertex.normal * .08), normal = bind * vertex.normal,
						u = (vertex.pos.x + 8.956452) / 14.190309,
						v = (5.485492 - vertex.pos.z) / 10.049533,
					})
				end
			end
		end
	end

	if #vertices == 0 then return end
	self.restVideoCRTMesh = Mesh()
	self.restVideoCRTMesh:BuildFromTriangles(vertices)
	self.restVideoCRTMaterial = CreateMaterial("restvideo_crt_scan_" .. self:EntIndex(), "UnlitGeneric", {
		["$basetexture"] = "color/black", ["$model"] = "1",
		["$envmap"] = "env_cubemap", ["$envmaptint"] = "[0.2 0.25 0.3]",
	})
	self.restVideoCRTGlow = CreateMaterial("restvideo_crt_glow_" .. self:EntIndex(), "UnlitGeneric", {
		["$basetexture"] = "color/black", ["$additive"] = "1",
		["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
	})
	self.restVideoCRTTarget = GetRenderTarget("restvideo_crt_scan_" .. self:EntIndex(), 512, 512)
end

function ENT:UpdateCRTTexture(screen)
	local now = RealTime()
	if now < (self.restVideoCRTNextUpdate or 0) then return end
	self.restVideoCRTNextUpdate = now + 1 / 30

	local source = staticMaterial
	local maxU, maxV = 1, 1
	if not self.restVideoDisabled and screen then
		screen:SetEntity(self)
		source = screen:GetVideoMaterial()
		local texture = source and source:GetTexture("$basetexture")
		if texture then
			local width, height = screen:GetPanel():GetSize()
			maxU, maxV = width / texture:Width(), height / texture:Height()
		end
	end

	local texture = source and source:GetTexture("$basetexture")
	render.PushRenderTarget(self.restVideoCRTTarget)
		render.Clear(0, 0, 0, 255, false, false)
		cam.Start2D()
			if texture then
				surface.SetMaterial(source)
				surface.SetDrawColor(255, 255, 255)
				surface.DrawTexturedRectUV(0, 0, 512, 512, 0, 0, maxU, maxV)
				-- A small horizontal halo imitates the phosphor/analogue signal spread.
				self.restVideoCRTGlow:SetTexture("$basetexture", texture)
				surface.SetMaterial(self.restVideoCRTGlow)
				surface.SetDrawColor(255, 235, 215, 12)
				for offset = 1, 3 do
					surface.DrawTexturedRectUV(-offset, 0, 512, 512, 0, 0, maxU, maxV)
					surface.DrawTexturedRectUV(offset, 0, 512, 512, 0, 0, maxU, maxV)
				end
			end

			-- Broad dark gaps, not a square RGB pixel grid.
			for row = 0, 511, 4 do
				surface.SetDrawColor(0, 0, 0, 115)
				surface.DrawRect(0, row, 512, 1)
				surface.SetDrawColor(0, 0, 0, 45)
				surface.DrawRect(0, row + 1, 512, 1)
			end

			surface.SetDrawColor(0, 0, 0, 190)
			for index, gradient in ipairs(crtGradients) do
				surface.SetMaterial(gradient)
				if index <= 2 then
					surface.DrawTexturedRect(index == 1 and 0 or 416, 0, 96, 512)
				else
					surface.DrawTexturedRect(0, index == 3 and 0 or 416, 512, 96)
				end
			end
		cam.End2D()
	render.PopRenderTarget()
	self.restVideoCRTMaterial:SetTexture("$basetexture", self.restVideoCRTTarget)
end

function ENT:DrawCRT(screen)
	if not self.restVideoCRTMesh then self:CreateCRTMesh() end
	if not self.restVideoCRTMesh then return end
	local matrix = self:GetBoneMatrix(0)
	if not matrix then return end

	self:UpdateCRTTexture(screen)
	render.SetMaterial(self.restVideoCRTMaterial)
	cam.PushModelMatrix(matrix)
		self.restVideoCRTMesh:Draw()
	cam.PopModelMatrix()
end

function ENT:OnRemove()
	if self.restVideoCRTMesh then
		self.restVideoCRTMesh:Destroy()
		self.restVideoCRTMesh = nil
		self.restVideoCRTMaterial:SetTexture("$basetexture", "color/black")
		self.restVideoCRTGlow:SetTexture("$basetexture", "color/black")
		self.restVideoCRTNextUpdate = nil
	end

	RestVideo.UntrackEntity(self)
end

function ENT:Draw(flags)
	-- Keep the glass and the extracted video mesh on the same geometry at every distance.
	self:SetLOD(0)
	self:DrawModel(flags)
	self:SetLOD(-1)
	if bit.band(flags or 0, bit.bor(STUDIO_SSAODEPTHTEXTURE, STUDIO_SHADOWDEPTHTEXTURE)) ~= 0 then return end
	if self:IsDormant() or EyePos():DistToSqr(self:GetPos()) > 2500 * 2500 then return end

	self:DrawCRT(self:GetScreen())
end

