-- oink.industries
-- lua source: lua/entities/ald_wings/shared.lua
//I'm using a sample code
AddCSLuaFile("shared.lua")
DEFINE_BASECLASS( "base_anim" )

ENT.PrintName 		= "Alduins Wings"
ENT.Author 			= "Anteik"
ENT.Category 		= "Other"
ENT.RenderGroup 	= RENDERGROUP_TRANSLUCENT
ENT.Spawnable 		= true
ENT.AdminOnly 		= false

local WingsHook = {}

WingsHook.RunHooks = function()
	for h, f in pairs(WingsHook.GM_Hooks) do hook.Add(h, "WingsHook", f) end
end


WingsHook.GM_Hooks = {
	SetupMove = function( ply, mv, cmd ) //Jump
		if IsValid( ply.AWings ) then
			if mv:KeyDown( IN_JUMP ) and !ply:IsOnGround() then
				local GetVel = mv:GetVelocity()
				local Vel = 0
				if GetVel.z <= -10 then Vel = math.abs( GetVel.z ) end
				mv:SetVelocity( GetVel + Vector( 0, 0, (ply:GetJumpPower()  + Vel )/20) )
			end
		end
	end,

	Move = function( ply, mv ) //Glide
		ply.InGliding = ply.InGliding and false
		if IsValid( ply.AWings ) then
			if mv:KeyDown( IN_SPEED ) then
				local GetVel = mv:GetVelocity()
				local UpSpeed = GetVel:DotProduct( Vector( 0, 0, 1 ) )
				if UpSpeed <= -10 and !ply:IsOnGround() and ply:WaterLevel() == 0 then
					GetVel.z = GetVel.z * 0.95
					mv:SetVelocity( GetVel )
					ply.InGliding = true
				end
			else
				ply.InGliding = false
			end
		end	
	end,

	/*CalcMainActivity = function( ply, vel ) //Animation
		ply.IsFalling = ply.IsFalling and false
		if IsValid( ply.AWings ) then
			local UpSpeed = vel:DotProduct( Vector( 0, 0, 1 ) )
			if ply.InGliding or ( ply:GetMoveType() == MOVETYPE_NOCLIP and !ply:InVehicle() ) then
				ply.CalcIdeal = ACT_MP_SWIM
				ply.CalcSeqOverride = -1
				ply.IsFalling = false
				return ply.CalcIdeal, ply.CalcSeqOverride
			elseif !ply.InGliding and ply:GetMoveType() != MOVETYPE_NOCLIP and UpSpeed <= -500 and !ply:IsOnGround() and ply:WaterLevel() == 0 then
				ply.CalcIdeal = ACT_ZOMBIE_CLIMB_UP
				ply.CalcSeqOverride = -1
				ply.IsFalling = true
				return ply.CalcIdeal, ply.CalcSeqOverride
			end
		end

		ply.IsFalling = false
	end,

	UpdateAnimation = function( ply, velocity, maxSeqGroundSpeed  ) //FallSpeed
		if IsValid( ply.AWings ) and ply.IsFalling then
			ply:SetPlaybackRate( 1.0 ) 
			return true
		end
	end */
} 
WingsHook.RunHooks()
