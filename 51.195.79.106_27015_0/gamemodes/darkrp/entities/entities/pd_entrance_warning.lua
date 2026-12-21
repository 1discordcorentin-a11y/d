-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/pd_entrance_warning.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
	self:NetworkVar("Vector", 0, "Size")
end

if SERVER then
	function ENT:Initialize()
		self:SetModel("models/hunter/plates/plate1x1.mdl")
		self:DrawShadow(false)
	end
end

if CLIENT then
	function ENT:Initialize()
		self:SetRenderBounds(-self:GetSize(), self:GetSize())
	end

	local function NearestPoint(ent, point)
		local mins, maxs = ent:GetRenderBounds()
		point = ent:WorldToLocal(point)
		return ent:LocalToWorld(Vector(math.Clamp(point[1], mins[1], maxs[1]), math.Clamp(point[2], mins[2], maxs[2]), math.Clamp(point[3], mins[3], maxs[3])))
	end
	surface.CreateFont("pd_entrance_warning", {
		font = "Tahoma",
		extended = true,
		size = 128,
	})
	local dist_min = 120
	local dist_max = 80
	local scale = .04
	function ENT:DrawTranslucent()
		local pl = LocalPlayer()
		if pl:isCP() or pl:FindStat("pd_permit") and not pl:FindStat("pd_permit"):Expiring() then return end

		local eyepos = EyePos()
		local point = NearestPoint(self, eyepos)
		local dist = eyepos:Distance(point)
		local frac = math.Clamp((dist - dist_min) / (dist_max - dist_min), 0, 1)
		if frac == 0 then return end
		if self:GetUp():Dot(eyepos - point) <= 0 then return end
		local size = self:GetSize() / scale
		cam.Start3D2D(self:GetPos(), self:GetAngles(), scale)
		surface.SetDrawColor(250, 150, 150, frac * 140)
		surface.DrawRect(-size[1], -size[2], size[1] * 2, size[2] * 2)
		draw.SimpleText(darkrp.getPhrase("pd_entrance_warning"), "pd_entrance_warning", 0, -size[2] * 0.2, Color(0, 0, 0, frac * 250), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end
end
