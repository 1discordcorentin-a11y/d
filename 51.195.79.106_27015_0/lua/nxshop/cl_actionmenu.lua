-- oink.industries
-- lua source: lua/nxshop/cl_actionmenu.lua
local PANEL = {}

local defaultmodel = server.halloween and "models/grinchfox/foliage/pumpkin02e.mdl" or "models/grinchfox/nxlogo.mdl"

local DefaultLayout = function(self)
	local min, max = self.Entity:GetModelBounds()
	local mid = (max+min) * 0.5
	local side = math.max(max.x, max.y) * 2 + 32
	self:RunAnimation()
	self.Entity:SetAngles( Angle( 0, math.deg(RealTime() * 1), 0) )
	self:SetCamPos(Vector(side,0, mid.z))
	self:SetLookAt(Vector(0, 0, mid.z))
end

local DefaultLayout2 = function(self)
	local min, max = self.Entity:GetModelBounds()
	local mid = (max+min) * 0.5
	local side = math.max(max.x, max.y) * 2 + 32
	self:RunAnimation()
	self.Entity:SetAngles( Angle( 0, math.deg(-self.spin), 0) )
	self:SetCamPos(Vector(side,0, mid.z))
	self:SetLookAt(Vector(0, 0, mid.z))
end


local function getplayermodel()
	local mdl = LocalPlayer():GetModel():lower()

	mdl = mdl:gsub("models/characters/badasses/", "models/joshers/badasses/playermodels/"):gsub("models/fearless/", "models/ccz/")

	if not nxshop.isModelAcceptable( mdl, LocalPlayer() ) or mdl == "models/player.mdl" or not util.IsValidModel(mdl) then
		--mdl = player_manager.TranslatePlayerModel(GetConVarString("cl_playermodel"))
		mdl = "models/player/group01/male_04.mdl"
	end

	return mdl
end

local SpinLayout = function(self)
	local pl = LocalPlayer()

	if IsValid(pl) then
		local model = getplayermodel()

		if self.Entity:GetModel() ~= model then
			local sequence = self.Entity:GetSequenceName(self.Entity:GetSequence())
			self.Entity:SetModel(model)
			self.Entity:ResetSequence(sequence)
			self.Entity:SetEyeTarget(Vector(1024, 0, 0))
			self.Entity:InvalidateBoneCache()
			self.Entity:SetupBones()
			self.Entity.nextHatCheck = nil
		end

		for materialId = 0, 31 do
			local material = pl:GetSubMaterial(materialId)
			if self.Entity:GetSubMaterial(materialId) ~= material then
				self.Entity:SetSubMaterial(materialId, material ~= "" and material or nil)
			end
		end

		local rules = DarkRP and DarkRP.ApplyWearBodygroups and DarkRP.Config.wearBodygroups[model]
		for groupId = 0, self.Entity:GetNumBodyGroups() - 1 do
			if not rules or not rules[self.Entity:GetBodygroupName(groupId)] then
				local value = pl:GetBodygroup(groupId)
				if self.Entity:GetBodygroup(groupId) ~= value then self.Entity:SetBodygroup(groupId, value) end
			end
		end

		if rules and self.previewSlots then DarkRP.ApplyWearBodygroups(self.Entity, self.previewSlots) end

		if self.Entity:GetSkin() ~= pl:GetSkin() then self.Entity:SetSkin(pl:GetSkin()) end
	end

	local attname = self.attname or "eyes"
	local dist = self.dist or 32
	local attid = self.Entity:LookupAttachment(attname)
	if attid <= 0 then
		attid = self.Entity:LookupAttachment("forward")
	end
	local att = self.Entity:GetAttachment(attid)
	if not att then
		return
	end
	local ltime = math.min(1,FrameTime()*4)
	self.acc = Lerp(FrameTime() * 10, self.acc, 0)
	self.dist_t = self.dist_t and Lerp(ltime, self.dist_t, dist) or dist
	self.pos_t = self.pos_t and Lerp(ltime, self.pos_t, Vector(0,0,att.Pos.z)) or att.Pos
	self.spin = self.spin + self.acc*FrameTime()*60 -- нормально выглядит при 60 кадрах в секунду
	self:SetLookAt(self.pos_t)
	self:SetFOV(30)
	self.Entity:SetAngles( Angle( 0, math.deg(-self.spin), 0) )
	self:SetCamPos(self.pos_t + Vector( self.dist_t, 0, 0))
end

local mat = Material("skybox/sky_day01_05lf")

function PANEL:Init()
	--[[
	self.hint = self.scene:Add("DLabel")
	self.hint:SetMouseInputEnabled(false)
	self.hint:SetFont("NxShop24")
	self.hint:Dock(TOP)
	self.hint:SetContentAlignment(5)
	self.hint:SetText(nxshop.l.scroll)
	self.hint:SizeToContents()
	self.hint:SetTextColor(Color(255, 255, 255, 50))
	self.hint:SetVisible(false)
	]]

	self.scene = self:Add("DModelPanel")
	self.scene:SetModel( defaultmodel )

	self.scene.LayoutEntity = DefaultLayout

	self.scene:SetFOV(60)
	self.scene:Dock(FILL)
	self.scene:SetAmbientLight( Color(23,23,23) )
	self.scene:SetDirectionalLight( BOX_TOP, Color( 255,255,255 ) )
	self.scene:SetDirectionalLight( BOX_FRONT, Color( 128,128,128 ) )
	self.scene:SetDirectionalLight( BOX_RIGHT, Color( 200,192,128 ) )
	self.scene:SetDirectionalLight( BOX_BACK, Color( 32,128,255 ) )
	self.scene:SetDirectionalLight( BOX_BOTTOM, Color( 48,64,32 ) )
	self.scene:SetDirectionalLight( BOX_LEFT, Color( 32,24,16 ) )
	self.scene:NoClipping(true)
	self.scene.spin = 0

	self.scene.Paint = function(s, w, h)
		--surface.SetMaterial(mat)
		--surface.SetDrawColor(color_white)
		--surface.SetDrawColor(color_white)
		--surface.DrawTexturedRect(0, 0, w, h)
		surface.SetDrawColor(Color(64, 64, 64, 100))
		surface.DrawRect(0, 0, w, h)
		DModelPanel.Paint(s, w, h)
	end

	function self.scene:DrawModel()

		local ret = self:PreDrawModel( self.Entity )
		if ( ret != false ) then
			render.BindLocalCubemap( "editor/cubemap" )
			self.Entity:DrawModel()
			self:PostDrawModel( self.Entity )
		end

	end

	self.scene:SetCursor("sizewe")

	function self.scene:DragMousePress()
		self.PressX = gui.MousePos()
		self.Pressed = true
	end

	function self.scene:DragMouseRelease()
		self.Pressed = false
	end

	function self.scene:Think()
		if self.Pressed and self.spin then
			local mx = gui.MousePos()
			self.spin = self.spin + ((self.PressX or mx) - mx) * 0.01
			self.PressX = gui.MousePos()
		end
	end

	local pnlpt = self:Add("EditablePanel")
	pnlpt:Dock(TOP)

	self.title = pnlpt:Add("DLabel")
	self.title:SetFont("DermaNotLarge")
	self.title:SetText("")
	self.title:SetContentAlignment(5)
	self.title:SetTall(0)
	self.title:Dock(TOP)
	self.title:DockMargin(0, 0, 0, 0)

	self.desc = pnlpt:Add("Panel")
	self.desc:SetTall(0)
	self.desc:Dock(TOP)
	self.desc:DockMargin(0, LargeMargin, 0, 0)

	self.carstat = pnlpt:Add("nxshop.carstat")
	self.carstat:SetTall(0)
	self.carstat:Dock(TOP)
	self.carstat:DockMargin(0, LargeMargin, 0, 0)

	pnlpt.Paint = function(s, w, h)
		surface.SetDrawColor(Color(64, 64, 64, 100))
		surface.DrawRect(0, 0, w, h)
	end

	pnlpt:DockPadding(MediumMargin, MediumMargin, MediumMargin, MediumMargin)
	pnlpt:DockMargin(0, 0, 0, MediumMargin)
	self.pnlpt = pnlpt
	self.pnlpt:SetVisible(false)


	self:Refresh()
end

function PANEL:OnMouseWheeled(dt)
	self.scene.dist = math.Clamp((self.scene.dist or 0) - dt * 5, 16, 200)
end

function PANEL:Think()
	if not self.item or not self.pnlpt:IsVisible() then return end

	local item = nxshop.Items[self.item.class]
	if not item or item == self.item then return end

	local spin = self.scene.spin
	nxshop.spawnedShop:SetItem(item)
	self.scene.spin = spin
end


function PANEL:SetItem(item)
	self.item = item

	self.title:SetText(item.title)
	self.title:SizeToContents()

	self.desc:SetVisible(true)
	self.desc:SetTall(0)
	--self.desc:SizeToContents()

	if item.category == "cars" and item.class ~= "helicopter" then
		self.carstat:SetVisible(true)
		self.carstat:Set(item.class:gsub("^car_", ""))
	else
		self.carstat:SetVisible(false)
	end

	self.pnlpt:SetVisible(true)
	self.pnlpt:InvalidateChildren(true)
	self.pnlpt:SizeToChildren(false, true)

	local _, _, _, oldPriceUntil = nxshop.priceHandler(item)

	local description = item.description

	if description and description:Left(1) == "#" then
		description = nxshop.l[description:sub(2)] or item.description
	end

	if not description or description == "" then
		self.desc:SetTall(0)
		self.desc:SetVisible(false)
		self.pnlpt:InvalidateChildren(true)
		self.pnlpt:SizeToChildren(false, true)
	else
		local obj = markup.Parse("<font=DermaNotDefault>" .. (oldPriceUntil and (nxshop.l.price_increase_desc):format(os.date("%d.%m.%Y", oldPriceUntil)) or "") .. (description or ""):gsub("\t", ""), self:GetWide() - MediumMargin * 2)
		self.desc:SetSize(obj:GetWidth(), obj:GetHeight())
		self.desc.Paint = function(s, w, h)
			obj:Draw(w/2, h/2, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 255)
		end

		self.pnlpt:InvalidateChildren(true)
		self.pnlpt:SizeToChildren(false, true)
	end

	--self.hint:SetVisible(false)

	if IsValid( hatEnt ) then
		if hatEnt.item.onremove then
			hatEnt.item.onremove( hatEnt )
		end
		SafeRemoveEntityDelayed( hatEnt, 0 )
	end
	if item.category == "hats" or item.presentHoldtype then
		--self.hint:SetVisible(true)
		if self.scene:GetModel() ~= getplayermodel() or self.scene.pollutedSequence then
			self.scene:SetModel(getplayermodel())
			self.scene:SetColor(color_white)
			self.scene.Entity.GetPlayerColor = function() return LocalPlayer():GetPlayerColor() end
			self.scene.pollutedSequence = nil
		end
		--self.scene.Entity:SetPos(Vector(-32, 0, -64))
		self.scene.Entity:SetEyeTarget(Vector(1024, 0, 0))
		local slots = {}
		if item.slot and item.model and not item.unequip and not item.presentHoldtype then slots[item.slot] = true end
		self.scene.previewSlots = slots

		self.scene.Entity.RenderOverride = nil
		if item.model and not item.presentHoldtype then
			hatEnt = ClientsideModel( item.model )
			hatEnt:SetNoDraw( true )
			hatEnt.item = item
			nxshop.applyHatProperties( hatEnt, item )
			self.scene.Entity.RenderOverride = function(ent)
				nxshop.attachHat(ent, hatEnt, item, true)
				render.SetColorModulation( 1, 1, 1 )
				ent:DrawModel()
				if not item.ondraw or (item.ondraw and not item.ondraw( hatEnt )) then
					if item.color then render.SetColorModulation( item.color.r/255, item.color.g/255, item.color.b/255 ) end
					hatEnt:DrawModel()
					if item.color then render.SetColorModulation( 1, 1, 1 ) end
				end
			end
		end

		if item.presentHoldtype then
			self.scene.spin = 0
			self.scene.Entity:SetSequence("idle_" .. item.presentHoldtype)
			self.scene.pollutedSequence = true
			self.scene.Entity.RenderOverride = nil
		end

		--self.scene.spin = 0
		self.scene.acc = 0
		self.scene.dist = item.viewport_dist
		self.scene.attname = item.viewport_attachment
		self.scene.LayoutEntity = SpinLayout
	else
		self.scene.spin = 2
		self.scene:SetModel(item.model or defaultmodel )
		if item.category == "cars" then
			for k, v in pairs(nxcars_stats[item.class:gsub("^car_", "")].bgs) do
				self.scene.Entity:SetBodygroup(k, v)
			end
		end
		self.scene:SetFOV(60)
		self.scene.LayoutEntity = item.category == "cars" and DefaultLayout2 or DefaultLayout
		if item.class == "helicopter" then nxshop.SetupHelicopterPreview(self.scene, true) end
	end
	self.scene:SetColor(color_white)
--	nxshop.applyHatProperties( hatEnt, item )

	self:InvalidateLayout(true)
end

function PANEL:SetPlayerActive()
	self.scene.previewSlots = nil
	--self.hint:SetVisible(true)
	self.pnlpt:SetVisible(false)
	self.title:SetText("")
	self.title:SetTall(0)
	self.desc:SetText("")
	self.desc:SetTall(0)
	if self.scene:GetModel() ~= getplayermodel() then
		self.scene.spin = 0
		self.scene:SetModel(getplayermodel())
		self.scene:SetColor(color_white)
		self.scene.Entity.GetPlayerColor = function() return LocalPlayer():GetPlayerColor() end
	end
	--self.scene.Entity:SetPos(Vector(-32, 0, -64))
	self.scene.Entity:SetEyeTarget(Vector(1024, 0, 0))
	self.scene.Entity:SetColor(color_white)
	self.scene.Entity.GetPlayerColor = function() return LocalPlayer():GetPlayerColor() end

	self.scene.spin = self.scene.spin or 0
	self.scene.acc = 0
	self.scene.LayoutEntity = SpinLayout
	self.scene:SetColor(color_white)

	self.scene.dist = 96
	self.scene.attname = "chest"

	self.scene.Entity.RenderOverride = function(ent)
		render.SetColorModulation(1, 1, 1)
		nxshop.drawHat(ent, LocalPlayer(), true, true)
		if DarkRP and DarkRP.ApplyWearBodygroups then DarkRP.ApplyWearBodygroups(ent, ent.CSHats) end
		ent:DrawModel()

		for k, v in pairs(ent.CSHats) do
			if v:GetRenderGroup() ~= RENDERGROUP_TRANSLUCENT then
				if v.RenderOverride then
					v:RenderOverride()
				else
					v:DrawModel()
				end
			end
		end

		for k, v in pairs(ent.CSHats) do
			if v:GetRenderGroup() == RENDERGROUP_TRANSLUCENT then
				if v.RenderOverride then
					v:RenderOverride()
				else
					v:DrawModel()
				end
			end
		end
	end

	self:InvalidateLayout(true)
end

local grad = Material("gui/gradient_down")

function PANEL:PaintOver(w, h)
	if not self.successAlpha or self.successAlpha <= 0 then return end

	surface.SetAlphaMultiplier(self.successAlpha)
	surface.SetDrawColor(Color(32, 255, 64))
	surface.SetMaterial(grad)
	surface.DrawTexturedRect(0, 0, w, h)

	if SysTime() >= self.successWait then
		self.successAlpha = self.successAlpha - FrameTime()
	end

	if self.successText then
		draw.BeautyText(self.successText, "DermaNotLarge", "DermaNotLarge", w/2, h/2, color_white, ALIGN_CENTER, ALIGN_CENTER)
	end

	surface.SetAlphaMultiplier(1)
end

function PANEL:Success(txt)
	self.successAlpha = 0.8
	self.successWait = SysTime() + 2
	self.successText = txt
end

function PANEL:Refresh()
end

derma.DefineControl("ShopActionMenu", "", PANEL, "EditablePanel")



local PANEL = {}

function PANEL:Init()

end

function PANEL:Set(class)
	self:Clear()

	local d = nxcars_stats[class]

	local t = self:Add("DLabel")
	t:Dock(TOP)
	t:SetFont("DermaNotDefault")
	t:SetText(Translate("shop.car_seats"):format(d.seats))
	t:SizeToContents()

	local lines = {
		self:AddStatLine("shop.car_maxspeed", d.maxspeed, nxcars_topstats.maxspeed),
		self:AddStatLine("shop.car_horsepower", d.horses, nxcars_topstats.horses),
		self:AddStatLine("shop.car_hardness", d.hardness, nxcars_topstats.hardness),
		self:AddStatLine("shop.car_fuel_cons", d.fuel, nxcars_topstats.fuel),
	}

	local maxt = 0
	for k, v in pairs(lines) do
		maxt = math.max(maxt, v.t:GetWide())
	end

	for k, v in pairs(lines) do
		v.t:SetWide(maxt)
	end

	--[[
	self:InvalidateChildren(true)
	self:InvalidateLayout(true)
	self:SizeToChildren(false, true)
	]]

	-- rubat when 22 Mar 2019 Panel.SizeToChildren() and Panel.ChildrenSize() no longer count panels marked for deletion

	local h = 0

	for k, v in pairs(self:GetChildren()) do
		if v:IsValid() then
			h = h + v:GetTall()
		end
	end

	self:SetTall(h)
end

function PANEL:AddStatLine(str, val, best)
	local l = self:Add("Panel")
	l:Dock(TOP)

	local t = l:Add("DLabel")
	l.t = t
	t:SetFont("DermaNotDefault")
	t:SetText(Translate(str):format(val))
	t:SizeToContents()
	t:Dock(LEFT)
	t:DockMargin(0, 0, MediumMargin, 0)

	l:SetTall(t:GetTall())

	local p = l:Add("DProgress")
	p:Dock(LEFT)
	p:DockMargin(0, SmallMargin, 0, SmallMargin)
	p:SetWide(yscale(100))
	p:SetFraction(val/best)

	return l
end

derma.DefineControl("nxshop.carstat", "", PANEL, "Panel")

