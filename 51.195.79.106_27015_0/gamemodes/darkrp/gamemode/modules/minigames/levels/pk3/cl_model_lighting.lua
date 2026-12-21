-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/cl_model_lighting.lua
local pk3 = DarkRP.Minigames.PK3

local function participant(match, pl)
	return IsValid(pl) and pl:GetNWInt("match_instance", 0) == match.serverInstanceId
		and pl:GetNWString("match_scenario", "") == match.scenarioId
end

-- A raw FBSP probe can be almost black on a studio model even while the
-- surrounding lightmapped floor is readable. Lift shadows, retain highlights.
local function modelChannel(value)
	return .70 + .85 * math.sqrt(value)
end

local function setFace(face, ambient, diffuse, weight)
	weight = math.max(weight, 0)
	render.SetModelLighting(face, modelChannel(ambient.x + diffuse.x * weight),
		modelChannel(ambient.y + diffuse.y * weight), modelChannel(ambient.z + diffuse.z * weight))
end

function pk3.BindModelLighting(match, map)
	local released, ownsLighting, worldPass
	local baseAmbient, baseDiffuse, baseDirection

	local function restore()
		if not ownsLighting then return end
		render.SuppressEngineLighting(false)
		render.ResetModelLighting(1, 1, 1)
		ownsLighting = false
	end

	local function apply(ambient, diffuse, dir)
		if not ambient then restore() return end
		ownsLighting = true
		render.SuppressEngineLighting(true)
		-- Source ambient cube storage: +X, -X, +Y, -Y, +Z, -Z.
		setFace(0, ambient, diffuse, dir.x)
		setFace(1, ambient, diffuse, -dir.x)
		setFace(2, ambient, diffuse, dir.y)
		setFace(3, ambient, diffuse, -dir.y)
		setFace(4, ambient, diffuse, dir.z)
		setFace(5, ambient, diffuse, -dir.z)
	end

	local function endPass()
		worldPass, baseAmbient, baseDiffuse, baseDirection = nil, nil, nil, nil
		restore()
	end

	local mins, maxs = map.mins + map.offset, map.maxs + map.offset
	local function beginPass(world, depth, sky, sky3D)
		-- A vetoed draw may have no matching post hook. Never carry it into another pass.
		endPass()
		if released or depth or sky3D or render.GetRenderTarget() then return end
		if match.state ~= "running" or not participant(match, LocalPlayer()) then return end

		local view = render.GetViewSetup(true)
		-- The engine reports view ID 0; VIEW_MAIN isn't exported by all clients.
		if view.viewid ~= 0 or not view.origin:WithinAABox(mins, maxs) then return end

		worldPass = world
		baseAmbient, baseDiffuse, baseDirection = pk3.SampleModelLight(map, view.origin)
		apply(baseAmbient, baseDiffuse, baseDirection)
	end

	local function beginWorld(_, depth, sky, sky3D)
		beginPass(true, depth, sky, sky3D)
	end

	-- There is no per-studio-model draw hook. Use the viewer sample for props,
	-- weapons and custom model draws without replacing their render functions.
	match:Hook("PreDrawOpaqueRenderables", beginWorld)
	match:Hook("PostDrawOpaqueRenderables", endPass)
	match:Hook("PreDrawTranslucentRenderables", beginWorld)
	match:Hook("PostDrawTranslucentRenderables", endPass)
	match:Hook("PrePlayerDraw", function(_, pl)
		if not worldPass then return end
		if not participant(match, LocalPlayer()) then endPass() return end
		if not participant(match, pl) then restore() return end

		local pos = pl:WorldSpaceCenter()
		if not pos:WithinAABox(mins, maxs) then restore() return end
		apply(pk3.SampleModelLight(map, pos))
	end)
	match:Hook("PostPlayerDraw", function()
		if worldPass then apply(baseAmbient, baseDiffuse, baseDirection) end
	end)

	-- Enclose all viewmodels/hands, even when a SWEP vetoes its individual draw.
	match:Hook("PreDrawViewModels", function() beginPass(false) end)
	match:Hook("PreDrawEffects", endPass)
	match:Hook("RenderScene", endPass)
	match:Hook("PostRender", endPass)
	return function()
		released = true
		endPass()
	end
end

