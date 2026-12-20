-- oink.industries
-- lua source: addons/zeros-pizzamaker_v2.5.7/lua/zpiz/util/sh_effects.lua
/*
    Addon id: e226f4ba-3ec8-468a-b615-dd31f974c7f7
    Version: v2.5.7 (stable)
*/

zpiz = zpiz or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

zclib.NetEvent.AddDefinition("zpiz_customer_sit", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end
	zclib.Animation.Play(ent, "d1_t03_sit_bed", 1)
end, true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 683a80f8f6d7c71ab4d0a95203293db432b82b256479f4a85425904b3037d63c

zclib.NetEvent.AddDefinition("zpiz_customer_sit_random", {
	[1] = {
		type = "entity"
	},
	[2] = {
		type = "uiint"
	}
}, function(received)
	local ent = received[1]
	local customerDataID = received[2]
	if customerDataID == nil then return end
	if not IsValid(ent) then return end
	local customerData = zpiz.config.Customers[customerDataID]
	local sitAnim = customerData.SitAnim[math.random(#customerData.SitAnim)]
	zclib.Animation.Play(ent, sitAnim, 1)
end, true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 19073c703221468091b04370891c596a5217a805fdda00d675349e75b957fa7d

zclib.NetEvent.AddDefinition("zpiz_customer_serv_random", {
	[1] = {
		type = "entity"
	},
	[2] = {
		type = "uiint"
	}
}, function(received)
	local ent = received[1]
	local customerDataID = received[2]
	if customerDataID == nil then return end
	if not IsValid(ent) then return end
	local customerData = zpiz.config.Customers[customerDataID]
	local ServAnim = customerData.ServAnim[math.random(#customerData.ServAnim)]
	zclib.Animation.Play(ent, ServAnim, 1)
end, true)

zclib.NetEvent.AddDefinition("zpiz_oven_open", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end
	zclib.Animation.Play(ent, "open", 1)
end, true)

zclib.NetEvent.AddDefinition("zpiz_oven_close", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end
	zclib.Animation.Play(ent, "close", 1)
end, true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 16705ab80178541e1d049fb3bf42c8ab6fa59c55f4103e2f73b30bfa17bed061

zclib.NetEvent.AddDefinition("zpiz_pizza_bake", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end
	zclib.Effect.ParticleEffect("zpizmak_oven_main", ent:GetPos(), ent:GetAngles(), ent)
end, true)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

