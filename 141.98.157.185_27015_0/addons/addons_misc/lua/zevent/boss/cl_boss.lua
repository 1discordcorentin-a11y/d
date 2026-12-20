-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/boss/cl_boss.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/

if SERVER then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45

// Called when the PumpkinBoss smashes on the ground
net.Receive("ZPN.Boss.SmashImpact", function(len)
	zclib.Debug("ZPN.Boss.SmashImpact Len: " .. len)

	local PumpkinBoss = net.ReadEntity()
	local pos = net.ReadVector()
	local scale = net.ReadFloat()

	if IsValid(PumpkinBoss) and pos and scale then
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950191

		// Effect
		local effectdata = EffectData()
		effectdata:SetOrigin(pos)
		effectdata:SetScale(500 * scale)
		effectdata:SetRadius( 100 )
		util.Effect("ThumperDust", effectdata, false, true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45

		// Sound
		PumpkinBoss:EmitSound("coast.thumper_dust")
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

// Called when the PumpkinBoss starts healing
net.Receive("ZPN.Boss.StartHeal", function(len)
	zclib.Debug("ZPN.Boss.StartHeal Len: " .. len)

	local PumpkinBoss = net.ReadEntity()

	if IsValid(PumpkinBoss) then
		zclib.Animation.PlayTransition(PumpkinBoss,zpn.Theme.Boss.anim["action_heal_start"], 1,zpn.Theme.Boss.anim["action_heal_loop"],1)
	end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198

// Called when the PumpkinBoss stops healing
net.Receive("ZPN.Boss.StopHeal", function(len)
	zclib.Debug("ZPN.Boss.StopHeal Len: " .. len)

	local PumpkinBoss = net.ReadEntity()

	if IsValid(PumpkinBoss) then

		zclib.Animation.Play(PumpkinBoss,zpn.Theme.Boss.anim["action_heal_end"], 1)
	end
end)

