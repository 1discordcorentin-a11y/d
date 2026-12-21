-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/base_weldable/shared.lua
ENT.Type = "anim"

ENT.PrintName		= "Basic wall weldable prop"
ENT.MountDistance 	= 48	-- trace distance from prop to wall
ENT.UnmountDistance 	= 96	-- unmount distance from prop to player
ENT.DistanceToWall 	= 4 	-- distance from prop to wall when mounting
ENT.MountAngle		= Angle(0,0,0) -- how to turn it when mounting
ENT.MountSounds		= {"/physics/metal/metal_solid_impact_bullet1.wav",
						"/physics/metal/metal_solid_impact_bullet2.wav",
						"/physics/metal/metal_solid_impact_bullet3.wav",
						"/physics/metal/metal_solid_impact_bullet4.wav"}
ENT.Model = "models/props_c17/canister01a.mdl"
