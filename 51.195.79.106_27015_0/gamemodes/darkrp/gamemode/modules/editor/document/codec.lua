-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/editor/document/codec.lua
local codec = {}
local maxDepth, maxNodes, defaultMaxBytes = 32, 32768, 262144

-- All entry points throw on invalid input. Limits apply per operation, not per branch.
-- JSON uses {version = 1, scene = string?, map = string?, data = taggedValue}.
-- ToJSON(value, metadata?) and FromJSON(text, maxBytes?) are always data-only;
-- FromJSON returns value, metadata. ParseJSON returns the checked raw JSON table.
-- JSON null is rejected: the engine otherwise drops it, hiding fields/array holes.
local function finite(value)
	return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function scalar(value)
	local valueType = type(value)
	assert(valueType == "string" or valueType == "boolean" or finite(value), "Invalid scalar or table key")
end

local function state()
	return {seen = {}, nodes = 0}
end

local function visit(context, value, depth)
	assert(depth <= maxDepth, "Codec depth budget exceeded")
	context.nodes = context.nodes + 1
	assert(context.nodes <= maxNodes, "Codec node budget exceeded")
	if type(value) ~= "table" then return end
	assert(not context.seen[value], "Aliased or cyclic table")
	assert(getmetatable(value) == nil or isvector(value) or isangle(value) or IsColor(value), "Unsupported table metatable")
	context.seen[value] = true
end

local function fields(value, allowed)
	assert(type(value) == "table", "Expected table")
	assert(getmetatable(value) == nil, "Unsupported table metatable")
	for key in pairs(value) do
		assert(allowed[key], "Unknown field: " .. tostring(key))
	end
end

local function array(value, context, depth, expected)
	assert(type(value) == "table", "Expected array")
	assert(getmetatable(value) == nil, "Unsupported array metatable")
	visit(context, value, depth)
	local count = 0
	for key in pairs(value) do
		assert(finite(key) and key >= 1 and key % 1 == 0, "Invalid array key")
		count = count + 1
	end

	assert(count == #value, "Sparse array")
	for index = 1, count do assert(rawget(value, index) ~= nil, "Sparse array") end
	assert(not expected or count == expected, "Invalid tuple length")
	return count
end

local function codeTag(tag, layer)
	assert(layer, "Code requires an explicit code layer")
	assert(tag.kind == "code" or tag.kind == "callback", "Unknown value kind")
	fields(tag, tag.kind == "code" and {kind = true, value = true, base = true} or {kind = true, value = true})
	assert(type(tag.value) == "string", "Invalid code payload")
	assert(tag.base == nil or type(tag.base) == "string", "Invalid code base")
end

local keyOrder = {number = 1, string = 2, boolean = 3}
local function sortedKeys(value)
	local keys = {}
	for key in pairs(value) do
		scalar(key)
		table.insert(keys, key)
		assert(#keys <= maxNodes, "Codec node budget exceeded")
	end

	table.sort(keys, function(first, second)
		local firstType, secondType = type(first), type(second)
		if firstType ~= secondType then return keyOrder[firstType] < keyOrder[secondType] end
		if firstType == "boolean" then return not first and second end
		return first < second
	end)
	return keys
end

local function encode(value, layer, context, depth)
	visit(context, value, depth)
	local kind, payload
	if isvector(value) then
		kind, payload = "vector", {value.x, value.y, value.z}
	elseif isangle(value) then
		kind, payload = "angle", {value.p, value.y, value.r}
	elseif IsColor(value) then
		kind, payload = "color", {value.r, value.g, value.b, value.a}
	end

	if kind then
		visit(context, payload, depth)
		local count = kind == "color" and 4 or 3
		for index = 1, count do assert(finite(payload[index]), "Invalid native scalar") end
		return {kind = kind, value = payload}
	end

	local valueType = type(value)
	if valueType == "string" or valueType == "number" or valueType == "boolean" then
		scalar(value)
		return {kind = valueType, value = value}
	end

	if valueType == "function" then
		assert(layer and type(layer.Encode) == "function", "Code requires an explicit code layer")
		local tag = layer:Encode(value)
		assert(type(tag) == "table" and getmetatable(tag) == nil, "Invalid code tag")
		codeTag(tag, layer)
		return {kind = tag.kind, value = tag.value, base = tag.base}
	end

	assert(valueType == "table", "Unsupported value type: " .. valueType)
	local entries = {}
	visit(context, entries, depth)
	for _, key in ipairs(sortedKeys(value)) do
		local entry = {key = key}
		visit(context, entry, depth)
		entry.value = encode(value[key], layer, context, depth + 1)
		table.insert(entries, entry)
	end
	return {kind = "table", value = entries}
end

local function decode(tag, layer, context, depth, materialize)
	assert(type(tag) == "table", "Expected value tag")
	visit(context, tag, depth)
	local kind, value = tag.kind, tag.value
	assert(type(kind) == "string", "Missing value kind")
	if kind == "code" or kind == "callback" then
		codeTag(tag, layer)
		assert(type(layer.Decode) == "function", "Invalid code layer")
		if not materialize then return end
		local callback = layer:Decode(tag)
		assert(type(callback) == "function", "Code layer must return a function")
		return callback
	end

	fields(tag, {kind = true, value = true})
	if kind == "string" or kind == "number" or kind == "boolean" then
		assert(type(value) == kind, "Invalid scalar tag")
		scalar(value)
		return value
	end

	if kind == "vector" or kind == "angle" or kind == "color" then
		local count = array(value, context, depth, kind == "color" and 4 or 3)
		for index = 1, count do assert(finite(value[index]), "Invalid native scalar") end
		if not materialize then return end
		if kind == "vector" then return Vector(value[1], value[2], value[3]) end
		if kind == "angle" then return Angle(value[1], value[2], value[3]) end
		return Color(value[1], value[2], value[3], value[4])
	end

	assert(kind == "table", "Unknown value kind: " .. kind)
	local count = array(value, context, depth)
	local output, keys = {}, {}
	for index = 1, count do
		local entry = value[index]
		visit(context, entry, depth)
		fields(entry, {key = true, value = true})
		scalar(entry.key)
		assert(not keys[entry.key], "Duplicate entry key: " .. tostring(entry.key))
		keys[entry.key] = true
		local child = decode(entry.value, layer, context, depth + 1, materialize)
		if materialize then output[entry.key] = child end
	end
	return output
end

function codec.Encode(value, codeLayer)
	return encode(value, codeLayer, state(), 0)
end

function codec.Decode(tag, codeLayer)
	-- Validate the entire tree before an explicit layer can run any callbacks.
	decode(tag, codeLayer, state(), 0, false)
	return decode(tag, codeLayer, state(), 0, true)
end

local function numberLiteral(value)
	return string.format("%.17g", value)
end

local function literal(value)
	if type(value) == "string" then return string.format("%q", value) end
	if type(value) == "number" then return numberLiteral(value) end
	return tostring(value)
end

local function exportTag(tag, depth)
	local kind, value = tag.kind, tag.value
	if kind == "string" or kind == "number" or kind == "boolean" then return literal(value) end
	if kind ~= "table" then
		local values = {}
		for _, component in ipairs(value) do table.insert(values, numberLiteral(component)) end
		local constructor = ({vector = "Vector", angle = "Angle", color = "Color"})[kind]
		return constructor .. "(" .. table.concat(values, ", ") .. ")"
	end

	local lines = {"{"}
	for _, entry in ipairs(value) do
		table.insert(lines, string.rep("\t", depth + 1) .. "[" .. literal(entry.key) .. "] = " .. exportTag(entry.value, depth + 1) .. ",")
	end
	table.insert(lines, string.rep("\t", depth) .. "}")
	return table.concat(lines, "\n")
end

function codec.Export(value)
	return "return " .. exportTag(codec.Encode(value), 0) .. "\n"
end

local function utf8(codepoint)
	if codepoint < 128 then return string.char(codepoint) end
	if codepoint < 2048 then return string.char(192 + math.floor(codepoint / 64), 128 + codepoint % 64) end
	if codepoint < 65536 then
		return string.char(224 + math.floor(codepoint / 4096), 128 + math.floor(codepoint / 64) % 64, 128 + codepoint % 64)
	end

	return string.char(240 + math.floor(codepoint / 262144), 128 + math.floor(codepoint / 4096) % 64,
		128 + math.floor(codepoint / 64) % 64, 128 + codepoint % 64)
end

function codec.ParseJSON(text, maxBytes)
	maxBytes = maxBytes or defaultMaxBytes
	assert(finite(maxBytes) and maxBytes >= 1 and maxBytes % 1 == 0, "Invalid JSON byte budget")
	assert(type(text) == "string" and #text <= maxBytes, "JSON byte budget exceeded")
	local position, nodes, length = 1, 0, #text
	local function whitespace()
		while text:sub(position, position):match("[ \t\r\n]") do position = position + 1 end
	end
	local function hex()
		local digits = text:sub(position, position + 3)
		assert(#digits == 4 and digits:match("^%x%x%x%x$"), "Invalid Unicode escape")
		position = position + 4
		return tonumber(digits, 16)
	end
	local escapes = {['"'] = '"', ['\\'] = '\\', ['/'] = '/', b = '\b', f = '\f', n = '\n', r = '\r', t = '\t'}
	local function jsonString()
		assert(text:sub(position, position) == '"', "Expected JSON string")
		position = position + 1
		local chunks = {}
		while position <= length do
			local byte = text:byte(position)
			position = position + 1
			if byte == 34 then return table.concat(chunks) end
			assert(byte >= 32, "Control byte in JSON string")
			if byte == 92 then
				local escape = text:sub(position, position)
				position = position + 1
				if escape == "u" then
					local codepoint = hex()
					if codepoint >= 55296 and codepoint <= 56319 then
						assert(text:sub(position, position + 1) == "\\u", "Missing low surrogate")
						position = position + 2
						local low = hex()
						assert(low >= 56320 and low <= 57343, "Invalid low surrogate")
						codepoint = 65536 + (codepoint - 55296) * 1024 + low - 56320
					else
						assert(codepoint < 56320 or codepoint > 57343, "Unexpected low surrogate")
					end
					table.insert(chunks, utf8(codepoint))
				else
					assert(escapes[escape], "Invalid JSON escape")
					table.insert(chunks, escapes[escape])
				end
			elseif byte >= 128 then
				local count = byte >= 194 and byte <= 223 and 1 or byte >= 224 and byte <= 239 and 2 or byte >= 240 and byte <= 244 and 3
				assert(count, "Invalid UTF-8")
				local codepoint = byte % (2 ^ (6 - count))
				for offset = 0, count - 1 do
					local continuation = text:byte(position + offset)
					assert(continuation and continuation >= 128 and continuation <= 191, "Invalid UTF-8")
					codepoint = codepoint * 64 + continuation - 128
				end
				assert(codepoint >= ({128, 2048, 65536})[count] and codepoint <= 1114111
					and (codepoint < 55296 or codepoint > 57343), "Invalid UTF-8 codepoint")
				table.insert(chunks, text:sub(position - 1, position + count - 1))
				position = position + count
			else
				table.insert(chunks, string.char(byte))
			end
		end
		error("Unterminated JSON string")
	end
	local parseValue
	parseValue = function(depth)
		assert(depth <= 128, "JSON depth budget exceeded")
		nodes = nodes + 1
		assert(nodes <= 60000, "JSON node budget exceeded")
		whitespace()
		local token = text:sub(position, position)
		if token == '"' then jsonString() return end
		if token == "{" or token == "[" then
			local object, keys = token == "{", {}
			local closing = object and "}" or "]"
			position = position + 1
			whitespace()
			if text:sub(position, position) == closing then position = position + 1 return end
			while true do
				if object then
					local key = jsonString()
					assert(not keys[key], "Duplicate JSON object key: " .. key)
					keys[key] = true
					whitespace()
					assert(text:sub(position, position) == ":", "Expected JSON colon")
					position = position + 1
				end
				parseValue(depth + 1)
				whitespace()
				local separator = text:sub(position, position)
				position = position + 1
				if separator == closing then return end
				assert(separator == ",", "Expected JSON separator")
				whitespace()
			end
		end

		for _, keyword in ipairs({"true", "false"}) do
			if text:sub(position, position + #keyword - 1) == keyword then position = position + #keyword return end
		end

		-- Match only JSON's number grammar, then require a delimiter in the caller.
		local start = position
		if token == "-" then position = position + 1 end
		if text:sub(position, position) == "0" then
			position = position + 1
		else
			assert(text:sub(position, position):match("[1-9]"), "Invalid JSON value (null is unsupported)")
			repeat position = position + 1 until not text:sub(position, position):match("%d")
		end

		if text:sub(position, position) == "." then
			position = position + 1
			assert(text:sub(position, position):match("%d"), "Invalid JSON fraction")
			repeat position = position + 1 until not text:sub(position, position):match("%d")
		end

		if text:sub(position, position):match("[eE]") then
			position = position + 1
			if text:sub(position, position):match("[+-]") then position = position + 1 end
			assert(text:sub(position, position):match("%d"), "Invalid JSON exponent")
			repeat position = position + 1 until not text:sub(position, position):match("%d")
		end

		assert(finite(tonumber(text:sub(start, position - 1))), "Nonfinite JSON number")
	end
	parseValue(0)
	whitespace()
	assert(position == length + 1, "Trailing JSON content")
	local value = util.JSONToTable(text, false, true)
	assert(type(value) == "table", "Engine rejected JSON document")
	return value
end

local function metadataFields(metadata)
	fields(metadata, {scene = true, map = true, editorCamera = true})
	assert(metadata.scene == nil or type(metadata.scene) == "string", "Invalid scene metadata")
	assert(metadata.map == nil or type(metadata.map) == "string", "Invalid map metadata")
	local camera = metadata.editorCamera
	if camera == nil then return end
	fields(camera, {x = true, y = true, z = true, pitch = true, yaw = true, roll = true})
	for _, axis in ipairs({"x", "y", "z", "pitch", "yaw", "roll"}) do
		assert(finite(camera[axis]) and math.abs(camera[axis]) <= 32768, "Invalid editor camera metadata")
	end
end

function codec.ToJSON(value, metadata)
	metadata = metadata or {}
	metadataFields(metadata)
	local text = util.TableToJSON({version = 1, scene = metadata.scene, map = metadata.map,
		editorCamera = metadata.editorCamera, data = codec.Encode(value)}, true)
	assert(type(text) == "string", "JSON encoding failed")
	return text
end

function codec.FromJSON(text, maxBytes)
	local document = codec.ParseJSON(text, maxBytes)
	fields(document, {version = true, scene = true, map = true, editorCamera = true, data = true})
	assert(document.version == 1, "Unsupported document version")
	local metadata = {scene = document.scene, map = document.map, editorCamera = document.editorCamera}
	metadataFields(metadata)
	return codec.Decode(document.data), metadata
end

return codec

