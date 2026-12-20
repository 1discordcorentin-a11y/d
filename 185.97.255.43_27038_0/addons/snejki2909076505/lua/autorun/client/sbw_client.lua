-- oink.industries
-- lua source: addons/snejki2909076505/lua/autorun/client/sbw_client.lua
CreateConVar( "cl_sbw_lefthandedsnowball", "0", {FCVAR_ARCHIVE}  )
cvars.AddChangeCallback("cl_sbw_lefthandedsnowball", function(convar_name, value_old, value_new)
	surface.PlaySound( "GUI/tacobell.wav" )
	local f = vgui.Create( "Panel" )
	f:SetSize( ScrW(), ScrH() ) 
	f:SetVisible( true ) 
	f:MakePopup()
	f:Center()
	f.Paint = function( s, w, h )
		draw.RoundedBox( 12, w/2-250-1, h/2-200-1, 500+2, 400+2, Color(255, 255, 255, 255) )
		draw.RoundedBox( 12, w/2-250, h/2-200, 500, 400, Color(27, 40, 56, 255) )
		local text = "Rejoin to the server for the changes to take effect!"
		local text1 = "hope your arm heals, *garry's mod buddy god*!"
		surface.SetTextColor( 255, 255, 255 )
		surface.SetFont( "Trebuchet24" )
		local ww, hh =  surface.GetTextSize( text )
		surface.SetTextPos( w/2 - (ww/2), h/2 - (hh-2) + 4 ) 
		surface.DrawText( text )
		surface.SetFont( "Trebuchet18" )
		local ww1, hh1 =  surface.GetTextSize( text1 )
		surface.SetTextPos( w/2 - (ww1/2), h/2 - (hh1-2) + 20 ) 
		surface.DrawText( text1 )
	end
	local b = vgui.Create( "Button", f )
	b:SetSize( 150, 30 )
	b:SetPos(ScrW()/2 - 75, ScrH()/2 + 100)
	b:SetVisible( true )
	b:SetText( "" )
	b.Paint = function( s, w, h )
		draw.RoundedBox( 4, 0, 0, w, h, Color(67, 80, 96,255) )
		surface.SetFont( "Trebuchet18" )
		local text = "OKAY I UNDERSTAND"
		local ww, hh =  surface.GetTextSize( text )
		surface.SetTextPos( w/2 - (ww/2), h/2 - (hh/2) ) 
		surface.DrawText( text )
	end
	function b:OnMousePressed()
		f:Remove()
	end
end)
hook.Add( "PopulateToolMenu", "SnowballSettings", function()
	spawnmenu.AddToolMenuOption( "Utilities", "Admin", "SnowballSettings", "#esstx.snowballsettings", "", "", function( p_ )
		p_:CheckBox( "#esstx.checkbox.infsnwb.t", "sv_sbw_infinitysnowballs" )
		p_:CheckBox( "#esstx.checkbox.expsnwb.t", "sv_sbw_explosivesnowballs" )
		p_:CheckBox( "#esstx.checkbox.flmsnwb.t", "sv_sbw_flamingsnowballs" )
		p_:CheckBox( "#esstx.checkbox.ndsnwb.t", "sv_sbw_nodamage" )
		
		p_:CheckBox( "#esstx.checkbox.cangrabsnowballgrass.t", "sv_sbw_grabsnowballfromgrass" )
		p_:ControlHelp( "#esstx.checkbox.cangrabsnowballgrass.d" )
		
		p_:CheckBox( "#esstx.checkbox.bellsnd.t", "sv_sbw_givesound" )
		p_:ControlHelp( "#esstx.checkbox.bellsnd.d" )
		
		-- XD
		--p_:CheckBox( "Don't turn it on!", "sv_dontturniton" )
		--p_:ControlHelp( "ACHTUNG! ACHTUNG!" )
		
		local function cpr(s, t, w, h)
			local es = math.random(0, 100000)
			local eg = false
			if(es>99800 and es<99900)then
				eg = true
				surface.PlaySound( "GUI/meow.wav" )
			end
			local si = math.random(18, 48)
			local x = math.random(0, w-si)
			table.insert(s.t, {x = math.random(0, w), y = -48, s = math.random(20, 50),  a =  math.random(100, 255), si = si, eg = eg, ege = false})
		end
		local b = vgui.Create( "DButton" )
		b:SetText( "" )
		b.mat = Material("GUI/thumbup.png")
		b.matl = Material("GUI/light.png")
		b:SetSize( 0, 84 )
		b.t = {}
		b.t_ = 0
		b.f = false
		b.m = Material("GUI/thumbupb.png")
		b.cat = Material("GUI/catsmile.png")
		b.Paint = function( s, w, h )
			-- BG
			draw.RoundedBox( 4, 0, 0, w, h, Color(27, 40, 56,255) )
			local clcan = FrameTime()*30
			s.t_ = s.t_ + clcan
			if(s.t_ > 20)then
				cpr(s, t, w, h)
				s.t_ = 0
			end
			for _, v in pairs(s.t)do
				local c = v.si/2
				local clsp = FrameTime() * v.s
				surface.SetDrawColor( 255, 255, 255, v.a )
				if v.eg then
					local mx, my = s:CursorPos()
					if !v.ege then
						if mx > v.x-c and mx < v.x + c and my > v.y - c and my < v.y + c then
							surface.PlaySound( "GUI/meow1.wav" )
							v.ege = true
							break
						end
						v.y = v.y + clsp
					else
						v.si = v.si + clcan
						if v.si > 64 then
							v.a = v.a - clcan
							if v.a <= 0 then table.RemoveByValue( s.t, v ) end
						end
					end
					surface.SetMaterial( s.cat )
				else
					v.y = v.y + clsp
					surface.SetMaterial( s.m )
				end
				surface.DrawTexturedRect( v.x-c, v.y-c, v.si, v.si, v.r )
				if(v.y-c>h)then table.RemoveByValue( s.t, v ) end
			end
			-- ThumbUp
			surface.SetDrawColor( 255, 255, 255, math.cos(CurTime()*2)*50 )
			surface.SetMaterial( s.matl )
			surface.DrawTexturedRect( w/2-32, h/2-32+16,  64, 64 )
			-- Light
			surface.SetDrawColor( 255, 255, 255, 255 )
			surface.SetMaterial( s.mat )
			surface.DrawTexturedRect( w/2-8, h/2-8+16,  16, 16 )
			-- Text
			local text = "#esstx.rateit"
			surface.SetFont( "Default" )
			local ww, hh =  surface.GetTextSize( text )
			surface.SetTextColor( 255, 255, 255 )
			surface.SetTextPos( w/2 - (ww/2), h/2 - (hh/2)-16 ) 
			surface.DrawText( text )
		end
		b.DoClick = function()
			gui.OpenURL( "https://steamcommunity.com/sharedfiles/filedetails/?id=2909076505" )
			surface.PlaySound( "GUI/rateit.wav" )
		end
		
		p_:AddItem( b )
	end )
end )

local s_ = 0
hook.Add( "RenderScreenspaceEffects", "SnowImpactEffect", function()
	if(s_>0)then
		s_ = s_ - 0.0001
		DrawMaterialOverlay( "effect/snow_overlay_bump", s_ )
	end
end )
net.Receive( "SSIE", function()
	s_ = 0.1
end )
