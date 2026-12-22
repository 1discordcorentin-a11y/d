-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_cr1_scout/cl_init.lua
include("shared.lua")

ENT.SignalSprite = Material( "sprites/light_glow02_add" )
ENT.LightMaterial = Material( "effects/lvs/laat_spotlight" )
ENT.GlowMaterial = Material( "sprites/light_glow02_add" )
local mat = Material( "sprites/light_glow02_add" )

local TENTACLES = {
    {
        name = "rope1_seg01",
        weight = 0.4,
        axes = {
            Vector(-0.3172414, 0.8147307, -0.4853574),
            Vector(-0.9225931, -0.1466865, 0.3567983),
            Vector(0.2194992, 0.5609786, 0.7982000)
        }
    },
    {
        name = "rope1_seg02",
        weight = 0.3,
        axes = {
            Vector(-0.3207886, 0.8131495, -0.4856774),
            Vector(-0.9210339, -0.1482239, 0.3601752),
            Vector(0.2208873, 0.5628654, 0.7964869)
        }
    },
    {
        name = "rope1_seg03",
        weight = 0.2,
        axes = {
            Vector(-0.3251881, 0.8132177, -0.4826279),
            Vector(-0.9191747, -0.1519000, 0.3633790),
            Vector(0.2221950, 0.5617859, 0.7968852)
        }
    },
    {
        name = "rope1_seg04",
        weight = 0.1,
        axes = {
            Vector(-0.3260900, 0.8132930, -0.4818920),
            Vector(-0.9186136, -0.1522588, 0.3646453),
            Vector(0.2231912, 0.5615797, 0.7967521)
        }
    },

    {
        name = "rope2_seg01",
        weight = 0.4,
        axes = {
            Vector(-0.1379382, 0.9183829, -0.3708717),
            Vector(-0.8979759, 0.0420187, 0.4380340),
            Vector(0.4178665, 0.3934555, 0.8188897)
        }
    },
    {
        name = "rope2_seg02",
        weight = 0.3,
        axes = {
            Vector(-0.1379416, 0.9198426, -0.3672352),
            Vector(-0.8979774, 0.0402806, 0.4381941),
            Vector(0.4178620, 0.3902141, 0.8204415)
        }
    },
    {
        name = "rope2_seg03",
        weight = 0.2,
        axes = {
            Vector(-0.1383287, 0.9224511, -0.3604845),
            Vector(-0.8979979, 0.0366869, 0.4384675),
            Vector(0.4176899, 0.3843670, 0.8232844)
        }
    },
    {
        name = "rope2_seg04",
        weight = 0.1,
        axes = {
            Vector(-0.1377523, 0.9226035, -0.3603153),
            Vector(-0.8979676, 0.0371742, 0.4384886),
            Vector(0.4179455, 0.3839543, 0.8233472)
        }
    },

    {
        name = "rope3_seg01",
        weight = 0.4,
        axes = {
            Vector(0.2245548, 0.9726549, 0.0593099),
            Vector(-0.7630215, 0.1376472, 0.6315469),
            Vector(0.6061133, -0.1870716, 0.7730659)
        }
    },
    {
        name = "rope3_seg02",
        weight = 0.3,
        axes = {
            Vector(0.2245529, 0.9725187, 0.0615087),
            Vector(-0.7630211, 0.1362173, 0.6318573),
            Vector(0.6061145, -0.1888178, 0.7726403)
        }
    },
    {
        name = "rope3_seg03",
        weight = 0.2,
        axes = {
            Vector(0.2245526, 0.9722224, 0.0660276),
            Vector(-0.7630137, 0.1332768, 0.6324930),
            Vector(0.6061240, -0.1924079, 0.7717467)
        }
    },
    {
        name = "rope3_seg04",
        weight = 0.1,
        axes = {
            Vector(0.2245553, 0.9722618, 0.0654367),
            Vector(-0.7630245, 0.1336669, 0.6323977),
            Vector(0.6061093, -0.1919380, 0.7718752)
        }
    },

    {
        name = "rope4_seg01",
        weight = 0.4,
        axes = {
            Vector(0.2266638, -0.5510115, 0.8031251),
            Vector(-0.7642243, 0.4105807, 0.4973779),
            Vector(-0.6038086, -0.7265052, -0.3280326)
        }
    },
    {
        name = "rope4_seg02",
        weight = 0.3,
        axes = {
            Vector(0.2256275, -0.5513855, 0.8031602),
            Vector(-0.7643843, 0.4109282, 0.4968447),
            Vector(-0.6039941, -0.7260248, -0.3287537)
        }
    },
    {
        name = "rope4_seg03",
        weight = 0.2,
        axes = {
            Vector(0.2247221, -0.5512512, 0.8035061),
            Vector(-0.7645265, 0.4115127, 0.4961417),
            Vector(-0.6041516, -0.7257957, -0.3289701)
        }
    },
    {
        name = "rope4_seg04",
        weight = 0.1,
        axes = {
            Vector(0.2238628, -0.5519850, 0.8032422),
            Vector(-0.7646552, 0.4115421, 0.4959188),
            Vector(-0.6043077, -0.7252211, -0.3299493)
        }
    },

    {
        name = "rope5_seg01",
        weight = 0.4,
        axes = {
            Vector(-0.1318848, -0.7778359, -0.6144735),
            Vector(-0.8974495, -0.1695410, 0.4072349),
            Vector(-0.4209404, 0.6051670, -0.6757086)
        }
    },
    {
        name = "rope5_seg02",
        weight = 0.3,
        axes = {
            Vector(-0.1320460, -0.7774891, -0.6148777),
            Vector(-0.8974619, -0.1695994, 0.4071833),
            Vector(-0.4208635, 0.6055962, -0.6753719)
        }
    },
    {
        name = "rope5_seg03",
        weight = 0.2,
        axes = {
            Vector(-0.1315844, -0.7771532, -0.6154011),
            Vector(-0.8974162, -0.1703268, 0.4069802),
            Vector(-0.4211052, 0.6058232, -0.6750175)
        }
    },
    {
        name = "rope5_seg04",
        weight = 0.1,
        axes = {
            Vector(-0.1326439, -0.7767176, -0.6157235),
            Vector(-0.8975210, -0.1694548, 0.4071132),
            Vector(-0.4205493, 0.6066258, -0.6746432)
        }
    },

    {
        name = "rope6_seg01",
        weight = 0.4,
        axes = {
            Vector(-0.3204120, -0.4419144, -0.8378830),
            Vector(-0.9207258, -0.0626696, 0.3851447),
            Vector(-0.2227108, 0.8948655, -0.3868019)
        }
    },
    {
        name = "rope6_seg02",
        weight = 0.3,
        axes = {
            Vector(-0.3203127, -0.4415168, -0.8381304),
            Vector(-0.9207390, -0.0629826, 0.3850622),
            Vector(-0.2227990, 0.8950397, -0.3863476)
        }
    },
    {
        name = "rope6_seg03",
        weight = 0.2,
        axes = {
            Vector(-0.3198740, -0.4407844, -0.8386833),
            Vector(-0.9208120, -0.0638344, 0.3847471),
            Vector(-0.2231274, 0.8953403, -0.3854606)
        }
    },
    {
        name = "rope6_seg04",
        weight = 0.1,
        axes = {
            Vector(-0.3203416, -0.4407188, -0.8385393),
            Vector(-0.9207237, -0.0633574, 0.3850372),
            Vector(-0.2228208, 0.8954065, -0.3854842)
        }
    }
}

function ENT:OnFrame()
	local FT = RealFrameTime()

	self:AnimLandingGear( FT )
	self:AnimControlSurfaces(FrameTime())
	self:AnimRamp( FT )
end

function ENT:AnimRamp( FT )
end

function ENT:AnimLandingGear( frametime )
end

-- Сила отклонения щупалец в градусах.
local PITCH_AMOUNT = 25 -- вверх / вниз
local YAW_AMOUNT = 25   -- влево / вправо
local ROLL_AMOUNT = 10  -- крен

-- Скорость реакции: больше = быстрее.
local RESPONSE = 5

function ENT:AnimControlSurfaces( dt )
	 local model = self:GetModel()

    -- Находим кости один раз для текущей модели.
    if self._ScoutBoneModel ~= model then
        self._ScoutBoneModel = model
        self._ScoutBones = {}

        for _, item in ipairs(TENTACLES) do
            local id = self:LookupBone(item.name)

            if id then
                self._ScoutBones[#self._ScoutBones + 1] = {
                    id = id,
                    config = item
                }
            end
        end
    end

    local steer = self:GetSteer() or vector_origin
    local enabled = self:GetEngineActive() and 1 or 0

    local pitch =
        -math.Clamp(steer.y, -1, 1) * PITCH_AMOUNT * enabled

    local yaw =
        -math.Clamp(steer.z, -1, 1) * YAW_AMOUNT * enabled

    local roll =
        math.Clamp(steer.x, -1, 1) * ROLL_AMOUNT * enabled

    -- Плавность, независимая от частоты кадров.
    local blend = 1 - math.exp(-RESPONSE * math.max(dt, 0))

    self.smPitch = Lerp(blend, self.smPitch or 0, pitch)
    self.smYaw = Lerp(blend, self.smYaw or 0, yaw)
    self.smRoll = Lerp(blend, self.smRoll or 0, roll)

    for _, bone in ipairs(self._ScoutBones) do
        local c = bone.config

        -- Направления корпуса в локальных координатах кости.
        local localSide = c.axes[1]
        local localUp = c.axes[2]

        -- Требуемое отклонение щупальца.
        local displacement =
            localUp * self.smPitch
            + localSide * (self.smYaw + self.smRoll)

        -- X идёт вдоль сегмента.
        -- Создаём изгиб поперёк X, исключая осевое скручивание.
        local bendAxis = Vector(
            0,
            -displacement.z,
            displacement.y
        )

        local degrees = bendAxis:Length() * c.weight
        local result = Angle(0, 0, 0)

        if degrees > 0.0001 then
            bendAxis:Normalize()

            -- Корректное преобразование ось/угол в Angle.
            result:RotateAroundAxis(bendAxis, degrees)
        end

        self:ManipulateBoneAngles(bone.id, result)
    end
end

function ENT:RemoveLight()
	if IsValid( self.projector ) then
		self.projector:Remove()
		self.projector = nil
	end
end

function ENT:OnRemoved()
	self:RemoveLight()
end

function ENT:PreDrawTranslucent()
	if not self:GetLightsEnabled() then 
		self:RemoveLight()

		return false
	end

	local SpotLight = self:GetAttachment( self:LookupAttachment( "light" ) )

	if not SpotLight then return end

	if not IsValid( self.projector ) then
		local thelamp = ProjectedTexture()
		thelamp:SetBrightness( 15 ) 
		thelamp:SetTexture( "effects/flashlight/soft" )
		thelamp:SetColor( Color(115, 115, 255) ) 
		thelamp:SetEnableShadows( true ) 
		thelamp:SetFarZ( 3500 ) 
		thelamp:SetNearZ( 75 ) 
		thelamp:SetFOV( 65 )
		self.projector = thelamp
	end

	local Dir = SpotLight.Ang:Forward()

	render.SetMaterial( self.GlowMaterial )
	render.DrawSprite( SpotLight.Pos + Dir * -1, 40, 40, Color( 185, 185, 255, 255) )

	render.SetMaterial( self.LightMaterial )
	render.DrawBeam( SpotLight.Pos, SpotLight.Pos + Dir * 400, 190, 0, 0.95, Color( 185, 185, 255, 50) ) 

	if IsValid( self.projector ) then
		self.projector:SetPos( SpotLight.Pos )
		self.projector:SetAngles( SpotLight.Ang )
		self.projector:Update()
	end

	return false
end

function ENT:PostDrawTranslucent()
	self:PreDrawTranslucent()
end

ENT.LVSHudPaintVehicleHealth = PPLVSVehicles.Health
ENT.LVSHudPaintWeaponInfo = PPLVSVehicles.Ammo
ENT.LVSHudPaintSeatSwitcher = PPLVSVehicles.Seats

