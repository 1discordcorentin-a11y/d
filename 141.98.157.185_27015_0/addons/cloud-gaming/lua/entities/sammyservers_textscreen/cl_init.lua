-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/sammyservers_textscreen/cl_init.lua
include("shared.lua")
ENT.RenderGroup = RENDERGROUP_BOTH

for i=1,100 do
	surface.CreateFont("V" .. tostring(i), {
		font = "coolvetica",
		size = i,
		weight = 400,
		antialias = false,
		outline = true
	})
end

function ENT:Initialize()
	self.lines = self.lines or {}
	self:SetMaterial("models/effects/vol_light001")
	self:SetRenderMode(RENDERMODE_TRANSALPHA)
	self:SetColor(Color(255, 255, 255, 1))
	self.Loaded = false
end

function ENT:Draw()
	//self:DrawModel()
	if self:GetPos():DistToSqr(LocalPlayer():GetPos()) < 400000 then
		if self.Sent and !self.Loaded then return end
		if !self.Loaded then
			net.Start("textscreens_download")
				net.WriteEntity(self)
			net.SendToServer()
			self.Sent = true
			return
		end
		local ang = self:GetAngles()
		local pos = self:GetPos() - Vector(0, 0, 0)
		local camangle = Angle(ang.p, ang.y, ang.r)
		camangle:RotateAroundAxis(ang:Up(), 270)
		self.lines = self.lines or {}
		local totheight = 0

		for k, v in pairs(self.lines) do
			v.size = tonumber(v.size) > 100 and 100 or v.size
			surface.SetFont("V" .. math.Clamp(v.size, 1, 100))
			TextWidth, TextHeight = surface.GetTextSize(v.text)
			self.lines[k].width = TextWidth
			self.lines[k].height = TextHeight
			totheight = totheight + TextHeight
		end

		cam.Start3D2D(pos, camangle, .25)
		render.PushFilterMin(TEXFILTER.ANISOTROPIC)
		local curheight = 0

		for k, v in pairs(self.lines) do
			draw.DrawText(v.text, "V" .. math.Clamp(v.size, 1, 100), 0, -(totheight / 2) + curheight, v.color, TEXT_ALIGN_CENTER)
			curheight = curheight + v.height
		end

		render.PopFilterMin()
		cam.End3D2D()
		camangle:RotateAroundAxis(camangle:Right(), 180)
		cam.Start3D2D(pos, camangle, .25)
		render.PushFilterMin(TEXFILTER.ANISOTROPIC)
		local curheight = 0

		for k, v in pairs(self.lines) do
			draw.DrawText(v.text, "V" .. math.Clamp(v.size, 1, 100), 0, -(totheight / 2) + curheight, v.color, TEXT_ALIGN_CENTER)
			curheight = curheight + v.height
		end

		render.PopFilterMin()
		cam.End3D2D()
	end
end

net.Receive("textscreens_update", function(len)
	local ent = net.ReadEntity()

	if IsValid(ent) and ent:GetClass() == "sammyservers_textscreen" then
		ent.lines = {}
		for i=1, net.ReadUInt(3) do
			local line = {color = Color(net.ReadRGB()), size = net.ReadUInt(8), text = net.ReadString()}
			table.insert(ent.lines, line)
		end
		ent.Loaded = true
	end
end)
