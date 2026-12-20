-- oink.industries
-- lua source: addons/addons_misc/lua/ch_purge/client/ch_purge_sounds.lua
CH_Purge.Sounds = CH_Purge.Sounds or {}

CreateClientConVar( "cg_purge_sounds", 1, true, false )

local function StopPurgeSounds()
	for _, snd in pairs( CH_Purge.Sounds ) do
		if snd then
			snd:Stop()
		end
	end
end

cvars.AddChangeCallback( "cg_purge_sounds", function( _, _, new )
	if tonumber( new ) == 0 then
		StopPurgeSounds()
	end
end, "CH_Purge.SoundToggle" )

function CH_Purge.InitializeSounds()
	if not CH_Purge.Config.EnablePurgeSounds then
		return
	end
	
	local ply = LocalPlayer()
	
	CH_Purge.Sounds.Announcement = CreateSound( ply, CH_Purge.Config.PhaseSounds["Announcement"] )
	CH_Purge.Sounds.Announcement:Stop()
	
	CH_Purge.Sounds.SirenStart = CreateSound( ply, CH_Purge.Config.PhaseSounds["Start"] )
	CH_Purge.Sounds.SirenStart:Stop()
	
	CH_Purge.Sounds.SirenEnd = CreateSound( ply, CH_Purge.Config.PhaseSounds["End"] )
	CH_Purge.Sounds.SirenEnd:Stop()
end
hook.Add( "InitPostEntity", "CH_Purge.InitializeSounds", CH_Purge.InitializeSounds )

--[[
	Player sound corresponding to the phase we're entering
--]]
net.Receive( "CH_Purge_Net_EmitPhaseSound", function( length, ply )
	local phase = net.ReadUInt( 2 )

	if not GetConVar( "cg_purge_sounds" ):GetBool() then
		return
	end
	
	if phase == 0 then
		-- Ending
		if CH_Purge.Sounds.SirenEnd then
			CH_Purge.Sounds.SirenEnd:Stop()
		end
		
		CH_Purge.Sounds.SirenEnd:Play()
	elseif phase == 1 then
		-- Countdown / Announcement
		if CH_Purge.Sounds.Announcement then
			CH_Purge.Sounds.Announcement:Stop()
		end
		
		CH_Purge.Sounds.Announcement:Play()
	elseif phase == 2 then
		-- Starting
		if CH_Purge.Sounds.SirenStart then
			CH_Purge.Sounds.SirenStart:Stop()
		end
		
		CH_Purge.Sounds.SirenStart:Play()
	end
end )
