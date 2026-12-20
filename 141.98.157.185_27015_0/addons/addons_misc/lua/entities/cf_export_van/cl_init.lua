-- oink.industries
-- lua source: addons/addons_misc/lua/entities/cf_export_van/cl_init.lua
include('shared.lua')   

local function DrawInfo(ent)
	ent.sellingPrice = ent.sellingPrice or cf.sellPrice
	draw.RoundedBox(12,0,0,620,180, Color(0,0,0,225))
	draw.RoundedBoxEx(12,0,0,620,74, Color(255,255,255,10), true,true,false,false)
	draw.SimpleText( cf.VanText, "dank_ui.large", 310, 37, Color( 255, 255, 255, 155 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText( cf.VanDescText1..DarkRP.formatMoney(ent.sellingPrice)..cf.VanDescText2, "dank_ui.30", 310, 127, Color( 255, 255, 255, 155 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:Draw()  
	self:DrawModel()
	
	local fixedAng = self:GetAngles()
	fixedAng:RotateAroundAxis( self:GetRight(), -90 ) 
	fixedAng:RotateAroundAxis( self:GetForward(), 90 ) 
	
	local fixedPos = self:GetPos() + self:GetUp()*60 + self:GetRight()*20 + self:GetForward()*46
	cam.Start3D2D(fixedPos, fixedAng, 0.097)
		DrawInfo(self)
	cam.End3D2D()
	
	local fixedAng = self:GetAngles()
	fixedAng:RotateAroundAxis( self:GetRight(), 90 ) 
	fixedAng:RotateAroundAxis( self:GetForward(), 90 ) 
	
	local fixedPos = self:GetPos() + self:GetUp()*60 + self:GetRight()*-32 + self:GetForward()*-46
	cam.Start3D2D(fixedPos, fixedAng, 0.097)
		DrawInfo(self)
	cam.End3D2D()
end  
