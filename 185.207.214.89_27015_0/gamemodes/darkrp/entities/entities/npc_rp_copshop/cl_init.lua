-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_rp_copshop/cl_init.lua
plib.IncludeSH 'shared.lua'
local mat = WebMaterial("sup/entities/npcs/copshop.png")
local color_white = ui.col.White:Copy()
local color_black = ui.col.Black:Copy()
local complex_off = Vector(0, 0, 9)
local simple_off = Vector(0, 0, 75)
local ang = Angle(0, 90, 90)

function ENT:Draw()
	self:DrawModel()
	local pos
	local bone = self:LookupBone('ValveBiped.Bip01_Head1')
	if bone then
		pos = self:GetBonePosition(bone) + complex_off
	else
		pos = self:GetPos() + simple_off
	end
	ang.y = (LocalPlayer():EyeAngles().y - 90)
	local inView, dist = self:InDistance(150000)
	if (not inView) then return end
	local alpha = 255 - (dist/590)
	color_white.a = alpha
	color_black.a = alpha
	local x = math.sin(CurTime() * math.pi) * 30
	cam.Start3D2D(pos, ang, 0.03)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(-64, -246 + x, 128, 128)
		draw.SimpleTextOutlined('Арсенал', '3d2d', 0, x, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
	cam.End3D2D()
end

local fr
net('rp.CopshopMenu', function()
	if IsValid(fr) then fr:Close() end

	local w, h = ScrW() * .3, ScrH() * .4

	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('Арсенал полиции')
		self:SetSize(w, h)
		self:Center()
		self:MakePopup()
	end)


	local x, y = fr:GetDockPos()

	local lbl = ui.Create('DLabel', function(self, p)
		self:SetFont('ui.18')
		self:SetPos(x, 50)
		self:SetWide(p:GetWide() - 10)
	--	self:SetAutoStretchVertical(true)
		self:SetWrap(true)
		if isGov then
			self:SetTall(290)
			self:SetText('')
		else
			self:SetTall(290)
			self:SetText('')
		end



		p:SetTall(x + 5 + self:GetTall())

	end, fr)


	local list = ui.Create('ui_scrollpanel', function(self, p)
		self:SetSpacing(2)
		self:DockToFrame()
		self:PerformLayout()
	end, fr)

	for k, v in pairs(rp.CopItems) do
		list:AddItem(ui.Create('rp_shopbutton', function(self)
			self:SetTall(50)
			self:SetInfo(v.Model, v.Name, v.Price, function()
				-- self:SetSize(list:GetWide(), 100)
				cmd.Run('copbuy', v.Name)
			end)
		end))
	end
end)


