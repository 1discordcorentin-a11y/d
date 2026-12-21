-- oink.industries
-- lua source: lua/postinit/stringext_sh.lua
-- Unicode (str:u...())

if SERVER then
	AddCSLuaFile("postinit/utf8.lua")
end
include("postinit/utf8.lua")

function string:uvalid()
	return string.utf8len(self) and true or false
end

function string:uforce()
	return utf8.force(self) -- does not replace all possible errors; todo: replace with a properly working implementation
end

function string:ulen()
	return string.utf8len(self)
end

-- stops counting at max+1
function string:ulenlimit(max)
	return string.utf8lenlimit(self, max)
end

function string:ulonger(max)
	return #self > max * 4 or self:ulenlimit(max) > max
end

function string:usub(n1, n2)
	return string.utf8sub(self, n1, n2)
end

function string:uLeft(n)
	return self:usub(1, n)
end

function string:uRight(n)
	return self:usub(-n)
end

function string:ulower()
	return string.utf8lower(self)
end

function string:uupper()
	return string.utf8upper(self)
end

-- use this for capitalization, more language-specific correctness than upper
function string:utitlecase()
	return self:uupper() -- same as uupper for now, proper implementation later
end

-- use this to case-indifferently compare texts, more language-specific correctness than lower
function string:ucasefold()
	return self:ulower() -- same as ulower for now, proper implementation later
end

function string:uCapitalize()
	return self:uLeft(1):utitlecase() .. self:usub(2)
end

function net.ReadStringU()
	return net.ReadString():uforce()
end


-- like String:Left(bytes), but makes sure not to cut off UTF sequences
function string:LeftSafe(bytes)
	if #self <= bytes then
		return self
	end

	return self:Left(utf8.offset(self, 0, bytes + 1) - 1)
end

-- https://gist.github.com/Badgerati/3261142
function string.Levenshtein(str1, str2)
	local len1 = #str1
	local len2 = #str2

	-- quick cut-offs to save time
	if len1 == 0 then
		return len2
	elseif len2 == 0 then
		return len1
	elseif str1 == str2 then
		return 0
	end

	local matrix = {}
	local cost

	-- initialise the base matrix values
	for i = 0, len1 do
		matrix[i] = {}
		matrix[i][0] = i
	end
	for j = 0, len2 do
		matrix[0][j] = j
	end

	-- actual Levenshtein algorithm
	for i = 1, len1 do
		for j = 1, len2 do
			if str1[i] == str2[j] then
				cost = 0
			else
				cost = 1
			end

			matrix[i][j] = math.min(matrix[i-1][j] + 1, matrix[i][j-1] + 1, matrix[i-1][j-1] + cost)
		end
	end

	-- return the last value - this is the Levenshtein distance
	return matrix[len1][len2]
end

local totable = string.ToTable
local string_sub = string.sub
local string_find = string.find
local string_len = string.len
function string.SplitKeepSeparator( str, separator, withpattern )
	if ( separator == "" ) then return totable( str ) end
	if ( withpattern == nil ) then withpattern = false end

	local ret = {}
	local current_pos = 1
	local strlen = string_len( str )

	for i = 1, strlen do
		local start_pos, end_pos, match = string_find( str, separator, current_pos, !withpattern )
		if ( !start_pos ) then break end
		table.insert(ret, string_sub( str, current_pos, start_pos - 1 ))
		-- table.insert(ret, match)
		table.insert(ret, string_sub( str, start_pos, end_pos ))
		current_pos = end_pos + 1
	end

	if current_pos <= strlen then
		table.insert(ret, string_sub( str, current_pos ))
	end

	return ret
end

function string.finds(a, b, c)
	return string.find(a, b, c, true)
end

