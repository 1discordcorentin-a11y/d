-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/acts_sh.lua
rp.acts = rp.acts or {}

function rp.acts.IsTaunting(pl)
	return pl:IsPlayingTaunt() and not pl.ActCancelled
end

rp.Gestures = {
	{ 'cheer', 'Ура' },
	{ 'laugh', 'Смех' },
	{ 'muscle', 'Мускулы' },
	{ 'zombie', 'Зомби' },
	{ 'robot', 'Робот' },
	{ 'dance', 'Танец' },
	{ 'agree', 'Согласие' },
	{ 'becon', 'За мной' },
	{ 'disagree', 'Несогласие' },
	{ 'salute', 'Отдать честь' },
	{ 'wave', 'Помахать' },
	{ 'forward', 'Вперёд' },
	{ 'pers', 'Упорство' },
}

rp.PlayerActs = {
	robot		= ACT_GMOD_TAUNT_ROBOT,
	salute		= ACT_GMOD_TAUNT_SALUTE,
	agree		= ACT_GMOD_GESTURE_AGREE,
	becon		= ACT_GMOD_GESTURE_BECON,
	dance		= ACT_GMOD_TAUNT_DANCE,
	forward		= ACT_SIGNAL_FORWARD,
	muscle		= ACT_GMOD_TAUNT_MUSCLE,
	zombie		= ACT_GMOD_GESTURE_TAUNT_ZOMBIE,
	give		= ACT_GMOD_GESTURE_ITEM_GIVE,
	drop		= ACT_GMOD_GESTURE_ITEM_DROP,
	attack		= ACT_GMOD_GESTURE_RANGE_ZOMBIE_SPECIAL,
	angry		= ACT_HL2MP_IDLE_MELEE_ANGRY,
}

local cmd = rp.AddCommand('act', function(pl, action)
	if not rp.paid.Has(pl, 'emotes') then
		rp.Notify(pl, NOTIFY_ERROR, 'Нужно приобрести пак развлечений в донате!')
		return
	end

	local enum = rp.PlayerActs[action:lower()]
	if enum and pl:Alive() then
		pl:DoAnimationEvent(enum)
	end
end)
:AddParam(cmd.STRING)

if SERVER then
	util.AddNetworkString('rp.acts.Cancel')

	hook.Add('PlayerShouldTaunt', 'rp.acts.Paid', function(pl)
		if rp.paid.Has(pl, 'emotes') then return end

		rp.Notify(pl, NOTIFY_ERROR, 'Нужно приобрести пак развлечений в донате!')

		return false
	end)

	net.Receive('rp.acts.Cancel', function(_, pl)
		if not pl:IsPlayingTaunt() then return end
		if (pl.ActCancelCooldown or 0) > CurTime() then return end

		pl.ActCancelCooldown = CurTime() + 0.5

		pl:DoAnimationEvent(PLAYERANIMEVENT_CANCEL)
	end)
else
	hook.Add('CreateMove', 'rp.acts.Cancel', function(cmd)
		local pl = LocalPlayer()
		if not IsValid(pl) then return end

		if not pl:IsPlayingTaunt() then
			pl.ActCancelled = nil
			return
		end

		if pl.ActCancelled or not cmd:KeyDown(IN_JUMP) then return end

		pl.ActCancelled = true

		net.Start('rp.acts.Cancel')
		net.SendToServer()
	end)

	hook.Add('ShouldDrawLocalPlayer', 'rp.acts.ThirdPerson', function(pl)
		if rp.acts.IsTaunting(pl) then return true end
	end)

	hook.Add('PreDrawViewModel', 'rp.acts.ThirdPerson', function()
		if rp.acts.IsTaunting(LocalPlayer()) then return true end
	end)
end


if SERVER then
	timer.Create("DisableCross", 5, 0, function()
		for _, ply in pairs(player.GetAll()) do
			ply:CrosshairDisable()
		end
	end)
	
	util.AddNetworkString( "SayTTS" )

	hook.Remove( "PlayerSay", "TTSFTW" )
	hook.Add( "PlayerSay", "TTSFTW", function( ply, text, team )
		if not team then
			if ply:HasPurchase("govorilka") and string.sub( text, 1, 1 ) != "/" and string.sub( text, 1, 1 ) != "!" and string.sub( text, 1, 1 ) != "@" and ply:Alive() then
				net.Start( "SayTTS" )
					net.WriteString( text )
					net.WriteEntity( ply )
				net.Broadcast()
			end
		end
	end )

	hook.Add( "playerUnArrested", "respawn", function( ply )
		ply:Spawn()
	end)
else
	local char_to_hex = function(c)
	  return string.format("%%%02X", string.byte(c))
	end

	local function urlencode(url)
	  if url == nil then
		return
	  end
	  url = url:gsub("\n", "\r\n")
	  url = url:gsub("([^%w ])", char_to_hex)
	  url = url:gsub(" ", "+")
	  return url
	end

	local hex_to_char = function(x)
	  return string.char(tonumber(x, 16))
	end

	local urldecode = function(url)
	  if url == nil then
		return
	  end
	  url = url:gsub("+", " ")
	  url = url:gsub("%%(%x%x)", hex_to_char)
	  return url
	end

	local surface_SetMaterial = surface.SetMaterial
	local surface_SetDrawColor = surface.SetDrawColor
	local surface_DrawTexturedRect = surface.DrawTexturedRect
	local fd_material = Material( "icon16/lock.png" )
	
	net.Receive( "SayTTS",  function()
		local text = net.ReadString()
		local ply = net.ReadEntity()

		if !IsValid( ply ) then return end

		if LocalPlayer():GetPos():Distance(ply:GetPos()) > 1000 then return end
		
		sound.PlayURL( "https://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&q=" .. urlencode(text) .. "&tl=ru", "3d", function( snd )
			if IsValid( snd ) and IsValid( ply ) then
				snd:SetPos( ply:GetPos() )
				snd:SetVolume( 1 )
				snd:Play()
				snd:Set3DFadeDistance( 200, 1000 )
				ply.sound = snd
			end
		end )
	end )

	hook.Add( "Think", "FollowPlayerSound", function()
		for k,v in pairs( player.GetAll() ) do
			if IsValid( v.sound ) then
				v.sound:SetPos( v:GetPos() )
			end
		end
	end )
end
