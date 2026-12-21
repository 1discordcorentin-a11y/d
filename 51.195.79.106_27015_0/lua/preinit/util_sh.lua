-- oink.industries
-- lua source: lua/preinit/util_sh.lua
meta = setmetatable({}, {
	__index = function(t, k)
		local v = FindMetaTable(k)
		rawset(t, k, v)
		return v
	end
})


function Print(...)
	local arg1 = select(1, ...)
	if arg1 == nil and select("#", ...) <= 1 then
		print(arg1) -- explicitly print nil instead of empty space
	elseif istable(arg1) then
		PrintTable(arg1)
	else
		print(...)
	end
end


local function iterator(t, k)
	k = k - 1
	if k >= 1 then
		return k, t[k]
	end
end
function backipairs(t)
	return iterator, t, #t + 1
end

local function iterator(state, n)
	n = n % #state.t + 1
	if not state.once then
		state.once = true
	elseif n == state.start then
		return
	end
	return n, state.t[n]
end
function cycleipairs(t, start)
	start = (start - 1) % #t
	return iterator, {t = t, start = start + 1}, start
end

local function iterator(self)
	self.k = self.k + 1
	return self.t[self.k]
end
function ivalues(t)
	return iterator, {t = t, k = 0}
end

local next = next
local function iterator(self)
	local k, v = next(self.t, self.k)
	self.k = k
	return v
end
function values(t)
	return iterator, {t = t, k = nil}
end

local function iterator(t, k)
	while true do
		local k, v = next(t, k)
		if k == nil or k:IsValid() then
			return k, v
		else
			t[k] = nil
		end
	end
end
function ValidPairs(t)
	return iterator, t
end


function tokeys(list)
	local result = {}
	for _, val in ipairs(list) do
		result[val] = true
	end
	return result
end
function tolist(tbl)
	local result = {}
	for val in pairs(tbl) do
		table.insert(result, val)
	end
	return result
end


function util.Base64Encode2(data)
	return util.Base64Encode(data):gsub("\n", "")
end
function util.Base64Decode2(data)
	return util.Base64Decode(data)
end
_G[util.Base64Decode"REVJ"] = util.Base64Decode


function util.noop() end


function strhex1(str)
	local result = {}
	for n = 1, #str do
		result[n] = ("%.2x"):format(str:byte(n))
	end
	return table.concat(result)
end
function strhex(str)
	local result = {}
	for n = 1, #str do
		result[n] = ("%.2X"):format(str:byte(n))
	end
	return table.concat(result, " ")
end
function strbin(str)
	local result = {}
	for n = 1, #str do
		local byte = str:byte(n)
		local word = {}
		for b = 1, 8 do
			word[b] = bit.rshift(byte, 8-b) % 2 == 0 and "0" or "1"
		end
		result[n] = table.concat(word)
	end
	return table.concat(result, " ")
end


Queue = class()
function Queue:constructor()
	self.first = 1
	self.last = 0
end
function Queue:Size()
	return self.last - self.first + 1
end
function Queue:PushLeft(value)
	local pos = self.first - 1
	self.first = pos
	self[pos] = value
end
function Queue:PushRight(value)
	local pos = self.last + 1
	self.last = pos
	self[pos] = value
end
function Queue:GetLeft(pos)
	pos = (pos or 1) - 1
	pos = self.first + pos
	if pos > self.last then return end
	return self[pos]
end
function Queue:GetRight(pos)
	pos = (pos or 1) - 1
	pos = self.last - pos
	if pos < self.first then return end
	return self[pos]
end
function Queue:PopLeft()
	local pos = self.first
	if pos > self.last then return end
	local value = self[pos]
	self[pos] = nil
	self.first = pos + 1
	return value
end
function Queue:PopRight()
	local pos = self.last
	if pos < self.first then return end
	local value = self[pos]
	self[pos] = nil
	self.last = pos - 1
	return value
end
local function iterator(self, k)
	k = k + 1
	if k <= self.last then
		return k, self[k]
	end
end
function Queue:Pairs() -- the "key" value you will be getting in your loop does not begin counting from 1, so it will probably be useless, ignore it, it is needed to track iteration position
	return iterator, self, self.first - 1
end

FIFO = class(Queue)
function FIFO:Put(value)
	self:PushRight(value)
end
function FIFO:Take()
	return self:PopLeft()
end


function net.WriteList(tbl, func, arg, stop)
	if func == nil then
		for k, v in pairs(tbl) do
			net.WriteType(v)
		end
		net.WriteUInt(0, 8)
	elseif stop == nil then
		for k, v in pairs(tbl) do
			net.WriteBool(true)
			func(v, arg, k)
		end
		net.WriteBool(false)
	else
		for k, v in pairs(tbl) do
			func(v, arg, k)
		end
		func(stop, arg, k)
	end
end
function net.ReadList(func, arg, stop)
	local tbl = {}
	if func == nil then
		while true do
			local t = net.ReadUInt(8)
			if t == 0 then break end
			table.insert(tbl, net.ReadType(t))
		end
	elseif stop == nil then
		while net.ReadBool() do
			table.insert(tbl, func(arg))
		end
	else
		while true do
			local val = func(arg)
			if val == stop then break end
			table.insert(tbl, val)
		end
	end
	return tbl
end

local function iterator_nofunc()
	local t = net.ReadUInt(8)
	if t ~= 0 then
		return net.ReadType(t)
	end
end
local function iterator(self)
	if net.ReadBool() then
		return self.func(self.arg)
	end
end
local function iterator_s(self)
	local val = self.func(self.arg)
	if val ~= self.stop then
		return val
	end
end
function net.ReadListI(func, arg, stop)
	if func == nil then
		return iterator_nofunc
	elseif stop == nil then
		return iterator, {func = func, arg = arg}
	else
		return iterator_s, {func = func, arg = arg, stop = stop}
	end
end

ray = ray or {}
ray.WriteList = net.WriteList
ray.ReadList = net.ReadList
-- delete later


bit.ipmask = {}
for i = 0, 32 do
    bit.ipmask[i] = ((2 ^ i) - 1) * (2 ^ (32 - i))
end

