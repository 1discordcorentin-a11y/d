-- oink.industries
-- lua source: addons/cga/lua/d3a/init.lua
D3A = D3A or {
	Config = {},
	Alias = "CGA",
	Version = "2",
}

CGA = CGA or {}

D3A.IncludeSV = (SERVER) and include or function() end
D3A.IncludeCL = (SERVER) and AddCSLuaFile or include
D3A.IncludeSH = function(path) D3A.IncludeSV(path) D3A.IncludeCL(path) end

D3A.IncludeSH "d3a_configs/misc.lua"
D3A.IncludeSH "util.lua"

print "\n\n"
D3A.Print("This server runs " .. D3A.Alias .. " " .. D3A.Version .. "\n\n")

local Files, Folders
if (SERVER) then
	D3A.Print("Parsing serverside files")
	local mysqlCfgOk = pcall(D3A.IncludeSV, "d3a_configs/mysql.lua")
	if !mysqlCfgOk or !D3A.Config.hostname then
		ErrorNoHalt("[CGA] Missing MySQL config. Copy d3a_configs/mysql.example.lua to d3a_configs/mysql.lua and fill in credentials.\n")
	end
	Files, Folders = file.Find("d3a/server/*.lua", "LUA")
	for k, v in ipairs(Files) do
		D3A.Print(" | " .. v)
		D3A.IncludeSV("d3a/server/" .. v)
	end
end

D3A.IncludeSH "d3a_configs/ranks.lua"

D3A.Print("Parsing clientside files")
Files, Folders = file.Find("d3a/client/*.lua", "LUA")
for k, v in ipairs(Files) do
	D3A.Print(" | " .. v)
	D3A.IncludeCL("d3a/client/" .. v)
end

D3A.Print("Parsing shared files")
Files, Folders = file.Find("d3a/shared/*.lua", "LUA")
for k, v in ipairs(Files) do
	D3A.Print(" | " .. v)
	D3A.IncludeSH("d3a/shared/" .. v)
end

local function include_(f)
	if Cloud && Cloud.DevMode then print("CGA | " .. f) end
	if string.find(f, 'sv_') then
		D3A.IncludeSV(f)
	elseif string.find(f, 'cl_') then
		D3A.IncludeCL(f)
	else
		D3A.IncludeSH(f)
	end
end

local fol = "d3a/plugins/"
local function include_dir(dir, recursive)
	local files, folders = file.Find(fol .. dir .. '/*', 'LUA')
	for _, f in ipairs(files) do
		if f == "sh_cfg.lua" then continue end
		if !string.EndsWith(f, ".lua") then continue end
		if string.StartWith(f, "_") then continue end
		include_(fol .. dir .. "/" .. f)
	end
	if (recursive ~= false) then
		for _, f in ipairs(folders) do
			local new = dir .. '/' .. f
			include_dir(new)
		end
	end
end

local _, folders = file.Find(fol .. "*", 'LUA')
for _, folder in ipairs(folders) do
	if file.Exists(fol .. folder .. "/sh_cfg.lua", "LUA") then
		D3A.IncludeSH(fol .. folder .. '/' .. "sh_cfg.lua")
	end
	include_dir(folder, true)
end

D3A.Print("Scripts loaded. Initializing when GM is ready.")
print "\n\n"

hook.Add("Initialize", "D3A.Initialize", function() hook.Call("D3A_Initialize", GAMEMODE) end)
