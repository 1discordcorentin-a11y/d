-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/cosmetics/hats/hats_cl.lua
local PANEL = {}



function PANEL:Init()

	self.AngleSlider = ui.Create('ui_slider', self)

	self.AngleSlider.OnChange = function(s, value)



		self.ModelPanel.Entity:SetAngles(Angle(0, (value - 0.5) * 360, 0))

	end

	self.AngleSlider.Paint = function(s, w, h)

	end



	self.ModelPanel = ui.Create('DModelPanel', self)

	self.ModelPanel:SetMouseInputEnabled(false)

	self.ModelPanel:SetFOV(20)

	self.ModelPanel:SetModel(LocalPlayer():GetModel())

	self.ModelPanel.Apparel = LocalPlayer():GetApparel()

	self.ModelPanel.DrawModel = function(self)

		self.Entity:DrawModel()



		self.Entity:SetEyeTarget(gui.ScreenToVector(gui.MousePos()))



		if self.Apparel then

			for k, v in pairs(self.Apparel) do

				rp.hats.Render(self.Entity, rp.hats.List[v])

			end

		end

	end

	self.ModelPanel.LayoutEntity = function(self)

		self:RunAnimation()

	end

	self.ModelPanel.Entity.GetPlayerColor = function()

		return LocalPlayer():GetPlayerColor()

	end



	local hz = 60



	if IsValid(self.ModelPanel.Entity) then

		local headBone = self.ModelPanel.Entity:LookupBone('ValveBiped.Bip01_Head1')

		if headBone then

			hz = self.ModelPanel.Entity:GetBonePosition(headBone).z

		end

	end

	if hz < 5 then

		hz = 40

	end

	hz = hz * 0.6



	self.ModelPanel:SetCamPos(Vector(175, 0, hz))

	self.ModelPanel:SetLookAt(Vector(0, 0, hz))



	self.Sequences = {

		'pose_standing_01',

		'pose_standing_02',

		'pose_standing_03',

		'pose_standing_04',

	}



	self:FindSequence()

end



function PANEL:PerformLayout()

	local w, h = self:GetSize()



	self.ModelPanel:SetSize(w, h - 25)

	self.ModelPanel:SetPos(0, 0)



	self.AngleSlider:SetWide(w - 40)

	self.AngleSlider:SetPos(0, h - self.AngleSlider:GetTall())

end



function PANEL:FindSequence()

	if IsValid(self.ModelPanel.Entity) then

		local seqno

		repeat

			seqno = self.ModelPanel.Entity:LookupSequence(self.Sequences[math.random(1, #self.Sequences)])

		until seqno

		self.ModelPanel.Entity:SetSequence(seqno)

	end

end



function PANEL:AddSequence(sequence)

	self.Sequences[#self.Sequences + 1] = sequence

end



function PANEL:SetApparel(inf)

	self.ModelPanel.Apparel = inf

end



function PANEL:SetOutfit(outfit)

	self.Outfit = outfit

	self.ModelPanel.Entity:SetOutfit(outfit)

end



function PANEL:SetFOV(fov)

	return self.ModelPanel:SetFOV(fov)

end



function PANEL:SetModel(model)

	return self.ModelPanel:SetModel(model)

end



function PANEL:Paint(w, h)

	surface.SetDrawColor(ui.col.Outline)



	surface.DrawLine(20, h - 10, w - 40, h - 10)



	draw.NoTexture()



	surface.DrawPoly({

		{x = 20, y = h - 10},

		{x = 40, y = h - 20},

		{x = 40, y = h}

	})



	surface.DrawPoly({

		{x = w - 40, y = h - 20},

		{x = w - 20, y = h - 10},

		{x = w - 40, y = h}

	})

end



vgui.Register('rp_playerpreview', PANEL, 'Panel')

rp.hats = rp.hats or {}
rp.hats.List = rp.hats.List or {}
rp.hats.stored = rp.hats.stored or {}

local vecneg = Vector(0, 0, -32000)
local boneIndices = setmetatable({}, {__mode = 'k'})
local heights = {}

local function findBone(ent, name)
	local model = ent:GetModel()
	local previous = boneIndices[ent]
	if not previous or previous.model ~= model then
		previous = {model = model, bones = {}}
		boneIndices[ent] = previous
	end
	local bone = previous.bones[name]
	if bone == nil then
		bone = ent:LookupBone(name)
		previous.bones[name] = bone
	end
	return bone
end

local function hatOffset(hat, cfg)
	if not cfg.usebounds then return cfg.infooffset end
	local model = hat:GetModel()
	if not model then return cfg.infooffset end
	local height = heights[model]
	if height then return height end
	local min, max = hat:GetModelBounds()
	height = max.z - min.z
	if height ~= 0 then heights[model] = height end
	return height
end
local fittedIcons = {}

local function setHatModel(icon, model, skin)
	icon:SetModel(model, skin)
	local key = model .. ':' .. (skin or 0)
	if fittedIcons[key] then return end
	local ent = ClientsideModel(model, RENDERGROUP_OTHER)
	if not IsValid(ent) then return end
	ent:SetNoDraw(true)
	ent:SetSkin(skin or 0)
	local mins, maxs = ent:GetRenderBounds()
	local sequence = ent:GetSequenceInfo(ent:GetSequence())
	if sequence and sequence.bbmin ~= sequence.bbmax then
		mins, maxs = sequence.bbmin, sequence.bbmax
	end
	local center = (mins + maxs) * 0.5
	local direction = Vector(1, 1, 0.5):GetNormalized()
	local angle = (-direction):Angle()
	local right, up = angle:Right(), angle:Up()
	local distance = 1
	local spread = math.tan(math.rad(20)) * 0.85
	for _, x in ipairs({mins.x, maxs.x}) do
		for _, y in ipairs({mins.y, maxs.y}) do
			for _, z in ipairs({mins.z, maxs.z}) do
				local offset = Vector(x, y, z) - center
				distance = math.max(distance, offset:Dot(direction) + math.max(math.abs(offset:Dot(right)), math.abs(offset:Dot(up))) / spread)
			end
		end
	end
	local pos = center + direction * distance
	icon:RebuildSpawnIconEx({ent = ent, cam_pos = pos, cam_ang = angle, cam_fov = 40})
	ent:Remove()
	fittedIcons[key] = true
end

function rp.hats.Render(ent, cfg, draft)
	cfg = cfg and rp.hats.List[cfg.UID]
	if cfg and cfg.ShouldRender then
		local boneName = cfg.bone or 'ValveBiped.Bip01_Head1'
		local bonenum = findBone(ent, boneName)

		rp.hats.stored[ent] = rp.hats.stored[ent] or {}

		local hat = rp.hats.stored[ent][cfg.type]
		if not IsValid(hat) then
			hat = ClientsideModel(cfg.model, RENDERGROUP_BOTH)
		end

		if IsValid(hat) then
			if hat:GetModel() ~= cfg.model then
				if hat.vgAccessoryShape then
					hat:DisableMatrix("RenderMultiply")
					hat.vgAccessoryShape, hat.vgBaseShape, hat.vgHairDepth = nil, nil, nil
				end
				hat:SetModel(cfg.model)
				hat.vgAccessoryMaterials = nil
				hat.HatsScale = nil
			end
			hat.UID = cfg.UID
			if not hat.HatsReady then
				hat:SetNoDraw(true)
				hat.HatsReady = true
			end
			rp.hats.stored[ent][cfg.type] = hat

			if bonenum then
				local matrix = ent:GetBoneMatrix(bonenum)
				if not matrix then return end
				local pos, ang = matrix:GetTranslation(), matrix:GetAngles()
				local a = vg and vg.accessories
				if a and a.getBodyAnchor and cfg.bone then pos, ang = a.getBodyAnchor(ent, boneName, matrix) end
				local item = draft
				if not item and a then
					local id = 'rp_hat_' .. cfg.UID
					item = a.legacy and a.legacy.get(id) or rp.hats.GetWardrobeItem(id)
				end
				local category = rp.hats.WardrobeCategory(cfg)
				local eyeFit = category == 'glasses' or (item and item.eyeFit) or (a and a.eyeFitModels and a.eyeFitModels[cfg.model])
				local scale = ent:GetModelScale()
				if a and a.getHatFit and category == 'hats' and boneName == a.categories.hats.targetBone then
					pos, scale = a.getHatFit(ent, pos, ang, scale)
				elseif eyeFit and a and a.fitEyeHeight and boneName == a.categories.glasses.targetBone then
					pos = a.fitEyeHeight(ent, pos, ang, category == 'glasses')
				end

				local offang = draft and draft.ang or cfg.offang
				ang:RotateAroundAxis(ang:Forward(), offang.p + 270)
				ang:RotateAroundAxis(ang:Right(), offang.y + 270)
				ang:RotateAroundAxis(ang:Up(), offang.r - 5)

				local offpos = draft and draft.pos or cfg.offpos
				pos = pos + (ang:Forward() * offpos.x + ang:Right() * offpos.y + ang:Up() * offpos.z) * scale

				local modelScale, depth = (draft and draft.scale or cfg.scale) * scale
				if a and a.fitMaskDepth then pos, depth = a.fitMaskDepth(ent, cfg, pos, ang, modelScale) end
				if hat.HatsScale ~= modelScale then
					hat:SetModelScale(modelScale, 0)
					hat.HatsScale = modelScale
				end

				hat:SetPos(pos)
				hat:SetAngles(ang)

				if a and a.applyAppearance then a.applyAppearance(hat, item or cfg, false, depth) else hat:SetSkin(draft and draft.skin or cfg.skin or 0) end

				hat:SetRenderOrigin(pos)
				hat:SetRenderAngles(ang)
				hat:SetupBones()
				local col = draft and draft.color or cfg.color
				if col and (col.r ~= 255 or col.g ~= 255 or col.b ~= 255) then
					local r, g, b = render.GetColorModulation()
					render.SetColorModulation(r * col.r / 255, g * col.g / 255, b * col.b / 255)
					hat:DrawModel()
					render.SetColorModulation(r, g, b)
				else
					hat:DrawModel()
				end

				if a and a.trackHeadTop then a.trackHeadTop(ent, hat, boneName) end
				hat:SetRenderOrigin()
				hat:SetRenderAngles()

			else
				hat:SetRenderOrigin(vecneg)
			end

			local offset = hatOffset(hat, cfg)

			if (not ent.InfoOffset) or (offset > ent.InfoOffset) then
				ent.InfoOffset = offset
			end
			return hat
		end
	end
end

hook('PostPlayerDraw', 'hats.PostPlayerDraw', function(pl)
	local apparel = pl:GetNetVar('ActiveApparel')
	pl.InfoOffset = nil

	if apparel then
		local lp = LocalPlayer()

		if (pl ~= lp) and (not pl.IsCurrentlyVisible) then return end

		if pl == lp and not lp.third_person_state then
			local weapon = lp:GetActiveWeapon()
			if IsValid(weapon) and weapon:GetClass() ~= 'gmod_camera' then return end
		end

		local a = vg and vg.accessories
		local slots = a and pl:GetNW2Bool('vg_acc_wearing') and a.getSlots(pl)
		for _, uid in pairs(apparel) do
			local hat = rp.hats.List[uid]
			local visible = hat ~= nil
			if visible and slots then
				for category in pairs(rp.hats.VGCategories(hat)) do
					if slots[category] then visible = false break end
				end
			end
			if visible then rp.hats.Render(pl, hat) end
		end
	end
end)

local nextCleanup = 0
hook('Think', 'hats.Think', function()
	local now = SysTime()
	if now < nextCleanup then return end
	nextCleanup = now + 0.2

	local lp = LocalPlayer()
	for ent, hats in pairs(rp.hats.stored) do
		local valid = IsValid(ent)
		local player = valid and ent:IsPlayer()
		local apparel = player and ent:GetNetVar('ActiveApparel')
		local hidden = player and (not ent:Alive() or (ent == lp and not lp.third_person_state)
			or (ent ~= lp and not ent.IsCurrentlyVisible))
		for slot, hat in pairs(hats) do
			if not IsValid(hat) then
				hats[slot] = nil
			elseif not valid or not rp.hats.List[hat.UID] or (player and (hidden or not apparel or apparel[slot] ~= hat.UID)) then
				hat:Remove()
				hats[slot] = nil
			end
		end
		if not next(hats) then rp.hats.stored[ent] = nil end
	end
end)

local PANEL = {}

function PANEL:Init()
	self.List = ui.Create('ui_listview', self)
	self.List:SetPadding(-1)
	self.List.Paint = function() end

	self.Types = {
		[1] = 'Шапки',
		[2] = 'Маски',
		[3] = 'Очки',
		[4] = 'Шарфы'
	}
	self.Previews = {}
	hook.Add('RPApparelVisibilityChanged', self, function(panel)
		if panel.Hat and not rp.hats.List[panel.Hat.UID] then panel:Reset() end
		if not panel.HatsAdded then return end
		for _, section in ipairs(panel.Types) do section.Container:Clear() end
		panel:AddHats()
	end)

	for i = 1, 4 do
		local name = self.Types[i]
		self.Types[i] = ui.Create('ui_collapsible_section')
		self.Types[i]:SetText(name)
		self.Types[i].OnCollapsing = function()
			self.List:InvalidateLayout()
		end
		self.List:AddItem(self.Types[i])

		self.Previews[i] = ui.Create('rp_modelicon', self)
		self.Previews[i]:SetToolTip('Слот #' .. i)
		self.Previews[i].DoClick = function(s)
			--self:SelectHat(s.Hat)
		end

		self.Previews[i].Paint = function(s, w, h)
			draw.RoundedBox(5, 0, 0, w, h, ui.col.Black)
			draw.RoundedBox(5, 0, 0, w, h, ui.col.Hover)
		end

		self.Previews[i].PaintOver = function(s, w, h)
			if (not s.ShouldDraw) then
				draw.RoundedBox(5, 0, 0, w, h, ui.col.Black)
				draw.SimpleText('Слот ' .. i, 'ui.18', w * 0.5, h * 0.5, ui.col.White, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end

	self.Name = ui.Create('ui_button', self)
	self.Name:SetDisabled(true)
	self.Name:SetText('Выберите предмет')

	self.Preview = ui.Create('rp_playerpreview', self)
	self.Preview:Hide()

	self.BuyCash = ui.Create('ui_button', self)
	self.BuyCash:Hide()
	self.BuyCash.Confirm = false
	self.BuyCash.DoClick = function(s)
		if (not s.Confirm) then
			s:SetText('Нажмите еще раз')
			s.Confirm = true
		else
			cmd.Run('buyapparel', self.Hat.UID)
		end
	end

	self.Equip = ui.Create('ui_button', self)
	self.Equip:Hide()
	self.Equip.DoClick = function()
		if LocalPlayer():GetApparel() and (LocalPlayer():GetApparel()[self.Hat.type] == self.Hat.UID) then
			self.Equip:SetText('Надеть')
			cmd.Run('removeapparel', self.Hat.UID)
		else
			self.Equip:SetText('Снять')
			cmd.Run('setapparel', self.Hat.UID)
		end
	end
end

function PANEL:Reset()
	self.Hat = nil
	self.Name:SetText('Выберите предмет')
	for _, preview in ipairs(self.Previews) do preview.ShouldDraw = false end
	self.Preview:SetApparel(LocalPlayer():GetApparel())
	self.BuyCash:Hide()
	self.Equip:Hide()
end

function PANEL:SelectHat(hat)
	hat = hat and rp.hats.List[hat.UID]
	if not hat then self:Reset() return end
	self.Hat = hat
	self.BuyCash.Confirm = false
	self.OwnedHat = LocalPlayer():HasApparel(hat.UID)
	self.EquippedHat = LocalPlayer():GetApparel()[hat.type]

	self.Name:SetText(hat.name)

	self.Preview:Show()

	local apparel = table.Copy(LocalPlayer():GetApparel())

	for k, v in pairs(apparel) do
		if hat.slots[k] then
			apparel[k] = nil
		end
	end

	apparel[hat.type] = hat.UID

	for k, v in ipairs(self.Previews) do
		v.ShouldDraw = false
	end

	for k, v in pairs(apparel) do
		local obj = rp.hats.List[v]
		if obj then
			for slot in pairs(obj.slots) do
				setHatModel(self.Previews[slot], obj.model, obj.skin)
				self.Previews[slot].ShouldDraw = true
			end
		end
	end

	self.Apparel = apparel
	self.Preview:SetApparel(apparel)

	local hasHat = LocalPlayer():HasApparel(hat.UID)

	if hasHat then
		self.Equip:Show()
		self.Equip:SetText((LocalPlayer():GetApparel() and (LocalPlayer():GetApparel()[hat.type] == hat.UID)) and 'Снять' or 'Надеть')
		self.BuyCash:Hide()
	else
		if (not LocalPlayer():CanAfford(hat.price)) then
			self.BuyCash:SetDisabled(true)

		else
			self.BuyCash:SetDisabled(false)
		end
		self.BuyCash:SetText(rp.FormatMoney(hat.price))
		self.BuyCash:Show()

		self.Equip:Hide()
	end
end

function PANEL:Think()
	if self.Hat and (self.OwnedHat ~= LocalPlayer():HasApparel(self.Hat.UID) or self.EquippedHat ~= LocalPlayer():GetApparel()[self.Hat.type]) then
		self:SelectHat(self.Hat)
	end
end

function PANEL:AddHats()
	local size = self.List:GetWide() * .125

	local sortedTypes = {
		[1] = {},
		[2] = {},
		[3] = {},
		[4] = {}
	}

	for k, v in pairs(rp.hats.Categories) do
		sortedTypes[1][v] = {}
		sortedTypes[2][v] = {}
		sortedTypes[3][v] = {}
		sortedTypes[4][v] = {}
	end

	for k, v in pairs(rp.hats.List) do
		local key = LocalPlayer():HasApparel(v.UID) and 1 or rp.hats.Categories[v.category]

		sortedTypes[v.type][key][v.UID] = v
	end

	for typeId, categories in ipairs(sortedTypes) do
		local i, y = 0, 0
		for categoryId, hats in ipairs(categories) do
			if table.IsEmpty(hats) then continue end

			for k, v in pairs(rp.hats.Categories) do
				if (v == categoryId) then
					self.Types[typeId]:AddItem(ui.Create('ui_button', function(s)
						s:SetPos(0, y)
						s:SetText(k)
						s:SetSize(self.List:GetWide(), 30)
						s:SetDisabled(true)
					end))
				end
			end
			y = y + 29

			for uid, hat in SortedPairsByMemberValue(hats, 'price', false) do
				if (i == 8) then
					i = 0
					y = y + size
				end

				self.Types[typeId]:AddItem(ui.Create('rp_modelicon', function(m)
					m:SetSize(size, size)
					m:SetPos(i * size, y)
					setHatModel(m, hat.model, hat.skin)
					m.DoClick = function()
						self:SelectHat(hat)
					end
					m.Paint = function(m, w, h)
						if self.Hat and (self.Hat.UID == hat.UID) then
							draw.Box(1, 1, w - 2, h - 2, ui.col.Hover)
							draw.OutlinedBox(1, 1, w - 2, h - 2, ui.col.Background, ui.col.White)
						elseif LocalPlayer():GetApparel() and (LocalPlayer():GetApparel()[hat.type] == hat.UID) then
							draw.OutlinedBox(1, 1, w - 2, h - 2, ui.col.Background, ui.col.Green)
						end
					end
					m:SetTooltip(hat.name .. '\n' .. rp.FormatMoney(hat.price))
				end))
				i = i + 1
			end
			i = 0
			y = (y + size) - 1
		end
		self.Types[typeId]:SetTall(y)
		self.Types[typeId]:Collapse(true, true)
	end
end

function PANEL:PerformLayout()
	local w, h = self:GetWide(), self:GetTall()

	self.List:SetPos(5, 5)
	self.List:SetSize(w * .65 - 7.5, h - 10)

	local leftX, leftW = (w * .65) + 2.5, (w * .35) - 7.5

	self.Name:SetPos(leftX, 5)
	self.Name:SetSize(leftW, 30)

	local prevX, prevY = leftX, 40
	for k, v in ipairs(self.Previews) do
		v:SetPos(prevX, prevY)
		v:SetSize(50, 50)

		prevY = prevY + 55
	end

	self.Preview:SetPos(leftX, 35)
	self.Preview:SetSize(leftW, h - 80)

	self.BuyCash:SetPos(leftX, h - 35)
	self.BuyCash:SetSize(leftW, 30)

	self.Equip:SetPos(leftX, h - 35)
	self.Equip:SetSize(leftW, 30)

	if (not self.HatsAdded) then
		self:AddHats()

		self.HatsAdded = true
	end
end

vgui.Register('rp_hatspanel', PANEL, 'Panel')


