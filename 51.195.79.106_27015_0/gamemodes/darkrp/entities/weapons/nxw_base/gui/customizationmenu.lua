-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/nxw_base/gui/customizationmenu.lua
surface.CreateFont("NXW-Title", {
	font = "Roboto",
	extended = true,
	size = yscale(100),
	weight = 500,
	antialias = true,
})

surface.CreateFont("NXW-Stat", {
	font = "Roboto",
	extended = true,
	size = yscale(50),
	weight = 500,
	antialias = true,
})

local textur = GetRenderTarget("accuracygraph", 512, 512)

local function updateChart(wep)
	local textur = GetRenderTarget("accuracygraph", 512, 512)
	local man = ClientsideModel("models/player/group01/male_04.mdl")
	man:SetNoDraw(true)
	man:SetPos(Vector(256, 0, -64))
	man:SetAngles(Angle(0, 180, 0))

	local self = wep
	local AccumulatedPunchAng = Angle()

	render.PushRenderTarget(textur)
		render.Clear(0, 0, 0, 0, true, true)

		render.RenderView({
			origin = Vector(1024-256, 0, -3071 + 64),
			angles = Angle(),
			fov = 53,
		})

		cam.Start3D(Vector(), Angle(), 53, 0, 0, 512, 512)
			render.SetColorMaterial()
			--render.DrawQuadEasy(Vector(255, 0, 0), Vector(-1, 0, 0), 256, 256, Color(127, 127, 127), 0)
			render.ClearDepth()

			render.SuppressEngineLighting(true)
			render.ResetModelLighting(1, 1, 1)
			man:DrawModel()
			man:Remove()

			render.ClearDepth()
		
			for try = 1, 1000 do
				local Cone = self.ConeStayAim
				AccumulatedPunchAng:Zero()
				for i = 1, 10 do
					for h = 1, (1 or self.Primary.NumShots) do
						local x, y, z

						repeat
							x = math.Rand( -0.5, 0.5 ) + math.Rand( -0.5, 0.5 )
							y = math.Rand( -0.5, 0.5 ) + math.Rand( -0.5, 0.5 )
							z = x * x + y * y
						until z < 1

						local dir = AccumulatedPunchAng:Forward() + x * Cone * AccumulatedPunchAng:Right() + y * Cone * AccumulatedPunchAng:Up()
						local hit = util.IntersectRayWithPlane(vector_origin, dir, Vector(256, 0, 0), Vector(-1, 0, 0))
						--print(hit)
						if hit then
							render.DrawSphere( hit, 1, 6, 6, HSVToColor((i-1)/9*270, 1, 1) )
						end
					end

					local permHoriz = math.Rand(self.HorizRecoil[1], self.HorizRecoil[2])
					local permPunch = Angle(-self.Recoil, -permHoriz, 0) * ((i == 1 or not self.Primary.Automatic) and self.FirstShotRecoilMul or 1)
					AccumulatedPunchAng = AccumulatedPunchAng + permPunch
					Cone = Cone + self.ConeIncrease
				end
			end
		cam.End3D()
	render.PopRenderTarget()
end

local paddingOffset = yscale(24)

local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:SetPos(0, 0)
	self:MakePopup()
	self:SetKeyBoardInputEnabled(false)

	local dock = self:Add("EditablePanel")
	self._dock = dock
	dock:Dock(TOP)
	dock:DockMargin(0, 0, 0, paddingOffset*2)

	local right = dock:Add("EditablePanel")
	self._right = right
	right:Dock(RIGHT)
	right:SetWide(256)
	local d = right:Add("EditablePanel")
	d:Dock(TOP)
	d:SetSize(256, 256)
	local textur = GetRenderTarget("accuracygraph", 512, 512)
	d.Paint = function(s, w, h)
		local x, y = s:LocalToScreen(0, 0)
		render.DrawTextureToScreenRect(textur, x, y, w, h)
	end

	local left = dock:Add("EditablePanel")
	self._left = left
	left:Dock(FILL)

	self.title = left:Add("DLabel")
	self.title:Dock(TOP)
	self.title:SetFont("NXW-Title")

	self.stat1 = left:Add("DLabel")
	self.stat1:Dock(TOP)
	self.stat1:SetFont("NXW-Stat")

	self.dmgChart = left:Add("EditablePanel")
	self.dmgChart:Dock(TOP)
	self.dmgChart:SetSize(512, 128)
	self.dmgChart:NoClipping(true)
	self.dmgChart:DockMargin(0, 0, 0, paddingOffset*2)

	self.dmgChart.Paint = function(s, w, h)
		self:DrawDamageChart(math.min(w, 512), h)
	end

	self.attachmentLayout = self:Add("DIconLayout")
	self.attachmentLayout:Dock(TOP)
	self.attachmentLayout:SetSize(yscale(100))
	self.attachmentLayout:SetSpaceX(yscale(10))
	self.attachmentLayout:SetSpaceY(yscale(10))

	self:DockPadding(paddingOffset, paddingOffset, paddingOffset, paddingOffset)
end

function PANEL:DrawDamageChart(w, h)
	if not IsValid(self.wep) then return end
	self.wep:DrawDamageChart(w, h, self.dmgChart)
end

function PANEL:Think()
	if not IsValid(self.wep) or gui.IsGameUIVisible() or LocalPlayer():GetActiveWeapon() ~= self.wep then
		self:Remove()
		gui.HideGameUI() -- todo: better way
		return
	end

	if (self.nextStatsUpdate or 0) > RealTime() then return end
	self.nextStatsUpdate = RealTime() + 0.2
	self:UpdateStats(self.wep)
end

local fixicons = {
	eotech = "eotech553",
	leupold = "mk4",
	sg55x30mag = "sg55xmag",
}

function PANEL:UpdateStats(wep)
	local text = wep:GetStatsText()
	if self.stat1:GetText() == text then return end

	self.stat1:SetText(text)
	self.stat1:SetTooltip(DarkRP.getPhrase("nxw_stats_hint"))
	self.stat1:SizeToContents()
	self._left:InvalidateLayout(true)
	self._dock:SizeToChildren(true, true)
end

function PANEL:Update(wep)
	updateChart(wep)
	self.wep = wep

	self.title:SetText(wep.PrintName)
	self.title:SizeToContents()
	self:UpdateStats(wep)

	--PrintTable(wep.SupportedAttachments)

	for k, v in pairs(wep.SupportedAttachments) do
		if k == "BaseClass" then
			continue
		end

		local att = self.attachmentLayout:Add("DImageButton")
		att:SetTooltip(v)
		att:SetSize(yscale(100), yscale(100))
		att:SetImage("vgui/fas2atts/" .. (fixicons[v] or v))

		att.DoClick = function()
			if LocalPlayer():HasAttachment(v) then
				local newState = not LocalPlayer():GetActiveWeapon():GetAttachmentState(v)
				LocalPlayer():GetActiveWeapon():SwitchAttachment(v, newState)
				surface.PlaySound(newState and "cstm/attach.wav" or "cstm/detach.wav")
			end
		end

		att.Paint = function(s, w, h)

			if IsValid(self.wep) and self.wep:GetAttachmentState(v) then
				surface.SetDrawColor(0, 255, 0, 255)
			elseif not LocalPlayer():HasAttachment(v) then
				surface.SetDrawColor(255, 108, 91, 255)
			else
				surface.SetDrawColor(107, 149, 255, 255)
			end

			surface.DrawOutlinedRect(0, 0, w, h)
			surface.DrawOutlinedRect(1, 1, w-2, h-2)
		end
	end

	self._left:InvalidateLayout(true)
	self._left:InvalidateChildren()
	self._left:SizeToChildren(true, true)
	self._dock:SizeToChildren(true, true)
end

local matBlurScreen = Material("pp/blurscreen")
function PANEL:Paint(w, h)
	if true then
		self.fade = math.min(1, (self.fade or 0.1) + FrameTime()*4)
		local x, y = self:LocalToScreen(0, 0)
		render.SetScissorRect(x, y, x + self:GetWide(), y + self:GetTall(), true)

		surface.SetMaterial( matBlurScreen )
		surface.SetDrawColor( 255, 255, 255, 255 )

		local steps = 3
		for i = 1, steps do
			matBlurScreen:SetFloat( "$blur", 5 * (i/steps) * self.fade )
			matBlurScreen:Recompute()
			render.UpdateScreenEffectTexture()
			surface.DrawTexturedRect( x * -1, y * -1, ScrW(), ScrH() )
		end

		surface.SetDrawColor( 0, 0, 0, 200 * self.fade )
		surface.DrawRect(0, 0, w, h)

		render.SetScissorRect(0, 0, 0, 0, false)
	else
		surface.SetDrawColor( 255, 255, 255, 15 )
		surface.DrawRect(0, 0, w, h)
	end
end

return vgui.RegisterTable(PANEL, "EditablePanel")

