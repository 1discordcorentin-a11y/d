-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/sh_arena.lua
local pk3 = DarkRP.Minigames.PK3
local bloodMessage = "DarkRP.Minigames.PK3.BloodMark"

function pk3.Source(match)
	local source = match.levelSnapshot and match.levelSnapshot.provenance
	if source and source.kind == "pk3" then return source end
end

if SERVER then
	util.AddNetworkString(bloodMessage)
	local function sendBlood(match, ent, pos, normal)
		if not IsValid(ent) or ent:GetClass() ~= "rp_minigame_fbsp" or not table.iHasValue(match.entities, ent) then return end
		net.Start(bloodMessage, true)
		net.WriteUInt(match.id, 32)
		net.WriteVector(pos)
		net.WriteNormal(normal)
		net.Send(match.players)
	end

	function pk3.BindBloodMarks(match)
		match:Hook("GibHitArenaSurface", function(self, gib, data)
			if not table.iHasValue(self.entities, gib) or (gib.nextArenaBlood or 0) > CurTime() then return end
			gib.nextArenaBlood = CurTime() + .2
			-- PhysicsCollide normals point out of the moving gib, into the surface.
			sendBlood(self, data.HitEntity, data.HitPos, -data.HitNormal)
		end)
		match:Hook("PostEntityTakeDamage", function(self, pl, damage, taken)
			if not taken or not self.combatants or not self.combatants[pl] or damage:GetDamage() <= 0 then return end
			local pos = damage:GetDamagePosition()
			if pos == vector_origin then pos = pl:WorldSpaceCenter() end
			local dir = damage:GetDamageForce():GetNormalized()
			local tr = util.TraceLine({start = pos, endpos = pos + dir * 128, filter = pl, mask = MASK_SOLID})
			if not tr.Hit then tr = util.TraceLine({start = pos, endpos = pos - vector_up * 96, filter = pl, mask = MASK_SOLID}) end
			if tr.Hit and not tr.StartSolid then sendBlood(self, tr.Entity, tr.HitPos, tr.HitNormal) end
		end)
	end
	local impactMessage = "DarkRP.Minigames.PK3.RailImpact"
	util.AddNetworkString(impactMessage)

	function pk3.BindRailImpact(match, weapon)
		local createBeam = weapon.CreateBeam
		function weapon:CreateBeam(tr)
			local ent = tr.Entity
			if match.state == "running" and match:IsActive() and tr.Hit and not tr.HitSky and not tr.StartSolid
				and not tr.AllSolid and IsValid(ent) and ent:GetClass() == "rp_minigame_fbsp" and table.iHasValue(match.entities, ent) then
				net.Start(impactMessage, true)
				net.WriteUInt(match.id, 32)
				net.WriteVector(tr.HitPos)
				net.WriteNormal(tr.HitNormal)
				net.WriteUInt(math.Clamp(self:GetRailColorNumber(), 0, 7), 3)
				net.Send(match.players)
			end
			return createBeam(self, tr)
		end
	end

	function pk3.SyncPlayer(match, pl)
		local source = pk3.Source(match)
		if not source or pl:IsBot() or pk3.IsReady(pl, source.hash, source.bspPath) then return true end
		return pk3.RequestFor(pl, source.hash, source.bspPath)
	end

	function pk3.SyncRoster(match)
		local source = pk3.Source(match)
		if not source then return true end

		local ready = true
		for _, pl in ipairs(match.players) do
			if not pl:IsBot() and not pk3.IsReady(pl, source.hash, source.bspPath) then
				local requested, reason = pk3.RequestFor(pl, source.hash, source.bspPath)
				if not requested then return false, reason end
				ready = false
			end
		end

		if not ready then return false, "pk3_preparing" end
		return true
	end
else
	local shadowMaterial = Material("decals/dark")
	local function arenaFloor(ent)
		return ent:GetClass() == "rp_minigame_fbsp"
	end

	function pk3.DrawContactShadows(match, map)
		if not cvars.Bool("r_shadows") then return end
		local now = CurTime()
		if not match.shadowRefresh or match.shadowRefresh <= now then
			match.shadowRefresh = now + .2
			match.shadowCasters = {}
			for _, ent in ipairs(ents.FindInBox(map.mins + map.offset, map.maxs + map.offset)) do
				if ent:GetClass() ~= "rp_minigame_fbsp" and ent:GetModel() and not ent:GetNoDraw()
					and not IsValid(ent:GetParent()) and not (ent:IsWeapon() and IsValid(ent:GetOwner())) then
					if not ent:IsPlayer() or (ent:Alive() and ent:GetNWInt("match_instance") == match.serverInstanceId) then
						table.insert(match.shadowCasters, ent)
					end
				end
			end
		end

		local eye = EyePos()
		local shade = Color(255, 255, 255)
		render.SetMaterial(shadowMaterial)
		for _, ent in ipairs(match.shadowCasters) do
			if IsValid(ent) and not ent:IsDormant() and ent:GetPos():DistToSqr(eye) < 2400 ^ 2 then
				local mins, maxs = ent:WorldSpaceAABB()
				local foot = Vector((mins.x + maxs.x) * .5, (mins.y + maxs.y) * .5, mins.z + 8)
				local hit = util.TraceLine({start = foot, endpos = foot - vector_up * 144, mask = MASK_SOLID, filter = arenaFloor})
				if hit.Hit and not hit.StartSolid and IsValid(hit.Entity) and arenaFloor(hit.Entity) and hit.HitNormal.z > .35 then
					local fade = 1 - hit.Fraction
					local width = math.Clamp(maxs.x - mins.x, 8, 100)
					local height = math.Clamp(maxs.y - mins.y, 8, 100)
					shade.a = 190 * fade
					render.DrawQuadEasy(hit.HitPos + hit.HitNormal * .4, hit.HitNormal, width, height, shade, 0)
				end
			end
		end
	end

	local bloodMaterials = {}
	for index = 1, 4 do bloodMaterials[index] = Material("decals/blood" .. index) end
	net.Receive(bloodMessage, function()
		local match = DarkRP.Minigames.GetActive()
		local id = net.ReadUInt(32)
		if not match or match.serverInstanceId ~= id or match.state ~= "running" or not pk3.Source(match) then return end
		if not cvars.Bool("violence_hblood") or not cvars.Bool("r_decals") then return end
		local pos, normal = net.ReadVector(), net.ReadNormal()
		local marks = match.bloodMarks or {}
		match.bloodMarks = marks
		if #marks >= 96 then table.remove(marks, 1) end
		local material = table.iRandom(bloodMaterials)
		local scale = material:GetFloat("$decalscale")
		table.insert(marks, {pos = pos + normal * .35, normal = normal, material = material,
			width = material:Width() * scale, height = material:Height() * scale, angle = math.Rand(0, 360)})
	end)

	function pk3.DrawBloodMarks(match)
		if not match.bloodMarks or not cvars.Bool("violence_hblood") or not cvars.Bool("r_decals") then return end
		for _, mark in ipairs(match.bloodMarks) do
			render.SetMaterial(mark.material)
			render.DrawQuadEasy(mark.pos, mark.normal, mark.width, mark.height, color_white, mark.angle)
		end
	end
	local palette = {Color(255,0,0), Color(255,255,0), Color(0,255,0), Color(0,255,255), Color(0,0,255), Color(255,0,255)}
	local glow = Material("sprites/light_glow02_add")
	net.Receive("DarkRP.Minigames.PK3.RailImpact", function()
		local match = DarkRP.Minigames.GetActive()
		local id = net.ReadUInt(32)
		if not match or match.serverInstanceId ~= id or match.state ~= "running" or not pk3.Source(match) then return end
		if not cvars.Bool("q3_dynlight") then return end
		local pos, normal = net.ReadVector(), net.ReadNormal()
		local tint = palette[net.ReadUInt(3)] or color_white
		match.railImpact = {pos = pos + normal * .5, normal = normal, tint = Color(tint.r, tint.g, tint.b), expires = CurTime() + 1.1}
	end)

	function pk3.DrawRailImpact(match)
		local hit = match.railImpact
		if not hit then return end
		local age = 1.1 - (hit.expires - CurTime())
		if age >= 1.1 then match.railImpact = nil return end
		local size = 2 * (32 - 24 * age)
		hit.tint.a = 255 * (1 - age / 1.1)
		render.SetMaterial(glow)
		render.DrawQuadEasy(hit.pos, hit.normal, size, size, hit.tint, 0)
	end
end

function pk3.StartLevel(match)
	local source = pk3.Source(match)
	if not source then return true end

	local map, reason = pk3.GetMap(source.hash, source.bspPath)
	if not map then return false, reason end

	if SERVER then
		local offset = pk3.FindArenaOffset(map)
		if not offset then return false, "pk3_placement_blocked" end

		local placed = pk3.PlaceMap(map, offset)
		if placed ~= map then
			local configured, err = DarkRP.Minigames.PlacePK3Level(match, placed)
			if not configured then return false, err end
		end

		map = placed
		local ready, err = pk3.SpawnArena(match, map, source.hash)
		if ready then pk3.BindBloodMarks(match) end
		return ready, err
	end

	-- The canonical arena bounds are sent by the server, not chosen by the client.
	local shift, matrix
	if map.upperOffset and match.arenaMins:DistToSqr(map.mins + map.upperOffset) < match.arenaMins:DistToSqr(map.mins + map.offset) then
		shift = map.upperOffset - map.offset
		matrix = Matrix()
		matrix:SetTranslation(shift)
		map = pk3.PlaceMap(map, map.upperOffset)
	end

	match.pk3Map = map
	pk3.BindJumpPads(match, map)
	match.releaseModelLighting = pk3.BindModelLighting(match, map)
	match:Hook("PostDrawOpaqueRenderables", function(_, depth, sky, sky3D)
		-- Rockford's mg_room1 can mark the main world pass as sky.
		if depth or sky3D or (sky and not EyePos():WithinAABox(match.arenaMins, match.arenaMaxs)) then return end
		local renderer = pk3.GetRenderer(source.hash, source.bspPath)
		if renderer then
			renderer:Draw(shift, matrix)
			pk3.DrawContactShadows(match, map)
			pk3.DrawBloodMarks(match)
			pk3.DrawRailImpact(match)
		end
	end)
	return true
end

