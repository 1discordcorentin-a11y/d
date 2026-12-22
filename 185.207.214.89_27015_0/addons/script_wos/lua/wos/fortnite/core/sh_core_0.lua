-- oink.industries
-- lua source: addons/script_wos/lua/wos/fortnite/core/sh_core.lua
--[[-------------------------------------------------------------------
	Fortnite Dancing Shared Core:
		All shared functions for good prediction between server/client
			Powered by
						  _ _ _    ___  ____  
				__      _(_) | |_ / _ \/ ___| 
				\ \ /\ / / | | __| | | \___ \ 
				 \ V  V /| | | |_| |_| |___) |
				  \_/\_/ |_|_|\__|\___/|____/ 
											  
 _____         _                 _             _           
|_   _|__  ___| |__  _ __   ___ | | ___   __ _(_) ___  ___ 
  | |/ _ \/ __| '_ \| '_ \ / _ \| |/ _ \ / _` | |/ _ \/ __|
  | |  __/ (__| | | | | | | (_) | | (_) | (_| | |  __/\__ \
  |_|\___|\___|_| |_|_| |_|\___/|_|\___/ \__, |_|\___||___/
                                         |___/             
----------------------------- Copyright 2019 ]]--[[
							  
	Lua Developer: King David
	Contact: www.wiltostech.com
]]--

wOS = wOS or {}
wOS.Fortnite = wOS.Fortnite or {}

local ENTITY = FindMetaTable( "Entity" )
local PLAYER = FindMetaTable( "Player" )
local Ent_GetTable = ENTITY.GetTable
local Ent_GetNWBool = ENTITY.GetNWBool
local Ent_GetNWString = ENTITY.GetNWString
local Ent_LookupSequence = ENTITY.LookupSequence
local Ent_SetCycle = ENTITY.SetCycle
local Ent_SetPlaybackRate = ENTITY.SetPlaybackRate
local Ply_InVehicle = PLAYER.InVehicle
local Ply_Alive = PLAYER.Alive
local EMOTE_ENABLED = "wOS.Fortnite.EmoteEnabled"
local EMOTE_NAME = "wOS.Fortnite.Emote"

hook.Add( "CalcMainActivity", "wOS.Fortnite.PerformEmote", function( ply )

	if not Ent_GetNWBool( ply, EMOTE_ENABLED, false ) then return end
	if Ply_InVehicle( ply ) then return end

	local tab = Ent_GetTable( ply )
	if not tab.WOS_FortniteLastBool then
		Ent_SetCycle( ply, 0 )
		tab.WOS_FortniteLastBool = true
	end

	local seq = Ent_LookupSequence( ply, Ent_GetNWString( ply, EMOTE_NAME, "" ) )
	if not seq or seq < 1 then return end
	return -1, seq

end )

hook.Add( "UpdateAnimation", "wOS.Fortnite.AnimationSpeed", function( ply, _, __ )

	if not Ent_GetNWBool( ply, EMOTE_ENABLED, false ) then return end
	if not Ply_Alive( ply ) then return end
	if Ply_InVehicle( ply ) then return end
	Ent_SetPlaybackRate( ply, 1 )
	return true

end )
