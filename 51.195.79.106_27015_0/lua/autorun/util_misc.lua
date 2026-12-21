-- oink.industries
-- lua source: lua/autorun/util_misc.lua
local Entity = FindMetaTable("Entity")
local Player = FindMetaTable("Player")
local _Vector = FindMetaTable("Vector")

-- Perform a simple 2d vector to X axis projection
-- note: is fou want a different axis, you can simply x and y
-- level : number         X axis level
-- x1,y1,x2,y2 : number   vector coordinates
-- returns: x  : number   resulting positon on axis
function util.ProjectToAxis2D(level, x1, y1, x2, y2)
	local fc = (y1-level)/(y1-y2)
	return x2*fc+x1*(1-fc)
end

Player.__tostring = function(ent)
	return ent:IsValid() and ("Player [%d][%s]"):format(ent:UserID(), ent:Name()) or "Player [NULL]"
end

local ModelInfoCache = {}
function util.ModelInfo(path)
	if ModelInfoCache[path] == nil then
		local mdl = file.Open(path, "rb", "GAME")

		if mdl then
			local info = {}

			mdl:ReadLong() -- int id
			mdl:ReadLong() -- int version
			mdl:ReadLong() -- int checksum
			for n = 1, 64 do mdl:ReadByte() end -- char[64] name
			mdl:ReadLong() -- int dataLength
			mdl:ReadFloat() mdl:ReadFloat() mdl:ReadFloat() -- Vector eyeposition
			mdl:ReadFloat() mdl:ReadFloat() mdl:ReadFloat() -- Vector illumposition
			info.mins = Vector(mdl:ReadFloat(), mdl:ReadFloat(), mdl:ReadFloat()) -- Vector hull_min
			info.maxs = Vector(mdl:ReadFloat(), mdl:ReadFloat(), mdl:ReadFloat()) -- Vector hull_max

			mdl:Close()

			ModelInfoCache[path] = info
		else
			ModelInfoCache[path] = false
		end
	end

	return ModelInfoCache[path]
end

function util.LocalToWorldBBox(min, max, pos, ang)
	local points = {
		LocalToWorld(min, angle_zero, pos, ang),
		LocalToWorld(max, angle_zero, pos, ang),
		LocalToWorld(Vector(max.x, min.y, min.z), angle_zero, pos, ang),
		LocalToWorld(Vector(min.x, max.y, min.z), angle_zero, pos, ang),
		LocalToWorld(Vector(max.x, max.y, min.z), angle_zero, pos, ang),
		LocalToWorld(Vector(min.x, min.y, max.z), angle_zero, pos, ang),
		LocalToWorld(Vector(max.x, min.y, max.z), angle_zero, pos, ang),
		LocalToWorld(Vector(min.x, max.y, max.z), angle_zero, pos, ang),
	}
	local wmin, wmax = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
	for _, v in ipairs(points) do
		wmin.x = math.min(wmin.x, v.x)
		wmin.y = math.min(wmin.y, v.y)
		wmin.z = math.min(wmin.z, v.z)
		wmax.x = math.max(wmax.x, v.x)
		wmax.y = math.max(wmax.y, v.y)
		wmax.z = math.max(wmax.z, v.z)
	end
	return wmin, wmax
end

local result = {}
function util.TestSolid(trace, box1, box2) -- yes, magnificent
	trace.output = result

	trace.start = Vector(box1[1], box1[2], box1[3])
	trace.endpos = Vector(box2[1], box1[2], box1[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box1[1], box2[2], box1[3])
	trace.endpos = Vector(box2[1], box2[2], box1[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box1[1], box1[2], box2[3])
	trace.endpos = Vector(box2[1], box1[2], box2[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box1[1], box2[2], box2[3])
	trace.endpos = Vector(box2[1], box2[2], box2[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box1[1], box1[2], box1[3])
	trace.endpos = Vector(box1[1], box2[2], box1[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box2[1], box1[2], box1[3])
	trace.endpos = Vector(box2[1], box2[2], box1[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box1[1], box1[2], box2[3])
	trace.endpos = Vector(box1[1], box2[2], box2[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box2[1], box1[2], box2[3])
	trace.endpos = Vector(box2[1], box2[2], box2[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box1[1], box1[2], box1[3])
	trace.endpos = Vector(box1[1], box1[2], box2[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box2[1], box1[2], box1[3])
	trace.endpos = Vector(box2[1], box1[2], box2[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box1[1], box2[2], box1[3])
	trace.endpos = Vector(box1[1], box2[2], box2[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	trace.start = Vector(box2[1], box2[2], box1[3])
	trace.endpos = Vector(box2[1], box2[2], box2[3])
	util.TraceLine(trace)
	if result.Hit then return true end

	return false
end

function util.VectorRand2D()
	local θ = math.random() * math.pi * 2
	return Vector(math.cos(θ), math.sin(θ))
end
function _Vector:AddZ(z) -- add Z [-1.0, 1.0] component to a 2D unit vector - resulting vector is still a unit vector
	local m = math.sqrt(1 - z^2)
	self.x = self.x * m
	self.y = self.y * m
	self.z = z
end
function util.VectorRand() -- like VectorRand(), but actually provides proper unit vectors instead of some shit with varying lengths
	local θ = math.random() * math.pi * 2
	local z = math.random() * 2 - 1
	local m = math.sqrt(1 - z^2)
	return Vector(math.cos(θ) * m, math.sin(θ) * m, z)
end
--[[
function util.VectorRand() -- like VectorRand(), but actually provides proper unit vectors instead of some shit with varying lengths
	local vec = util.VectorRand2D()
	vec:AddZ(math.random() * 2 - 1)
	return vec
end
]]

function meta.Entity:PrintSaveTable()
	local tbl = self:GetSaveTable()
	for k, v in pairs(tbl) do
		if istable(v) then
			tbl[k] = "list (" .. #v .. "#)"
		end
	end
	PrintTable(tbl)
end

local random = math.random
function util.UUID()
	local template ='xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'
	return string.gsub(template, '[xy]', function (c)
		local v = (c == 'x') and random(0, 0xf) or random(8, 0xb)
		return string.format('%x', v)
	end)
end

string.InputCheckInvalid = 0
string.InputCheckShort = 1
string.InputCheckLong = 2
function string.InputCheck(str, min, max)
	if not max then
		max = min
		min = 1
	end

	-- do simple length first to avoid doing expensive utf8 operations on some superlong shit hackers could send
	if #str > max * 4 then
		return string.InputCheckLong, #str
	end

	local len = str:ulenlimit(max)

	if not len then
		return string.InputCheckInvalid, #str
	end

	if len < min then
		return string.InputCheckShort, len
	end

	if len > max then
		return string.InputCheckLong, len
	end

	return nil, len
end

function string.BadLen(str, min, max) -- if `max` is not provided then `min` is `max`
	local result, len = str:InputCheck(min, max)

	if result == string.InputCheckInvalid then
		return "??", len
	elseif result == string.InputCheckShort then
		return darkrp.getPhrase("rpname_fail_length_min", min), len
	elseif result == string.InputCheckLong then
		return darkrp.getPhrase("rpname_fail_length_max", max or min), len
	else
		return nil, len
	end
end

local banned = {
	[0x000C] = true, -- <Form Feed> (FF)
	--[0x0020] = true, -- Space (SP)
	[0x1680] = true, -- Ogham Space Mark
	[0x2000] = true, -- En Quad
	[0x2001] = true, -- Em Quad
	[0x2002] = true, -- En Space
	[0x2003] = true, -- Em Space
	[0x2004] = true, -- Three-Per-Em Space
	[0x2005] = true, -- Four-Per-Em Space
	[0x2006] = true, -- Six-Per-Em Space
	[0x2007] = true, -- Figure Space
	[0x2008] = true, -- Punctuation Space
	[0x2009] = true, -- Thin Space
	[0x200A] = true, -- Hair Space
	[0x200B] = true, -- Zero Width Space
	[0x2028] = true, -- Line Separator
	[0x202F] = true, -- Narrow No-Break Space
	[0x205F] = true, -- Medium Mathematical Space (MMSP)
	[0x2063] = true, -- Invisible Separator
	[0x2064] = true, -- Invisible Plus
	[0x2800] = true, -- Braille Pattern Blank
	[0x3000] = true, -- Ideographic Space
	[0x00A0] = true, -- No-Break Space

	[0x0009] = true, -- <Character Tabulation> (HT, TAB)
	[0x000B] = true, -- <Line Tabulation> (VT)
	[0x001F] = true, -- <Information Separator One> (US)
	[0x007F] = true, -- Basic Latin Delete

	[0x1160] = true, -- Hangul Jungseong Filler
	[0x3164] = true, -- Hangul Filler
	[0xFFA0] = true, -- Halfwidth Hangul Filler
}

function string.ContainsBadSpaces(str)
	for _, codepoint in utf8.codes(str) do
		if banned[codepoint] then return true end
	end

	return false
end

local tests = {

}
function Player:IsTester(test)
	if tests[test] then
		return tests[test](self)
	else
		return self:IsAdmin() and server.region.area == "ru"
	end
end

