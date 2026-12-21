-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames/levels/pk3/sh_archive.lua
local minigames = DarkRP.Minigames
minigames.PK3 = minigames.PK3 or {}
local PK3 = minigames.PK3
-- ray.netb has an 8-bit continuation count and ~64 KiB blocks.
PK3.MaxArchiveBytes = 16 * 1024 * 1024 - 65536
local maxEntry, maxTotal = 32 * 1024 * 1024, 96 * 1024 * 1024
local floor = math.floor

local function tree(lengths, allowSingle)
	local counts, nextCode, symbols = {}, {}, {}
	for _, width in ipairs(lengths) do counts[width] = (counts[width] or 0) + 1 end
	local code = 0
	for width = 1, 15 do
		code = (code + (width == 1 and 0 or counts[width - 1] or 0)) * 2
		assert(code + (counts[width] or 0) <= 2 ^ width, "Invalid DEFLATE tree")
		nextCode[width] = code
	end
	assert(code + (counts[15] or 0) == 32768 or allowSingle and (counts[1] or 0) + (counts[0] or 0) == #lengths, "Incomplete DEFLATE tree")
	for index, width in ipairs(lengths) do
		if width > 0 then
			symbols[2 ^ width + nextCode[width]] = index - 1
			nextCode[width] = nextCode[width] + 1
		end
	end
	return symbols
end

local widths, distWidths = {}, {}
for i = 0, 287 do widths[i + 1] = i < 144 and 8 or i < 256 and 9 or i < 280 and 7 or 8 end
for i = 1, 32 do distWidths[i] = 5 end
local fixed, fixedDist = tree(widths), tree(distWidths)
local order = {16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15}
local lengthBase = {3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258}
local unpack = unpack or table.unpack

local function inflate(bytes, first, packed, size)
	local pos, stop, bits, count = first, first + packed, 0, 0
	local function read(n)
		while count < n do
			assert(pos < stop, "Truncated DEFLATE stream")
			bits = bits + bytes:byte(pos) * 2 ^ count
			pos, count = pos + 1, count + 8
		end
		local scale = 2 ^ n
		local value = bits % scale
		bits, count = floor(bits / scale), count - n
		return value
	end
	local function decode(symbols)
		local code = 1
		for _ = 1, 15 do
			code = code * 2 + read(1)
			if symbols[code] then return symbols[code] end
		end
		error("Invalid DEFLATE code")
	end
	local window, chunks, total, blocks = {}, {}, 0, 0
	local function emit(byte)
		local index = total % 32768 + 1
		window[index], total = byte, total + 1
		if index % 512 == 0 then chunks[#chunks + 1] = string.char(unpack(window, index - 511, index)) end
	end
	local final
	repeat
		blocks = blocks + 1
		assert(blocks <= 32768, "Too many DEFLATE blocks")
		final = read(1) == 1
		local kind = read(2)
		if kind == 0 then
			bits, count = 0, 0
			local length = read(16)
			assert(length + read(16) == 65535 and total + length <= size and pos + length <= stop, "Invalid stored block")
			for i = pos, pos + length - 1 do emit(bytes:byte(i)) end
			pos = pos + length
		else
			assert(kind ~= 3, "Invalid DEFLATE block type")
			local literals, distances = fixed, fixedDist
			if kind == 2 then
				local nl, nd, nc = read(5) + 257, read(5) + 1, read(4) + 4
				assert(nl <= 286 and nd <= 32, "Invalid DEFLATE alphabet")
				local widths = {}
				for i = 1, 19 do widths[i] = 0 end
				for i = 1, nc do widths[order[i] + 1] = read(3) end
				local alphabet, lengths = tree(widths), {}
				while #lengths < nl + nd do
					local symbol = decode(alphabet)
					local value, run = symbol, 1
					if symbol == 16 then value, run = lengths[#lengths], read(2) + 3
					elseif symbol == 17 then value, run = 0, read(3) + 3
					elseif symbol == 18 then value, run = 0, read(7) + 11 end
					assert(value and #lengths + run <= nl + nd, "Invalid DEFLATE repeat")
					for _ = 1, run do lengths[#lengths + 1] = value end
				end
				assert(lengths[257] > 0, "Missing DEFLATE end code")
				local distanceLengths = {}
				for i = 1, nd do distanceLengths[i], lengths[nl + i] = lengths[nl + i], nil end
				literals, distances = tree(lengths, true), tree(distanceLengths, true)
			end
			while true do
				local symbol = decode(literals)
				if symbol == 256 then break end
				if symbol < 256 then
					assert(total < size, "DEFLATE output exceeds size")
					emit(symbol)
				else
					assert(symbol <= 285, "Invalid DEFLATE length code")
					local extra = symbol == 285 and 0 or math.max(0, floor((symbol - 261) / 4))
					local length = lengthBase[symbol - 256] + read(extra)
					local dc = decode(distances)
					assert(dc < 30, "Invalid DEFLATE distance code")
					local distanceBits = math.max(0, floor(dc / 2) - 1)
					local distance = dc < 4 and dc + 1 or (2 + dc % 2) * 2 ^ distanceBits + 1 + read(distanceBits)
					assert(distance <= total and total + length <= size, "Invalid DEFLATE copy")
					for _ = 1, length do emit(window[(total - distance) % 32768 + 1]) end
				end
			end
		end
	until final
	assert(total == size and pos == stop, "Incorrect DEFLATE size")
	local tail = total % 512
	if tail > 0 then
		local last = (total - 1) % 32768 + 1
		chunks[#chunks + 1] = string.char(unpack(window, last - tail + 1, last))
	end
	return table.concat(chunks)
end

local function uint(bytes, pos, width)
	assert(pos >= 1 and pos + width - 1 <= #bytes, "Truncated ZIP field")
	local value = 0
	for i = pos + width - 1, pos, -1 do value = value * 256 + bytes:byte(i) end
	return value
end

local function safePath(path)
	return type(path) == "string" and #path > 0 and #path <= 240 and not path:find("[%c:\\]")
		and not path:find("^/") and not path:find("//", 1, true) and not ("/" .. path .. "/"):find("/%.%./")
		and not ("/" .. path .. "/"):find("/%./")
end

function PK3.ValidKey(hash, path)
	return type(hash) == "string" and #hash == 64 and hash:match("^[a-f0-9]+$") ~= nil
		and safePath(path) and path == path:lower() and path:sub(-4) == ".bsp"
end

local function checked(fn, ...)
	local ok, value = pcall(fn, ...)
	if ok then return value end
	return nil, tostring(value):match(":%d+: (.*)$") or tostring(value)
end

local function readEntry(self, path)
	assert(safePath(path), "Invalid ZIP path")
	local entry = assert(self.entries[path:lower()], "Missing ZIP entry")
	local bytes
	if entry.method == 8 then bytes = inflate(self.bytes, entry.first, entry.packed, entry.size)
	else bytes = self.bytes:sub(entry.first, entry.first + entry.size - 1) end
	assert(tonumber(util.CRC(bytes)) == entry.crc, "ZIP checksum mismatch")
	return bytes
end

local function read(self, path)
	return checked(readEntry, self, path)
end

local function open(bytes)
	assert(type(bytes) == "string" and #bytes <= PK3.MaxArchiveBytes, "Invalid PK3 size")
	local ending
	for i = #bytes - 21, math.max(1, #bytes - 65557), -1 do
		if bytes:byte(i) == 80 and bytes:sub(i, i + 3) == "PK\5\6" and i + 21 + uint(bytes, i + 20, 2) == #bytes then ending = i break end
	end
	assert(ending and uint(bytes, ending + 4, 4) == 0, "Missing or split ZIP directory")
	local count, directory = uint(bytes, ending + 10, 2), uint(bytes, ending + 16, 4) + 1
	assert(count <= 4096 and count == uint(bytes, ending + 8, 2) and directory + uint(bytes, ending + 12, 4) == ending, "Invalid ZIP directory")
	local entries, ranges, names, pos, total = {}, {}, {}, directory, 0
	for _ = 1, count do
		assert(bytes:sub(pos, pos + 3) == "PK\1\2" and uint(bytes, pos + 34, 2) == 0, "Invalid ZIP entry")
		local flags, method = uint(bytes, pos + 8, 2), uint(bytes, pos + 10, 2)
		local crc, packed, size = uint(bytes, pos + 16, 4), uint(bytes, pos + 20, 4), uint(bytes, pos + 24, 4)
		local nameLength, offset = uint(bytes, pos + 28, 2), uint(bytes, pos + 42, 4) + 1
		local name = bytes:sub(pos + 46, pos + 45 + nameLength)
		pos = pos + 46 + nameLength + uint(bytes, pos + 30, 2) + uint(bytes, pos + 32, 2)
		local path = name:lower()
		assert(pos <= ending and safePath(path) and not names[path], "Invalid or duplicate ZIP path")
		names[path] = true
		assert((method == 8 or method == 0 and size == packed) and flags % 2 == 0 and flags % 2048 < 16 and flags < 4096, "Unsupported ZIP encoding")
		total = total + size
		assert(size <= maxEntry and total <= maxTotal, "PK3 expanded size exceeds limit")
		assert(bytes:sub(offset, offset + 3) == "PK\3\4" and uint(bytes, offset + 6, 2) == flags and uint(bytes, offset + 8, 2) == method, "Invalid ZIP local header")
		local first = offset + 30 + nameLength + uint(bytes, offset + 28, 2)
		local after = first + packed
		assert(after <= directory and uint(bytes, offset + 26, 2) == nameLength and bytes:sub(offset + 30, offset + 29 + nameLength) == name, "Invalid ZIP local entry")
		local sizes = offset + 14
		if flags % 16 >= 8 then
			sizes = after
			if bytes:sub(sizes, sizes + 3) == "PK\7\8" then sizes = sizes + 4 end
			after = sizes + 12
		end
		assert(after <= directory and uint(bytes, sizes, 4) == crc and uint(bytes, sizes + 4, 4) == packed and uint(bytes, sizes + 8, 4) == size, "Inconsistent ZIP sizes")
		ranges[#ranges + 1] = {offset, after}
		if path:sub(-1) ~= "/" then entries[path] = {method = method, crc = crc, size = size, packed = packed, first = first} end
	end
	assert(pos == ending, "ZIP directory size mismatch")
	table.sort(ranges, function(a, b) return a[1] < b[1] end)
	for i = 2, #ranges do assert(ranges[i - 1][2] <= ranges[i][1], "Overlapping ZIP entries") end
	return {entries = entries, bytes = bytes, Read = read}
end

function PK3.Open(bytes)
	return checked(open, bytes)
end

function PK3.DecodeMap(bytes, path)
	local archive, reason = PK3.Open(bytes)
	if not archive then return nil, reason end
	if not path then
		for name in pairs(archive.entries) do
			if name:sub(-4) == ".bsp" then
				if path then return nil, "Select a BSP path" end
				path = name
			end
		end
	end
	if not safePath(path) or path:lower():sub(-4) ~= ".bsp" then return nil, "Invalid BSP path" end
	local data, reason = archive:Read(path)
	if not data then return nil, reason end
	local ok, map, reason = pcall(PK3.Parse, data)
	if not ok or not map then return nil, reason or "Invalid BSP" end
	map.bspPath, map.data = path:lower(), data
	return map, archive
end

-- At most two parsed maps in each realm: pin the live level while staging a replacement.
local cache = PK3.cache or {}
PK3.cache = cache
function PK3.Cached(hash, path)
	for _, entry in ipairs(cache) do
		if entry.hash == hash and entry.path == path then return entry end
	end
end

function PK3.GetMap(hash, path)
	local entry = PK3.Cached(hash, path)
	if entry then return entry.map end
	return nil, "PK3 map not cached"
end

function PK3.Store(entry)
	local match = minigames.GetActive()
	local source = match and match.levelSnapshot and match.levelSnapshot.provenance
	local removed
	if #cache >= 2 then
		local oldest = cache[1]
		local pinned = source and source.hash == oldest.hash and source.bspPath == oldest.path
		removed = table.remove(cache, pinned and 2 or 1)
	end
	table.insert(cache, entry)
	return removed
end

