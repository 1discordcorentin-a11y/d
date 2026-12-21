-- oink.industries
-- lua source: lua/ray/sh_enc.lua
-- Ray SH Encode Module



local enc = {}

function enc:constructor()
	self.c = {}
	self.cn = 0

	self.b = 0
	self.bn = 0
end

function enc:Finish()
	while self.bn ~= 0 do
		self:advance()
	end
end

function enc:Return()
	self:Finish()

	return table.concat(self.c)
end

function enc:advance()
	self.bn = self.bn + 1

	if self.bn == 8 then
		self.cn = self.cn + 1
		self.c[self.cn] = string.char(self.b)

		self.b = 0
		self.bn = 0
	end
end

function enc:Bit(v)
	self.b = self.b + bit.lshift(v, self.bn)
	self:advance()
end

function enc:Bool(v)
	if v then
		self.b = self.b + 2 ^ self.bn
	end
	self:advance()
end

function enc:UInt(v, s) -- max 52 bits
	for n = 0, s-1 do
		-- self:Bit(bit.band(bit.rshift(v, n), 1)) -- this might be faster, but it limits the size to 32 bits
		self:Bit(math.floor(v / 2^n) % 2)
	end
end

function enc:Int(v, s) -- max 52 bits
	self:UInt(v, s)
	-- it just works, no need to do anything special for negative numbers
end

local function encFloat(self, number, size_fraction, size_exponent)
	local fraction, exponent, sign

	if number ~= number then
		fraction = 2 ^ (size_fraction - 1)
		exponent = 2 ^ size_exponent - 1
		sign = 1
	elseif number == 0 then
		fraction = 0
		exponent = 0
		sign = 0
	else
		if number < 0 then
			sign = 1
			number = -number
		else
			sign = 0
		end

		if number == math.huge then
			fraction = 0
			exponent = 2 ^ size_exponent - 1
		else
			fraction, exponent = math.frexp(number)
			exponent = exponent + (2 ^ (size_exponent - 1) - 1)

			if exponent <= 0 then
				fraction = math.ldexp(fraction, exponent - 1)
				exponent = 0
			elseif exponent == 1 then
				exponent = 0
			else
				fraction = fraction * 2 - 1
				exponent = exponent - 1
			end

			fraction = math.ldexp(fraction, size_fraction)
			fraction = fraction + 0.5
		end
	end

	self:UInt(fraction, size_fraction)
	self:UInt(exponent, size_exponent)
	self:Bit(sign)
end
function enc:Float(value)
	encFloat(self, value, 23, 8)
end
function enc:Double(value)
	encFloat(self, value, 52, 11)
end

function enc:String(v)
	for p = 1, #v do
		self:UInt(v:byte(p), 8)
	end
	self:UInt(0, 8)
end

function enc:Data(v)
	for p = 1, #v do
		self:UInt(v:byte(p), 8)
	end
end

function enc:List(list, func, arg)
	for k, v in next, list do
		self:Bit(1)
		func(self, v, arg, k)
	end
	self:Bit(0)
end

ray.enc = class(nil, enc)



local dec = {}

function dec:constructor(d)
	self.c = d
	self.bn = 0
end

function dec:Skip(a)
	self.bn = self.bn + a
end

function dec:Bit()
	self.bn = self.bn + 1
	return bit.band(bit.rshift(self.c:byte(math.ceil(self.bn / 8)), (self.bn - 1) % 8), 1)
end

function dec:Bool()
	return self:Bit() ~= 0
end

function dec:UInt(s)
	local v = 0
	for n = 0, s-1 do
		v = v + self:Bit() * 2^n
	end
	return v
end

function dec:Int(s)
	local v = self:UInt(s)
	if v >= 2^(s-1) then
		v = v - 2^s
	end
	return v
end

local function decFloat(self, size_fraction, size_exponent)
	local fraction = self:UInt(size_fraction)
	local exponent = self:UInt(size_exponent)
	local sign = self:Bool()

	if exponent == 2 ^ size_exponent - 1 then
		if fraction == 0 then
			fraction = math.huge
		else
			return 0/0
		end
	else
		fraction = math.ldexp(fraction, -size_fraction)
		if exponent > 0 then
			fraction = fraction + 1
		else
			exponent = exponent + 1
		end
		exponent = exponent - (2 ^ (size_exponent - 1) - 1)
		fraction = math.ldexp(fraction, exponent)
	end

	if sign then
		fraction = -fraction
	end

	return fraction
end
function dec:Float()
	return decFloat(self, 23, 8)
end
function dec:Double()
	return decFloat(self, 52, 11)
end

function dec:String()
	local n = 0
	local s = {}
	while true do
		local c = self:UInt(8)
		if c == 0 then
			return table.concat(s)
		else
			n = n + 1
			s[n] = string.char(c)
		end
	end
end

function dec:Data(s)
	local d = {}
	for n = 1, s do
		d[n] = string.char(self:UInt(8))
	end
	return table.concat(d)
end

function dec:List(func, arg)
	local list = {}
	while self:Bool() do
		table.insert(list, func(self, arg))
	end
	return list
end

ray.dec = class(nil, dec)



function net.WriteBuffer(buf)
	local data = buf:Return()
	net.WriteUInt(#data, 16)
	net.WriteData(data)
end

function net.ReadBuffer()
	local size = net.ReadUInt(16)
	local data = net.ReadData(size)
	return ray.dec(data)
end



local encSeg = {}
function encSeg:constructor()
	self:super()

	self.ss = {self.c}
end
function encSeg:SegCut()
	self.c = {}
	self.cn = 0

	table.insert(self.ss, self.c)
end
ray.encSeg = class(ray.enc, encSeg)

