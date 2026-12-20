-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/autorun/zmlab_load.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/

zmlab = zmlab or {}
zmlab.f = zmlab.f or {}

local function NicePrint(txt)
	if SERVER then
		MsgC(Color(98, 149, 193), txt .. "\n")
	else
		MsgC(Color(193, 193, 98), txt .. "\n")
	end
end

local IgnoreFileTable = {}
function zmlab.f.PreLoadFile(fdir,afile,info)
	IgnoreFileTable[afile] = true
	zmlab.f.LoadFile(fdir,afile,info)
end

function zmlab.f.LoadFile(fdir,afile,info)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 628f78fcb4e5dec381ddaf6b2260e358ff7d1f5d3493db30db7a8bb66ae5dd7e

	if info then
		local nfo = "// [ Initialize ]: " .. afile .. string.rep( " ", 30 - afile:len() ) .. "//"
		NicePrint(nfo)
	end

	if SERVER then
		AddCSLuaFile(fdir .. afile)
	end

	include(fdir .. afile)
end

function zmlab.f.LoadAllFiles(fdir)
	local files, dirs = file.Find(fdir .. "*", "LUA")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

	for _, afile in ipairs(files) do
		if string.match(afile, ".lua") and not IgnoreFileTable[afile] then
			zmlab.f.LoadFile(fdir,afile,true)
		end
	end

	for _, dir in ipairs(dirs) do
		zmlab.f.LoadAllFiles(fdir .. dir .. "/")
	end
end

// Initializes the Script
function zmlab.f.Initialize()
	NicePrint(" ")
	NicePrint("///////////////////////////////////////////////////")
	NicePrint("///////////////// Zeros MethLab ///////////////////")
	NicePrint("///////////////////////////////////////////////////")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

	zmlab.f.PreLoadFile("zmlab/sh/","zmlab_config.lua",true)
	zmlab.f.LoadAllFiles("zmlab_languages/")

	zmlab.f.LoadAllFiles("zmlab/sh/")
	if SERVER then
		zmlab.f.LoadAllFiles("zmlab/sv/")
	end
	zmlab.f.LoadAllFiles("zmlab/cl/")

	NicePrint("///////////////////////////////////////////////////")
	NicePrint("///////////////////////////////////////////////////")
end

if SERVER then

	timer.Simple(0,function()
		zmlab.f.Initialize()
	end)
else

                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f6244d299fb5b9238406aecb708c65decf8a9547f8074bf76fd4ec2ecf678467

	// This needs to be called instantly on client since client settings wont work otherwhise
	zmlab.f.PreLoadFile("zmlab/sh/","zmlab_materials.lua",false)
	zmlab.f.PreLoadFile("zmlab/cl/","zmlab_fonts.lua",false)
	zmlab.f.PreLoadFile("zmlab/cl/","zmlab_settings_menu.lua",false)

	timer.Simple(0,function()
		zmlab.f.Initialize()
	end)
end

