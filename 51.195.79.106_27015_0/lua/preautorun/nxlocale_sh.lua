-- oink.industries
-- lua source: lua/preautorun/nxlocale_sh.lua
nxlocale = {}
nxlocale.directory = {}
nxlocale.fallbacks = {
	uk = "ru",
}

--local langUserInfo = CreateConVar("_nxgml", "en", FCVAR_USERINFO)

nxlocale.getLanguage = function()
	return string.lower(SERVER and server and server.region.lang or GetConVarString("gmod_language"):Split("-")[1])
end

--langUserInfo:SetString(nxlocale.getLanguage())

-- TODO: flatten all keys in directory and don't do this shit
nxlocale.translate = function(key)
	local path = key:Split(".")

	local result = nxlocale.directory
	for _, node in ipairs(path) do
		result = result[node]
		if not result then
			return key
		end
	end
	return result
end

_G.Translate = nxlocale.translate

local function scan(piece, lng)
	local t = {}
	local fb = nxlocale.fallbacks[lng]

	for keyname, content in pairs(piece) do
		--if not istable(content) then continue end
		local fk, fv = next(content)

		if istable(fv) and #fv == 0 then
			t[keyname] = scan(content, lng)
		else
			t[keyname] = content[lng] or (fb and content[fb]) or content.en or fv
		end
	end

	return t
end

local function doload()
	for _, f in SortedPairs(file.Find("nxlocale/*.lua", "LUA"), true) do
		local piece = include("nxlocale/" .. f)
		if not piece then continue end
		AddCSLuaFile("nxlocale/" .. f)

		local name = string.GetFileFromFilename(f):Left(-5)
		local lng = nxlocale.getLanguage()

		nxlocale.directory[name] = scan(piece, lng)
	end
end

nxlocale.doload = doload

nxlocale.getSpecificLngTable = function(name, lang)
	local piece = include("nxlocale/" .. name .. ".lua")
	return scan(piece, lang)
end

function nxlocale.reload()
	doload()
	--langUserInfo:SetString(nxlocale.getLanguage())
	hook.Run("LocaleChanged", nxlocale.getLanguage())
end

nxlocale.reload()

cvars.AddChangeCallback("gmod_language", function(name, old, new)
	nxlocale.reload()
end, "nxlocale")


-- Auto Tests...
assert(isstring(Translate("esc.resume")))
assert(isfunction(nxlocale.getSpecificLngTable))

