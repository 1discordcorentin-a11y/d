-- oink.industries
-- lua source: lua/ray/sh_util_file.lua
-- Ray SH Util Module

function ray.meta.File:WriteUInt8(n)
	self:WriteByte(n)
end
function ray.meta.File:ReadUInt8()
	return self:ReadByte()
end

function ray.meta.File:WriteInt16(n)
	self:WriteShort(n)
end
function ray.meta.File:ReadInt16()
	return self:ReadShort()
end

function ray.meta.File:WriteUInt16(n)
	self:WriteShort(n >= 2^15 and n - 2^16 or n)
end
function ray.meta.File:ReadUInt16()
	local n = self:ReadShort()
	return n and (n >= 0 and n or 2^16 + n)
end

function ray.meta.File:WriteInt32(n)
	self:WriteLong(n)
end
function ray.meta.File:ReadInt32()
	return self:ReadLong()
end

function ray.meta.File:WriteUInt32(n)
	self:WriteLong(n >= 2^31 and n - 2^32 or n)
end
function ray.meta.File:ReadUInt32()
	local n = self:ReadLong()
	return n and (n >= 0 and n or 2^32 + n)
end

function ray.meta.File:WriteString(s)
	for p = 1, #s do
		self:WriteByte(s:byte(p, p))
	end
	self:WriteByte(0)
end
function ray.meta.File:ReadString()
	local n = 0
	local s = {}
	while true do
		local c = self:ReadByte()
		if c == 0 then
			return table.concat(s)
		else
			n = n + 1
			s[n] = string.char(c)
		end
	end
end

function ray.meta.File:WriteData(s)
	for p = 1, #s do
		self:WriteByte(s:byte(p, p))
	end
end
