-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/f42/shoplist_cl.lua
-- [fastrp] Иконки медиа (FastMedia) в F4. Сами модели — PHX-заготовки; в мире
-- корпус перекрашен, а экран, решётки и шкалу дорисовывает код аддона. Здесь
-- тот же Draw энтити рисуется в render target с клиент-моделью под видом
-- нужного класса. В DModelPanel нельзя: 3D2D во вьюпорте панели съезжает.
local mediaIcons = {}
local MEDIA_ICON = 128

local function sentMember(class, key)
	local seen = 0
	while class and class ~= 'base_anim' and class ~= 'base_entity' and seen < 8 do
		local stored = scripted_ents.GetStored(class)
		if not stored then return end
		if stored.t[key] ~= nil then return stored.t[key] end
		class, seen = stored.t.Base, seen + 1
	end
end

local function mediaKind(class)
	if not MEDIA or not class then return end
	if class == 'ent_boombox' then return 'radio', MEDIA.Model end
	if MEDIA.Screens and MEDIA.Screens[class] then return 'screen', MEDIA.Screens[class].model end
	if MEDIA.Speakers and MEDIA.Speakers[class] then return 'speaker', MEDIA.Speakers[class].model end
end

local function mediaIcon(class)
	local ic = mediaIcons[class]
	if ic then
		if ic.broken then return end
		if IsValid(ic.cm) then return ic end
	end
	local kind, model = mediaKind(class)
	if not kind then return end
	local draw, drawT = sentMember(class, 'Draw'), sentMember(class, 'DrawTranslucent')
	if not draw and not drawT then return end

	local cm = ClientsideModel(model, RENDERGROUP_OPAQUE)
	if not IsValid(cm) then return end
	cm:SetNoDraw(true)
	cm:SetMaterial(MEDIA.BodyMaterial)

	-- Прокси: GetClass нужного класса, корпус в цвет MEDIA.BodyColor,
	-- остальные методы — клиент-модели.
	local col, wrap = MEDIA.BodyColor, {}
	local proxy = {
		GetClass = function() return class end,
		DrawModel = function()
			render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
			cm:DrawModel()
			render.SetColorModulation(1, 1, 1)
		end,
	}
	proxy.Draw = function() if draw then draw(proxy) else proxy.DrawModel() end end
	setmetatable(proxy, {__index = function(_, k)
		if wrap[k] then return wrap[k] end
		local v = cm[k]
		if type(v) ~= 'function' then return v end
		wrap[k] = function(_, ...) return v(cm, ...) end
		return wrap[k]
	end})

	local rt = GetRenderTargetEx('fastrp_shopicon_' .. class, MEDIA_ICON, MEDIA_ICON, RT_SIZE_LITERAL,
		MATERIAL_RT_DEPTH_SEPARATE, bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
	local mat = CreateMaterial('fastrp_shopicon_' .. class, 'UnlitGeneric', {
		['$basetexture'] = rt:GetName(), ['$translucent'] = 1, ['$vertexalpha'] = 1,
	})

	-- Как стоит в мире: динамик вертикально (верх лица = -Right), экран лицом вбок
	local base = kind == 'speaker' and Angle(0, 0, 90) or kind == 'screen' and Angle(90, 0, 0) or Angle()
	local mins, maxs = cm:OBBMins(), cm:OBBMaxs()
	local size = mins:Distance(maxs)
	local camPos = Vector(1, 0.42, 0.22):GetNormalized() * size / 2 / math.tan(math.rad(25))

	ic = {cm = cm, proxy = proxy, drawT = drawT, rt = rt, mat = mat, base = base,
		obbCenter = (mins + maxs) / 2, camPos = camPos, camAng = (-camPos):Angle(), yaw = 0, wantAt = 0}
	mediaIcons[class] = ic
	return ic
end

local function renderMediaIcon(ic)
	local cm = ic.cm
	local ang = Angle(ic.base)
	ang:RotateAroundAxis(Vector(0, 0, 1), ic.yaw)
	cm:SetAngles(ang)
	cm:SetPos(Vector())
	cm:SetPos(-cm:LocalToWorld(ic.obbCenter)) -- центр корпуса в нуле при любом повороте
	cm:SetupBones()

	render.PushRenderTarget(ic.rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.SetWriteDepthToDestAlpha(false) -- иначе в альфу пишется глубина: корпус полупрозрачный
	render.Clear(0, 0, 0, 0, true, true)
	local clip = DisableClipping(true) -- 3D2D с отрицательными координатами иначе срезается
	cam.Start3D(ic.camPos, ic.camAng, 50, 0, 0, MEDIA_ICON, MEDIA_ICON)
		render.SuppressEngineLighting(true)
		render.ResetModelLighting(0.5, 0.5, 0.5)
		render.SetModelLighting(BOX_TOP, 1, 1, 1)
		render.SetModelLighting(BOX_FRONT, 1, 1, 1)
		-- Код медиа смотрит на EyePos/ViewPos — подставляем камеру иконки
		local eye, view, camPos = EyePos, MEDIA.ViewPos, ic.camPos
		EyePos = function() return camPos end
		MEDIA.ViewPos = EyePos
		local ok, err = pcall(function()
			ic.proxy:Draw()
			if ic.drawT then ic.drawT(ic.proxy) end
		end)
		EyePos, MEDIA.ViewPos = eye, view
		render.SuppressEngineLighting(false)
	cam.End3D()
	DisableClipping(clip)
	render.SetWriteDepthToDestAlpha(true)
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
	render.SetColorModulation(1, 1, 1)
	surface.SetAlphaMultiplier(1)
	render.DepthRange(0, 1)

	if not ok then
		ic.broken = true
		ErrorNoHalt('[F4] иконка медиа ' .. tostring(ic.proxy:GetClass()) .. ': ' .. tostring(err) .. '\n')
	end
end

-- Рендер вне vgui (в Paint панели действует её 2D-смещение); только пока иконку видно
hook.Add('DrawOverlay', 'rp.shop.MediaIcons', function()
	local now = RealTime()
	for _, ic in pairs(mediaIcons) do
		if not ic.broken and now - ic.wantAt < 0.25 and IsValid(ic.cm) then
			renderMediaIcon(ic)
		end
	end
end)

local PANEL = {}

function PANEL:Init()
	self:SetText('')

	
	self.Icon = vgui.Create('DModelPanel', self)
end

function PANEL:PerformLayout()
	self.Icon:SetPos(0,0)
	self.Icon:SetSize(50,50)
end

function PANEL:PaintOver(w, h)
	draw.SimpleTextOutlined(self.Title, 'ui.22', 60, h * .5, rp.col.White, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, rp.col.Black)
	draw.SimpleTextOutlined(self.Price, 'ui.22', w - 10, h * .5, rp.col.White, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER, 1, rp.col.Black)
end

function PANEL:SetInfo(model, title, price, doclick, class)

  	self.Icon:SetModel(model)
		 

	local PrevMins, PrevMaxs = self.Icon.Entity:GetRenderBounds()
	self.Icon:SetCamPos(PrevMins:Distance(PrevMaxs) * Vector(0.5, 0.5, 0.1))
	self.Icon:SetLookAt((PrevMaxs + PrevMins) / 2)
	
	function self.Icon:LayoutEntity(ent)
		if self:GetParent().Hovered then
			ent:SetAngles(Angle(0, ent:GetAngles().y + 0.3, 0))
		end
			
	end

	-- [fastrp] медиа: картинка из render target вместо голой модели
	if mediaIcon(class) then
		local modelPaint = vgui.GetControlTable('DModelPanel').Paint
		function self.Icon:Paint(w, h)
			local ic = mediaIcon(class)
			if not ic then return modelPaint(self, w, h) end
			ic.wantAt = RealTime()
			if self:GetParent().Hovered then ic.yaw = (ic.yaw + FrameTime() * 18) % 360 end
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(ic.mat)
			surface.DrawTexturedRect(0, 0, w, h)
		end
	end
	
	function self.Icon:DoClick()
		self:GetParent():DoClick()
	end
	
	function self.Icon:OnCursorEntered()
		self:GetParent():OnCursorEntered()
	end
	
	function self.Icon:OnCursorExited()
		self:GetParent():OnCursorExited()
	end






	self.Title = title
	 
	self.Price = ""
	if price != "" then
		self.Price = rp.FormatMoney(price)
	end 
	self.DoClick = doclick
	self.Icon.DoClick = doclick
end

vgui.Register('rp_shopbutton', PANEL, 'DButton')


PANEL = {}

function PANEL:PerformLayout()
	local c = 0
	local even = false
	for k, v in ipairs(self:GetChildren()) do
		v:SetPos(even and (self:GetWide() * .5) or 0, c * 49)
		v:SetSize(self:GetWide() * .5 + 1, 50)
		if even then
			c = c + 1
		end
		
		even = (not even)
	end
end

function PANEL:AddItem(model, title, price, doclick, class)
	local btn = ui.Create('rp_shopbutton', self)
	btn:SetInfo(model, title, price, doclick, class)
	self:SetTall(math.ceil(#self:GetChildren() * .5) * 49 + 1)
end

vgui.Register('rp_shopcatagory', PANEL, 'Panel')


PANEL = {}

function PANEL:Init()
	local cat

	self.Cats = {}

	self.List = ui.Create('ui_listview', self)
	self.List.Paint = function() end

	self.List:AddSpacer('Патроны'):SetTall(30)
	cat = ui.Create('rp_shopcatagory')
	for k, v in ipairs(rp.ammoTypes) do
		cat:AddItem(v.model, v.name, v.price, function()
			cmd.Run('buyammo', v.ammoType)
		end)
	end
	self.List:AddItem(cat)

	

	for k, v in ipairs(rp.shipments) do
		if (v.allowed[LocalPlayer():Team()] == true) then
			if (not self.Cats['Коробки']) then
				self.List:AddSpacer('Коробки'):SetTall(30)
				self.Cats['Коробки'] = true
				cat = ui.Create('rp_shopcatagory')
			end
			cat:AddItem(v.model, v.name, v.price, function()
				cmd.Run('buyshipment', v.name)
			end)
		end
	end
	self.List:AddItem(cat)

	local enities = {}

	for k, v in ipairs(rp.entities) do
		if (v.allowed[LocalPlayer():Team()] == true) and ((not v.customCheck) or v.customCheck(LocalPlayer())) then
			enities[v.catagory] = enities[v.catagory] or {}
			table.insert(enities[v.catagory], v)
		end
	end

	for name, items in pairs(enities) do
		if (not self.Cats[name]) then
			self.List:AddSpacer(name):SetTall(30)
			self.Cats[name] = true
			cat = ui.Create('rp_shopcatagory')
		end
			
		for k, v in ipairs(items) do
			cat:AddItem(v.model, v.name, v.pricesep or v.price, function()
				cmd.Run(v.cmd:sub(2))
			end, v.ent)
		end

		self.List:AddItem(cat)
	end

	self.List:AddItem(cat)
end

function PANEL:PerformLayout()
	self.List:SetPos(5,5)
	self.List:SetSize(self:GetWide() - 10, self:GetTall() - 10)
end

vgui.Register('rp_shoplist', PANEL, 'Panel')
