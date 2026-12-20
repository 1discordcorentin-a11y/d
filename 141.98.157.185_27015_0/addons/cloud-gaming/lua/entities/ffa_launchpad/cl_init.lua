-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ffa_launchpad/cl_init.lua
include("shared.lua")

local COL_BG = Color(20, 20, 20, 220)
local COL_ACCENT = DankUI.CloudBlue
local COL_WHITE = Color(240, 240, 240)

local DRAW_DIST = 520
local SKIN_EPSILON = 0.35

local function padPlaneBasis(ent)
	local up = ent:GetUp()
	local raw = ent:GetAngles():Forward()
	local fwd = raw - up * raw:Dot(up)
	if fwd:LengthSqr() < 1e-4 then
		raw = ent:GetAngles():Right()
		fwd = raw - up * raw:Dot(up)
	end
	if fwd:LengthSqr() < 1e-4 then
		return nil, nil, up
	end
	fwd:Normalize()
	local right = fwd:Cross(up)
	if right:LengthSqr() < 1e-6 then
		right = up:Cross(fwd)
	end
	right:Normalize()
	return fwd, right, up
end

local function padTopFaceGeometry(ent, fwd, right)
	local mn, mx = ent:GetRenderBounds()
	if not mn or not mx or not fwd or not right then return nil end

	local up = ent:GetUp()
	local corners = {}
	for ix = 0, 1 do
		for iy = 0, 1 do
			for iz = 0, 1 do
				local lx = ix == 0 and mn.x or mx.x
				local ly = iy == 0 and mn.y or mx.y
				local lz = iz == 0 and mn.z or mx.z
				table.insert(corners, ent:LocalToWorld(Vector(lx, ly, lz)))
			end
		end
	end

	local maxDot = -1e12
	for _, w in ipairs(corners) do
		maxDot = math.max(maxDot, w:Dot(up))
	end

	local topVerts = {}
	for _, w in ipairs(corners) do
		if w:Dot(up) >= maxDot - 0.75 then
			table.insert(topVerts, w)
		end
	end
	if #topVerts < 3 then return nil end

	local faceAvg = Vector(0, 0, 0)
	for _, v in ipairs(topVerts) do
		faceAvg:Add(v)
	end
	faceAvg:Div(#topVerts)

	local lc = Vector((mn.x + mx.x) * 0.5, (mn.y + mx.y) * 0.5, (mn.z + mx.z) * 0.5)
	local obbMid = ent:LocalToWorld(lc)
	local planeDist = (obbMid - faceAvg):Dot(up)
	local surfaceCenter = obbMid - up * planeDist + up * SKIN_EPSILON

	local maxTan = 0
	for _, v in ipairs(topVerts) do
		local d = v - surfaceCenter
		d:Sub(up * d:Dot(up))
		maxTan = math.max(maxTan, d:Length())
	end

	local radius = maxTan * 0.71
	if radius < 8 then radius = 48 end

	return surfaceCenter, radius
end

local function meshTri(a, b, c, col)
	mesh.Color(col.r, col.g, col.b, col.a)
	mesh.Position(a)
	mesh.TexCoord(0, 0)
	mesh.AdvanceVertex()
	mesh.Color(col.r, col.g, col.b, col.a)
	mesh.Position(b)
	mesh.TexCoord(0, 0)
	mesh.AdvanceVertex()
	mesh.Color(col.r, col.g, col.b, col.a)
	mesh.Position(c)
	mesh.TexCoord(0, 0)
	mesh.AdvanceVertex()
end

local function drawPadSurfaceMeshes(surfaceCenter, diskR, fwd, right, up)
	local center = surfaceCenter
	local ringOut = diskR * 1.00
	local ringIn = diskR * 0.86

	local colDisk = Color(20, 20, 20, 252)
	local colRing = Color(COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b, 210)
	local pulse = 0.55 + 0.45 * math.abs(math.sin(CurTime() * 4.5))
	local colArrow = Color(COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b, 200 + math.floor(55 * pulse))

	render.SetColorMaterial()
	render.SuppressEngineLighting(true)

	local segs = 48

	mesh.Begin(MATERIAL_TRIANGLES, segs * 3)
	for i = 0, segs - 1 do
		local a0 = (i / segs) * math.pi * 2
		local a1 = ((i + 1) / segs) * math.pi * 2
		local p0 = center + fwd * (diskR * math.cos(a0)) + right * (diskR * math.sin(a0))
		local p1 = center + fwd * (diskR * math.cos(a1)) + right * (diskR * math.sin(a1))
		meshTri(center, p0, p1, colDisk)
	end
	mesh.End()

	mesh.Begin(MATERIAL_TRIANGLES, segs * 6)
	for i = 0, segs - 1 do
		local a0 = (i / segs) * math.pi * 2
		local a1 = ((i + 1) / segs) * math.pi * 2
		local o0 = center + fwd * (ringOut * math.cos(a0)) + right * (ringOut * math.sin(a0))
		local o1 = center + fwd * (ringOut * math.cos(a1)) + right * (ringOut * math.sin(a1))
		local i0 = center + fwd * (ringIn * math.cos(a0)) + right * (ringIn * math.sin(a0))
		local i1 = center + fwd * (ringIn * math.cos(a1)) + right * (ringIn * math.sin(a1))
		meshTri(o0, o1, i1, colRing)
		meshTri(o0, i1, i0, colRing)
	end
	mesh.End()

	local lift = up * 0.55
	local root = center + lift
	local tip = root + fwd * (diskR * 0.62)
	local neck = tip - fwd * (diskR * 0.22)
	local tail = root + fwd * (diskR * 0.12)
	local wing = diskR * 0.2
	local hw = diskR * 0.07

	mesh.Begin(MATERIAL_TRIANGLES, 9)
	meshTri(tip, neck + right * wing, neck - right * wing, colArrow)
	meshTri(neck + right * hw, neck - right * hw, tail - right * hw, colArrow)
	meshTri(neck + right * hw, tail - right * hw, tail + right * hw, colArrow)
	mesh.End()

	render.SuppressEngineLighting(false)
end

local function billboardAng()
	local lp = LocalPlayer()
	if not IsValid(lp) then return Angle(0, 0, 0) end
	local ang = lp:EyeAngles()
	ang:RotateAroundAxis(ang:Up(), -90)
	ang:RotateAroundAxis(ang:Forward(), 90)
	return ang
end

function ENT:Draw()
	self:DrawModel()

	local lp = LocalPlayer()
	if not IsValid(lp) then return end

	local pos = self:GetPos()
	local dist = pos:Distance(lp:GetPos())
	if dist > DRAW_DIST then return end

	local fwd, right, up = padPlaneBasis(self)
	if not up then
		up = self:GetUp()
	end
	if not fwd or not right then
		fwd = self:GetAngles():Forward()
		right = self:GetAngles():Right()
	end

	local topCenter, diskR = padTopFaceGeometry(self, fwd, right)
	if not topCenter or not diskR then
		topCenter = pos + up * 4 + up * SKIN_EPSILON
		diskR = 85
	end

	local uiPos = topCenter + up * 72

	if fwd and right and up then
		cam.Start3D()
			drawPadSurfaceMeshes(topCenter, diskR, fwd, right, up)
		cam.End3D()
	end

	local scale3d = 0.14
	local pw, ph = 360, 110
	local px, py = -pw / 2, -ph / 2

	cam.Start3D2D(uiPos, billboardAng(), scale3d)
		draw.RoundedBox(8, px, py, pw, ph, COL_BG)
		surface.SetDrawColor(COL_ACCENT.r, COL_ACCENT.g, COL_ACCENT.b, 200)
		surface.DrawOutlinedRect(px, py, pw, ph, 3)

		draw.SimpleText("Launch Pad", "dank_ui.large", 0, py + 6, COL_ACCENT, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		draw.SimpleText("Press E", "dank_ui.medium", 0, py + 66, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

