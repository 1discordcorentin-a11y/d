-- oink.industries
-- lua source: addons/addons_misc/lua/entities/cf_cigarette_machine/cl_init.lua
include('shared.lua')   
include("cf_config.lua")

local menu

local function EntityPrice(class)
	local index = Jobs.FindEntityIndex(class)
	local row = index and DarkRPEntities[index]
	if(!row) then return 0 end
	local price = row.price
	local discountPercent = hook.Run("DarkRP.PriceDiscount", LocalPlayer(), row, "entity")
	if(discountPercent) then
		price = math.Round(price - (price * discountPercent))
	end
	return price
end

local function AddButton(fr, y, think, click)
	local btn = vgui.Create("DButton", fr)
	btn:SetSize(fr:GetWide() - 20, 40)
	btn:SetPos(10, y)
	btn.Think = think
	btn.DoClick = click
	return btn
end

net.Receive("CigFactory.Menu", function()
	local ent = net.ReadEntity()
	if(!IsValid(ent)) then return end

	if(IsValid(menu)) then menu:Remove() end
	local fr = vgui.Create("dank_ui.frame")
	menu = fr
	fr:SetSize(300, 300)
	fr:Center()
	fr:SetTitle("AUTO-CIG 2000")

	local function SendAction(action)
		net.Start("CigFactory.Buy")
		net.WriteEntity(ent)
		net.WriteUInt(action, 3)
		net.SendToServer()
	end

	local function SupplyButton(y, name, action, class, amount, getAmount, getCap)
		AddButton(fr, y, function(btn)
			if(!IsValid(ent)) then fr:Close() return end
			if(getAmount(ent) >= getCap(ent)) then
				btn:SetText(name .. " - Full")
				btn:SetEnabled(false)
			else
				btn:SetText("Buy " .. name .. " (+" .. amount .. ") - " .. DarkRP.formatMoney(EntityPrice(class)))
				btn:SetEnabled(true)
			end
		end, function()
			SendAction(action)
		end)
	end

	local function UpgradeButton(y, name, action, class, getOwned)
		AddButton(fr, y, function(btn)
			if(!IsValid(ent)) then fr:Close() return end
			if(getOwned(ent)) then
				btn:SetText(name .. " - Installed")
				btn:SetEnabled(false)
			else
				btn:SetText("Buy " .. name .. " - " .. DarkRP.formatMoney(EntityPrice(class)))
				btn:SetEnabled(true)
			end
		end, function()
			SendAction(action)
		end)
	end

	SupplyButton(40, "Tobacco", 0, "cf_tobacco_pack", 750,
		function(e) return e.tobaccoAmount or 0 end,
		function(e) return cf.maxTobaccoStorage + (e.storageUpgrade and cf.storageUpgradeBoostTobacco or 0) end)
	SupplyButton(90, "Paper", 1, "cf_roll_paper", 150,
		function(e) return e.paperAmount or 0 end,
		function(e) return cf.maxPaperStorage + (e.storageUpgrade and cf.storageUpgradeBoostPaper or 0) end)
	UpgradeButton(140, "Storage Upgrade", 2, "cf_storage_upgrade", function(e) return e.storageUpgrade end)
	UpgradeButton(190, "Engine Upgrade", 3, "cf_engine_upgrade", function(e) return e.engineUpgrade end)

	AddButton(fr, 240, function(btn)
		if(!IsValid(ent)) then fr:Close() return end
		btn:SetText(ent.switchedOn and "Turn Production Off" or "Turn Production On")
	end, function()
		SendAction(4)
	end)
end)

local TobaccoTexture = Material("materials/icons/cf_tobacco.png", "smooth")
local PaperTexture = Material("materials/icons/cf_paper.png", "smooth")
local StorageUpgradeTexture = Material("materials/icons/cf_storage_upgrade.png", "smooth")
local EngineUpgradeTexture = Material("materials/icons/cf_engine_upgrade.png", "smooth")

function ENT:Draw()  
	self:DrawModel()
	
	local dist = self:GetPos():Distance( LocalPlayer():GetPos() )
	if(dist)>700 then return end
	
	self.tobaccoAmount = self.tobaccoAmount or 0
	self.paperAmount = self.paperAmount or 0
	self.machineHealth = self.machineHealth or 0
	
	local fixedAng = self:GetAngles()
	fixedAng:RotateAroundAxis( self:GetUp(), -90 ) 
	fixedAng:RotateAroundAxis( self:GetRight(), 56 ) 
	
	local fixedPos = self:GetPos() + self:GetUp()*23.7 + self:GetRight()*-27 + self:GetForward()*-15.2
	cam.Start3D2D(fixedPos, fixedAng, 0.1)
		draw.RoundedBox(1,0,0,234,150, Color(0,0,0,225)) 
		surface.SetDrawColor( Color(255,255,255,15) ) 
		surface.DrawOutlinedRect( 10, 10, 214, 131 ) 
		
		draw.RoundedBox(3,206,54,8,54, Color(255,255,255,15)) 
		
		draw.SimpleText( cf.MachineHealth, "cf_machine_small", 210, 106, Color( 255, 255, 255, 155 ), TEXT_ALIGN_CENTER) 
		draw.RoundedBox(3,207,107-52*(self.machineHealth/cf.maxMachineHealth),6,52*(self.machineHealth/cf.maxMachineHealth), Color(255,255,255,155)) 
		
		if(!self.switchedOn) then
			self.productionProgress = 0
			draw.SimpleText( cf.ProductionOffText, "cf_machine_main", 114, 100, Color( 255, 255, 255, 155 ), TEXT_ALIGN_CENTER) 
		else
			draw.SimpleText( cf.ProducingText, "cf_machine_main", 114, 100, Color( 255, 255, 255, 155 ), TEXT_ALIGN_CENTER) 
			self.productionProgress = self.productionProgress or 0
			self.productionProgress = Lerp(2*FrameTime(), self.productionProgress, self.productionTime)
			draw.RoundedBox(3,22,124,190,6, Color(255,255,255,25)) 
			draw.RoundedBox(3,22,124,(190/(math.ceil(cf.timeToProduce/(self.engineUpgrade and cf.engineUpgradeBoost or 1))-1))*self.productionProgress,6, Color(255,255,255,155)) 
		end
		
		surface.SetDrawColor( self.tobaccoAmount>=cf.tobaccoProductionCost and Color(255,255,255,35) or Color(255,0,0,35) ) 
		surface.SetMaterial( TobaccoTexture )
		surface.DrawTexturedRect( 40, 20, 64, 64 ) 
		surface.SetDrawColor( self.paperAmount>=cf.paperProductionCost and Color(255,255,255,35) or Color(255,0,0,35) ) 
		surface.SetMaterial( PaperTexture )
		surface.DrawTexturedRect( 120, 20, 64, 64 ) 
		
		if(self.tobaccoAmount>=cf.tobaccoProductionCost) then
			draw.SimpleText( self.tobaccoAmount.."/"..cf.maxTobaccoStorage + (self.storageUpgrade and cf.storageUpgradeBoostTobacco or 0), "cf_machine_small", 72, 52, Color( 255, 255, 255, 225 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText( cf.RefillNeededText, "cf_machine_small", 72, 52, Color( 255, 80, 80, 155 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)	
		end
		
		if(self.paperAmount>=cf.paperProductionCost) then
			draw.SimpleText( self.paperAmount.."/"..cf.maxPaperStorage + (self.storageUpgrade and cf.storageUpgradeBoostPaper or 0), "cf_machine_small", 152, 52, Color( 255, 255, 255, 225 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.SimpleText( cf.RefillNeededText, "cf_machine_small", 152, 52, Color( 255, 80, 80, 155 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)	
		end
		
		surface.SetDrawColor( self.storageUpgrade and Color(255,255,255,35) or Color(255,255,255,2) ) 
		surface.SetMaterial( StorageUpgradeTexture )
		surface.DrawTexturedRect( 202, 14, 16, 16 ) 

		surface.SetDrawColor( self.engineUpgrade and Color(255,255,255,35) or Color(255,255,255,2) ) 
		surface.SetMaterial( EngineUpgradeTexture )
		surface.DrawTexturedRect( 202, 34, 16, 16 ) 
		
	cam.End3D2D()
end  
