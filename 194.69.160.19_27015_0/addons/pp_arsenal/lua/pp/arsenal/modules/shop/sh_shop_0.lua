-- oink.industries
-- lua source: addons/pp_arsenal/lua/pp/arsenal/modules/shop/sh_shop.lua
local P = include("pp/arsenal/modules/sh_preview.lua")
local S = {
	Class = "pp_shop_vendor",
	Permission = "pp_shop_configure",
	NetAction = "PP.Shop.Action",
	NetState = "PP.Shop.State",
	NetNotice = "PP.Shop.Notice",
	Buy = 0,
	Save = 1,
	Remove = 2,
	MaxItems = 48,
	MaxName = 96,
	MaxClass = 96,
	Preview = P,
	PreviewFormat = 2,
	MaxPrice = 2147483647,
	MaxRevision = 4294967295,
	UseRangeSquared = 140 ^ 2,
}

function S.WritePreview(value)
	local text = value or ""
	net.WriteUInt(#text, 8)
	if #text > 0 then net.WriteData(text, #text) end
end

function S.ReadPreview(bits, limit)
	if bits < 8 then return end
	local length = net.ReadUInt(8)
	local remaining = bits - 8 - length * 8
	if length > limit or remaining < 0 then return end
	return length > 0 and net.ReadData(length) or "", remaining
end

function S.ValidItem(item)
	if not istable(item) or type(item.entity) ~= "boolean" then return false end
	local class, name, price = item.class, item.name, item.price
	if not isstring(class) or #class > S.MaxClass or not class:match("^[a-z][a-z0-9_]*$")
		or class == S.Class then return false end
	if not isstring(name) or #name > S.MaxName or name == "" or name:find("%c")
		or not utf8.len(name) then return false end
	if item.preview_model ~= nil and not P.ModelPath(item.preview_model) then return false end
	if item.preview_image ~= nil and not P.ImagePath(item.preview_image) then return false end
	return isnumber(price) and price >= 0 and price <= S.MaxPrice and price % 1 == 0
end

function S.Price(price)
	if price == 0 then return "Gratuit" end
	return tostring(price) .. " PR"
end

return S

