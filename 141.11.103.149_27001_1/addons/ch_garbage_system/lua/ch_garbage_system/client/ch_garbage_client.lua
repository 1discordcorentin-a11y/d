-- oink.industries
-- lua source: addons/ch_garbage_system/lua/ch_garbage_system/client/ch_garbage_client.lua
net.Receive( "CH_GarbageSystem_TrashContainerUpdateStatus", function()
	local ply = LocalPlayer()

	-- Read net message
	local ent = net.ReadEntity()
	local should_add = net.ReadBool()
	
	-- aPhone compatability
	if should_add and aphone then
		for k, ply in ipairs( player.GetAll() ) do
			if ply:CH_GARBAGE_IsGarbageCollector() then
				aphone.Contacts.Send( ply:aphone_GetID(), "A trash container has been marked as full. You can see it on the map." )
			end
		end
	end

	-- All checks passed! Add it to the table clientside
	CH_GarbageSystem.FullTrashContainers[ ent ] = should_add
end )

--[[
	DRAW FULL CONTAINERS ON MAP
--]]
local CH_GarbageSystem_CachedDistance = CH_GarbageSystem_CachedDistance or {}
local full_text = CH_GarbageSystem.Config.Lang["Full Container"][CH_GarbageSystem.Config.Language]
local mat_dollar = Material( "materials/craphead_scripts/ch_garbage_system/money.png", "noclamp smooth" )

function CH_GarbageSystem.DisplayFullContainers()
	-- Check if enabled
	if not CH_GarbageSystem.Config.DisplayFullContainers then
		return
	end

	-- Player var
	local ply = LocalPlayer()
	
	-- Check if garbage collector
	if not ply:CH_GARBAGE_IsGarbageCollector() then
		return
	end
	
	-- Draw
	for ent, bool in pairs( CH_GarbageSystem.FullTrashContainers ) do
		if IsValid( ent ) and bool then
			local pos = ent:GetPos():ToScreen()
				
			if CH_GarbageSystem.Config.DrawDetailedHUD then
				-- Cache distance every 0.5 second.
				-- We're using Distance here because I want to show in units.
				-- Unfortunately cannot use DistToSqr for this.
				local ct = CurTime()
				if ( not CH_GarbageSystem_CachedDistance[ ent ] or CH_GarbageSystem_CachedDistance[ ent ].ct + 0.5 < ct ) then
					CH_GarbageSystem_CachedDistance[ ent ] = {
						dist = ent:GetPos():Distance( ply:GetPos() ),
						ct = ct
					}
				end
				
				local dist_to_trash = CH_GarbageSystem.Config.Lang["Distance"][CH_GarbageSystem.Config.Language] ..": ".. CH_GarbageSystem.UnitToMeter( CH_GarbageSystem_CachedDistance[ ent ].dist )
			
				surface.SetFont( "CH_GARBAGE_OverheadText" )
				local x, y = surface.GetTextSize( full_text )
				draw.SimpleTextOutlined( full_text, "CH_GARBAGE_OverheadText", pos.x - x / 2, pos.y - 30, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
			
				surface.SetFont( "CH_GARBAGE_OverheadText" )
				local x, y = surface.GetTextSize( dist_to_trash )
				draw.SimpleTextOutlined( dist_to_trash, "CH_GARBAGE_OverheadText", pos.x - x / 2, pos.y, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 2, CH_GarbageSystem.Config.Themes[CH_GarbageSystem.Config.Theme].color_black )
			else
				surface.SetDrawColor( color_white )
				surface.SetMaterial( mat_dollar )
				surface.DrawTexturedRect( pos.x, pos.y, 32, 32 )
			end
		end
	end
end
hook.Add( "HUDPaint", "CH_GarbageSystem.DisplayFullContainers", CH_GarbageSystem.DisplayFullContainers )
