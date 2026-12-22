-- oink.industries
-- lua source: lua/autorun/the_hand.lua
AddCSLuaFile()
resource.AddFile ("materials/vgui/entities/the_hand.vmt")
resource.AddFile ("materials/vgui/entities/the_hand.vtf")

local PropInvisAndReturn = function(ent)
	if IsValid(ent) and (ent.ghosted) then return end
	ent.oldcollision = ent:GetCollisionGroup()
	ent.oldrendermode = ent:GetRenderMode()
	ent.oldcolor = ent:GetColor()
	ent.ghosted = true

	ent:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
	ent:SetColor(Color(ent.oldcolor.r, ent.oldcolor.g, ent.oldcolor.b, 120))

	timer.Simple(15, function()
		if not IsValid(ent) then return end 
		ent.ghosted = false
		ent:SetCollisionGroup(ent.oldcollision)
		ent:SetColor(ent.oldcolor)
		ent:SetRenderMode(ent.oldrendermode)
	end)
end

hook.Add('PlayerButtonDown','TheHandAbility',function(p,b)
	if b == KEY_T and p:GetNWBool('TheHand') and p:GetActiveWeapon():GetClass() == "the_hand" and p.CDing != 1 and p.stop != 1 then
		p.CDing = 1;
		p.righthandpos = 1;
		timer.Simple(1.5, function() p.CDing = 0; end)

		local trace = p:GetEyeTrace()
			local tr = util.TraceLine( {
			start = p:GetShootPos(),
			endpos = p:GetShootPos() + p:GetAimVector() * 99999999,
			filter = p
		} )

		local effectdata = EffectData()
		effectdata:SetOrigin( p:GetPos()+ p:EyeAngles():Forward() * 100 + Vector(0,0,-50))
		util.Effect( "effect_thehand", effectdata )
		p:EmitSound("weapons/hand_ability.wav")

		if trace.HitPos:Distance(p:GetShootPos()) <= 75 then
			if SERVER and (CurTime() > (p.TheHandPropCooldown or 0)) then
				local ent = tr.Entity
				if ent:GetClass() == 'prop_physics' or ent:GetClass() == 'prop_physics_multiplayer' or ent:GetClass() == 'npc_turret_floor' or ent:IsWeapon() or ent:IsVehicle() then
					PropInvisAndReturn(ent)
					p.TheHandPropCooldown = CurTime() + 10
				elseif ent:IsNPC() or (ent.Base and ent.Base == 'base_nextbot') then
					--ent:TakeDamage(ent:Health() + 999, p, p)
					--ent:Remove()
					p.TheHandPropCooldown = CurTime() + 10
				elseif ent:IsPlayer() and !ent:GetNWBool('GoldExprienceRequiem') then
					ent:KillSilent()
					p.TheHandPropCooldown = CurTime() + 10
				elseif ent:IsPlayer() and ent:GetNWBool('GoldExprienceRequiem') then
					ent:TakeDamage(50, p, p)
					p.TheHandPropCooldown = CurTime() + 10
				else
					p:SetLaggedMovementValue(0)
					p:SetMoveType(MOVETYPE_NOCLIP)
					timer.Simple(0.1, function()
						p:SetLaggedMovementValue(1)
						p:SetMoveType(MOVETYPE_WALK)
						p:SetVelocity(p:EyeAngles():Forward() * 600 + Vector(1,1,1))
					end)
				end
			end
		elseif trace.HitPos:Distance(p:GetShootPos()) <= 1000 then
			if SERVER and (CurTime() > (p.TheHandPropCooldown or 0)) then
				local ent = tr.Entity
				if ent:GetClass() == 'prop_physics' or ent:GetClass() == 'prop_physics_multiplayer' or ent:GetClass() == 'npc_turret_floor' or ent:IsWeapon() or ent:IsVehicle() then
					local phys = ent:GetPhysicsObject()
					phys:SetVelocity( p:EyeAngles():Forward() * -1000 + Vector(1,1,1) )
					p.TheHandPropCooldown = CurTime() + 10
				elseif ent:IsNPC() or (ent.Base and ent.Base == 'base_nextbot') then
					ent:SetPos(p:GetShootPos() + p:EyeAngles():Forward() * 75 + Vector(0,0,-50) )
					p.TheHandPropCooldown = CurTime() + 10
				elseif ent:IsPlayer() then
					ent:SetPos(p:GetShootPos() + p:EyeAngles():Forward() * 75 + Vector(0,0,-50) )
					p.TheHandPropCooldown = CurTime() + 10
				else
					p:SetLaggedMovementValue(0)
					p:SetMoveType(MOVETYPE_NOCLIP)
					timer.Simple(0.1, function()
						p:SetLaggedMovementValue(1)
						p:SetMoveType(MOVETYPE_WALK)
						p:SetVelocity(p:EyeAngles():Forward() * 600 + Vector(1,1,1))
					end)
				end
			end
		else
			if SERVER then
				p:SetLaggedMovementValue(0)
				p:SetMoveType(MOVETYPE_NOCLIP)
				timer.Simple(0.1, function()
					p:SetLaggedMovementValue(1)
					p:SetMoveType(MOVETYPE_WALK)
					p:SetVelocity(p:EyeAngles():Forward() * 600 + Vector(1,1,1))
				end)
			end
		end
	end
end)

hook.Add('GetFallDamage','THfall',function(p,s)
	if p:GetNWBool('TheHand') and p:HasWeapon('the_hand') then
	return false
	end
end)

hook.Add('PlayerDeath','CencalTheHand',function(v,i,a)
	v:SetNWBool('TheHand',false)
	v.CDing = 0;
end)
