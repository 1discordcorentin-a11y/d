-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_asian_aaa_gauss/sh_tracks.lua
if SERVER then
	ENT.PivotSteerEnable = true
	ENT.PivotSteerByBrake = false
	ENT.PivotSteerWheelRPM = 55

	function ENT:OnLeftTrackRepaired()
		self:SetBodygroup(6,0)
	end

	function ENT:OnLeftTrackDestroyed()
		self:SetBodygroup(6,1)
	end

	function ENT:OnRightTrackRepaired()
		self:SetBodygroup(7,0)
	end

	function ENT:OnRightTrackDestroyed()
		self:SetBodygroup(7,1)
	end

	function ENT:TracksCreate( PObj )
		self:CreateTrackPhysics( "models/crysis/asian_aaa/track_col.mdl" )
		local WheelModel = "models/crysis/asian_aaa/wheel_col.mdl"

		local L1 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(97,49,40),  mdl = WheelModel } )
		local L2 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(69,49,21), mdl = WheelModel } )
		local L3 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(40,49,21), mdl = WheelModel } )
		local L4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(10,49,21), mdl = WheelModel } )
		local L5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-19,49,21), mdl = WheelModel } )
		local L6 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-48,49,21), mdl = WheelModel } )
		local L7 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-78,49,21), mdl = WheelModel } )
		local L8 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-104,49,40), mdl = WheelModel } )
		local LeftWheelChain = self:CreateWheelChain( {L1, L2, L3, L4, L5, L6, L7, L8} )
		self:SetTrackDriveWheelLeft( L4 )

		local R1 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(97,-49,40), mdl = WheelModel } )
		local R2 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(69,-49,21), mdl = WheelModel } )
		local R3 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(40,-49,21), mdl = WheelModel } )
		local R4 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(10,-49,21), mdl = WheelModel } )
		local R5 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-19,-49,21), mdl = WheelModel } )
		local R6 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-48,-49,21), mdl = WheelModel} )
		local R7 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-78,-49,21), mdl = WheelModel} )
		local R8 = self:AddWheel( { hide = true, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-104,-49,40), mdl = WheelModel} )
		local RightWheelChain = self:CreateWheelChain( {R1, R2, R3, R4, R5, R6, R7, R8} )
		self:SetTrackDriveWheelRight( R4 )

		local LeftTracksArmor = self:AddArmor( Vector(-2,47,20), Angle(0,0,0), Vector(-114,-9,-20), Vector(114,9,20), 590, self.TrackArmor )
		self:SetTrackArmorLeft( LeftTracksArmor, LeftWheelChain )

		local RightTracksArmor = self:AddArmor( Vector(-2,-47,20), Angle(0,0,0), Vector(-114,-9,-20), Vector(114,9,20), 590, self.TrackArmor )
		self:SetTrackArmorRight( RightTracksArmor, RightWheelChain )

		self:DefineAxle( {
			Axle = {
				ForwardAngle = Angle(0,0,0),
				SteerType = LVS.WHEEL_STEER_FRONT,
				SteerAngle = 30,
				TorqueFactor = 0,
				BrakeFactor = 1,
				UseHandbrake = true,
			},
			Wheels = { R1, L1, R2, L2 },
			Suspension = {
				Height = 15,
				MaxTravel = 10,
				ControlArmLength = 150,
				SpringConstant = 20000,
				SpringDamping = 1000,
				SpringRelativeDamping = 2000,
			},
		} )

		self:DefineAxle( {
			Axle = {
				ForwardAngle = Angle(0,0,0),
				SteerType = LVS.WHEEL_STEER_NONE,
				TorqueFactor = 1,
				BrakeFactor = 1,
				UseHandbrake = true,
			},
			Wheels = { R3, L3, L4, R4, L5, R5 },
			Suspension = {
				Height = 15,
				MaxTravel = 10,
				ControlArmLength = 150,
				SpringConstant = 20000,
				SpringDamping = 1000,
				SpringRelativeDamping = 2000,
			},
		} )

		self:DefineAxle( {
			Axle = {
				ForwardAngle = Angle(0,0,0),
				SteerType = LVS.WHEEL_STEER_REAR,
				SteerAngle = 30,
				TorqueFactor = 0,
				BrakeFactor = 1,
				UseHandbrake = true,
			},
			Wheels = { R6, L6, R7, L7, R8, L8 },
			Suspension = {
				Height = 15,
				MaxTravel = 10,
				ControlArmLength = 150,
				SpringConstant = 20000,
				SpringDamping = 1000,
				SpringRelativeDamping = 2000,
			},
		} )
	end

else

	ENT.TrackSystemEnable = true

	ENT.TrackScrollTexture = "models/crysis/asian_aaa/asian_tank_track"
	ENT.ScrollTextureData = {
		["$bumpmap"] = "models/crysis/asian_aaa/asian_tank_track_n",
		["$phong"] = "1",
		["$nocull"] = "1",
		["$phongboost"] = "0.25", 
		["$phongexponent"] = "10",
		["$phongfresnelranges"] = "[1 1 1]",
		["$translate"] = "[0.0 0.0 0.0]",
		["$colorfix"] = "{255 255 255}",
		["Proxies"] = {
			["TextureTransform"] = {
				["translateVar"] = "$translate",
				["centerVar"]    = "$center",
				["resultVar"]    = "$basetexturetransform",
			},
			["Equals"] = {
				["srcVar1"] =  "$colorfix",
				["resultVar"] = "$color",
			}
		}
	}

	ENT.TrackLeftSubMaterialID = 8
	ENT.TrackLeftSubMaterialMul = Vector(0.0110,0,0)

	ENT.TrackRightSubMaterialID = 9
	ENT.TrackRightSubMaterialMul = Vector(0.0110,0,0)

	ENT.TrackPoseParameterLeft = "spin_wheels_left"
	ENT.TrackPoseParameterLeftMul =  1.252

	ENT.TrackPoseParameterRight = "spin_wheels_right"
	ENT.TrackPoseParameterRightMul =  1.252

	ENT.TrackSounds = "track/strv121_tracks_66.wav"
	ENT.TrackHull = Vector(5,5,5)
	ENT.TrackData = {}
	for i = 1, 6 do
		for n = 0, 1 do
			local LR = n == 0 and "l" or "r"
			local LeftRight = n == 0 and "left" or "right"
			local data = {
				Attachment = {
					name = "vehicle_suspension_"..LR.."_"..i,
					toGroundDistance = 18,
					traceLength = 100,
				},
				PoseParameter = {
					name = "!suspension_"..LeftRight.."_"..i,
					rangeMultiplier = 0.5,
					lerpSpeed = 30,
				}
			}
			table.insert( ENT.TrackData, data )
		end
	end
end

