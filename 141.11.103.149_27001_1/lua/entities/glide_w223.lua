-- oink.industries
-- lua source: lua/entities/glide_w223.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "Mercedes-Benz W223 S500 4MATIC"

ENT.GlideCategory = "mr.gasparin cars"
ENT.ChassisModel = "models/mercedes_benz/cars/models/w223.mdl"

ENT.Author = "Mr.Gasparin" -- Author

DEFINE_BASECLASS( "base_glide_car" )



if CLIENT then


        -- === ANALOG SPEEDOMETER ===



    if not surface.HasFont or not surface.HasFont("w223font") then
        surface.CreateFont("w223font", {
            font = "Roboto",
            size = 40,
            weight = 700,
            antialias = true,
        })
    end


    local speedometerPos = Vector(44.1, 20.2, 49)
    local speedometerAng = Angle(0, -90, 90)


    function ENT:DrawSpeedometer()
        if not self:GetEngineState() or self:GetEngineState() == 0 then return end

        local speed = math.floor(self:GetVelocity():Length() * 0.06858) -- юниты -> км/ч

        local pos = self:LocalToWorld(speedometerPos)
        local ang = self:LocalToWorldAngles(speedometerAng)

        cam.Start3D2D(pos, ang, 0.03)
            draw.SimpleText(speed .. "", "w223font", 0, 0, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end

    function ENT:DrawTranslucent()
        self:DrawModel()
        self:DrawSpeedometer()
    end







    ENT.CameraOffset = Vector( -220, 0, 30 ) -- camera position (x,y,z)
    ENT.CameraAngleOffset = Angle( 5, 0, 0 ) -- camera angle
	ENT.CameraCenterOffset = Vector( 0, 0, 32 )


	ENT.HornSound = "glide/horns/car_horn_med_3.wav"
	ENT.ExhaustPopSound = ""	-- remove this if you want to enable exhaust pop


    ENT.ExhaustAlpha = 15

    ENT.ExhaustOffsets = { -- exhaust smoke positions (can be multiple)
        { pos = Vector( -125,30,14), scale = 4 },	
        { pos = Vector( -125,-30,14 ), scale = 4 },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 136, 0, 32 ), angle = Angle(), width = 36 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 100, 0, 49 ), angle = Angle() }
    }

    ENT.Headlights = {
        { offset = Vector( 123,36.0,31.5 ) },
        { offset = Vector( 123,-36.0,31.5 ) }
    }

    ENT.LightSprites = {
        { type = "taillight", offset = Vector( -120,34.4,42), dir = Vector( -1, 0, 0 ),size = 70},
        { type = "taillight", offset = Vector( -120,-34.4,42 ), dir = Vector( -1, 0, 0 ),size = 70 },
        { type = "taillight", offset = Vector( -124,24.4,42), dir = Vector( -1, 0, 0 ),size = 70},
        { type = "taillight", offset = Vector( -124,-24.4,42 ), dir = Vector( -1, 0, 0 ),size = 70 },

        { type = "reverse", offset = Vector( -118,34.4,39 ), dir = Vector( -1, 0, 0 ),size = 40 },
        { type = "reverse", offset = Vector( -118,-34.4,39 ), dir = Vector( -1, 0, 0 ),size = 40 },


        { type = "brake", offset = Vector( -120,34.4,42), dir = Vector( -1, 0, 0 ),size = 70, color = (Color(255,0,0)),},
        { type = "brake", offset = Vector( -120,-34.4,42 ), dir = Vector( -1, 0, 0 ),size = 70, color = (Color(255,0,0)), },
        { type = "brake", offset = Vector( -124,24.4,42), dir = Vector( -1, 0, 0 ),size = 70, color = (Color(255,0,0)),},
        { type = "brake", offset = Vector( -124,-24.4,42 ), dir = Vector( -1, 0, 0 ),size = 70, color = (Color(255,0,0)), },

        { type = "brake", offset = Vector( -68,0,65.5 ), dir = Vector( -1, 0, 0 ),size = 40, color = (Color(255,0,0)), },

        { type = "brake", offset = Vector( -68,3,65.5 ), dir = Vector( -1, 0, 0 ),size = 40, color = (Color(255,0,0)), },

        { type = "brake", offset = Vector( -68,-3,65.5 ), dir = Vector( -1, 0, 0 ),size = 40, color = (Color(255,0,0)), },

        { type = "headlight", offset = Vector( 123,36.0,31.5 ), dir = Vector( 2, 0, 0 ), color = (Color(229,238,242)),size = 15  },
        { type = "headlight", offset = Vector( 123,-36.0,31.5 ), dir = Vector( 2, 0, 0 ), color = (Color(229,238,242)),size = 15 },


        { type = "headlight", offset = Vector( 124,30.4,31.0 ), dir = Vector( 1, 0, 0 ),size = 15, beamType = "high", color = (Color(229,238,242)) },	
        { type = "headlight", offset = Vector( 124,-30.4,31.0 ), dir = Vector( 1, 0, 0 ),size = 15, beamType = "high", color = (Color(229,238,242)) },

        { type = "headlight", offset = Vector( 118,42.4,33.0 ), dir = Vector( 1, 0, 0 ),size = 15, beamType = "high", color = (Color(229,238,242)) },	
        { type = "headlight", offset = Vector( 118,-42.4,33.0 ), dir = Vector( 1, 0, 0 ),size = 15, beamType = "high", color = (Color(229,238,242)) },


		--front
		{ type = "signal_left", offset = Vector( 125,35.4,34.5 ), dir = Vector( 1, 0, 0 ), color = (Color(255,150,0)), size = 40 },
        { type = "signal_right", offset = Vector( 125,-35.4,34.5 ), dir = Vector( 1, 0, 0 ), color = (Color(255,150,0)), size = 40 },	

		--front
		{ type = "signal_left", offset = Vector( 42,52,50 ), dir = Vector( 1, 0, 0 ), color = (Color(255,150,0)), size = 40 },
        { type = "signal_right", offset = Vector( 42,-52,50 ), dir = Vector( 1, 0, 0 ), color = (Color(255,150,0)), size = 40 },		


		--rear
		
		{ type = "signal_left", offset = Vector( -118,34.4,39 ), dir = Vector( -1, 0, 0 ), color = (Color(255,150,0)), size = 30 },


		{ type = "signal_right", offset = Vector( -118,-34.4,39 ), dir = Vector( -1, 0, 0 ), color = (Color(255,150,0)), size = 30 },
}






    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "w223_streamm" )
    end




    function ENT:OnUpdateAnimations()

        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 3000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.2, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)







        -- === TACHOMETER (RPM) ===
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000) // this not work
        end

        self.rpm = Lerp(0.15, self.rpm, targetRPM)
        self:SetPoseParameter("vehicle_tacho", self.rpm)









        -- === FUEL INDICATOR ===
        self.fuel = self.fuel or 0
        local engineState = self:GetEngineState() or 0 -- 0..1
        self.fuel = Lerp(0.01, self.fuel, engineState)
        self:SetPoseParameter("fuel", self.fuel)










        -- === OIL TEMPERATURE INDICATOR ===
        self.temp = self.temp or 0

        local engineState = self:GetEngineState() or 0

        local targetTemp
        if engineState < 0.01 then

            targetTemp = 0
        else
            local health = self:GetChassisHealth() or 0
            local maxHealth = self.MaxChassisHealth or 100

            local healthRatio = math.Clamp(health / maxHealth, 0, 1)


            targetTemp = 0.4 + (1 - healthRatio) * (1 - 0.4) -- от 0.4 до 1.0
        end

        self.temp = Lerp(0.001, self.temp, targetTemp)
        self:SetPoseParameter("temp", self.temp)








        -- === GEARS ===
self.gear = self.gear or 0

local targetGear = 2 -- по умолчанию нейтраль (индекс 1)

if self:GetEngineState() == 0 then

    targetGear = 1
else
    local gear = self:GetGear()

    if gear == 0 then
        -- задняя передача (первая анимация, индекс 0)
        targetGear = 1
    else
        -- вперед: смещаем индекс на +1 от передачи, чтобы 1-я передача была 2-й анимацией
        targetGear = gear + 1
    end
end


if self.clutch and self.clutch == 1 then
    local clutchGear = (self:GetGear() == 0) and 0 or math.min(self:GetGear() + 2, (self.maxGear or 6) + 1)
    targetGear = clutchGear
end

-- Плавное приближение к анимации
self.gear = Lerp(0.15, self.gear, targetGear)


self:SetPoseParameter("gear", self.gear)








-- === THROTTLE ANIMATION ===
self._ThrottlePose = self._ThrottlePose or 0


local throttleValue = self.GetEngineThrottle and self:GetEngineThrottle() or 0


self._ThrottlePose = Lerp(0.1, self._ThrottlePose, throttleValue)


self:SetPoseParameter("gas", self._ThrottlePose)








-- === BRAKE ANIMATION ===
    self._brake = self._brake or 0

    if self:IsBraking() and self:GetBrakePower() > 0 then
        self._brake = Lerp(0.2, self._brake, 1)
    else
        self._brake = Lerp(0.2, self._brake, 0)
    end

    self:SetPoseParameter("brake", self._brake)







-- === CLUTCH ANIMATION ===

    self._clutchPose = self._clutchPose or 0
    self._clutchTimer = self._clutchTimer or 0
    self._prevGear = self._prevGear or self:GetGear()

    local gear = self:GetGear()

    if gear ~= self._prevGear then
        self._clutchPose = 1
        self._clutchTimer = CurTime() + 0.4 -- вернётся в 0 через 0.4 секунды
        self._prevGear = gear
    end


    if self._clutchTimer > 0 and CurTime() > self._clutchTimer then
        self._clutchPose = Lerp(0.1, self._clutchPose, 0)
    end

    self:SetPoseParameter("clutch", self._clutchPose)






-- === WIPERS ANIMATION === ( STORMFOX&gWeather )

    self.oldWiperTime = self.oldWiperTime or CurTime()
    self.wiperPose = self.wiperPose or 0

    local raining = false
    local engineOn = self:GetEngineState() and self:GetEngineState() >= 1


    if StormFox and StormFox.IsRaining then
        raining = StormFox.IsRaining()

    elseif StormFox2 and StormFox2.Weather and StormFox2.Weather.HasDownfall then
        raining = StormFox2.Weather.HasDownfall()

    elseif gWeather then
        raining = gWeather:IsRaining() or gWeather:IsSnowing()
    end


    if raining and engineOn then
        self.wiperPose = math.sin((CurTime() - self.oldWiperTime) / 0.3)


    elseif self:GetPoseParameter("wipers") > 0.01 or self:GetPoseParameter("wipers2") > 0.01 then
        self.wiperPose = math.sin((CurTime() - self.oldWiperTime) / 0.3)


    else
        self.oldWiperTime = CurTime()
        self.wiperPose = 0
    end


    self:SetPoseParameter("wipers", self.wiperPose)

    





-- === IGNITION KEY ANIMATION ===
local boneName = "key_car"
local boneIndex = self:LookupBone(boneName)

if boneIndex then

    local engineState = 0
    if self.GetEngineState then
        engineState = self:GetEngineState() or 0
    end


    local engineOn = false
    if type(engineState) == "number" then
        engineOn = (engineState ~= 0)
    elseif type(engineState) == "boolean" then
        engineOn = engineState
    else

        engineOn = false
    end

    if not engineOn then // двиг ВКЛ

        self._keyPos = Vector(0, 0, -0.5)
        self._keyAng = Angle(-25, 0, 0)

        self:ManipulateBonePosition(boneIndex, self._keyPos)
        self:ManipulateBoneAngles(boneIndex, self._keyAng)
    else

        local targetPos = Vector(0.0, -0.00, -0.0)     // двиг ВЫКЛ
        local targetAng = Angle(-0.0, -0.20, 0)

        self._keyPos = self._keyPos or Vector(0, 0, 0)
        self._keyAng = self._keyAng or Angle(0, 0, 0)

        self._keyPos = LerpVector(0.1, self._keyPos, targetPos)
        self._keyAng = LerpAngle(0.1, self._keyAng, targetAng)

        self:ManipulateBonePosition(boneIndex, self._keyPos)
        self:ManipulateBoneAngles(boneIndex, self._keyAng)
    end
end



-- === DISPLAYS BODYGROUP ===

    local engineOn = self:GetEngineState() and self:GetEngineState() ~= 0


    local currentBodygroup = self:GetBodygroup(1)

    if engineOn then
        if currentBodygroup ~= 1 then
            self:SetBodygroup(1, 1)
        end
    else
        if currentBodygroup ~= 0 then
            self:SetBodygroup(1, 0)
        end
    end




    end
end

if SERVER then






    ENT.SpawnPositionOffset = Vector( 0, 0, 60 )

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 1, -0, 10 ) ) -- Center of mass (X Y Z)
    end


    ENT.SpawnPositionOffset = Vector( 0, 0, 20 ) -- spawn offset 
    ENT.ChassisMass = 900 -- масса машины
    ENT.IsHeavyVehicle = false -- if it is a heavy vehicle set this to true

    ENT.BurnoutForce = 50
    ENT.UnflipForce = 50 -- force when unflipping the vehicle

    -- force to apply when trying to spin the vehicle while in air (jumping from a ramp for example)
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 ) -- Roll, pitch, yaw

    -- velocity of the above
    ENT.AirMaxAngularVelocity = Vector( 250, 220, 250 ) -- Roll, pitch, yaw

    function ENT:GetGears() -- gears
        return {
		
		-- higher = shorter
		
            [-1] = 2, -- Reverse
            [0] = 0, -- Neutral (this number has no effect)
            [1] = 1.20,
            [2] = 1.00,
            [3] = 0.80,
            [4] = 0.70,
            [5] = 0.65,
            [6] = 0.50,
            [7] = 0.45,
            [8] = 0.35,
--            [9] = 0.45, this dont work for glide max 8

			
        }
       end



		    ENT.LightBodygroups = {
			
--	    { type = "headlight", bodyGroupId = 10, subModelId = 1 }, -- Tail lights
--        { type = "headlight", bodyGroupId = 11, subModelId = 1 },  -- Headlights		
 		
--        { type = "brake", bodyGroupId = 12, subModelId = 1 },
--        { type = "reverse", bodyGroupId = 13, subModelId = 1 },
--       { type = "signal_left", bodyGroupId = 2, subModelId = 1 },
--       { type = "signal_right", bodyGroupId = 3, subModelId = 1 },
		
		--Interior
  --      { type = "signal_left", bodyGroupId = 4, subModelId = 1 },
--       { type = "signal_right", bodyGroupId = 5, subModelId = 1 },
--	{ type = "headlight", bodyGroupId = 1, subModelId = 1 },  -- Dash
--		{ type = "headlight", bodyGroupId = 19, subModelId = 1 },  -- Speed
--		{ type = "headlight", bodyGroupId = 20, subModelId = 1 },  -- Tacho
--		{ type = "headlight", bodyGroupId = 21, subModelId = 1 },  -- Fuel
--		{ type = "headlight", bodyGroupId = 22, subModelId = 1 },  -- Interior Lights
    }	


    function ENT:CreateFeatures()


        self.engineBrakeTorque = 2100


		self:SetColor( Color( 225, 237, 238, 255 ) ) -- set the default color (also disables random colors on spawn) (RGBA)

        self:SetSpringStrength( 1400 ) -- прочность подвески
        self:SetSpringDamper( 1400 ) -- подвеска упругость

        self:SetSuspensionLength( 13.00 ) -- высота подвески

        self:SetDifferentialRatio( 1.3 ) -- выше = короче
        self:SetTransmissionEfficiency( 1.0 )
        self:SetPowerDistribution( -1 ) -- 1 = front, 0 = all, -1 = back
        self:SetBrakePower( 3900 ) -- интенсивность тормозов

        self:SetMinRPMTorque( 2000 )
        self:SetMaxRPMTorque( 6050 )
        self:SetMinRPM( 900 ) 
        self:SetMaxRPM( 9000 ) 

        self:SetMaxSteerAngle( 33 ) -- максимальный угол поворота
        self:SetSteerConeChangeRate( 9 ) -- скорость поворота
        self:SetSteerConeMaxSpeed( 1600 ) -- максимальная скорость рулевого управления на высоких скоростях
        self:SetSteerConeMaxAngle( 0.35 ) -- угол поворота рулевого колеса на высоких скоростях
		self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 4000 ) -- максимальная тяга вперед
        self:SetSideTractionMultiplier( 15 ) -- боковой тяговый усилитель
        self:SetSideTractionMaxAng( 35 ) -- максимальный угол боковой тяги
        self:SetSideTractionMax( 2500 ) -- максимальная боковая тяга
        self:SetSideTractionMin( 2000 ) -- минимальная боковая тяга
		
		self:SetTurboCharged( false ) -- turbo: false = disabled, true = enabled
		self:SetFastTransmission( false ) 





        self:CreateSeat( Vector( -5, 21, 18 ), Angle( 0, 270, -5 ), Vector( 0, 80, 40 ), true )
        self:CreateSeat( Vector( 5, -21, 20 ), Angle( 0, 270, 5 ), Vector( 0, -80, 40 ), true )
        self:CreateSeat( Vector( -45, -20, 20 ), Angle( 0, 270, 5 ), Vector( -40, -80, 40 ), true )
        self:CreateSeat( Vector( -45, 20, 20 ), Angle( 0, 270, 5 ), Vector( -40, -80, 40 ), true )
        self:CreateSeat( Vector( -45, 0, 20 ), Angle( 0, 270, 5 ), Vector( -40, -80, 40 ), true )

        -- Front left
        self:CreateWheel( Vector( 94, 41, 26.5 ), {
            model = "models/mercedes_benz/cars/models/wheelw223.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1
        } )

        -- Front right
        self:CreateWheel( Vector( 94, -41, 26.5 ), {
            model = "models/mercedes_benz/cars/models/wheelw223.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1
        } )

        -- Rear left
        self:CreateWheel( Vector( -68.7, 41, 26.5 ), {
            model = "models/mercedes_benz/cars/models/wheelw223.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )

        -- Rear right
        self:CreateWheel( Vector( -68.7, -41, 26.5 ), {
            model = "models/mercedes_benz/cars/models/wheelw223.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:ChangeWheelRadius( 18.5 )

    end
end


