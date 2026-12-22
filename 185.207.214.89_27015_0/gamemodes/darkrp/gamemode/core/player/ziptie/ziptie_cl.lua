-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/player/ziptie/ziptie_cl.lua
rp.ziptie = rp.ziptie or {}
rp.ziptie.Ents = rp.ziptie.Ents or {}

local DefaultRope = Material("cable/rope")
local w = rp.col.Black
local rsm = render.SetMaterial
local rdb = render.DrawBeam
local off = Vector(0, 0, 6)
local carryModels = rp.ziptie.Ents
local involved = {}
local function Scan()
	for ent in pairs(carryModels) do
		if not IsValid(ent) or not IsValid(ent.Carrier) or not IsValid(ent.Carried) or not ent.Carried:IsBeingCarried() then
			carryModels[ent] = nil
			SafeRemoveEntity(ent)
		end
	end

	table.Empty(involved)
	for _, pl in ipairs(player.GetAll()) do
		local weapon = pl:GetActiveWeapon()
		if pl:IsZiptied() or pl:IsCarrying() or IsValid(pl.Ragdoll) or (IsValid(weapon) and weapon:GetClass() == "weapon_ziptie") then
			involved[pl] = true
		end
	end
end

timer.Create('rp.Zipties.Scan', 0.2, 0, Scan)

hook('PostPlayerDraw', 'rp.Zipties.PostPlayerDraw', function(pl)
	if not involved[pl] then return end

	if (pl:IsZiptied() and pl:Alive()) then
		local b1 = pl:LookupBone("ValveBiped.Bip01_R_Hand")
		if (!b1) then return end

		local b2 = pl:LookupBone("ValveBiped.Bip01_L_Hand")
		local b3 = pl:LookupBone("ValveBiped.Bip01_R_Foot")
		local b4 = pl:LookupBone("ValveBiped.Bip01_L_Foot")
		local b5 = pl:LookupBone("ValveBiped.Bip01_Neck1")
		local pos1 = pl:GetBonePosition(b1)
		local pos2 = pl:GetBonePosition(b2)
		local pos3 = pl:GetBonePosition(b3)
		local pos4 = pl:GetBonePosition(b4)
		local pos5 = pl:GetBonePosition(b5)

		rsm( DefaultRope )
		rdb( pos1, pos2, 0.7, 0, 5, w )
		rdb( pos2, pos4, -0.7, 0, 5, w )
		rdb( pos1, pos3, -0.7, 0, 5, w )
		rdb( pos4, pos3, -0.7, 0, 5, w )
		rdb( pos1, pos4, -0.7, 0, 5, w )
		rdb( pos2, pos3, -0.7, 0, 5, w )
		rdb( pos1, pos5, -0.7, 0, 5, w )
		rdb( pos2, pos5, -0.7, 0, 5, w )
	end

	local ragdoll = pl.Ragdoll
	if pl:IsCarrying() then
		if not IsValid(ragdoll) then
			local carried = pl:GetCarried()
			if not IsValid(carried) then return end

			ragdoll = ClientsideModel(carried:GetModel(), RENDERGROUP_BOTH)
			if not IsValid(ragdoll) then return end

			pl.Ragdoll = ragdoll
			ragdoll.Carrier = pl
			ragdoll.Carried = carried

			carryModels[ragdoll] = true
			ragdoll:SetSequence(ragdoll:LookupSequence('sit'))
		end

		local b1 = pl:LookupBone("ValveBiped.Bip01_R_Hand") or pl:LookupBone("ValveBiped.Bip01_L_Hand") or pl:LookupBone("ValveBiped.Bip01_Neck1")
		if not b1 then return end

		local pos = pl:GetBonePosition(b1)
		local ang = pl:EyeAngles()

		ang.pitch = 90
		ang.roll = 180
		pos.z = pos.z + 15

		ragdoll:SetPos(pos)
		ragdoll:SetAngles(ang)

		ragdoll:SetRenderOrigin(pos)
		ragdoll:SetRenderAngles(ang)
		ragdoll:SetupBones()
		ragdoll:DrawModel()

		ragdoll:SetRenderOrigin()
		ragdoll:SetRenderAngles()
	elseif IsValid(ragdoll) then
		carryModels[ragdoll] = nil
		ragdoll:Remove()
		pl.Ragdoll = nil
	end

	local weapon = pl:GetActiveWeapon()
	if IsValid(weapon) and weapon:GetClass() == "weapon_ziptie" then
		local b1 = pl:LookupBone("ValveBiped.Bip01_R_Hand")
		if (!b1) then return end

		local b2 = pl:LookupBone("ValveBiped.Bip01_L_Hand")
		if (!b2) then return end
		local forward = pl:EyeAngles():Forward() * 4
		local pos1 = pl:GetBonePosition(b1) + forward
		local pos2 = pl:GetBonePosition(b2) + forward

		rsm( DefaultRope )
		rdb( pos1, pos2, 0.7, 0, 5, w )
		rdb( pos1, pos1 - off, -0.7, 0, 5, w )
		rdb( pos2, pos2 - off, -0.7, 0, 5, w)
	end
end)

hook('PrePlayerDraw', 'rp.Zipties.PrePlayerDraw', function(pl)
	if not pl:IsBeingCarried() then return end

	local carrier = pl:GetCarrier()
	if IsValid(carrier) and carrier == LocalPlayer() and not rp.thirdPerson.isEnabled() then
		return true
	end
end)

hook('ZiptieStatusChanged', 'rp.Zipties.ZiptieStatusChanges', function(pl, ziptied)
	pl.Interactions = ziptied and {{Key="E",Text="Развязать"},{Key="R",Text="Подобрать"}} or nil
	if ziptied then involved[pl] = true end
end)

