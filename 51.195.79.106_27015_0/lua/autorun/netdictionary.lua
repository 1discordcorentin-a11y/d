-- oink.industries
-- lua source: lua/autorun/netdictionary.lua
net.Dictionary = class()

function net.Dictionary:constructor(bits)
	self.dict = {}
	self.id = 0
	self.bits = bits
end

function net.Dictionary:WriteString(str)
	if not str then
		net.WriteUInt(0, self.bits)
		return
	end

	local id = self.dict[str]
	if id then
		net.WriteUInt(id, self.bits)
	else
		self.id = self.id + 1
		self.dict[str] = self.id
		net.WriteUInt(self.id, self.bits)
		net.WriteString(str)
	end
end

function net.Dictionary:ReadString()
	local id = net.ReadUInt(self.bits)
	if id == 0 then return end

	if not self.dict[id] then
		self.dict[id] = net.ReadString()
	end
	return self.dict[id]
end

