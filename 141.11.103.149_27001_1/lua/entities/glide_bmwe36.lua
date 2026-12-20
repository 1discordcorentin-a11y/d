-- oink.industries
-- lua source: lua/entities/glide_bmwe36.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.Base = "base_glide_car"
ENT.PrintName = "BMW E36 M3"

ENT.GlideCategory = "mr.gasparin cars"
ENT.ChassisModel = "models/bmw/models/bmwe36m3.mdl"

ENT.Author = "Mr.Gasparin" -- Author

DEFINE_BASECLASS( "base_glide_car" )

if CLIENT then

    ENT.CameraOffset = Vector( -220, 0, 30 ) -- camera position (x,y,z)
    ENT.CameraAngleOffset = Angle( 5, 0, 0 ) -- camera angle
	ENT.CameraCenterOffset = Vector( 0, 0, 32 )


	ENT.HornSound = "glide/horns/car_horn_med_1.wav"
	ENT.ExhaustPopSound = ""	-- remove this if you want to enable exhaust pop


    ENT.ExhaustAlpha = 20

    ENT.ExhaustOffsets = { -- exhaust smoke positions (can be multiple)

	

        { pos = Vector( -95,24.8,18.00 ), scale = 4 },
    }

    ENT.EngineSmokeStrips = {
        { offset = Vector( 95, 6, 32 ), angle = Angle(), width = 5 },
        { offset = Vector( 95, -6, 32 ), angle = Angle(), width = 5 }
    }

    ENT.EngineFireOffsets = {
        { offset = Vector( 65, 0, 50 ), angle = Angle() }
    }

    ENT.Headlights = {
        { offset = Vector( 90,19.4,33 ) },
        { offset = Vector( 90,-19.4,33 ) }
    }

    ENT.LightSprites = {
        { type = "taillight", offset = Vector( -96,22,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -96,-22,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -95,26,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -95,-26,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -94,29,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -94,-29,40.4 ), dir = Vector( -1, 0, 0 ) },

        { type = "taillight", offset = Vector( -96,22,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -96,-22,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -95,26,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -95,-26,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -94,29,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "taillight", offset = Vector( -94,-29,38.4 ), dir = Vector( -1, 0, 0 ) },



        { type = "reverse", offset = Vector( -94,22,42.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -94,-22,42.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -94,24,42.7 ), dir = Vector( -1, 0, 0 ) },
        { type = "reverse", offset = Vector( -94,-24,42.7 ), dir = Vector( -1, 0, 0 ) },

        { type = "brake", offset = Vector( -96,22,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -96,-22,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -95,26,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -95,-26,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -94,29,40.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -94,-29,40.4 ), dir = Vector( -1, 0, 0 ) },

        { type = "brake", offset = Vector( -96,22,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -96,-22,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -95,26,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -95,-26,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -94,29,38.4 ), dir = Vector( -1, 0, 0 ) },
        { type = "brake", offset = Vector( -94,-29,38.4 ), dir = Vector( -1, 0, 0 ) },

        { type = "headlight", offset = Vector( 90,19.4,33 ), dir = Vector( 2, 0, 0 ) },
        { type = "headlight", offset = Vector( 90,-19.4,33 ), dir = Vector( 2, 0, 0 ) },


        { type = "headlight", offset = Vector( 90,27.5,33 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high" },	
        { type = "headlight", offset = Vector( 90,-27.5,33 ), dir = Vector( 1, 0, 0 ), size = 40, beamType = "high" },


		--front
		{ type = "signal_left", offset = Vector( 88,33.5,33 ), dir = Vector( 1, 0, 0 ), color = (Color(255,150,0)), size = 50 },
        { type = "signal_right", offset = Vector( 88,-33.5,33 ), dir = Vector( 1, 0, 0 ), color = (Color(255,150,0)), size = 50 },		


		--rear
		
		{ type = "signal_left", offset = Vector( -94,29,42.7 ), dir = Vector( -1, 0, 0 ), color = (Color(255,150,0)), size = 30 },
		{ type = "signal_left", offset = Vector( -94,26,42.7 ), dir = Vector( -1, 0, 0 ), color = (Color(255,150,0)), size = 30 },
		{ type = "signal_right", offset = Vector( -94,-29,42.7 ), dir = Vector( -1, 0, 0 ), color = (Color(255,150,0)), size = 30 },
		{ type = "signal_right", offset = Vector( -94,-26,42.7 ), dir = Vector( -1, 0, 0 ), color = (Color(255,150,0)), size = 30 },
}




    function ENT:OnCreateEngineStream( stream )
        stream:LoadPreset( "bmwe36_streamm" )
    end




    function ENT:OnUpdateAnimations()
        -- Вызов базового поведения
        if BaseClass and BaseClass.OnUpdateAnimations then
            BaseClass.OnUpdateAnimations(self)
        end

        -- === SPEEDOMETER ===
        local velocity = self:GetVelocity()
        local speed = velocity:Length()
        local targetSpeed = math.Clamp(speed / 5000, 0, 1)

        self._SmoothSpeed = self._SmoothSpeed or 0
        self._SmoothSpeed = Lerp(0.02, self._SmoothSpeed, targetSpeed)
        self:SetPoseParameter("vehicle_guage", self._SmoothSpeed)







        -- === TACHOMETER (RPM) ===
        self.rpm = self.rpm or 0

        local targetRPM = 0
        if self:GetEngineState() then
            targetRPM = self:GetEngineRPM() / (self:GetMaxRPM() or 8000)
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
            -- Двигатель выключен — температура масла 0
            targetTemp = 0
        else
            local health = self:GetChassisHealth() or 0
            local maxHealth = self.MaxChassisHealth or 100

            local healthRatio = math.Clamp(health / maxHealth, 0, 1)

            -- Стрелка температуры 0.4 при полном здоровье, и 1 при минимальном здоровье
            targetTemp = 0.4 + (1 - healthRatio) * (1 - 0.4) -- от 0.4 до 1.0
        end

        self.temp = Lerp(0.001, self.temp, targetTemp)
        self:SetPoseParameter("temp", self.temp)








        -- === GEARS ===
self.gear = self.gear or 0

local targetGear = 2 -- по умолчанию нейтраль (индекс 1)

if self:GetEngineState() == 0 then
    -- двигатель выключен — нейтраль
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

-- Если сцепление включено — показываем следующую передачу, не выходя за maxGear + 1 (т.к. сдвиг)
if self.clutch and self.clutch == 1 then
    local clutchGear = (self:GetGear() == 0) and 0 or math.min(self:GetGear() + 2, (self.maxGear or 6) + 1)
    targetGear = clutchGear
end

-- Плавное приближение к целевой анимации
self.gear = Lerp(0.25, self.gear, targetGear)

-- Передаем в poseparameter "gear"
self:SetPoseParameter("gear", self.gear)








-- === THROTTLE ANIMATION ===
self._ThrottlePose = self._ThrottlePose or 0

-- Получаем значение газа (от 0 до 1)
local throttleValue = self.GetEngineThrottle and self:GetEngineThrottle() or 0

-- Плавная анимация poseparameter throttle
self._ThrottlePose = Lerp(0.1, self._ThrottlePose, throttleValue)

-- Применяем к poseparameter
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

    -- Если передача сменилась, "выжимаем" сцепление
    if gear ~= self._prevGear then
        self._clutchPose = 1
        self._clutchTimer = CurTime() + 0.4 -- вернётся в 0 через 0.4 секунды
        self._prevGear = gear
    end

    -- Возврат сцепления в 0
    if self._clutchTimer > 0 and CurTime() > self._clutchTimer then
        self._clutchPose = Lerp(0.1, self._clutchPose, 0)
    end

    self:SetPoseParameter("clutch", self._clutchPose)






-- === WIPERS ANIMATION === ( STORMFOX&gWeather )

    self.oldWiperTime = self.oldWiperTime or CurTime()
    self.wiperPose = self.wiperPose or 0

    local raining = false
    local engineOn = self:GetEngineState() and self:GetEngineState() >= 1

    -- Проверка погодных аддонов
    if StormFox and StormFox.IsRaining then
        raining = StormFox.IsRaining()

    elseif StormFox2 and StormFox2.Weather and StormFox2.Weather.HasDownfall then
        raining = StormFox2.Weather.HasDownfall()

    elseif gWeather then
        raining = gWeather:IsRaining() or gWeather:IsSnowing()
    end

    -- Если идёт дождь/снег и двигатель работает — включить анимацию
    if raining and engineOn then
        self.wiperPose = math.sin((CurTime() - self.oldWiperTime) / 0.3)

    -- Если недавно шли дворники — продолжаем движение, пока не остановятся
    elseif self:GetPoseParameter("wipers") > 0.01 or self:GetPoseParameter("wipers2") > 0.01 then
        self.wiperPose = math.sin((CurTime() - self.oldWiperTime) / 0.3)

    -- Дворники останавливаются
    else
        self.oldWiperTime = CurTime()
        self.wiperPose = 0
    end

    -- Применение к poseparameters
    self:SetPoseParameter("wipers", self.wiperPose)




-- === IGNITION KEY ANIMATION ===
local boneName = "key_car"
local boneIndex = self:LookupBone(boneName)

if boneIndex then
    -- Получаем состояние двигателя, если метода нет - считаем 0
    local engineState = 0
    if self.GetEngineState then
        engineState = self:GetEngineState() or 0
    end

    -- Проверяем состояние двигателя:
    -- если engineState == 0 или false — двигатель выключен
    -- если engineState == 1 или true (любой ненулевой) — двигатель включен
    local engineOn = false
    if type(engineState) == "number" then
        engineOn = (engineState ~= 0)
    elseif type(engineState) == "boolean" then
        engineOn = engineState
    else
        -- на всякий случай — если пришло что-то странное, считаем выключенным
        engineOn = false
    end

    if not engineOn then
        -- Двигатель выключен — мгновенно сбрасываем ключ в нулевые координаты
        self._keyPos = Vector(0, 0, -0.5)
        self._keyAng = Angle(-25, 0, 0)

        self:ManipulateBonePosition(boneIndex, self._keyPos)
        self:ManipulateBoneAngles(boneIndex, self._keyAng)
    else
        -- Двигатель включен — плавно анимируем ключ в альтернативные координаты
        local targetPos = Vector(0.0, -0.00, -0.0)
        local targetAng = Angle(-0.0, -0.20, 0)

        self._keyPos = self._keyPos or Vector(0, 0, 0)
        self._keyAng = self._keyAng or Angle(0, 0, 0)

        self._keyPos = LerpVector(0.1, self._keyPos, targetPos)
        self._keyAng = LerpAngle(0.1, self._keyAng, targetAng)

        self:ManipulateBonePosition(boneIndex, self._keyPos)
        self:ManipulateBoneAngles(boneIndex, self._keyAng)
    end
end

    end
end

if SERVER then


local function SetupMaterialChangeChecker(ent)
    if not IsValid(ent) then return end


    ent._LastEngineState = ent:GetEngineState()
    ent._LastHeadlightState = ent:GetHeadlightState()

    timer.Create("CheckEngineState" .. ent:EntIndex(), 0.3, 0, function()
        if not IsValid(ent) then
            timer.Remove("CheckEngineState" .. ent:EntIndex())
            return
        end

        local currentEngineState = ent:GetEngineState()
        local currentHeadlightState = ent:GetHeadlightState()


        if ent._LastEngineState ~= currentEngineState or ent._LastHeadlightState ~= currentHeadlightState then
            ent._LastEngineState = currentEngineState
            ent._LastHeadlightState = currentHeadlightState

            if currentEngineState == 2 and currentHeadlightState == 2 then
                -- Двигатель и фары ВКЛ
                ent:SetSubMaterial( 11, "models/bmwe/e36/digitalgauge" )  
                ent:SetSubMaterial( 12, "models/bmwe/e36/speedometr_on_red" )   
                ent:SetSubMaterial( 16, "models/bmwe/e36/interior_symbols_on_red" )  
                ent:SetSubMaterial( 7, "models/bmwe/e36/red_on" )  

            elseif currentEngineState == 2 and currentHeadlightState == 1 then
                -- Двигатель и фары ВКЛ
                ent:SetSubMaterial( 11, "models/bmwe/e36/digitalgauge" )  
                ent:SetSubMaterial( 12, "models/bmwe/e36/speedometr_on_red" )   
                ent:SetSubMaterial( 16, "models/bmwe/e36/interior_symbols_on_red" )  
                ent:SetSubMaterial( 7, "models/bmwe/e36/red_on" )  
 
            elseif currentEngineState == 2 then
                -- Двигатель ВКЛ
                ent:SetSubMaterial( 11, "models/bmwe/e36/digitalgauge" )  
                ent:SetSubMaterial( 12, "models/bmwe/e36/speedometr_on" )   
                ent:SetSubMaterial( 16, "models/bmwe/e36/interior_symbols_on" )  
                ent:SetSubMaterial( 7, "models/bmwe/e36/red_on" )  
 
            else
                -- Двигатель ВЫКЛ
                ent:SetSubMaterial( 11, "models/[gs]shared/main_tex/black2" )  
                ent:SetSubMaterial( 12, "models/bmwe/e36/speedometr" )  
                ent:SetSubMaterial( 16, "models/bmwe/e36/interior_symbols" )  
                ent:SetSubMaterial( 7, "models/[gs]shared/main_tex/red" )  
           
            end
        end
    end)
end

function ENT:Initialize()
    self.BaseClass.Initialize(self)
    SetupMaterialChangeChecker(self)
end

function ENT:OnRemove()
    timer.Remove("CheckEngineState" .. self:EntIndex())
end



    ENT.SpawnPositionOffset = Vector( 0, 0, 60 )

    function ENT:InitializePhysics()
        self:SetSolid( SOLID_VPHYSICS )
        self:SetMoveType( MOVETYPE_VPHYSICS )
        self:PhysicsInit( SOLID_VPHYSICS, Vector( 1, -0, 10 ) ) -- Center of mass (X Y Z)
    end


    ENT.SpawnPositionOffset = Vector( 0, 0, 20 ) -- spawn offset 
    ENT.ChassisMass = 700 -- weight of the vehicle
    ENT.IsHeavyVehicle = false -- if it is a heavy vehicle set this to true

    ENT.BurnoutForce = 40
    ENT.UnflipForce = 40 -- force when unflipping the vehicle

    -- force to apply when trying to spin the vehicle while in air (jumping from a ramp for example)
    ENT.AirControlForce = Vector( 0.5, 0.3, 0.5 ) -- Roll, pitch, yaw

    -- velocity of the above
    ENT.AirMaxAngularVelocity = Vector( 250, 220, 250 ) -- Roll, pitch, yaw

    function ENT:GetGears() -- gears
        return {
		
		-- higher = shorter
		
            [-1] = 1.5, -- Reverse
            [0] = 0, -- Neutral (this number has no effect)
            [1] = 2.0,
            [2] = 1.3,
            [3] = 0.80,
            [4] = 0.65,
            [5] = 0.50,
            [6] = 0.40,

			
        }
       end



		    ENT.LightBodygroups = {
			
--	    { type = "headlight", bodyGroupId = 10, subModelId = 1 }, -- Tail lights
--        { type = "headlight", bodyGroupId = 11, subModelId = 1 },  -- Headlights		
 		
--        { type = "brake", bodyGroupId = 12, subModelId = 1 },
--        { type = "reverse", bodyGroupId = 13, subModelId = 1 },
--        { type = "signal_left", bodyGroupId = 14, subModelId = 1 },
--        { type = "signal_right", bodyGroupId = 15, subModelId = 1 },
		
		--Interior
        { type = "signal_left", bodyGroupId = 12, subModelId = 1 },
        { type = "signal_right", bodyGroupId = 13, subModelId = 1 },
--		{ type = "headlight", bodyGroupId = 13, subModelId = 1 },  -- Dash
--		{ type = "headlight", bodyGroupId = 19, subModelId = 1 },  -- Speed
--		{ type = "headlight", bodyGroupId = 20, subModelId = 1 },  -- Tacho
--		{ type = "headlight", bodyGroupId = 21, subModelId = 1 },  -- Fuel
--		{ type = "headlight", bodyGroupId = 22, subModelId = 1 },  -- Interior Lights
    }	



    function ENT:CreateFeatures()


        self.engineBrakeTorque = 2000

		self:SetColor( Color( 200, 153, 0, 255 ) ) -- set the default color (also disables random colors on spawn) (RGBA)

        self:SetSpringStrength( 900 ) -- прочность подвески
        self:SetSpringDamper( 1200 ) -- подвеска упругость

        self:SetSuspensionLength( 8.90 ) -- высота подвески

        self:SetDifferentialRatio( 0.9 ) -- выше = короче
        self:SetTransmissionEfficiency( 1.0)
        self:SetPowerDistribution( -1 ) -- 1 = front, 0 = all, -1 = back
        self:SetBrakePower( 3300 ) -- интенсивность тормозов

        self:SetMinRPMTorque( 1200 )
        self:SetMaxRPMTorque( 6000 )
        self:SetMinRPM( 1000 ) 
        self:SetMaxRPM( 8000 ) 

        self:SetMaxSteerAngle( 35 ) -- максимальный угол поворота
        self:SetSteerConeChangeRate( 14 ) -- скорость поворота
        self:SetSteerConeMaxSpeed( 1450 ) -- максимальная скорость рулевого управления на высоких скоростях
        self:SetSteerConeMaxAngle( 0.30 ) -- угол поворота рулевого колеса на высоких скоростях
		self:SetCounterSteer ( 0.8 )

        self:SetForwardTractionMax( 3500 ) -- максимальная тяга вперед
        self:SetSideTractionMultiplier( 11 ) -- боковой тяговый усилитель
        self:SetSideTractionMaxAng( 35 ) -- максимальный угол боковой тяги
        self:SetSideTractionMax( 3400 ) -- максимальная боковая тяга
        self:SetSideTractionMin( 1700 ) -- минимальная боковая тяга
		
		self:SetTurboCharged( false ) -- turbo: false = disabled, true = enabled
		self:SetFastTransmission( false ) 





        self:CreateSeat( Vector( -19, 16, 18 ), Angle( 0, 270, -5 ), Vector( 0, 80, 40 ), true )
        self:CreateSeat( Vector( -6, -16, 21 ), Angle( 0, 270, 5 ), Vector( 0, -80, 40 ), true )
        self:CreateSeat( Vector( -38, -16, 21 ), Angle( 0, 270, 5 ), Vector( -40, -80, 40 ), true )
        self:CreateSeat( Vector( -38, 16, 21 ), Angle( 0, 270, 5 ), Vector( -40, 80, 40 ), true )
        self:CreateSeat( Vector( -38, 0, 21 ), Angle( 0, 270, 5 ), Vector( -40, -80, 40 ), true )

        -- Front left
        self:CreateWheel( Vector( 65, 36, 26.5 ), {
            model = "models/bmw/models/wheele36m3.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
            steerMultiplier = 1
        } )

        -- Front right
        self:CreateWheel( Vector( 65, -36, 26.5 ), {
            model = "models/bmw/models/wheele36m3.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
            steerMultiplier = 1
        } )

        -- Rear left
        self:CreateWheel( Vector( -58, 36, 26.5 ), {
            model = "models/bmw/models/wheele36m3.mdl",
            modelAngle = Angle( 0, 180, 0 ),
            useModelSize = true,
        } )

        -- Rear right
        self:CreateWheel( Vector( -58, -36, 26.5 ), {
            model = "models/bmw/models/wheele36m3.mdl",
            modelAngle = Angle( 0, 0, 0 ),
            useModelSize = true,
        } )

        self:ChangeWheelRadius( 15.10 )
    end
end


