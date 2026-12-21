-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/cl_water.lua
local pk3 = DarkRP.Minigames.PK3

-- Qfusion water brightens the geometry behind the surface twice, then filters
-- it with a moving pool tint. These faces have no useful vertex lighting.
function pk3.WaterMaterial(hash, name, def, getImage)
	local stages = def.stages
	if not def.water or not stages or #stages ~= 3 then return end
	for index, stage in ipairs(stages) do
		if not stage.image then return end
		if index < 3 and not (stage.src == "gl_dst_color" and stage.dst == "gl_one") then return end
		if index == 3 and not (stage.src == "filter" or stage.src == "gl_dst_color" and stage.dst == "gl_zero") then return end
		for _, field in ipairs({"scaleX", "scaleY", "scrollX", "scrollY"}) do
			if stage[field] and not (math.abs(stage[field]) <= 65536) then return end
		end
	end

	local textures, passes = {}, {}
	for index, stage in ipairs(stages) do
		textures[index] = getImage(stage.image, stage.clamp)
		if not textures[index] then return end
	end

	local prefix = "mg_pk3_water_" .. util.SHA256(hash .. name) .. "_"
	for index, stage in ipairs(stages) do
		local mat = CreateMaterial(prefix .. index, "UnlitGeneric", {
			["$basetexture"] = "color/white", ["$translucent"] = "1",
			["$nocull"] = def.nocull and "1" or "0", ["$vertexcolor"] = "0",
			-- Apply the arena brightness once, to the final composite.
			["$color"] = index == 3 and "[0.92 0.92 0.92]" or "[1 1 1]",
		})
		mat:SetTexture("$basetexture", textures[index])
		mat:Recompute()
		local uv = Matrix()
		uv:SetField(1, 1, stage.scaleX or 1)
		uv:SetField(2, 2, stage.scaleY or 1)
		passes[index] = {mat = mat, uv = uv, dx = stage.scrollX or 0, dy = stage.scrollY or 0}
	end

	local lastTime
	local function draw(mesh)
		local now = CurTime()
		for index, pass in ipairs(passes) do
			if lastTime ~= now then
				pass.uv:SetField(1, 4, (now * pass.dx) % 1)
				pass.uv:SetField(2, 4, (now * pass.dy) % 1)
				pass.mat:SetMatrix("$basetexturetransform", pass.uv)
			end

			render.SetMaterial(pass.mat)
			render.OverrideBlend(true, BLEND_DST_COLOR, index == 3 and BLEND_ZERO or BLEND_ONE, BLENDFUNC_ADD,
				BLEND_ZERO, BLEND_ONE, BLENDFUNC_ADD)
			mesh:Draw()
		end
		lastTime = now
	end

	return passes[1].mat, true, function(mesh)
		-- The ripple textures are RGB-only. Test depth, but never write it.
		render.OverrideDepthEnable(true, false)
		local ok, err = pcall(draw, mesh)
		render.OverrideBlend(false)
		render.OverrideDepthEnable(false, false)
		if not ok then error(err, 0) end
	end
end

