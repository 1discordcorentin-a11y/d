-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/accessories/cl_accessories.lua
local VECTOR = FindMetaTable("Vector")
local ENTITY = FindMetaTable("Entity")
local ClientsideModel = ClientsideModel
local pairs = pairs
local cache = {}

local function ModelIsCached(ply, slot)
	return cache[ply] && cache[ply][slot]
end

local function CacheModel(ply, slot, itemModel)
	cache[ply] = cache[ply] or {}
	cache[ply][slot] = itemModel
end

local function CreateModel(ply, slot, item, scale)
	local should_create = !ModelIsCached(ply, slot)
	if !should_create && (cache[ply][slot].id != item.id || scale != math.Round(cache[ply][slot]:GetModelScale(), 2)) then
		cache[ply][slot]:Remove()
		should_create = true
	end
	if should_create then
		if !Cloud.TestMode && Tokens.Accessories.Invalid[item.model] then return false end
		local itemModel = ClientsideModel(item.model, RENDERGROUP_BOTH)
		if !itemModel || !IsValid(itemModel) then return end
		if item.scale then itemModel:SetModelScale(math.Round(scale, 2), 0) end
		if item.skin then itemModel:SetSkin(item.skin) end
		if item.color then itemModel:SetColor(item.color) end
		if item.material then itemModel:SetMaterial(item.material) end
		itemModel.id = item.id
		CacheModel(ply, slot, itemModel)
		return itemModel
	end
	return cache[ply][slot]
end

local function DrawModel(item, model, pos, ang, offang, offpos)
	ang:RotateAroundAxis(ang:Forward(), offang.p + 270)
	ang:RotateAroundAxis(ang:Right(), offang.y + 270)
	ang:RotateAroundAxis(ang:Up(), offang.r - 5)

	pos = pos + (ang:Forward() * offpos.x) + (ang:Right() * offpos.y) + (ang:Up() * offpos.z)
		
	model:SetPos(pos)
	model:SetAngles(ang)
	model:SetRenderOrigin(pos)
	model:SetRenderAngles(ang)
	model:SetupBones()
	model:DrawModel()
	model:SetRenderOrigin()
	model:SetRenderAngles()
end

local offsets = {
	["models/player/leet.mdl"] = 3,
	["models/player/arctic.mdl"] = 1.2,
	["models/player/urban.mdl"] = 3,
	["models/player/swat.mdl"] = 3,
	["models/player/riot.mdl"] = 3,
	["models/player/gasmask.mdl"] = 3,
	["models/player/guerilla.mdl"] = 1.6,
	["models/player/combine_soldier_prisonguard.mdl"] = 0
}

local function DrawItemModified(ply, item, slot, mod)
	local model = CreateModel(ply, slot, item, mod.scale)
	if !model then return end
	local bone = ply:LookupBone(item.bone || 'ValveBiped.Bip01_Head1')
	if !bone then return end
	local pos, ang = ply:GetBonePosition(bone)
	DrawModel(item, model, pos, ang, mod.offang, mod.offpos)
end

local function DrawItem(ply, item, slot, mod)
	local bone = ply:LookupBone(item.bone || 'ValveBiped.Bip01_Head1')
	if !bone then return end
	local pos, ang = ply:GetBonePosition(bone)
	local offang, offpos, scale = item.offang, item.offpos, item.scale
	if (item.model_adjustments && item.model_adjustments[ply:GetModel()]) then
		local tbl = item.model_adjustments[ply:GetModel()]
		offang, offpos, scale = tbl.offang, tbl.offpos, tbl.scale
	else
		local offset = offsets[ply:GetModel()]
		if offset == 0 then return end
		if offset then pos = pos + ang:Forward() * offset end
	end
	local model = CreateModel(ply, slot, item, scale || 1)
	if !model then return end
	DrawModel(item, model, pos, ang, offang, offpos)
end

local function GetAccessory(slot, accessory)
	return slot == "mask" and Tokens.Accessories.Masks[accessory] or slot == "hat" and Tokens.Accessories.Hats[accessory]
end

function Tokens.Accessories.Render(ply, slot, itemID, mod)
	if mod then
		DrawItemModified(ply, GetAccessory(slot, itemID), slot, mod)
	else
		DrawItem(ply, GetAccessory(slot, itemID), slot)
	end
end

local convar = GetConVar("cg_thirdperson")
local max_dist = 350000

local function ShouldDraw(ply)
	return (LocalPlayer().PlayersInView && LocalPlayer().PlayersInView[ply]) && (ply != LocalPlayer() || (ply == LocalPlayer() && convar:GetBool()))
end

hook.Add("PostPlayerDraw", "Tokens.Accessories.Draw", function(ply)
	local hat, mask = ply:GetHat(), ply:GetMask()
	if (hat || mask) && ShouldDraw(ply) then
		if mask then
			Tokens.Accessories.Render(ply, "mask", mask)
		end
		if hat then
			Tokens.Accessories.Render(ply, "hat", hat)
		end
	end
end)

local function RemoveAllModels(ply)
	for slot, model in pairs(cache[ply]) do
		model:Remove()
	end
	cache[ply] = nil
end

function Tokens.Accessories.ClearCache(ent)
	if cache[ent] then
		RemoveAllModels(ent)
	end
end

local function ShouldRemoveModels(ply)
	return (!ply.IsCGNPC && !ply:Alive() && !ply:IsCloaked()) || (ply == LocalPlayer() and !convar:GetBool()) || Camo.IsEnabled(ply) || !LocalPlayer().PlayersInView[ply]
end

hook.Add("Think", "Accessories.Remove", function()
	for ply, modelCache in pairs(cache) do
		if !IsValid(ply) or (IsValid(ply) and (ply:IsPlayer() || ply.IsCGNPC) and ShouldRemoveModels(ply)) then 
			RemoveAllModels(ply)
			return
		end
		if IsValid(ply) && ply:IsPlayer() then
			if modelCache["hat"] && !ply:GetHat() then
				modelCache["hat"]:Remove()
				modelCache["hat"] = nil
			end

			if modelCache["mask"] && !ply:GetMask() then
				modelCache["mask"]:Remove()
				modelCache["mask"] = nil
			end
		end
	end
end)
