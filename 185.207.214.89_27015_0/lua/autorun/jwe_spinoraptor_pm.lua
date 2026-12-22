-- oink.industries
-- lua source: lua/autorun/jwe_spinoraptor_pm.lua
CreateConVar( "player_dinosaur_sounds", "1", { FCVAR_ARCHIVE, FCVAR_NOTIFY } ) 
CreateConVar( "player_dinosaur_footsteps", "1", { FCVAR_ARCHIVE, FCVAR_NOTIFY } ) 

player_manager.AddValidModel( "JWE spinoraptor", "models/echo/jwe/spinoraptor_pm.mdl" )

player_manager.AddValidHands( "JWE spinoraptor", "models/weapons/c_arms_spinoraptor.mdl", 0, "0" )

sound.AddSoundOverrides( "lua/pm_jwe_spinoraptor_sounds.lua" )
spinoraptor_sounds = "models/echo/jwe/spinoraptor_pm.mdl"

///////////////////////////////////////////////////////////////////

hook.Add("PlayerDeathSound","spinoraptor_PlayerDeathSound",function(ply,spinoty)
	if GetConVarNumber( "player_dinosaur_sounds" ) == 1 then	
	if(ply:GetModel() == spinoraptor_sounds)then
		ply:EmitSound("playermodel_spinoraptor.die")
		return true
	end
end
end)

hook.Add("PlayerHurt","spinoraptor_PlayerHurt",function(ply,spinoty)
	if GetConVarNumber( "player_dinosaur_sounds" ) == 1 then	
	if(ply:GetModel() == spinoraptor_sounds)then
		ply:EmitSound("playermodel_spinoraptor.pain")
		return true
	end
end
end)
if SERVER then
hook.Add("PlayerFootstep","spinoraptor_PlayerFootstep",function(ply,spinoty)
	if GetConVarNumber( "player_dinosaur_footsteps" ) == 1 and ply:Alive() then
if(ply:GetModel() == spinoraptor_sounds)then
ply:EmitSound("playermodel_spinoraptor.footsteps")
return true
end
end
end)
end
if CLIENT then
hook.Add("PlayerFootstep","mute_spinoraptor_PlayerFootstep",function(ply,spinoty)
	if GetConVarNumber( "player_dinosaur_footsteps" ) == 1 and ply:Alive() then	
if(ply:GetModel() == spinoraptor_sounds)then
ply:EmitSound("player/null.mp3")
return true
end
end
end)
end
////////////////////////////////////////////////////////////////////////////////////////////////

hook.Add("PreDrawPlayerHands", "c_arms_spinoraptor", function(hands, vm, ply, wpn)
    if IsValid(hands) and hands:GetModel() == "models/weapons/c_arms_spinoraptor.mdl" then
        hands:SetSkin(ply:GetSkin())
    end
end)

CreateConVar( "player_dinosaur_sounds_jump", "0", { FCVAR_NOTIFY, FCVAR_ARCHIVE } )
hook.Add("SetupMove", "jwe_spinoraptor", function(ply)
	if(ply:GetModel() == "models/echo/jwe/spinoraptor_pm.mdl") then
		ply.jwe_spinoraptor = true
		else
		ply.jwe_spinoraptor = false
	end
end)

hook.Add("KeyPress", "jwespinoraptor_Jump", function(ply, key)
	if GetConVarNumber( "player_dinosaur_sounds_jump" ) == 1 and math.random(1,2)==2 then
	if ( SERVER and ply:Alive() and key==IN_JUMP and ply:IsOnGround() and !ply:InVehicle() and ply:GetMoveType() != MOVETYPE_NOCLIP) then
		local cooldownTime = 1 -- Set the cooldown time in seconds
		if CurTime()<(ply.spinoraptor_Spawn_Last or -999) + cooldownTime then
                return
            end

		if ply.jwe_spinoraptor then
			local sndtbl = ply.jwe_spinoraptor
			if sndtbl then
				local pitch = math.random(95, 120)
				ply:EmitSound( "playermodel/spinoraptor/jump" .. math.random( 1, 15 ) .. ".mp3", 75, pitch)

				-- Set the last jump time to the current time for cooldown
                    		ply.spinoraptor_Spawn_Last = CurTime()

                    return true
                end
            end
        end
    end
end)

CreateConVar( "player_dinosaur_viewheight", "1", { FCVAR_NOTIFY, FCVAR_ARCHIVE } )

hook.Add("PlayerSpawn",  "jwe_spinoraptor_Viewheight_Offset", function(ply)
	if not ply or not ply:IsValid() then return end
	if (ply:GetModel() == "models/echo/jwe/spinoraptor_pm.mdl") then
	timer.Simple(0.1, function()
	if GetConVarNumber( "player_dinosaur_viewheight" ) == 1 then
	ply:SetViewOffset( Vector( 0, 0, 79 ) )
	ply:SetViewOffsetDucked( Vector( 0, 0, 30 ) )
	ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 83 ) )
	ply:SetHullDuck( Vector( -16, -16, 0 ), Vector( 16, 16, 34 ) )
	end
	end)
else
	ply:SetViewOffset( Vector(0,0,64) )
	ply:SetViewOffsetDucked( Vector(0,0,28) )
	ply:SetHull( Vector( -16, -16, 0 ), Vector( 16, 16, 70 ) )
	ply:SetHullDuck( Vector( -16, -16, 0 ), Vector( 16, 16, 34 ) )
	end
end)
