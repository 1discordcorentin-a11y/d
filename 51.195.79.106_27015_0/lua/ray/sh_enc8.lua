-- oink.industries
-- lua source: lua/ray/sh_enc8.lua
-- Ray SH Encode8 Module



local enc = {}

function enc:constructor()
	self.c = {}
	self.cn = 0

	self.b = 0
	self.bn = 0
end

function enc:Return()
	return table.concat(self.c)
end

function enc:Data(v)
	self.cn = self.cn + 1
	self.c[self.cn] = v
end

function enc:Byte(v)
	self:Data(string.char(v))
end

function enc:Bit(v)
	self.b = self.b + bit.lshift(v, self.bn)
	self.bn = self.bn + 1

	if self.bn == 8 then
		self:Byte(self.b)

		self.b = 0
		self.bn = 0
	end
end

function enc:Bool(v)
	self:Byte(v and 1 or 0)
end

function enc:Bits(v, s) -- max 52 bits
	for n = 0, s-1 do
		self:Bit(math.floor(v / 2^n) % 2)
	end
end

function enc:UInt(v, s) -- max 52 bits
	for n = 0, s-8, 8 do
		self:Byte(math.floor(v / 2^n) % 256)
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

	self:Bits(fraction, size_fraction)
	self:Bits(exponent, size_exponent)
	self:Bit(sign)
end
function enc:Float(value)
	encFloat(self, value, 23, 8)
end
function enc:Double(value)
	encFloat(self, value, 52, 11)
end

function enc:String(v)
	self:Data(v)
	self:Byte(0)
end

function enc:List(list, func, arg)
	for k, v in next, list do
		self:Bool(true)
		func(self, v, arg, k)
	end
	self:Bool(false)
end

ray.enc8 = class(nil, enc)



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

function dec:Byte()
	self.bn = self.bn + 8
	return self.c:byte(math.ceil(self.bn / 8))
end

function dec:Bool()
	return self:Byte() ~= 0
end

function dec:Bits(s)
	local v = 0
	for n = 0, s-1 do
		v = v + self:Bit() * 2^n
	end
	return v
end

function dec:UInt(s)
	local v = 0
	for n = 0, s-8, 8 do
		v = v + self:Byte() * 2^n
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
	local fraction = self:Bits(size_fraction)
	local exponent = self:Bits(size_exponent)
	local sign = self:Bit()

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

	if sign ~= 0 then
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
	local p1 = math.floor(self.bn / 8) + 1
	local p2 = self.c:find("\0", p1, true)
	self.bn = p2 * 8
	return self.c:sub(p1, p2 - 1)
end

function dec:Data(s)
	local p1 = math.floor(self.bn / 8)
	local p2 = p1 + s
	self.bn = p2 * 8
	return self.c:sub(p1 + 1, p2)
end

function dec:List(func, arg)
	local list = {}
	while self:Bool() do
		table.insert(list, func(self, arg))
	end
	return list
end

ray.dec8 = class(nil, dec)

