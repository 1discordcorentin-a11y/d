-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ent_signal_jammer/cl_init.lua
include("shared.lua")

CG.JammerZonesCL = CG.JammerZonesCL or {}

function ENT:Think()
	if CG.JammerZonesCL[self] then
		CG.JammerZonesCL[self].pos = self:GetPos()
	end
end

function ENT:OnRemove()
	CG.JammerZonesCL[self] = nil
end

local color_black = Color(0, 0, 0)

function ENT:Initialize()
	CG.JammerZonesCL[self] = {
		pos = self:GetPos(),
		radius = self.JamRadius,
	}
	-- Store a fixed text angle once at spawn based on the entity's own facing
	-- The jammer screen faces along -GetRight(), so we derive the yaw from that
	local outward = -self:GetRight()
	self.TextYaw = outward:Angle().y - 90
end

function ENT:Draw()
	self:DrawModel()

	local distSqr = self:GetPos():DistToSqr(LocalPlayer():GetPos())
	if distSqr > 500 * 500 then return end

	if not self.TextYaw then
		local outward = -self:GetRight()
		self.TextYaw = outward:Angle().y - 90
	end

	local pos = self:GetPos() - Vector(0, 0, 5)
	local ang = Angle(0, self.TextYaw, 90)

	cam.Start3D2D(pos, ang, 0.1)
		local col = Color(255, 50, 50, 255)
		if math.floor(CurTime() * 3) % 2 ~= 0 then
			col.a = 100
		end
		draw.SimpleTextOutlined("JAMMING", "DermaLarge", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, color_black)
	cam.End3D2D()
end

