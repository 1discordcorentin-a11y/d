-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_shop_1/cl_init.lua
include('shared.lua')
-- Обновить \gamemodes\darkrp\gamemode\core\ui\vgui\f4\shoplist_cl.lua
-- обновить \gamemodes\darkrp\entities\weapons\pocket\init.lua


function ENT:Draw()
	self:DrawModel()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(self, self:GetNWString("name")) end
end

 
net.Receive( "Businnes_Open_Buy_Menu", function( len)
		local ent = net.ReadEntity()
		local DermaPanel = vgui.Create( "ui_frame" )
		DermaPanel:SetSize( 300, 93 )
		DermaPanel:SetTitle( "Бизнес продается за "..ent:GetNWString("cost") ) 
		DermaPanel:SetDraggable( true )
		DermaPanel:Center()	
		DermaPanel:MakePopup()
		
		local SendButt = vgui.Create( "DButton", DermaPanel)
		SendButt:SetText( "Купить бизнес" )
		SendButt:SetPos( 90, 40 )
		SendButt:SetSize( 120, 40 )
		SendButt.DoClick = function()
			net.Start( "Businnes_Buy" )
				net.WriteEntity(ent)
			net.SendToServer()
			DermaPanel:Remove()
		end
end)
local DermaPanel
local ItemsList
local GlobalTable = {}
local CurrentCount
local list
local PlayerList
local DermaPanelAdmin
local BankValue


local function Business_GetTitle(v)
	local item = table.Inherit(v,ITEMS[v.Class])
	if v.count then 
		return item:GetName( ) .. ' X' .. v.count
	else
		return item:GetName( )
	end 
end 

local function Business_GetModel(v)
	local item = table.Inherit(v,ITEMS[v.Class])
	return item:GetWorldModel( )
end 

net.Receive( "Businnes_UpdateList", function( len)
	local ent = net.ReadEntity()
	local table = net.ReadTable()
	if !IsValid(ItemsList) then return end
	ItemsList:Reset()

	for k,v in pairs(table) do
		local item = pon.decode(v.item)
		local Title = rp.inv.Wl[item.Class]	
		ItemsList:AddItem(ui.Create('rp_shopbutton', function(self)
			self:SetTall(50)
			self:SetInfo(Business_GetModel(item), Business_GetTitle(item), v.cost, function()
				if LocalPlayer():GetMoney() <= v.cost then return end
				if IsValid(CurrentCount) then 
					local Cost = #ItemsList:GetCanvas():GetChildren() - 1
					CurrentCount:SetText("Кол-во: "..Cost.."/"..ent:GetNWInt("max"))
				end 
				self:Remove()
				
				net.Start( "Businnes_Buy_Item" )
					net.WriteEntity(ent)
					net.WriteUInt(v.id, 32)
				net.SendToServer()
			end)
		end))	
	end

end)
local function UpdateInvList()
	list:Reset()
	

end 
net.Receive( "Businnes_Open_Menu", function( len)
	local ent = net.ReadEntity()
	local table = net.ReadTable()
	GlobalTable = table
	local ply = LocalPlayer()
	DermaPanel = vgui.Create( "ui_frame" )
	DermaPanel:SetSize( 350, 500 )
	DermaPanel:SetTitle( "" ) 
	DermaPanel:SetDraggable( true )
	DermaPanel:Center()	
	DermaPanel:MakePopup()
	DermaPanel:AddTopButton(180,120,"Настройки",function()
		if IsValid(DermaPanelAdmin) then return end 
		net.Start( "Businnes_Open_Settings" )
			net.WriteEntity(ent)
		net.SendToServer()	
	end ) 

	
	
		
	ItemsList = ui.Create('ui_scrollpanel', function(self, p)
		self:SetPos(5,35)
		self:SetTall( 460 )
		self:SetWide( 340 )
	end, DermaPanel)

	for k,v in pairs(table) do
		local item = pon.decode(v.item)
		local Title = rp.inv.Wl[item.Class]	
		ItemsList:AddItem(ui.Create('rp_shopbutton', function(self)
			self:SetTall(50)
			self:SetInfo(Business_GetModel(item), Business_GetTitle(item), v.cost, function()
				if LocalPlayer():GetMoney() >= v.cost then 
					self:Remove()
					local Count = #ItemsList:GetCanvas():GetChildren() - 1
					if IsValid(CurrentCount) then 
						CurrentCount:SetText("Кол-во: "..Count.."/"..ent:GetNWInt("max"))
					end 
					if BankValue and BankValue.value then 
						BankValue:SetText("Банк: "..BankValue.value + v.cost )
					end 
					net.Start( "Businnes_Buy_Item" )
						net.WriteEntity(ent)
						net.WriteUInt(v.id, 32)
					net.SendToServer()
				end 
			end)
		end))	
	end
	
end)
local function SetSubOwner(sendpane2,uid,ent)

	local text = ""
	local SubOwnerUi = vgui.Create( "DButton", sendpane2)
	steamworks.RequestPlayerInfo( uid, function( steamName )
		text = steamName
	end )
	SubOwnerUi:SetText( text )
	SubOwnerUi:SetPos( 44, 160  )
	SubOwnerUi:SetSize( 186, 30 )
	
	SubOwnerUi.Paint = function(btn, w, h)
		if SubOwnerUi.Hovered then 
			SubOwnerUi:SetText( "Убрать совладельца" )
		else
			SubOwnerUi:SetText( text )
		end 
		SubOwnerUi:SetFont('ui.20')
		SubOwnerUi:SetTextColor(color_white)
		draw.OutlinedBox(0, 0, w, h, color_flat_black, color_outline)
	end

	local Avatar = vgui.Create( "AvatarImage", sendpane2 )
	Avatar:SetSize( 28, 28 )
	Avatar:SetPos( 11, 161 )
	Avatar:SetSteamID( uid ,32)

	SubOwnerUi.DoClick = function()
		net.Start( "Businnes_Remove_Subowner" )
		net.WriteEntity(ent)
		net.SendToServer()
		SubOwnerUi:Remove()
		Avatar:Remove()
	end
end 

net.Receive( "Businnes_Open_Settings_Menu", function( len)
	local Table = net.ReadTable()
	local ent = net.ReadEntity()
	
	DermaPanelAdmin = vgui.Create( "ui_frame" )
	DermaPanelAdmin:SetSize( 250, 500 )
	DermaPanelAdmin:SetTitle( "" ) 
	DermaPanelAdmin:SetDraggable( true )	
	DermaPanelAdmin:MakePopup()	

	local sendpane2 = vgui.Create( "DPanel", DermaPanelAdmin )
	sendpane2:Dock( BOTTOM )
	sendpane2:SetSize( 50, 200 )

	CurrentCount = vgui.Create( "DLabel", sendpane2 )
	CurrentCount:SetPos(10, 3)
	CurrentCount:SetWide(200)
	CurrentCount:SetText("Кол-во: "..#GlobalTable.."/"..ent:GetNWInt("max"))

	BankValue = vgui.Create( "DLabel", sendpane2 )
	BankValue:SetPos(10, 18)
	BankValue:SetWide(200)
	BankValue:SetText("Банк: "..Table.Money)
	BankValue.value = Table.Money

	local dsc4 = vgui.Create( "DLabel", sendpane2 )
	dsc4:SetPos(10, 33)
	dsc4:SetWide(200)
	dsc4:SetText("Продаж: "..Table.sellcounts)
	
	local dsc5 = vgui.Create( "DLabel", sendpane2 )
	dsc5:SetPos(10, 48)
	dsc5:SetWide(200)
	dsc5:SetText("Последняя продажа:")
	
	local dsc6 = vgui.Create( "DLabel", sendpane2 )
	dsc6:SetPos(10, 63)
	dsc6:SetWide(200)
	dsc6:SetText(os.date( "%X - %d/%m/%Y" , Table.lastbuy ))

	list = ui.Create('ui_scrollpanel', function(self, p)
		self:SetPos(5,35)
		self:SetTall( 255 )
		self:SetWide( 240 )
	end, DermaPanelAdmin)
	local function Business_Cback(v)
		
		list:AddItem(ui.Create('rp_shopbutton', function(self)
			self:SetTall(50)
			self:SetInfo(v.Model, v.Title, "", function()
				if #ItemsList:GetCanvas():GetChildren() >= ent:GetNWInt("max") then return end 
				for n,b in pairs(ItemsList:GetCanvas():GetChildren()) do
					if b.temp then 
						Business_Cback(v)	
						b:Remove()
					end 
				end 
	
				
				local TempPanel = vgui.Create("rp_shopbutton", ItemsList)	
				TempPanel:SetTall(50)
				TempPanel.temp = true
				TempPanel.model = v.Model
				TempPanel:SetInfo(v.Model, v.Title, "", function()
						
				end)
				local ButSave
				if TempPanel.temp then 
					
					local price = ui.Create('DTextEntry', function(self, p)
						self:SetPos(205, 12)
						self:SetSize(100, 25)
						self:SetFont('ui.22')
					end, TempPanel)
					
					ButSave = ui.Create('DButton', function(self, p)
						self:SetText('✓')
						self:SetPos(305, 12)
						self:SetSize(25, 25)
						self.DoClick = function(s)
							local Count = #ItemsList:GetCanvas():GetChildren() 
							
							if tonumber(price:GetValue()) and tonumber(price:GetValue()) <= gmrp.npcbusinessconf.maxprice then 
								
								CurrentCount:SetText("Кол-во: "..Count.."/"..ent:GetNWInt("max"))
								
								net.Start( "Businnes_Add_Item" )
								net.WriteEntity(ent)
								net.WriteUInt(v.ID, 32)
								net.WriteUInt( math.ceil(price:GetValue()),32)
								net.SendToServer()
								TempPanel.temp = false
								price:Remove()
								ButSave:Remove()
							end 
						end
					end, TempPanel)
					
				end 
				ItemsList:AddItem(TempPanel)
				local x, y = TempPanel:GetPos()
				ItemsList:ScrollTo(y)	
				self:Remove()
				end)
			end))	
	end 

	for k,v in pairs(rp.inv.Data) do
		Business_Cback(v)
	end
		
	
	
	local SendButt = vgui.Create( "DButton", sendpane2)
	SendButt:SetText( "Снять все деньги" )
	SendButt:SetPos( 10, 90 )
	SendButt:SetSize( 220, 30 )
	SendButt.DoClick = function()
		net.Start( "Businnes_GetMoney" )
			net.WriteEntity(ent)
		net.SendToServer()
		BankValue:SetText("Банк: 0")
		BankValue.value = 0

	end
	
	
	local SendButt2 = vgui.Create( "DButton", sendpane2)
	SendButt2:SetText( "Добавить совладельца" )
	SendButt2:SetPos( 10, 125 )
	SendButt2:SetSize( 220, 30 )
	SendButt2.DoClick = function()

		if IsValid(PlayerList) then return end 
		PlayerList = vgui.Create( "ui_frame" )
		PlayerList:SetSize( 250, 500 )
		PlayerList:SetTitle( "Выберите совладельца" ) 
		PlayerList:SetDraggable( true )	
		PlayerList:MakePopup()	
		
		local getolayer = vgui.Create( "ui_playerrequest", PlayerList )
		getolayer:SetPos( 5, 35 )
		getolayer:SetTall( 460 )
		getolayer:SetWide( 240 )
		getolayer.OnSelection = function(self, row, ply)
			PlayerList:Remove()
			SetSubOwner(sendpane2,ply:SteamID64(),ent)
			net.Start( "Businnes_Add_Subowner" )
			net.WriteString(ply:SteamID64())
			net.WriteEntity(ent)
			net.SendToServer()
		end

		function PlayerList:Think()
			if IsValid(DermaPanel) then
				local x2, y2 = DermaPanel:GetPos()
				PlayerList:SetPos( x2 - PlayerList:GetWide() - 10   ,y2    )
			end
			if !IsValid(DermaPanel) then 
				PlayerList:Close()
			end
		end
	end

	if ent:GetNWString("subowner") != "0" then 
		SetSubOwner(sendpane2,ent:GetNWString("subowner"),ent)
	end 
	function DermaPanelAdmin:Think()
		if IsValid(DermaPanel) then
			local x2, y2 = DermaPanel:GetPos()
			DermaPanelAdmin:SetPos( DermaPanel:GetPos() + ( DermaPanel:GetWide() +10   ),y2    )
		end
		if !IsValid(DermaPanel) then 
			DermaPanelAdmin:Close() 
		end
	end
end)


