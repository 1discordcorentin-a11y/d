-- oink.industries
-- lua source: addons/ch_garbage_system/lua/entities/ch_garbage_truck_npc/cl_init.lua
include( "shared.lua" )

local mat_overhead = Material( "materials/craphead_scripts/ch_garbage_system/garbage_truck.png", "noclamp smooth" )

function ENT:DrawTranslucent()
	self:DrawModel()
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= CH_GarbageSystem.Config.DistanceTo3D2D or LocalPlayer():InVehicle() then
		return
	end
	
	local Ang = self:GetAngles()
	local AngEyes = LocalPlayer():EyeAngles()

	Ang:RotateAroundAxis( Ang:Forward(), 90 )
	Ang:RotateAroundAxis( Ang:Right(), -90 )
	
	cam.Start3D2D( self:GetPos() + self:GetUp() * 85, Angle( 0, AngEyes.y - 90, 90 ), 0.05 )
		draw.RoundedBox( 8, -375, 0, 750, 200, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_trans )

		-- Draw material over npc head
		surface.SetDrawColor( color_white )
		surface.SetMaterial( mat_overhead )
		surface.DrawTexturedRect( -330, -15, 240, 240 )
		
		local ply_name = CH_GarbageSystem.Config.Lang["Hey"][CH_GarbageSystem.Config.Language] .." ".. LocalPlayer():Nick() ..","
		if string.len( ply_name ) > 20 then
			ply_name = string.Left( ply_name, 20 ) ..".."
		end
		
		draw.SimpleTextOutlined( CH_GarbageSystem.Config.Lang["Garbage Truck"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_OverheadTitle", -60, 55, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_gray_title, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		draw.SimpleTextOutlined( ply_name, "CH_GARBAGE_OverheadText", -60, 105, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
		draw.SimpleTextOutlined( CH_GarbageSystem.Config.Lang["Retrieve your truck here"][CH_GarbageSystem.Config.Language], "CH_GARBAGE_OverheadText", -60, 140, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
	cam.End3D2D()
end
