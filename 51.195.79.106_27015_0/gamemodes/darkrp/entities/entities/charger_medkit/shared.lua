-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/charger_medkit/shared.lua
ENT.Type = "anim"
ENT.Base = "base_weldable"

ENT.PrintName		= "Health Charger"
ENT.AutomaticFrameAdvance = true 
ENT.MountDistance 	= 48	-- trace distance from prop to wall
ENT.UnmountDistance 	= 96	-- unmount distance from prop to player
ENT.DistanceToWall 	= 0	-- distance from prop to wall when mounting
ENT.MountAngle		= Angle(0, 0, 0) -- how to turn it when mounting
ENT.Model = "models/props_combine/health_charger001.mdl"

ENT.Volume			= 200	-- volume
ENT.ChargeLimit		= 100	-- heal limit
ENT.ChargeBy		= 1		-- heals by 1 at the time
ENT.ChargeDelay		= 0.2	-- 10 times at second
ENT.RechargeBy		= 2		-- charges back by 1 at time
ENT.RechargeDelay	= 0.1
ENT.RechargeAfter	= 10	-- 10 seconds before recharge

ENT.Category = "DarkRP"
ENT.Spawnable = true
ENT.AdminOnly = true
