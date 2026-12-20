-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/weapon_skins/sh_materials.lua
-- [[ CREATED BY ZOMBIE EXTINGUISHER ]]

local materialList = {} -- id, name, path, isRemovable

function SH_EASYSKINS.GetMaterialNameFromPath(path)

	local pathSplit = string.Split( path, "/" )
	local materialNameFull = pathSplit[#pathSplit]
	local materialName = string.Split( materialNameFull, ".vmt" )[1]
	
	-- uppercase first char
	return materialName:gsub( "^%l", string.upper )
	
end

function SH_EASYSKINS.GetMaterial(id)

	for i=1, #materialList do
			
		if materialList[i].id == id then
			return materialList[i], i
		end

	end
	
end

function SH_EASYSKINS.GetMaterialByPath(path)

	for i=1, #materialList do
			
		if materialList[i].path == path then
			return materialList[i], i
		end
	
	end

end

if CLIENT then
	local animatedMaterialCache = {} -- cache

	function CL_EASYSKINS.AnimatedVMTToUnlitGeneric(matPath)
		
		-- create a new animated UnlitGeneric Material
		if animatedMaterialCache[matPath] == nil then
			
			animatedMaterialCache[matPath] = CreateMaterial( matPath.."_unlitgeneric", "UnlitGeneric", {
				["$basetexture"] = matPath,
				["$vertexcolor"] = 1,
				["$vertexalpha"] = 1,
				["$translucent"] = 1,
				["$nolod"] = 1,
				["Proxies"] = {
					["AnimatedTexture"] = {
						["animatedtexturevar"] = "$basetexture",
						["animatedtextureframenumvar"] = "$frame",
						["animatedtextureframerate"] = "15"
					}
				}
			})
			
		end
		
		return animatedMaterialCache[matPath]
		
	end

	local materialCache = {} -- cache

	function CL_EASYSKINS.VMTToUnlitGeneric(matPath)
		
		-- create a new UnlitGeneric Material
		if materialCache[matPath] == nil then
			
			materialCache[matPath] = CreateMaterial( matPath.."_unlitgeneric", "UnlitGeneric", {
				["$basetexture"] = matPath,
				["$vertexcolor"] = 1,
				["$vertexalpha"] = 1,
				["$translucent"] = 1,
				["$nolod"] = 1
			})
			
		end
		
		return materialCache[matPath]
		
	end
end

local vmtCache = {} -- cache

function SH_EASYSKINS.GetVMTFromPath(path)
	
	if vmtCache[path] == nil then
		vmtCache[path] = file.Read( 'materials/'..path, "GAME" )
	end

	return vmtCache[path] or ''

end

local animatedMatCache = {} -- cache

// works for both the material object and a string path
function SH_EASYSKINS.IsMaterialAnimated(material)

	local matIsObj = istable(material)
	
	if matIsObj and material.isAnimated ~= nil then
		return material.isAnimated
	elseif animatedMatCache[material] ~= nil then
		return animatedMatCache[material]
	end
	
	local path = matIsObj and material.path or material
	
	-- open the material vmt file
	local vmtFile = SH_EASYSKINS.GetVMTFromPath(path)
	local isAnimatedTexture = string.find(vmtFile, "AnimatedTexture") ~= nil
	local isTextureScroll = string.find(vmtFile, "TextureScroll") ~= nil
	local isAnimated = (isAnimatedTexture or isTextureScroll) and SH_EASYSKINS.EXTRAMATERIALS[path] == nil

	if matIsObj then
		material.isAnimated = isAnimated
	else
		animatedMatCache[material] = isAnimated
	end
	
	return isAnimated

end
