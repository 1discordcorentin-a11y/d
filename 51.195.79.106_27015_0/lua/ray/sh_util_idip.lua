-- oink.industries
-- lua source: lua/ray/sh_util_idip.lua
-- Ray SH Util Module

function string:AID()
	local num = tonumber(self)
	return num and num >= 0 and num < 2^32 and num % 1 == 0 and num
end
function string:SIDAID()
	local a, b = self:upper():match("STEAM_0:([01]):(%d+)")
	if not (a and b) then return end
	local id = a + b * 2
	if id >= 2^32 then return end
	return id
end
function AIDSID(n)
	return ("STEAM_0:%d:%d"):format(n % 2, math.floor(n / 2))
end

function string:IP_AN()
	local a, b, c, d = self:match("(%d+)%.(%d+)%.(%d+)%.(%d+)")
	if not (a and b and c and d) then return end
	local addr = a * 256 ^ 3 + b * 256 ^ 2 + c * 256 + d
	if addr >= 2^32 then return end
	return addr
end
function IP_NA(n)
	return ("%d.%d.%d.%d"):format(math.floor(n / 256 ^ 3), math.floor(n / 256 ^ 2 % 256), math.floor(n / 256 % 256), n % 256)
end

function string:IPBlock_AN()
	local a, b, c, d, e = self:match("(%d+)%.(%d+)%.(%d+)%.(%d+)/(%d+)")
	if not (a and b and c and d and e) then return end
	local addr = a * 256 ^ 3 + b * 256 ^ 2 + c * 256 + d
	if addr >= 2^32 then return end
	local bits = e * 1
	if bits > 32 then return end
	return addr, bits
end

