-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/ent_picture/cl_init.lua
include("shared.lua")
cvar.Register("enable_pictureframes"):SetDefault(true):AddMetadata("State", "RPMenu"):AddMetadata("Menu", "Отображение Картин")

function ENT:RenderTexture()
	self.Rendering = true

	texture.Delete(self:EntIndex())

	local picture = texture.Create(self:EntIndex())
	picture:SetSize(570, 460)
	picture:SetFormat("png")
	picture:EnableProxy(true)
	picture:Download(self:GetURL(), function()
		if IsValid(self) then
			self.Rendering = false
			self.LastURL = self:GetURL()
		end
	end, function(e)
		if IsValid(self) then
			self.Rendering = false
		end
	end)
end

function ENT:GetTexture()
	return texture.Get(self:EntIndex())
end

function ENT:Draw()
	self:DrawModel()
	if (cvar.GetValue("enable_pictureframes") == false) or (not self:InSight()) then return end


	if (not self:GetTexture() and not self.Rendering) or (self:GetURL() ~= self.LastURL and not self.Rendering) then
		self:RenderTexture()
	elseif self:GetTexture() then
		local ang = self:GetAngles()
		ang:RotateAroundAxis(ang:Up(), 90)
		ang:RotateAroundAxis(ang:Forward(), 90)
		ang:RotateAroundAxis(ang:Right(), -90)
		cam.Start3D2D(self:GetPos() + self:GetUp() * 19 + self:GetRight() * -0.5 + self:GetForward() * 20, ang, 0.0462)

			surface.SetDrawColor(255,255,255,255)
			surface.DrawRect(0, 0, 874, 731)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(self:GetTexture())
			surface.DrawTexturedRect(0, 0, 874, 731)
		cam.End3D2D()
	end
end

local all_patterns = {"^https?://.*%.jpg", "^https?://.*%.png", "^https?://.*%.jpeg"}

local function IsValidURL(url)
	for _, pattern in ipairs(all_patterns) do
		if string.match(url, pattern) then return true end
	end
end

local fr

net.Receive("rp.OpenImageWindow", function()
	local set
	local text
	local ava

	if IsValid(fr) then
		fr:Close()
	end

	fr = vgui.Create("ui_frame")
	fr:SetSize(520, 155)
	fr:SetTitle("Изменить изображение")
	fr:MakePopup()
	fr:Center()

	set = vgui.Create("ui_button", fr)
	set:SetText("Изменить")
	set:SetPos(5, fr:GetTall() - 32)
	set:SetSize(fr:GetWide() - 10, 25)

	function set:DoClick()
		fr:Close()
		RunConsoleCommand("rp_setimage", text:GetValue())
	end

	fr.OT = fr.Think
	function fr:Think()
		fr:OT()

		if IsValid(set) and IsValid(text) and IsValidURL(text:GetValue()) then
			set:SetDisabled(false)
		else
			set:SetDisabled(true)
		end
	end
	
	text = vgui.Create("DTextEntry", fr)
	text:SetTooltip "Ссылка на картинку"
	text:SetPos(5, 90)
	text:SetSize(fr:GetWide() - 10, 25)

	text.OnEnter = function(s)
		set:DoClick()
	end

	local label = vgui.Create("DLabel", fr)
	label:SetText("Расширения .jpg и .png! За нецензуру бан.\nФормат ссылки: http://yourdomain.com/image.png")
	label:SetFont("ui.20")
	label:SetTextColor(color_white)
	label:SizeToContents()
	label:SetPos((fr:GetWide() - label:GetWide()) *.5, 35)
end)

