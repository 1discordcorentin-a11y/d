-- oink.industries
-- lua source: addons/addons_misc/lua/zevent/util/sh_effects.lua
/*
    Addon id: 5d8b797b-05d3-45b1-9efb-d4bfab61cce1
    Version: v3.4.5 (stable)
*/


/*
	Randomizes the fly direction of gibs
*/
local function PushGibs(pos,force,offset)
	for k,v in pairs(ents.FindByClass("class C_PhysPropClientside")) do
		if not IsValid(v) then continue end
		if v.zpn_GibUpdated then continue end
		if not zclib.util.InDistance(v:GetPos(), pos, 200) then return false end
		v.zpn_GibUpdated = true

		local phy = v:GetPhysicsObject()
		if IsValid(phy) then
			phy:SetMaterial( "default_silent" )
			phy:SetVelocityInstantaneous((VectorRand(-150, 150) + offset) * force)
			phy:SetAngleVelocityInstantaneous(VectorRand(-500, 500) * force)
		end
	end
end

zclib.NetEvent.AddDefinition("zpn_bomb_explode", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end
	zclib.Effect.ParticleEffect("zpn_fireexplosion", ent:GetPos(), angle_zero, ent)
	ent:EmitSound("zpn_bomb_explode")
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198089950198
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0eb78232a70c2762ed04f9aac58879b454c8050f6df267f63af5a46e0d0a9b5

zclib.NetEvent.AddDefinition("zpn_bomb_removefuse", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end
	ent:StopParticlesNamed("zpn_fuse")
end)

zclib.NetEvent.AddDefinition("zpn_partypopper_normal", {
	[1] = {
		type = "entity"
	},
	[2] = {
		type = "vector"
	},
	[3] = {
		type = "angle"
	},
}, function(received)
	local ent = received[1]
	local pos = received[2]
	local ang = received[3]
	if not IsValid(ent) then return end
	if pos == nil then return end
	if ang == nil then return end

	zclib.Effect.ParticleEffect("zpn_pumbkin_shot", pos, ang, ent)
	ent:EmitSound("zpn_partypopper")
end)

zclib.NetEvent.AddDefinition("zpn_partypopper_special", {
	[1] = {
		type = "entity"
	},
	[2] = {
		type = "vector"
	},
	[3] = {
		type = "angle"
	},
}, function(received)
	local ent = received[1]
	local pos = received[2]
	local ang = received[3]
	if not IsValid(ent) then return end
	if pos == nil then return end
	if ang == nil then return end

	zclib.Effect.ParticleEffect(zpn.Theme.PartyPopper_Projectile.effect_burst, pos, ang, ent)
	ent:EmitSound("zpn_partypopper_heavy")
end)

zclib.NetEvent.AddDefinition("zpn_destructable_destroy", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end

	if zpn.Theme.Destructibles.smash_effect then
		zclib.Effect.ParticleEffect(zpn.Theme.Destructibles.smash_effect, ent:GetPos(), ent:GetAngles(), ent)
	end

	if zpn.Theme.Destructibles.smash_sound then
		ent:EmitSound(zpn.Theme.Destructibles.smash_sound)
	end

	ent:GibBreakClient(Vector( math.Rand(0,200), math.Rand(0,200), 200))

	PushGibs(ent:GetPos(),2,vector_origin)

	if ent:GetClass() == "zpn_minion" then
		ent:StopParticlesNamed(zpn.Theme.Minions.effects["zpn_minion"])
		ent:StopParticlesNamed(zpn.Theme.Minions.effects["zpn_minion_eye"])
	end
end)

zclib.NetEvent.AddDefinition("zpn_slapper_open", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end

	zclib.Animation.PlayTransition(ent,"open", 1,"open_idle",1)
	ent:EmitSound("zpn_slapper_open")
end)

zclib.NetEvent.AddDefinition("zpn_slapper_trigger", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end

	zclib.Animation.Play(ent,"trigger", 1)

	timer.Simple(0.1,function()
		if IsValid(ent) then
			ent:EmitSound("zpn_slapper_trigger")
		end
	end)
	if ent.MakeBounch then ent:EmitSound("zpn_slapper_bounce") end

	if ent.OnTrigger then ent:OnTrigger() end

end)

local LootEffects = {
	"zmb_vgui_firework_blue",
	"zmb_vgui_firework_green",
	"zmb_vgui_firework_red",
	"zmb_vgui_firework_yellow",
}
zclib.NetEvent.AddDefinition("zpn_loot_collect", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end

	ent.Smashed = true

	if IsValid(ent.HullModel) then
		zclib.ClientModel.Remove(ent.HullModel)
	end

	zclib.Effect.ParticleEffect("zpn_loot01", ent:GetPos(),angle_zero, nil)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0cc19f78859fd6e5f660b9c6cd03822e699b4191cf02a9c6f92ad3f8398e5a45

	if zpn.Theme.Destructibles.smash_sound then
		ent:EmitSound("zpn_loot_collect")
	end

	ent:GibBreakClient(Vector( math.Rand(0,200), math.Rand(0,200), 200))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ae2092e42d0f8cc7b57977412630d61495d5a70609f1d357a937c0156cd2b2f1

	PushGibs(ent:GetPos(),2,vector_origin)
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- d61290e2cd6734404bebf3af2023735226936a7566023fdd6b3707dfa77f2f88

zclib.NetEvent.AddDefinition("zpn_loot_spawn", {
	[1] = {
		type = "entity"
	}
}, function(received)
	local ent = received[1]
	if not IsValid(ent) then return end

	zclib.Effect.ParticleEffect(LootEffects[math.random(#LootEffects)], ent:GetPos(),angle_zero, nil)
end)

