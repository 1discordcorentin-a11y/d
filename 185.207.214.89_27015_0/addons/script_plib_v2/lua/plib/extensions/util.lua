-- oink.industries
-- lua source: addons/script_plib_v2/lua/plib/extensions/util.lua
--[[---------------------------------------------------------
   Name: Tracer(vecStart, vecEnd, pEntity, iAttachment, flVelocity, bWhiz, pCustomTracerName, iParticleID)
   Desc: Create a tracer effect
-----------------------------------------------------------]]
-- Tracer flags
TRACER_FLAG_WHIZ = 0x0001
TRACER_FLAG_USEATTACHMENT = 0x0002

TRACER_DONT_USE_ATTACHMENT = -1

function util.Tracer(vecStart, vecEnd, pEntity, iAttachment, flVelocity, bWhiz, pCustomTracerName, iParticleID)
	local data = EffectData()
	data:SetStart(vecStart)
	data:SetOrigin(vecEnd)
	data:SetEntity(pEntity)
	data:SetScale(flVelocity)

	if (iParticleID ~= nil) then
		data:SetHitBox(iParticleID)
	end

	local fFlags = data:GetFlags()

	-- Flags
	if bWhiz then
		fFlags = bit.bor(fFlags, TRACER_FLAG_WHIZ)
	end

	if (iAttachment ~= TRACER_DONT_USE_ATTACHMENT) then
		fFlags = bit.bor(fFlags, TRACER_FLAG_USEATTACHMENT)
		data:SetAttachment(iAttachment)
	end

	data:SetFlags(fFlags)

	-- Fire it off
	if pCustomTracerName then
		util.Effect(pCustomTracerName, data)
	else
		util.Effect("Tracer", data)
	end
end

function util.FindHullIntersection(tbl, tr)
	local iDist = 1e12
	tbl.output = nil
	local vSrc = tbl.start
	local vHullEnd = vSrc + (tr.HitPos - vSrc) * 2
	tbl.endpos = vHullEnd
	local tBounds = { tbl.mins, tbl.maxs }
	local trTemp = util.TraceLine(tbl)

	if (trTemp.Fraction ~= 1) then
		table.CopyFromTo(trTemp, tr)
		return tr
	end

	local trOutput

	for i = 1, 2 do
		for j = 1, 2 do
			for k = 1, 2 do
				tbl.endpos = Vector( vHullEnd.x + tBounds[i].x,
					vHullEnd.y + tBounds[j].y,
					vHullEnd.z + tBounds[k].z )

				local trTemp = util.TraceLine(tbl)

				if (trTemp.Fraction ~= 1) then
					local iHitDistSqr = (trTemp.HitPos - vSrc):LengthSqr()

					if (iHitDistSqr < iDist) then
						trOutput = trTemp
						iDist = iHitDistSqr
					end
				end
			end
		end
	end

	if (trOutput) then
		table.CopyFromTo(trOutput, tr)
	end

	return tr
end

--[[---------------------------------------------------------
	Find an empty Vector
-----------------------------------------------------------]]
local Vector 				= Vector
local ents_FindInSphere 	= ents.FindInSphere
local util_PointContents 	= util.PointContents

local badpoints = {
	[CONTENTS_SOLID] 		= true,
	[CONTENTS_MOVEABLE] 	= true,
	[CONTENTS_LADDER]		= true,
	[CONTENTS_PLAYERCLIP] 	= true,
	[CONTENTS_MONSTERCLIP] 	= true,
}

local function isempty(pos, area)
	if badpoints[util_PointContents(pos)] then
		return false
	end
	local entities = ents_FindInSphere(pos, area)
	for i = 1, #entities do
		if (entities[i]:GetClass() == 'prop_physics') or (entities[i]:IsPlayer() and entities[i]:Alive()) then
			return false
		end
	end
	return true
end

function util.FindEmptyPos(pos, area, steps)
	pos = Vector(pos.x, pos.y, pos.z)
	area = area or 35

	if isempty(pos, area) then
		return pos
	end

	for i = 1, (steps or 6) do
		local step = (i * 50)
		if isempty(Vector(pos.x + step, pos.y, pos.z), area) then
			pos.x = pos.x + step
			return pos
		elseif isempty(Vector(pos.x, pos.y + step, pos.z), area) then
			pos.y = pos.y + step
			return pos
		elseif isempty(Vector(pos.x, pos.y, pos.z + step), area) then
			pos.z = pos.z + step
			return pos
		end
	end

	return pos
end

local function compatibleDecoder(decode)
	return type(decode) == 'function' and debug.getinfo(decode, 'S').what == 'C'
		and decode('AAH+/w==') == '\0\1\254\255' and decode('TWE=') == 'Ma'
		and decode('Y W!Jj\n') == 'abc' and decode('TQ') == 'M'
		and decode('T=Q==') == 'M' and decode('') == ''
end

local ok, compatible = pcall(compatibleDecoder, util.Base64Decode)
if not ok or not compatible then
	local alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'
	local byte, floor, concat = string.byte, math.floor, table.concat
	local values, chars = {}, {}
	for i = 1, 64 do values[byte(alphabet, i)] = i - 1 end
	for i = 0, 255 do chars[i] = string.char(i) end

	function util.Base64Decode(data)
		local out, blocks = {}, {}
		local a, b, c
		local n = 0
		for i = 1, string.len(data) do
			local v = values[byte(data, i)]
			if v then
				if not a then
					a = v
				elseif not b then
					b = v
				elseif not c then
					c = v
				else
					out[n + 1] = chars[a * 4 + floor(b / 16)]
					out[n + 2] = chars[b % 16 * 16 + floor(c / 4)]
					out[n + 3] = chars[c % 4 * 64 + v]
					a, b, c = nil, nil, nil
					n = n + 3
					if n == 3072 then
						blocks[#blocks + 1] = concat(out)
						n = 0
					end
				end
			end
		end
		if b then
			n = n + 1
			out[n] = chars[a * 4 + floor(b / 16)]
		end
		if c then
			n = n + 1
			out[n] = chars[b % 16 * 16 + floor(c / 4)]
		end
		if #blocks == 0 then return concat(out) end
		blocks[#blocks + 1] = concat(out, '', 1, n)
		return concat(blocks)
	end
end

function resource.AddDir(dir, recursive)
	local files, folders = file.Find(dir .. '*', 'GAME')

	for k, v in ipairs(files) do
		resource.AddFile(dir .. v)
	end
	if (recursive == true) then
		for k, v in ipairs(folders) do
			resource.AddDir(dir .. v, recursive)
		end
	end
end

function IsValid(object)
	if (not object) then return false end

	local isvalid = object.IsValid
	if (not isvalid) then return false end

	return isvalid(object)
end
