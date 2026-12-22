-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/lab_base/cl_init.lua
plib.IncludeSH 'shared.lua'

local color_white = Color(255, 255, 255)
local color_text = Color(255,255,255)
local color_textoutline = Color(0,0,0)

local color_outline = Color(245,245,245)
local color_grey 	= Color(50,50,50)
local color_red 	= Color(255,50,50)
local color_yellow 	= Color(255,255,50)
local color_green 	= Color(50,255,50)

local function barColor(perc)
	return ((perc <= .39) and color_red or ((perc <= .75) and color_yellow or color_green))
end

//ENT.CraftingEffect = Material 'galactic/supcraftingstation/hologram.vmt' -- steal this from cwrp thx
ENT.CraftingEffect = Material("models/shadertest/predator")
ENT.MetalMat = "phoenix_storms/metal_plate"

function ENT:Initialize()
	self.ClientsideModels = {}
	self.Metals = {}

	self:SetupAccessories()
end

function ENT:SetupAccessories()
	for k, v in ipairs(self.ClientsideModels) do if IsValid(v) then v:Remove() end end
	for k, v in ipairs(self.Metals) do if IsValid(v) then v:Remove() end end
	if (IsValid(self.ProgMdl)) then self.ProgMdl:Remove() end

	self.ClientsideModels = {}
	self.Metals = {}

	for k, v in ipairs(self.AccessoryModels) do
		local mdl = ClientsideModel(v[1])

		if (!IsValid(mdl)) then continue end

		mdl:SetParent(self)
		mdl:SetLocalPos(v[2])
		mdl:SetLocalAngles(v[3])
		mdl:SetModelScale(v[4], 0)
		mdl:SetNoDraw(true)
		mdl:SetRenderMode(RENDERMODE_TRANSALPHA)
		mdl:SetColor(color_white)

		table.insert(self.ClientsideModels, mdl)
	end

	for k, v in ipairs(self.MetalsPositions) do
		local mdl = ClientsideModel("models/props_junk/garbage_newspaper001a.mdl")

		if (!IsValid(mdl)) then continue end

		mdl:SetParent(self)
		mdl:SetLocalPos(v[1])
		mdl:SetLocalAngles(v[2])
		mdl:SetModelScale(0.35, 0)
		mdl:SetNoDraw(true)
		mdl:SetRenderMode(RENDERMODE_TRANSALPHA)
		mdl:SetMaterial(self.MetalMat)
		mdl:SetColor(color_white)

		table.insert(self.Metals, mdl)
	end
end

function ENT:DrawCrafting()
	if (!self:IsCrafting()) then
		self.StartCrafting = nil
		self.EndCrafting = nil
		return
	end

	if (!self.StartCrafting) then
		self.StartCrafting = RealTime()
		self.EndCrafting = RealTime() + (self:GetCraftTime() - CurTime())
	end

	if (not IsValid(self.ProgMdl)) then
		self.ProgMdl = ClientsideModel(self.ProgressModel[1])

		if (!IsValid(self.ProgMdl)) then return end

		self.ProgMdl:SetParent(self)
		self.ProgMdl:SetLocalPos(self.ProgressModel[2])
		self.ProgMdl:SetLocalAngles(self.ProgressModel[3])
		self.ProgMdl:SetModelScale(self.ProgressModel[4])
		self.ProgMdl:SetNoDraw(true)
		self.ProgMdl:SetRenderMode(RENDERMODE_TRANSALPHA)
		self.ProgMdl:SetColor(color_white)
	end

	if (self.ProgMdl:GetParent() ~= self) then
		self.ProgMdl:SetParent(self)
		self.ProgMdl:SetLocalPos(self.ProgressModel[2])
		self.ProgMdl:SetLocalAngles(self.ProgressModel[3])
	end

	local min, max = self.ProgMdl:OBBMins(), self.ProgMdl:OBBMaxs()
	local perc = (RealTime() - self.StartCrafting) / (self.EndCrafting - self.StartCrafting)
	local normal = -self.ProgMdl:GetUp() + self.ProgMdl:GetRight()
	local pos = self.ProgMdl:LocalToWorld(Vector(0, 0, self.ProgressModel[5]) + Vector(0, 0, self.ProgressModel[6]) * perc)
	local dist = normal:Dot(pos)

	self.ProgMdl:SetModelScale(self.ProgressModel[4], 0)
		render.ModelMaterialOverride(self.CraftingEffect)
			self.ProgMdl:DrawModel()
		render.ModelMaterialOverride()
	self.ProgMdl:SetModelScale(self.ProgressModel[4] + .01, 0)

	local old = render.EnableClipping(true)
		render.PushCustomClipPlane(normal, dist)
				self.ProgMdl:DrawModel()
		render.PopCustomClipPlane()
	render.EnableClipping(old)


	self.ProgMdl:SetModelScale(1, 0)
end

function ENT:Get3D2DInfo()
	local pos = self:GetPos()
	local ang = self:GetAngles()

	return pos, ang
end

function ENT:Draw()
	self:DrawModel()

	for k, v in ipairs(self.ClientsideModels) do
		if IsValid(v) then
			if (v:GetParent() ~= self) then
				v:SetParent(self)

				local modelInfo = self.AccessoryModels[k]

				v:SetLocalPos(modelInfo[2])
				v:SetLocalAngles(modelInfo[3])
				v:SetModelScale(modelInfo[4], 0)
			end
			v:DrawModel()
		end
	end

	for k, v in ipairs(self.Metals) do
		if (self:GetMetal() < k) then break end

		if IsValid(v) then
			if (v:GetParent() ~= self) then
				v:SetParent(self)

			local modelInfo = self.MetalsPositions[k]

				v:SetLocalPos(modelInfo[1])
				v:SetLocalAngles(modelInfo[2])
			end
			v:DrawModel()
		end
	end

	self:DrawCrafting()

	local inView, dist = self:InDistance(150000)

	if (not inView) then return end

	color_text.a = 255 - (dist/590)
	color_textoutline.a = color_text.a * 0.90

	local p, a = self:Get3D2DInfo()
	cam.Start3D2D(p, a, 0.03)
		draw.RoundedBox(20, self.LeftDock3D2D - 20, -400, self.RightDock3D2D - self.LeftDock3D2D + 40, 140, color_textoutline)

		if (!self:IsCrafting() or !self.EndCrafting) then
			draw.SimpleText(self.PrintName, '3d2d', (self.RightDock3D2D + self.LeftDock3D2D) * 0.5, -400, color_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		else
			local rem = math.max(self.EndCrafting - RealTime(), 0)
			rem = string.format("%02i:%02i", math.floor(rem / 60), math.floor(rem % 60))

			draw.SimpleText(self:GetCraftName(), '3d2d', self.LeftDock3D2D, -400, color_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(rem, '3d2d', self.RightDock3D2D, -400, color_text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		end
--
--		draw.SimpleTextOutlined("LeftDock", 'ui.130'', self.LeftDock3D2D, -400, color_text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, color_textoutline)
--		draw.SimpleTextOutlined("RightDock", 'ui.130'', self.RightDock3D2D, -400, color_text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, color_textoutline)
	cam.End3D2D()
end

local fr
local function doclick(ent, index)
	if (ent:GetMetal() == 0) then
		rp.Notify(NOTIFY_ERROR, "This lab is out of metal!")
		return
	else
		net.Start('rp.ItemLabCraft')
			net.WriteEntity(ent)
			net.WriteUInt(index, 10)
		net.SendToServer()
	end

	fr:Close()
end

local useDistance = 80
function ENT:PlayerUse()
	local ent = self

	if (ent:GetPos():Distance(LocalPlayer():GetPos()) >= useDistance) then return end

	if IsValid(fr) then fr:Close() end

	fr = ui.Create('ui_frame', function(self)
		self:SetTitle(ent.PrintName)
		self:SetSize(450, 450)
		self:Center()
		self:MakePopup()
		self.Think = function()
			if (not IsValid(ent)) or (ent:GetPos():Distance(LocalPlayer():GetPos()) >= useDistance) then
				fr:Close()
			end
		end
	end)

	local btn = ui.Create('ui_button', function(self, p)
		local x, y = p:GetDockPos()
		self:SetPos(x, y)
		self:SetSize(p:GetWide() - (x * 2), 30)
		self:SetText("Купить Металл ($" .. ent.MetalPrice .. " за штуку)")
		self.DoClick = function()
			if (LocalPlayer():GetMoney() >= ent.MetalPrice * (rp.cfg.ItemLabMaxMetal - ent:GetMetal())) then
				net.Start("rp.ItemLabRefill")
					net.WriteEntity(ent)
				net.SendToServer()

				self:SetDisabled(true)
			end
		end

		if (ent:GetMetal() == rp.cfg.ItemLabMaxMetal) then
			self:SetDisabled(true)
			self.Disabled = true
		end
	end, fr)

	local chk = ui.Create('ui_checkbox', function(self, p)
		local x, y = btn.x, btn.y + btn:GetTall() + 5

		self:SetPos(x, y)

		self:SetText("Повторять, пока не опустеет")
		self:SizeToContents()
		self:CenterHorizontal()

		self:SetValue(ent:GetRepeating())

		self.OnChange = function(self, val)
			net.Start('rp.ItemLabRepeating')
				net.WriteEntity(ent)
				net.WriteBool(val)
			net.SendToServer()
		end
	end, fr)

	ui.Create('ui_listview', function(self, p)
		local x, y = btn.x, chk.y + chk:GetTall() + 5

		self:SetPos(x, y)
		self:SetSize(p:GetWide() - (x * 2), p:GetTall() - y - 5)

		for k, v in ipairs(ent:GetCraftables()) do
			local shipID = rp.ShipmentMap[v.Class]
			local ship = rp.shipments[shipID]
			local priceSep = ship.pricesep
			local craftTime = ent:GetCraftingTime(LocalPlayer(), priceSep)
			craftTime = string.format("%02i:%02i", math.floor(craftTime / 60), math.floor(craftTime % 60))

			self:AddItem(ui.Create('DButton', function(self)
				self:SetText(ship.name .. ": " .. craftTime)
				self:SetTextColor(color_white)
				self:SetTall(50)
				self.DoClick = function() doclick(ent, k) end

				ui.Create('rp_modelicon', function(self)
					self:SetPos(0, 0)
					self:SetSize(50, 50)
					self:SetModel(v.Model)
					self:SetToolTip(ship.name)
					self.DoClick = function() doclick(ent, k) end

					self:SetDisabled(ent:IsCrafting())
				end, self)

				self:SetDisabled(ent:IsCrafting())
			end, self))

		end
	end, fr)
end
