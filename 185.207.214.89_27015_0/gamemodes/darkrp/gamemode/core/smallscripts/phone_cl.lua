-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/phone_cl.lua
Phone = {}

Phone.Accepted = false

function Phone.StartCall( ply )

	net.Start( 'phone' )

		net.WriteTable{

			ply=ply,

			act='call'

		}

	net.SendToServer()

end

function Phone.Call( ply )

	if IsValid( Phone.ActiveFrame ) then return end

	Phone.ActiveFrame = ui.Create( 'ui_frame' )

	Phone.ActiveFrame:SetSize( 241, 102 )

	Phone.ActiveFrame:SetPos( 10, ScrH()/2 - Phone.ActiveFrame:GetWide()/2 )

	local f = Phone.ActiveFrame

	f:SetTitle( 'Звонок' )

	local f = Phone.ActiveFrame

	function f:Close()

		local m = DermaMenu()

			m:AddOption( 'Бросить трубку' ).DoClick = function() Phone.Deny() self:Remove() end

		m:Open()

	end

	local accept = ui.Create( 'DPanel', f )

	accept:SetWide( 110 )
	
	accept:SetPos( 100, 50 )

	accept:SetText('')

	local pt = nil

	function accept:Paint(w,h)

		if Phone.Accepted == true then

			if not pt then

				pt = CurTime()

			end

			local time = CurTime() - pt

			local ft = string.FormattedTime( math.floor( time ) )

			draw.DrawText( string.format( '%s:%s:%s', ft.h, ft.m, ft.s ) , 'ui.22', w/2, h/2 - 9, Color( 255,255,255 ),TEXT_ALIGN_CENTER )

		else

			draw.DrawText( string.rep( '.', CurTime()%4 ) , 'ui.22', w/2, h/2 - 9, Color( 255,255,255 ),TEXT_ALIGN_CENTER )

		end

	end

	slb = ui.Create( "DButton", Phone.ActiveFrame )

	slb:SetSize( 154, 20 )

	slb:SetPos( 78, 78 )

	slb:SetText( "Бросить" )

	slb:SetImage( "icon16/phone_delete.png" )

	slb:SetTextColor( Color(255,255,255) )

	slb.DoClick = function(self)

		Phone.Deny()

	end

	local avatar = ui.Create( "AvatarImage", f )

	avatar:SetPos( 5, 34 )

	avatar:SetPlayer( ply,128 )

	avatar:SetSize( 64, 64 )

	local lbl = ui.Create( "DLabel", f )

	lbl:SetPos( 78, 31 )

	lbl:SetText( "" )

	lbl:SetSize( 154, 20 )
	
	lbl.Paint = function(self, w, h)
		local name = ply:Nick()
		if string.len(name) > 13 then
			name = string.sub( name, 1, 13 ) .. "..."
		end
		draw.DrawText( name, 'ui.22', w/2, h/2 - 9, Color( 255,255,255 ),TEXT_ALIGN_CENTER )
	end



end

function Phone.InCall( ply )

	if IsValid( Phone.ActiveFrame ) then return end

	Phone.ActiveFrame = ui.Create( 'ui_frame' )

	Phone.ActiveFrame:SetSize( 241, 102 )

	Phone.ActiveFrame:SetPos( 10, ScrH()/2 - Phone.ActiveFrame:GetWide()/2 )

	local f = Phone.ActiveFrame

	f:SetTitle( 'Звонок' )

	function f:Close()

		local m = DermaMenu()

		m:AddOption( 'Заглушить звонок' ).DoClick = function() self:SetAlpha( 100 ) Phone.Mute() end

		m:AddSpacer()

		m:AddOption( 'Бросить трубку' ).DoClick = function() Phone.Deny() self:Remove() end

		m:Open()

	end

	local decline = ui.Create( 'DButton', f )

	decline:SetSize( 154, 20 )

	decline:SetPos( 78, 78 )

	decline:SetText('Бросить')

	decline:SetImage( "icon16/phone_delete.png" )

	function decline:DoClick()

		Phone.Deny()

	end

	local accept = ui.Create( 'DButton', f )

	accept:SetSize( 154, 20 )

	accept:SetPos( 78, 54 )

	accept:SetText('Принять')

	accept:SetImage( "icon16/phone_add.png" )

	function accept:DoClick()

		net.Start'phone'

		net.WriteTable{ act='accept' }

		net.SendToServer()

		f:Remove()

		Phone.Call( ply )

	end

	local avatar = ui.Create( "AvatarImage", f )

	avatar:SetPos( 5, 34 )

	avatar:SetPlayer( ply,128 )

	avatar:SetSize( 64, 64 )

	local lbl = ui.Create( "DLabel", f )

	lbl:SetPos( 78, 31 )

	lbl:SetText( "" )

	lbl:SetSize( 154, 20 )

	lbl.Paint = function(self, w, h)
		local name = ply:Nick()
		if string.len(name) > 13 then
			name = string.sub( name, 1, 13 ) .. "..."
		end
		draw.DrawText( name, 'ui.22', w/2, h/2 - 9, Color( 255,255,255 ),TEXT_ALIGN_CENTER )
	end

end

function Phone.Deny()

	net.Start( 'phone' )

	net.WriteTable{ act='deny' }

	net.SendToServer()

end

function Phone.MuteForever()

	net.Start( 'phone' )

	net.WriteTable{ act='muteforever' }

	net.SendToServer()

end

function Phone.Mute()

	net.Start( 'phone' )

	net.WriteTable{ act='mute' }

	net.SendToServer()

end

net.Receive( 'phone_client', function()

	local t=net.ReadTable()

	if t.act == 'in' then

		Phone.InCall( t.ply )

	end

	if t.act == 'out' then

		Phone.Call( t.ply )

	end

	if t.act == 'accept' then

		Phone.Accepted = true

	end

	if t.act == 'deny' then

		Phone.Accepted = false

		if IsValid( Phone.ActiveFrame ) then Phone.ActiveFrame:Remove() end

	end

end)

net.Receive("PhonePlaySound", function(_, ply)
	local targ = net.ReadEntity()
	sound.PlayFile("sound/umb/opening.mp3", "3d", function(s)
		if IsValid(s) and IsValid(targ) then
			s:SetPos(targ:GetPos())
			s:Play()
			s:SetVolume(.5)
			s:Set3DFadeDistance( 50, 200 )
			s:EnableLooping(true)
			targ.Sound = s
			timer.Create("PhonePlay_" .. targ:SteamID64(), 0, 0.1, function()
				if LocalPlayer():GetPos():Distance(s:GetPos()) < 300 then
					s:SetVolume(.5)
				else
					s:SetVolume(0)
				end
				s:SetPos(targ:GetPos())
			end)
		end
	end)
end)

net.Receive("PhoneStopSound", function(_, ply)
	local targ = net.ReadEntity()
	if IsValid(targ) and IsValid(targ.Sound) then
		targ.Sound:Stop()
		timer.Destroy("PhonePlay_" .. targ:SteamID64())
	end
end)
