-- oink.industries
-- lua source: addons/pp_lvs_vehicules_lua/lua/entities/lvs_blackops_apc_hmg/sh_tracks.lua

if SERVER then
	ENT.PivotSteerEnable = false
	ENT.PivotSteerByBrake = false
	function ENT:TracksCreate( PObj )
		local WheelModel = "models/crysis2/blackops_apc/wheel_col.mdl"

		local L1 = self:AddWheel( { hide = true, width = 5, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(73,46,27.5), mdl = WheelModel } )
		local L2 = self:AddWheel( { hide = true, width = 5, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(32,46,27.5), mdl = WheelModel } )
		local L3 = self:AddWheel( { hide = true, width = 5, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-32,46,27.5), mdl = WheelModel } )
		local L4 = self:AddWheel( { hide = true, width = 5, wheeltype = LVS.WHEELTYPE_LEFT, pos = Vector(-77,46,27.5), mdl = WheelModel } )
		self:SetTrackDriveWheelLeft( L3 )

		local R1 = self:AddWheel( { hide = true, width = 5, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(73,-46,27.5), mdl = WheelModel } )
		local R2 = self:AddWheel( { hide = true, width = 5, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(32,-46,27.5), mdl = WheelModel } )
		local R3 = self:AddWheel( { hide = true, width = 5, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-32,-46,27.5), mdl = WheelModel } )
		local R4 = self:AddWheel( { hide = true, width = 5, wheeltype = LVS.WHEELTYPE_RIGHT, pos = Vector(-77,-46,27.5), mdl = WheelModel } )
		self:SetTrackDriveWheelRight( R3 )

		self:DefineAxle( {
			Axle = {
				ForwardAngle = Angle(0,0,0),
				SteerType = LVS.WHEEL_STEER_FRONT,
				SteerAngle = 30,
				TorqueFactor = 0.5,
				BrakeFactor = 1,
			},
			Wheels = { L1, R1, L2, R2 },
			Suspension = {
				Height = 15,
				MaxTravel = 16,
				ControlArmLength = 120,
				SpringConstant = 20000,
				SpringDamping = 2000,
				SpringRelativeDamping = 2000,
			},
		} )

		self:DefineAxle( {
			Axle = {
				ForwardAngle = Angle(0,0,0),
				SteerType = LVS.WHEEL_STEER_NONE,
				TorqueFactor = 0.5,
				BrakeFactor = 1,
				UseHandbrake = true,
			},
			Wheels = { L3, R3, L4, R4},
			Suspension = {
				Height = 15,
				MaxTravel = 16,
				ControlArmLength = 120,
				SpringConstant = 20000,
				SpringDamping = 2000,
				SpringRelativeDamping = 2000,
			},
		} )
	end
else			
	ENT.TrackSystemEnable = true
	
	ENT.TrackScrollTexture = ""
	ENT.ScrollTextureData = {
	}

	ENT.TrackLeftSubMaterialID = 999
	ENT.TrackLeftSubMaterialMul = Vector(0,0.023,0)

	ENT.TrackRightSubMaterialID = 999
	ENT.TrackRightSubMaterialMul = Vector(0,0.023,0)

	ENT.TrackPoseParameterLeft = "spin_wheels_left"
	ENT.TrackPoseParameterLeftMul =  1

	ENT.TrackPoseParameterRight = "spin_wheels_right"
	ENT.TrackPoseParameterRightMul =  1

	ENT.TrackSounds = "LVS.BLACKOPS_APC_TIRE_LOOP"
	ENT.TrackHull = Vector(5,5,5)
	ENT.TrackData = {}
	for i = 1, 4 do
		for n = 0, 1 do
			local LR = n == 0 and "l" or "r"
			local LeftRight = n == 0 and "left" or "right"
			local data = {
				Attachment = {
					name = "vehicle_suspension_"..LR.."_"..i,
					toGroundDistance = 27.5,
					traceLength = 100,
				},
				PoseParameter = {
					name = "!suspension_"..LeftRight.."_"..i,
					rangeMultiplier = 0.5,
					lerpSpeed = 100,
				}
			}
			table.insert( ENT.TrackData, data )
		end
	end
end

