-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/cl_materials.lua
local pk3 = DarkRP.Minigames.PK3
local floor = math.floor
local root = "minigames_pk3_images/"
local refs = pk3.RenderImageRefs or {}
pk3.RenderImageRefs = refs

-- Material() imports PNG/JPEG from DATA. Never use an archive-controlled name
-- on disk, and keep each source available until its last renderer is gone.
local function importImage(owner, bytes, extension, clamp)
	local path = root .. util.SHA256(bytes) .. (clamp and "_c" or "") .. extension
	if not owner.files[path] then
		if not refs[path] then file.Write(path, bytes) end
		owner.files[path] = true
		refs[path] = (refs[path] or 0) + 1
	end

	local mat = Material("../data/" .. path, clamp and "smooth mips" or "smooth mips noclamp")
	local tex = mat:GetTexture("$basetexture")
	assert(not mat:IsError() and tex and not tex:IsError(), "Cannot load PK3 image " .. path)
	return tex
end

local function uint32(num)
	return string.char(floor(num / 16777216) % 256, floor(num / 65536) % 256, floor(num / 256) % 256, num % 256)
end

local function chunk(name, data)
	local body = name .. data
	return uint32(#data) .. body .. uint32(tonumber(util.CRC(body)))
end

-- FBSP v1 pages are RGB24, 512x512. Encode as PNG with stored zlib blocks;
-- no render target, pixel-by-pixel GPU writes, or native codec dependency.
local function lightmapPNG(rgb)
	local blocks, a, b = {"\120\1"}, 1, 0
	for row = 0, 511 do
		local line = "\0" .. rgb:sub(row * 1536 + 1, (row + 1) * 1536)
		for i = 1, #line do
			a = a + line:byte(i)
			b = b + a
		end
		a, b = a % 65521, b % 65521
		table.insert(blocks, string.char(row == 511 and 1 or 0, 1, 6, 254, 249) .. line)
	end
	table.insert(blocks, uint32(b * 65536 + a))
	return "\137PNG\r\n\26\n" .. chunk("IHDR", uint32(512) .. uint32(512) .. "\8\2\0\0\0")
		.. chunk("IDAT", table.concat(blocks)) .. chunk("IEND", "")
end

local function big16(data, index)
	local high, low = data:byte(index, index + 1)
	if low then return high * 256 + low end
end

local function dimensions(bytes, ext)
	if ext == ".png" then
		if #bytes < 33 or bytes:sub(1, 16) ~= "\137PNG\r\n\26\n\0\0\0\13IHDR" then return end
		return big16(bytes, 17) * 65536 + big16(bytes, 19), big16(bytes, 21) * 65536 + big16(bytes, 23)
	end

	if bytes:sub(1, 2) ~= "\255\216" then return end
	local pos = 3
	while bytes:byte(pos) == 255 do
		pos = pos + 1
		local marker = bytes:byte(pos)
		if marker ~= 255 then
			local length = big16(bytes, pos + 1)
			if not length or length < 2 or pos + length > #bytes then return end
			if marker == 192 or marker == 193 or marker == 194 then return big16(bytes, pos + 6), big16(bytes, pos + 4) end
			if marker == 218 then return end
			pos = pos + length + 1
		end
	end
end

local function parseScripts(archive, shaders)
	local wanted, scripts, defs = {}, {}, {}
	for _, shader in ipairs(shaders) do wanted[shader.name:lower()] = true end
	for path in pairs(archive.entries) do
		if path:match("^scripts/.+%.shader$") then table.insert(scripts, path) end
	end
	table.sort(scripts)
	local total = 0
	for _, path in ipairs(scripts) do
		total = total + archive.entries[path].size
		assert(total <= 2097152, "PK3 shader text limit exceeded")
		local data = assert(archive:Read(path)):lower():gsub("//[^\r\n]*", ""):gsub("/%*.-%*/", "")
		local depth, name, def, stage = 0
		for line in data:gsub("([{}])", "\n%1\n"):gmatch("[^\r\n]+") do
			local cmd, arg, arg2, arg3 = line:match('^%s*([^%s"]+)%s*"?([^%s"]*)"?%s*([^%s"]*)%s*([^%s"]*)')
			if cmd == "{" then
				depth = depth + 1
				if depth == 1 and wanted[name] then
					def = {stages = {}}
					defs[name] = def
				elseif depth == 2 and def then
					assert(#def.stages < 64, "PK3 shader stage limit exceeded")
					stage = {}
				end
			elseif cmd == "}" then
				if depth == 2 and stage then table.insert(def.stages, stage) end
				if depth == 2 and stage and stage.image and stage.image:sub(1, 1) ~= "$" then
					if not def.base then def.base = stage elseif stage.add and not def.glow then def.glow = stage end
				end
				if depth == 2 then stage = nil end
				if depth == 1 then def, name = nil, nil end
				depth = math.max(0, depth - 1)
			elseif depth == 0 and cmd then
				name = cmd
			elseif def and depth == 1 then
				if cmd == "qer_editorimage" then def.editor = arg end
				if cmd == "q3map_surfacelight" then def.emitter = (tonumber(arg) or 0) > 0 end
				if cmd == "surfaceparm" and arg == "water" then def.water = true end
				if cmd == "surfaceparm" and arg == "nodraw" then def.skip = true end
				if cmd == "surfaceparm" and arg == "trans" then def.trans = true end
				if cmd == "cull" and (arg == "none" or arg == "disable" or arg == "twosided") then def.nocull = true end
			elseif stage and depth == 2 then
				if cmd == "map" then stage.map = true end
				if cmd == "rgbgen" then stage.rgb = arg end
				if cmd == "tcmod" and arg == "scale" then stage.scaleX, stage.scaleY = tonumber(arg2), tonumber(arg3) end
				if cmd == "tcmod" and arg == "scroll" then stage.scrollX, stage.scrollY = tonumber(arg2), tonumber(arg3) end
				if cmd == "map" or cmd == "clampmap" or cmd == "material" or cmd == "diffusemap" then stage.image = arg ~= "" and arg or name end
				if cmd == "animmap" then stage.image = arg2 end -- static first frame
				if cmd == "clampmap" then stage.clamp = true end
				if cmd == "alphafunc" then stage.cutout = true end
				if cmd == "blendfunc" then
					stage.src, stage.dst = arg, arg2
					stage.add = arg == "add" or (arg == "gl_one" and arg2 == "gl_one")
					stage.blend = arg == "blend" or arg == "gl_src_alpha"
				end
			end
		end
	end
	return defs
end

local extensions = {".png", ".jpg", ".jpeg"}
function pk3.RenderAssets(owner, archive, map, hash)
	file.CreateDir(root:sub(1, -2))
	local defs = parseScripts(archive, map.shaders)
	local textures, materials, pages = {}, {}, {}
	local pixels, images = 0, 0
	local function getImage(name, clamp)
		if not name then return end
		local stem = name:gsub("%.[%w]+$", "")
		for _, ext in ipairs(extensions) do
			local path = stem .. ext
			local entry = archive.entries[path]
			if entry then
				local key = path .. tostring(clamp)
				if textures[key] then return textures[key] end
				assert(entry.size <= 8388608, "Oversized PK3 image: " .. path)
				local bytes = assert(archive:Read(path))
				local w, h = dimensions(bytes, ext)
				assert(w and h and w > 0 and h > 0 and w <= 4096 and h <= 4096, "Invalid PK3 image: " .. path)
				pixels, images = pixels + w * h, images + 1
				assert(pixels <= 33554432 and images <= 256, "PK3 texture budget exceeded")
				textures[key] = importImage(owner, bytes, ext == ".jpeg" and ".jpg" or ext, clamp)
				return textures[key]
			end
		end
	end

	local function getMaterial(shaderId, lit)
		local shader = map.shaders[shaderId]
		local name = shader.name:lower()
		local def = defs[name] or {}
		if def.skip or bit.band(shader.flags, 128 + 512) ~= 0 or name == "noshader" then return end
		local key = shaderId .. tostring(lit)
		local cached = materials[key]
		if cached then return cached.mat, cached.transparent, cached.draw end

		if def.water and pk3.WaterMaterial then
			local mat, transparent, draw = pk3.WaterMaterial(hash, name, def, getImage)
			if mat then
				materials[key] = {mat = mat, transparent = transparent, draw = draw}
				return mat, transparent, draw
			end
		end

		local base = def.base or {}
		-- A single plain emitter map displays its own RGB, not the FBSP vertex lighting.
		-- Its opaque metal frame is part of the image (phonograph), not a black alpha mask.
		local lamp = def.emitter and #def.stages == 1 and base.map and not base.src and (not base.rgb or base.rgb == "identity")
		local texture = getImage(base.image or name, base.clamp) or getImage(def.editor) or getImage(name)
		local hdrTrim = lit and not lamp and map.bspPath == "maps/bipbeta2.bsp" and render.GetHDREnabled()
		local params = {
			["$color"] = hdrTrim and "[0.72 0.72 0.72]" or "[0.92 0.92 0.92]",
			["$basetexture"] = "concrete/concretefloor001a",
			["$vertexcolor"] = (lit or lamp) and "0" or "1",
			["$nocull"] = def.nocull and "1" or "0",
			["$translucent"] = (base.blend or def.trans) and not base.cutout and "1" or "0",
			["$alphatest"] = base.cutout and "1" or "0",
			["$additive"] = base.add and "1" or "0",
		}
		local glow = def.glow and getImage(def.glow.image, def.glow.clamp)
		if glow then
			params["$detail"] = "color/white"
			params["$detailscale"] = "1"
			params["$detailblendmode"] = "5" -- additive self-illumination
		end
		local prefix = hdrTrim and "mg_pk3_hdr_" or "mg_pk3_v2_"
		local mat = CreateMaterial(prefix .. util.SHA256(hash .. name .. tostring(lit)), lit and not lamp and "LightmappedGeneric" or "UnlitGeneric", params)
		if texture then mat:SetTexture("$basetexture", texture) end
		if glow then mat:SetTexture("$detail", glow) end
		mat:Recompute()
		local transparent = base.add or (base.blend or def.trans) and not base.cutout
		materials[key] = {mat = mat, transparent = transparent}
		return mat, transparent
	end

	local function page(index)
		if not index then return end
		if pages[index] then return pages[index] end
		local size = 512 * 512 * 3
		assert(index >= 1 and index <= 32 and index * size <= #map.lightmaps, "Invalid FBSP lightmap page")
		pages[index] = importImage(owner, lightmapPNG(map.lightmaps:sub((index - 1) * size + 1, index * size)), ".png", true)
		return pages[index]
	end
	return getMaterial, page
end

function pk3.ReleaseRenderImages(owner)
	for path in pairs(owner.files) do
		refs[path] = refs[path] - 1
		if refs[path] == 0 then
			file.Delete(path)
			refs[path] = nil
		end
	end
	owner.files = {}
end

