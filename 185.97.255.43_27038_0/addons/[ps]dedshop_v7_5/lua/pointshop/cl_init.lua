-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/cl_init.lua
--[[
	pointshop/cl_init.lua
	first file included clientside.
]]--

include "sh_init.lua"
include "cl_player_extension.lua"

include "vgui/dpointshopmenu.lua"
include "vgui/dpointshopitem.lua"
include "vgui/dpointshoppreview.lua"
include "vgui/dpointshopcolorchooser.lua"
include "vgui/dpointshopgivepoints.lua"

PS.ShopMenu = nil
PS.ClientsideModels = {}

PS.HoverModel = nil
PS.HoverModelClientsideModel = nil

local invalidplayeritems = {}

-- menu stuff

function PS:ToggleMenu(openMarketDirectly)
	if not IsValid(PS.ShopMenu) then
		PS.ShopMenu = vgui.Create('DPointShopMenu')
		PS.ShopMenu:SetVisible(false)
	end

	if PS.ShopMenu:IsVisible() and not openMarketDirectly then
		PS.ShopMenu:SetKeyboardInputEnabled(false)
		PS.ShopMenu:SetMouseInputEnabled(false)
		PS.ShopMenu:Hide()
		gui.EnableScreenClicker(false)
	else
		PS.ShopMenu:Show()
		PS.ShopMenu:MakePopup()
		PS.ShopMenu:SetKeyboardInputEnabled(true)
		PS.ShopMenu:SetMouseInputEnabled(true)
		gui.EnableScreenClicker(true)
		if openMarketDirectly and PS.ShopMenu.OpenMarket then
			PS.ShopMenu:OpenMarket()
		end
	end
end

function PS:SetHoverItem(item_id)
	local ITEM = PS.Items[item_id]
	if not ITEM then return end -- Защита от вызова с пустым или удаленным предметом
	
	if ITEM.Model then
		-- ПРЕДОТВРАЩЕНИЕ УТЕЧКИ ПАМЯТИ: Строго удаляем предыдущую модель, если она существует
		if IsValid(self.HoverModelClientsideModel) then
			self.HoverModelClientsideModel:Remove()
		end

		self.HoverModel = item_id
	
		-- Создаем новую модель
		local mdl = ClientsideModel(ITEM.Model, RENDERGROUP_OPAQUE)
		
		-- ИСПРАВЛЕНИЕ: Проверяем успешность создания энтити перед вызовом SetNoDraw.
		-- ClientsideModel может вернуть NULL, если модель повреждена.
		if IsValid(mdl) then
			self.HoverModelClientsideModel = mdl
			self.HoverModelClientsideModel:SetNoDraw(true)
		else
			self.HoverModelClientsideModel = nil
		end
	end
end

function PS:RemoveHoverItem()
	self.HoverModel = nil
	
	-- ПРЕДОТВРАЩЕНИЕ УТЕЧКИ ПАМЯТИ: Физическое удаление модели из памяти игры
	if IsValid(self.HoverModelClientsideModel) then
		self.HoverModelClientsideModel:Remove()
	end
	
	self.HoverModelClientsideModel = nil
end

-- modification stuff

function PS:ShowColorChooser(item, modifications)
	local chooser = vgui.Create('DPointShopColorChooser')
	chooser:SetColor(modifications.color)
	
	chooser.OnChoose = function(color)
		modifications.color = color
		self:SendModifications(item.ID, modifications)
	end
end

function PS:SendModifications(item_id, modifications)
	net.Start('PS_ModifyItem')
		net.WriteString(item_id)
		net.WriteTable(modifications)
	net.SendToServer()
end

-- net hooks

net.Receive('PS_ToggleMenu', function(length)
	PS:ToggleMenu()
end)

net.Receive('PS_Items', function(length)
	local ply = net.ReadEntity()
	-- ЗАЩИТА: Сервер может отправить энтити до того, как клиент его инициализирует
	if not IsValid(ply) then return end 
	
	local items = net.ReadTable() or {}
	ply.PS_Items = PS:ValidateItems(items)
end)

net.Receive('PS_Points', function(length)
	local ply = net.ReadEntity()
	if not IsValid(ply) then return end
	
	local points = net.ReadInt(32) or 0
	ply.PS_Points = PS:ValidatePoints(points)
end)

net.Receive('PS_AddClientsideModel', function(length)
	local ply = net.ReadEntity()
	local item_id = net.ReadString()
	
	if not IsValid(ply) then
		if not invalidplayeritems[ply] then
			invalidplayeritems[ply] = {}
		end
		
		table.insert(invalidplayeritems[ply], item_id)
		return
	end
	
	ply:PS_AddClientsideModel(item_id)
end)

net.Receive('PS_RemoveClientsideModel', function(length)
	local ply = net.ReadEntity()
	local item_id = net.ReadString()
	
	if not IsValid(ply) or not ply:IsPlayer() then return end
	
	ply:PS_RemoveClientsideModel(item_id)
end)

net.Receive('PS_SendClientsideModels', function(length)
	local itms = net.ReadTable() or {}
	
	for ply, items in pairs(itms) do
		if not IsValid(ply) then -- skip if the player isn't valid yet and add them to the table to sort out later
			invalidplayeritems[ply] = items
			continue
		end
			
		for _, item_id in pairs(items) do
			if PS.Items[item_id] then
				ply:PS_AddClientsideModel(item_id)
			end
		end
	end
end)

net.Receive('PS_SendNotification', function(length)
	local str = net.ReadString()
	notification.AddLegacy(str, NOTIFY_GENERIC, 5)
end)

-- hooks

hook.Add('Think', 'PS_Think', function()
	for ply, items in pairs(invalidplayeritems) do
		if IsValid(ply) then
			for _, item_id in pairs(items) do
				if PS.Items[item_id] then
					ply:PS_AddClientsideModel(item_id)
				end
			end
			
			invalidplayeritems[ply] = nil
		end
	end
end)

local cvar_etp = nil
local cvar_stp = nil
local ZERO_VEC = Vector(0, 0, 0)
local ZERO_ANG = Angle(0, 0, 0)

hook.Add("PostPlayerDraw", "PS_PostPlayerDraw", function(ply)
	if not IsValid(ply) or not ply:Alive() then return end

	-- FIX: совместимость с PAC3
	if pac then
		if pac.IsEditorActive and pac.IsEditorActive() then return end
		if pac.Editor and IsValid(pac.Editor) then return end
	end

	if cvar_etp == nil then cvar_etp = GetConVar("thirdperson_etp") or false end
	if cvar_stp == nil then cvar_stp = GetConVar("simple_thirdperson_enabled") or false end

	local lp = LocalPlayer()
	if ply == lp then
		local inThirdPerson = ply:ShouldDrawLocalPlayer()
			or (cvar_etp and cvar_etp:GetBool())
			or (cvar_stp and cvar_stp:GetBool())
			or (GetViewEntity() ~= ply)
		if not inThirdPerson then
			return
		end
	end

	-- Гарантия отображения: если на игроке надет аксессуар, а клиентская модель ещё не создана - досоздаём (с защитой от битых моделей)!
	if istable(ply.PS_Items) then
		ply._psBadModels = ply._psBadModels or {}
		for eq_id, eq_data in pairs(ply.PS_Items) do
			if istable(eq_data) and eq_data.Equipped and not ply._psBadModels[eq_id] then
				local it = PS.Items[eq_id]
				if it and it.Model and (it.Attachment or it.Bone) then
					if not PS.ClientsideModels[ply] or not IsValid(PS.ClientsideModels[ply][eq_id]) then
						ply:PS_AddClientsideModel(eq_id)
						if not PS.ClientsideModels[ply] or not IsValid(PS.ClientsideModels[ply][eq_id]) then
							ply._psBadModels[eq_id] = true
						end
					end
				end
			end
		end
	end

	if not PS.ClientsideModels[ply] then return end

	for item_id, model in pairs(PS.ClientsideModels[ply]) do
		-- ИСПРАВЛЕНИЕ: Проверяем, существует ли вообще эта модель перед тем как с ней работать.
		-- Если движок её удалил - очищаем запись.
		if not IsValid(model) then
			PS.ClientsideModels[ply][item_id] = nil
			continue
		end

		if not PS.Items[item_id] then
			PS.ClientsideModels[ply][item_id] = nil
			continue
		end

		local ITEM = PS.Items[item_id]

		if not ITEM.Attachment and not ITEM.Bone then
			PS.ClientsideModels[ply][item_id] = nil
			continue
		end

		local pos, ang = ZERO_VEC, ZERO_ANG

		local gotTransform = false
		if ITEM.Attachment then
			local attach_id = ply:LookupAttachment(ITEM.Attachment)
			if attach_id and attach_id > 0 then
				local attach = ply:GetAttachment(attach_id)
				if attach then
					pos = attach.Pos
					ang = attach.Ang
					gotTransform = true
				end
			end
		end
		if not gotTransform and ITEM.Bone then
			local bone_id = ply:LookupBone(ITEM.Bone)
			if bone_id then
				pos, ang = ply:GetBonePosition(bone_id)
				gotTransform = true
			end
		end
		if not gotTransform then continue end

		-- Сбрасываем базовый масштаб/скин перед расчётом, чтобы не накапливались старые значения
		model:SetModelScale(ITEM.BaseScale or 1.0, 0)
		model:SetSkin(ITEM.Skin or 0)

		model, pos, ang = ITEM:ModifyClientsideModel(ply, model, pos, ang)
		if not IsValid(model) then continue end

		-- Гарантированно применяем пользовательскую посадку, масштаб, скин, цвет и скрытие модели (бонус усиления остаётся!)
		local mods = (PS.IronCore and PS.IronCore.GetActiveModifiers) and PS.IronCore.GetActiveModifiers(ply, item_id) or nil
		if mods and mods.hidden == true then
			continue
		end
		if mods then
			model, pos, ang = PS.IronCore.ApplyOffsetToModel(ITEM, ply, model, pos, ang, mods)
		end
		local col = (mods and istable(mods.color)) and mods.color or nil

		model:SetPos(pos)
		model:SetAngles(ang)
		model:SetRenderOrigin(pos)
		model:SetRenderAngles(ang)
		model:SetupBones()

		if col then
			render.SetColorModulation((col.r or 255) / 255, (col.g or 255) / 255, (col.b or 255) / 255)
			model:DrawModel()
			render.SetColorModulation(1, 1, 1)
		else
			model:DrawModel()
		end

		model:SetRenderOrigin()
		model:SetRenderAngles()
	end
end)

-- ============================================================================
-- IRONCLAD V7.0: ПЛАВАЮЩАЯ КНОПКА «РЫНОК [F3]» (ПЕРЕТАСКИВАЕТСЯ ЧЕРЕЗ C-МЕНЮ)
-- ============================================================================
PS.IronShowFloatBtn = (cookie.GetString("ironps_float_show", "1") ~= "0")

local C_FLT_BG   = Color(18, 22, 38, 232)
local C_FLT_HOV  = Color(48, 36, 14, 245)
local C_FLT_GOLD = Color(255, 198, 48, 255)
local C_FLT_TXT  = Color(242, 246, 255, 255)

local function CreateFloatingMarketButton()
	if IsValid(PS.FloatingBtn) then PS.FloatingBtn:Remove() end
	local btn = vgui.Create("DPanel")
	btn:SetSize(156, 44)
	local sx = tonumber(cookie.GetString("ironps_float_x", "")) or (ScrW() - 176)
	local sy = tonumber(cookie.GetString("ironps_float_y", "")) or math.floor(ScrH() * 0.42)
	btn:SetPos(math.Clamp(sx, 6, ScrW() - 162), math.Clamp(sy, 6, ScrH() - 50))
	btn:SetMouseInputEnabled(false)
	btn:SetKeyboardInputEnabled(false)
	btn:SetVisible(PS.IronShowFloatBtn)

	btn.Dragging = false
	btn.DragOffX, btn.DragOffY = 0, 0
	btn.MovedDist = 0

	btn.Paint = function(self, w, h)
		if not PS.IronShowFloatBtn then return end
		local hov = self:IsHovered()
		draw.RoundedBox(10, 0, 0, w, h, hov and C_FLT_HOV or C_FLT_BG)
		surface.SetDrawColor(C_FLT_GOLD)
		surface.DrawOutlinedRect(0, 0, w, h, 2)
		local cnt = (PS.IronCore and istable(PS.IronCore.Market)) and #PS.IronCore.Market or 0
		draw.SimpleText("РЫНОК [F3]", "PS_DefaultBold", w * 0.5, 15, C_FLT_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText("Лотов: " .. tostring(cnt) .. " | C-меню", "PS_ItemText", w * 0.5, 31, C_FLT_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	btn.OnMousePressed = function(self, code)
		if code == MOUSE_LEFT then
			self.Dragging = true
			self.MovedDist = 0
			local mx, my = gui.MousePos()
			local px, py = self:GetPos()
			self.DragOffX = mx - px
			self.DragOffY = my - py
			self:MouseCapture(true)
		end
	end

	btn.OnCursorMoved = function(self)
		if not self.Dragging then return end
		local mx, my = gui.MousePos()
		local nx = math.Clamp(mx - self.DragOffX, 6, ScrW() - self:GetWide() - 6)
		local ny = math.Clamp(my - self.DragOffY, 6, ScrH() - self:GetTall() - 6)
		local ox, oy = self:GetPos()
		self.MovedDist = self.MovedDist + math.abs(nx - ox) + math.abs(ny - oy)
		self:SetPos(nx, ny)
	end

	btn.OnMouseReleased = function(self, code)
		if code == MOUSE_LEFT and self.Dragging then
			self.Dragging = false
			self:MouseCapture(false)
			local px, py = self:GetPos()
			cookie.Set("ironps_float_x", tostring(math.floor(px)))
			cookie.Set("ironps_float_y", tostring(math.floor(py)))
			if self.MovedDist < 6 then
				PS:ToggleMenu(true)
			end
		end
	end

	PS.FloatingBtn = btn
end

function PS:SetShowFloatBtn(b)
	PS.IronShowFloatBtn = (b == true)
	cookie.Set("ironps_float_show", PS.IronShowFloatBtn and "1" or "0")
	if IsValid(PS.FloatingBtn) then
		PS.FloatingBtn:SetVisible(PS.IronShowFloatBtn)
	elseif PS.IronShowFloatBtn then
		CreateFloatingMarketButton()
	end
end

hook.Add("OnContextMenuOpen", "PSIron_FloatCtxOpen", function()
	if IsValid(PS.FloatingBtn) and PS.IronShowFloatBtn then
		PS.FloatingBtn:SetMouseInputEnabled(true)
		PS.FloatingBtn:SetCursor("sizeall")
		PS.FloatingBtn:MoveToFront()
	end
end)

hook.Add("OnContextMenuClose", "PSIron_FloatCtxClose", function()
	if IsValid(PS.FloatingBtn) then
		PS.FloatingBtn.Dragging = false
		PS.FloatingBtn:MouseCapture(false)
		PS.FloatingBtn:SetMouseInputEnabled(false)
		PS.FloatingBtn:SetCursor("arrow")
	end
end)

hook.Add("InitPostEntity", "PSIron_ClientReadySync", function()
	timer.Simple(1.5, function()
		CreateFloatingMarketButton()
		net.Start("PSIron_RequestFullSync")
		net.SendToServer()
	end)
	timer.Simple(5.0, function()
		net.Start("PSIron_RequestFullSync")
		net.SendToServer()
	end)
end)

