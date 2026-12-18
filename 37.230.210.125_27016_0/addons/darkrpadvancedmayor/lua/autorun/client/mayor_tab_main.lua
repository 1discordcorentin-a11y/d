-- oink.industries
-- lua source: addons/darkrpadvancedmayor/lua/autorun/client/mayor_tab_main.lua

local PANEL = {}

function PANEL:Init()
	
	self.MAYOR_EconomyRating = vgui.Create("DLabel", self)
	self.MAYOR_EconomyRating:SetColor( Color( 255, 255, 255, 255) )
	self.MAYOR_EconomyRating:SetFont("MAYOR_Trebuchet20")
	self.MAYOR_EconomyRating:SetPos( 30, 35 )
	self.MAYOR_EconomyRating:SetText("Рейтинг мэра: ".. nw.GetGlobal("MAYOR_EcoPoints") .." / 100")
	self.MAYOR_EconomyRating:SizeToContents()

	self.MAYOR_EconomyBudget = vgui.Create("DLabel", self)
	self.MAYOR_EconomyBudget:SetColor( Color( 255, 255, 255, 255) )
	self.MAYOR_EconomyBudget:SetFont("MAYOR_Trebuchet20")
	self.MAYOR_EconomyBudget:SetText("Баланс: ".. DarkRP.formatMoney( nw.GetGlobal( "MAYOR_Money" )))
	self.MAYOR_EconomyBudget:SetPos(30, 55)
	self.MAYOR_EconomyBudget:SizeToContents()

	self.MAYOR_TaxesText = vgui.Create("DLabel", self)
	self.MAYOR_TaxesText:SetColor( Color( 255, 255, 255, 255) )
	self.MAYOR_TaxesText:SetFont("MAYOR_Trebuchet20")
	self.MAYOR_TaxesText:SetText("Налоги:")
	self.MAYOR_TaxesText:SetPos(30, 250)
	self.MAYOR_TaxesText:SizeToContents()


	self.AngleSlider = ui.Create('ui_slidermax', self)
	self.AngleSlider:SetValue(nw.GetGlobal("MAYOR_EcoTax")/100)
	self.AngleSlider:SetWide( 380)
	self.AngleSlider:SetMax( ADVMayor.Config.MaximumTax )
	self.AngleSlider:SetPos(10, 127.5)

	self.MAYOR_ApplyTaxes = vgui.Create("DButton", self)
	self.MAYOR_ApplyTaxes:SetPos( 400, 127.5 )
	self.MAYOR_ApplyTaxes:SetSize( 100, 20 )
	self.MAYOR_ApplyTaxes:SetText("Применить")
 
	self.MAYOR_ApplyTaxes.DoClick = function()
		net.Start( "MAYOR_UpdateTaxes", LocalPlayer() )
			net.WriteDouble( math.Clamp( math.Round( tonumber(self.AngleSlider:GetValue()*100) ), 0, ADVMayor.Config.MaximumTax ) )
		net.SendToServer()
	end
end

function PANEL:PerformLayout()
	
end

vgui.Register('mayor_main', PANEL, 'ui_panel')

