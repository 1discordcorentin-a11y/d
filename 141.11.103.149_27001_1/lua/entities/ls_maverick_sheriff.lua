-- oink.industries
-- lua source: lua/entities/ls_maverick_sheriff.lua
AddCSLuaFile()

if not Glide then return end
ENT.PrintName = "Maverick Sheriff"
ENT.GlideCategory = "Los Santos - Emergency"
ENT.Type = "anim"
ENT.Base = "base_glide_heli"
ENT.Author = "Exidnost"
ENT.IconOverride = "gui/gtav/Maverick Sheriff.png"

ENT.MainRotorOffset = Vector( 0, 0, 40 )
ENT.TailRotorOffset = Vector( -280, 5, 23 )

if CLIENT then
    ENT.CameraOffset = Vector( -700, 0, 150 )

    ENT.ExhaustPositions = {
        Vector( -40, 20, 37 ),
        Vector( -40, -20, 37 )
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 0, 0, 55 ), angle = Angle( 300, 0, 0 ) }
    }

    ENT.StrobeLights = {
        { offset = Vector( -333, 0, 75 ), blinkTime = 0 },
        { offset = Vector( -225, 60, 5 ), blinkTime = 0.1 },
        { offset = Vector( -225, -60, 5 ), blinkTime = 0.6 }
    }

    ENT.RotorBeatInterval = 0.09
end

if SERVER then
    ENT.ChassisMass = 500
    ENT.ChassisModel = "models/glide/gtav/maverick/maverick_sheriff.mdl"

    ENT.MainRotorRadius = 240
    ENT.TailRotorRadius = 40

    ENT.MainRotorModel = "models/glide/gtav/maverick/rotor_main_slow.mdl"
    ENT.MainRotorFastModel = "models/glide/gtav/maverick/rotor_main_fast.mdl"

    ENT.TailRotorModel = "models/glide/gtav/maverick/rotor_rear_slow.mdl"
    ENT.TailRotorFastModel = "models/glide/gtav/maverick/rotor_rear_fast.mdl"


    function ENT:CreateFeatures()
		self:SetColor( Color( 95, 90, 70, 255 ) )
        self:CreateSeat( Vector( 90, 17, -22 ), nil, Vector( 76, 80, -50 ), true )
        self:CreateSeat( Vector( 90, -17, -22 ), nil, Vector( 76, -80, -50 ), true )
        self:CreateSeat( Vector( 30, 20, -22 ), nil, Vector( 20, 90, -50 ), true )
        self:CreateSeat( Vector( 30, -20, -22 ), nil, Vector( -20, -90, -50 ), true )
        self:CreateSeat( Vector( 30, 0, -22 ), nil, Vector( -20, -110, -50 ), true )
    end
end

