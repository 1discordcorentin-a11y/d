-- oink.industries
-- lua source: addons/rp_dev/lua/entities/ent_prilavok/cl_init.lua
include('shared.lua')

ENT.RenderGroup = RENDERGROUP_BOTH

-- [fastrp] Товары на полках витрины: модель + ценник.
surface.CreateFont('PrilavokPrice', {font = 'Tahoma', size = 34, weight = 800, extended = true})
surface.CreateFont('PrilavokCount', {font = 'Tahoma', size = 24, weight = 600, extended = true})

-- Полки models/props_c17/display_cooler01a.mdl в локальных координатах (сняты с вершин модели):
-- z — верх полки, y — центр по глубине, front — передний край со стороны стекла (+Y), h — высота до следующей полки.
local SHELVES = {
	{z = 36.2, y = -4.0, front = 4.2,  h = 12},
	{z = 23.2, y = -2.5, front = 8.5,  h = 11},
	{z = 10.2, y = -1.5, front = 12.5, h = 11},
}
local SLOTS, X0, X1 = 4, -44, 44
local SLOT_W = (X1 - X0) / SLOTS
local MAX_DEPTH = 14
local DRAW_DIST = 700 * 700
local TAG_SCALE = 0.06
local GLASS_Y, GLASS_X, GLASS_Z0, GLASS_Z1 = 15, 50, 9, 50 -- проём переднего стекла (локально)
local TAG_BG, TAG_PRICE, TAG_COUNT = Color(0, 0, 0, 210), Color(255, 255, 255), Color(170, 170, 170)

local function shelfItemModel(data)
	local base = ITEMS and ITEMS[data.Class]
	if not base then return end
	local item = table.Inherit(table.Copy(data), base)
	local ok, mdl = pcall(item.GetWorldModel, item)
	if not (ok and isstring(mdl) and mdl ~= '') then mdl = base.Model end
	if isstring(mdl) and file.Exists(mdl, 'GAME') then return mdl end
end

local function rotYaw(v, yaw)
	if yaw == 0 then return Vector(v.x, v.y, v.z) end
	return Vector(-v.y, v.x, v.z) -- поворот на 90°
end

function ENT:ShelfClear()
	for _, v in ipairs(self.ShelfItems or {}) do
		if IsValid(v.cs) then v.cs:Remove() end
	end
	self.ShelfItems, self.ShelfSrc = nil, nil
end

function ENT:ShelfBuild(list)
	self:ShelfClear()
	self.ShelfSrc = list
	local items = {}
	self.ShelfItems = items
	if not istable(list) then return end

	local keys = table.GetKeys(list)
	table.sort(keys, function(a, b) return (tonumber(a) or 0) < (tonumber(b) or 0) end)

	local idx = 0
	for _, k in ipairs(keys) do
		if idx >= SLOTS * #SHELVES then break end
		local data = list[k]
		local mdl = istable(data) and data.Class and shelfItemModel(data)
		local cs = mdl and ClientsideModel(mdl, RENDERGROUP_OPAQUE)
		if IsValid(cs) then
			cs:SetNoDraw(true)
			local shelf = SHELVES[math.floor(idx / SLOTS) + 1]
			local cx = X0 + SLOT_W * (idx % SLOTS + 0.5)

			local mins, maxs = cs:GetModelBounds()
			local size = maxs - mins
			local yaw = size.y > size.x and 90 or 0 -- длинной стороной вдоль полки
			if yaw ~= 0 then size = Vector(size.y, size.x, size.z) end
			local s = math.min((SLOT_W - 2) / math.max(size.x, 0.1), MAX_DEPTH / math.max(size.y, 0.1), shelf.h / math.max(size.z, 0.1), 1.5)
			local c = rotYaw((mins + maxs) * 0.5, yaw)

			local m = Matrix()
			m:Scale(Vector(s, s, s))
			cs:EnableMatrix('RenderMultiply', m)

			items[#items + 1] = {
				cs = cs,
				lpos = Vector(cx - c.x * s, shelf.y - c.y * s, shelf.z - mins.z * s),
				lang = Angle(0, yaw, 0),
				tag = Vector(cx, shelf.front + 0.5, shelf.z + 1.6),
				price = rp.FormatMoney and rp.FormatMoney(tonumber(data.Cost) or 0) or ('$' .. tostring(data.Cost)),
				count = tonumber(data.Count) or 1,
			}
			idx = idx + 1
		end
	end
end

function ENT:OnRemove()
	self:ShelfClear()
end

function ENT:ShelfDraw()
	local list = self:GetNetVar('Prilavok')
	if list ~= self.ShelfSrc or not self.ShelfItems then self:ShelfBuild(list) end
	local items = self.ShelfItems
	if not items[1] then return end

	for _, it in ipairs(items) do
		if IsValid(it.cs) then
			it.cs:SetPos(self:LocalToWorld(it.lpos))
			it.cs:SetAngles(self:LocalToWorldAngles(it.lang))
			it.cs:SetupBones()
			it.cs:DrawModel()
		end
	end
end

-- Ценники рисуются после стекла и без буфера глубины (иначе их режут полки витрины),
-- а сквозь стены не видны: перед каждым трасса от камеры, мешает что-то кроме самой витрины — пропуск.
function ENT:ShelfDrawTags()
	local items = self.ShelfItems
	if not (items and items[1]) then return end
	local eye = EyePos()
	local tr = {start = eye, filter = {self, LocalPlayer(), GetViewEntity()}, mask = MASK_VISIBLE}

	-- ценники неподвижны: смотрят в сторону стекла (+Y) с лёгким наклоном вверх
	local n = self:LocalToWorld(Vector(0, 1, 0.3)) - self:GetPos()
	n:Normalize()
	local tagAng = n:Angle()
	tagAng:RotateAroundAxis(tagAng:Up(), 90)
	tagAng:RotateAroundAxis(tagAng:Forward(), 90)

	-- без глубины ценник просвечивал бы сквозь стенки витрины: рисуем, только если луч
	-- камера→ценник входит в витрину через переднее стекло (плоскость y=GLASS_Y в пределах проёма)
	local le = self:WorldToLocal(eye)
	if le.y <= GLASS_Y then return end

	cam.IgnoreZ(true)
	for _, it in ipairs(items) do
		local t = (GLASS_Y - le.y) / (it.tag.y - le.y)
		local hx, hz = le.x + (it.tag.x - le.x) * t, le.z + (it.tag.z - le.z) * t
		if math.abs(hx) > GLASS_X or hz < GLASS_Z0 or hz > GLASS_Z1 then continue end
		local pos = self:LocalToWorld(it.tag)
		tr.endpos = pos
		if util.TraceLine(tr).Hit then continue end
		cam.Start3D2D(pos, tagAng, TAG_SCALE)
			surface.SetFont('PrilavokPrice')
			local pw, ph = surface.GetTextSize(it.price)
			local cnt = it.count > 1 and (' x' .. it.count) or nil
			local cw = 0
			if cnt then
				surface.SetFont('PrilavokCount')
				cw = surface.GetTextSize(cnt)
			end
			local w = pw + cw
			draw.RoundedBox(6, -w / 2 - 8, -ph / 2 - 4, w + 16, ph + 8, TAG_BG)
			draw.SimpleText(it.price, 'PrilavokPrice', -w / 2, 0, TAG_PRICE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			if cnt then
				draw.SimpleText(cnt, 'PrilavokCount', -w / 2 + pw, 0, TAG_COUNT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		cam.End3D2D()
	end
	cam.IgnoreZ(false)
end

function ENT:DrawTranslucent()
	self:DrawModel() -- стекло витрины, поверх товаров
	if self:GetPos():DistToSqr(EyePos()) < DRAW_DIST then
		self:ShelfDrawTags()
	end
end

function ENT:Draw()
	self:DrawModel()

	if self:GetPos():DistToSqr(EyePos()) < DRAW_DIST then
		self:ShelfDraw()
	end

	if self:GetPos():Distance(LocalPlayer():GetPos()) < 600 then
		local pos = self:GetPos() + Vector(0, 0, 1) * math.sin(CurTime() * 2) * 2
		local PlayersAngle = LocalPlayer():GetAngles()
		local ang = Angle( 0, PlayersAngle.y - 180, 0 )

		ang:RotateAroundAxis(ang:Right(), -90)
		ang:RotateAroundAxis(ang:Up(), 90)

		cam.Start3D2D(pos, ang, 0.2)
			draw.SimpleTextOutlined( "Прилавок", "Trebuchet24", 0, -370, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 255))
		cam.End3D2D()
	end
end
function UpdateInvList()
	if IsValid(DermaPanel.InvList) then DermaPanel.InvList:Remove() end 

	DermaPanel.InvList = ui.Create('ui_scrollpanel', function(self, p)
		self:SetWide( 236 )
		self:Dock(RIGHT)
		self:DockMargin(0,5,0,0)
	end, DermaPanel) 


	for k,v in pairs(rp.inv.Data) do

		if  ITEMS[v.Class].CanSellPrilavok then 
			local Item = DermaPanel.InvList:AddItem(ui.Create('INV_List', function(self)
				self:SetTall(50)
				self:SetItem(v)
				self.DisableClick = true
				self:SetText('')
				function self:OnMousePressed(mb)
					OpenCountMenu(k,v)

				end 
			end))	
		end 
	end    
end 

function UpdateShopPrilavok(ReadItemsTable)
	if IsValid(DermaPanel.ItemsList) then DermaPanel.ItemsList:Remove() end 
	local trace = LocalPlayer():GetEyeTrace().Entity
	DermaPanel.ItemsList = ui.Create('ui_scrollpanel', function(self, p)
		self:SetWide( 400 )
		self:Dock(LEFT)
		self:DockMargin(0,5,0,0)
	end, DermaPanel) 

	for k,item in pairs(ReadItemsTable or {}) do

		
		local item = table.Inherit(item,ITEMS[item.Class])

		item.Title = item:GetName( )
		item.SubTitle = "Цена: "..item.Cost
		--item. = item:GetDescription()
		item.Model = item:GetWorldModel( )
	
		local Item = DermaPanel.ItemsList:AddItem(ui.Create('INV_List', function(self)
			self:SetTall(50)
			self.DisableClick = true
			self:SetItem(item)
			self:SetText('')
			function self:OnMousePressed(mb)
				if (trace:GetNWEntity("PP_Owner") != LocalPlayer()) then
					if (tonumber(ReadItemsTable[k].Cost) <= LocalPlayer():GetMoney())  then 
						ui.BoolRequest("Покупка", 'Вы хотите купить "'..item.Title..'" за '..item.Cost, function(ans)
							if ans == true then
								net.Start( "BuyItemFromKiosk" )
								net.WriteInt(k,32)
								net.SendToServer()
								ReadItemsTable[k] = nil
								UpdateShopPrilavok(ReadItemsTable)
							end
						end)
					else
						LocalPlayer():ChatPrint("Недостаточно денег")
					end 
				else
					ui.BoolRequest("Снять", 'Вы хотите снять с продажи "'..item.Title..'"', function(ans)
						if ans == true then
							net.Start( "BuyItemFromKiosk" )
							net.WriteInt(k,32)
							net.SendToServer()
							ReadItemsTable[k] = nil
							UpdateShopPrilavok(ReadItemsTable)
						end
					end)
				end 
			end 
		end))	

	end 
end
net.Receive( "openPrilavok", function( len)
	if IsValid(DermaPanel) then return end 
	if not LocalPlayer():UniqueID() then return end 
	local trace = LocalPlayer():GetEyeTrace().Entity
	if not trace:GetNWString("PP_Owner_Uid") then return end 
	local ReadItemsTable = trace:GetNetVar('Prilavok') or {}
	local SizePanel
	if LocalPlayer():UniqueID() != trace:GetNWString("PP_Owner_Uid") then
		SizePanel = 400
	else
		SizePanel = 650
	end

	DermaPanel = vgui.Create( "ui_frame" )
	DermaPanel:SetSize( SizePanel, 400 )

	if IsValid(trace:GetNWString("PP_Owner")) then 
		DermaPanel:SetTitle( "Киоск: " .. trace:GetNWString("PP_Owner"):Name() ) 
	else
		DermaPanel:SetTitle( "" )
	end 
	DermaPanel:SetDraggable( false )
	DermaPanel:Center()
	DermaPanel:MakePopup()


	if LocalPlayer():UniqueID() == trace:GetNWString("PP_Owner_Uid") then
		UpdateInvList()
	end
	UpdateShopPrilavok(ReadItemsTable)


	


	
	DermaPanel.OnClose = function()
		if IsValid(LocalPlayer().MainInventory) then LocalPlayer().MainInventory:Remove() end
	end

	function OpenCountMenu(k,v)

		local DermaPanelPrice = vgui.Create( "DFrame" )
		DermaPanelPrice:SetSize( 200, 150 )
		DermaPanelPrice:SetTitle("Выставить")
		DermaPanelPrice:SetDraggable( false )
		DermaPanelPrice:Center()
		DermaPanelPrice:MakePopup()
	

		local dsc2 = vgui.Create( "DLabel", DermaPanelPrice )
		dsc2:SetPos(10, 35)
		dsc2:SetFont("Trebuchet18")
		dsc2:SetWide(200)
		dsc2:SetText("Цена:")
		
		local DermaTextPrice = vgui.Create( "DTextEntry", DermaPanelPrice )
		DermaTextPrice:SetPos( 65, 35 )
		DermaTextPrice:SetTall( 20 )
		DermaTextPrice:SetWide( 100 )
		DermaTextPrice:SetEnterAllowed( true )
		
	
		local DermaNumSlider = vgui.Create( "DNumSlider", DermaPanelPrice )
		DermaNumSlider:SetPos( 10, 75 )			
		DermaNumSlider:SetSize( 200, 20 )		
		DermaNumSlider:SetText( "Кол-во:" )	
		DermaNumSlider:SetMin( 1 )		
		DermaNumSlider:SetValue(1)		 
		DermaNumSlider:SetMax( v.Count )			
		DermaNumSlider:SetDecimals( 0 )			
		


		local SendButt = vgui.Create( "DButton", DermaPanelPrice)
		SendButt:SetText( "  Поставить\n на продажу" )
		SendButt:SetPos( 10, 110 )
		SendButt:SetSize( 180, 30 )
		SendButt.DoClick = function ()
			if  DermaTextPrice:GetValue() != "" and tonumber(DermaTextPrice:GetValue())  then
				if tonumber(DermaTextPrice:GetValue()) > 150000 or tonumber(DermaTextPrice:GetValue()) < 10 then
					ply:ChatPrint( "Минимальная стоимость 10, а максимальная 150 000!" )
				else	
					
					net.Start( "AddItemToKiosk" )
						net.WriteInt(k,15)
						net.WriteInt(tonumber(DermaTextPrice:GetValue()),32)
						net.WriteInt(tonumber(math.Round(DermaNumSlider:GetValue())),16)
					net.SendToServer()

					
					timer.Simple( 0.1, function()  
						UpdateInvList()
					end)
					DermaPanelPrice:Close()
					
				end
			end
		end
	end 
end)



net.Receive( "UpdateKioskList", function( len)
	print("Update")
	--item:GetName(), item:GetDescription(), item:GetWorldModel( )
	local trace = LocalPlayer():GetEyeTrace().Entity
	UpdateShopPrilavok(trace:GetNetVar('Prilavok'))
end) 

