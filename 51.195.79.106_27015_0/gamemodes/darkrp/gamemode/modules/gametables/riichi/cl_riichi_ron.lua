-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/gametables/riichi/cl_riichi_ron.lua
RiichiRon = RiichiRon or {}

local up = Vector(0, 0, 1)
local previewDistance = 256

function RiichiRon.play(pos, normal)
	if not isvector(pos) then return false end
	if not isvector(normal) or normal:IsZero() then normal = up end

	local data = EffectData()
	data:SetOrigin(pos)
	data:SetNormal(normal:GetNormalized())
	-- AR2Explosion consumes Radius, not Scale (GMod Default Effects reference).
	data:SetRadius(8)
	util.Effect("AR2Explosion", data, false)
	sound.Play("nxrp/mahjong/cutin.mp3", pos, 75, 100, 1)
	return true
end

function RiichiRon.debug()
	local pl = LocalPlayer()
	if not IsValid(pl) or gui.IsGameUIVisible() then return end
	if CurTime() < (RiichiRon.nextDebugAt or 0) then return end

	local trace = pl:GetEyeTrace()
	local origin = EyePos()
	local nearbyHit = trace.Hit and not trace.HitSky
		and origin:DistToSqr(trace.HitPos) <= previewDistance ^ 2
	local pos, normal

	if nearbyHit and trace.HitWorld then
		pos, normal = trace.HitPos, trace.HitNormal
	else
		local ent = trace.Entity

		if not IsValid(ent) or ent:GetClass() ~= "game_table" then
			local vehicle = pl:GetVehicle()
			ent = IsValid(vehicle) and vehicle:GetParent() or nil
		end

		local game = IsValid(ent) and ent.clientGameID == "riichi" and ent.game

		if game and not game.removed then
			-- Clientside tile actors have no physics; test their rendered OBBs directly.
			local ray, best = EyeVector() * previewDistance, 1
			for _, pose in ipairs(game.poses) do
				local tilePos, tileAng = game:modelTransform(pose)
				local hit, _, fraction = util.IntersectRayWithOBB(
					origin, ray, tilePos, tileAng, RiichiWorld.tileMins, RiichiWorld.tileMaxs)

				if hit and fraction < best then
					pos, normal, best = hit, ent:GetAngles():Up(), fraction
				end
			end
		end

		if not pos and nearbyHit then pos, normal = trace.HitPos, trace.HitNormal end
	end

	if not pos then return end
	RiichiRon.nextDebugAt = CurTime() + .5
	RiichiRon.play(pos, normal)
end

