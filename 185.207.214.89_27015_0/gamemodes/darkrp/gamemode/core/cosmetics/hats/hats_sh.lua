-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/cosmetics/hats/hats_sh.lua
-- local CreditsPrice = {0, 59, 103, 160, 284, 170, 120, 160, 195, 340, 255, 289, 345, 390, 1680, 285}
local CreditsPrice = {0, 1180, 2060, 3200, 5680, 3400, 2400, 3200, 3900, 6800, 5100, 5780, 6900, 7800, 33600, 5700}
local function GetCreditsPrice(cat)
	local InCategory = rp.hats.Categories[cat]
	if InCategory == 1 then return end
	local price2 = 9999990
	if InCategory then
		price2 = CreditsPrice[InCategory]
	end
	return price2
end

rp.hats = rp.hats or {}
rp.hats.List = {}
rp.hats.mappings = rp.hats.mappings or {}
local wardrobeSlots = {'hats', 'masks', 'glasses'}
local wardrobeConflicts = {
    hats = {hats = true, masks = true},
    masks = {hats = true, masks = true, glasses = true},
    glasses = {glasses = true, masks = true},
    neck = {neck = true}, spine = {spine = true}
}
function rp.hats.WardrobeCategory(hat)
    return wardrobeSlots[hat.type] or (hat.category == 'Рюкзаки' and 'spine' or 'neck')
end

function rp.hats.VGCategories(hat)
    return wardrobeConflicts[rp.hats.WardrobeCategory(hat)]
end

local originals = {}
local workshop, models
local editFields = {name = 'name', price = 'price', rarity = 'rarity', color = 'color', scale = 'scale', skin = 'skin', pos = 'offpos', ang = 'offang'}

local function applyOverride(uid, edit)
    if edit == false then
        rp.hats.List[uid] = nil
        return
    end
    local original = originals[uid]
    local hat = rp.hats.List[uid] or table.Copy(original)
    rp.hats.List[uid] = hat
    for key, field in pairs(editFields) do
        hat[field] = edit and edit[key] or original[field]
    end
end

function rp.hats.SetWardrobeOverrides(overrides)
    rp.hats.wardrobeOverrides = overrides or {}
    if vg and vg.accessories then vg.accessories.legacyOverrides = rp.hats.wardrobeOverrides end
    local visibilityChanged = false
    for uid in pairs(originals) do
        local visible = rp.hats.List[uid] ~= nil
        local edit = rp.hats.wardrobeOverrides['rp_hat_' .. uid]
        if visible ~= (edit ~= false) then visibilityChanged = true end
        applyOverride(uid, edit)
    end
    rp.hats.wardrobeRevision = (rp.hats.wardrobeRevision or 0) + 1
    if visibilityChanged then hook.Run('RPApparelVisibilityChanged') end
end

function rp.hats.GetApparelRecord(uid)
    return rp.hats.List[uid] or originals[uid]
end

function rp.hats.GetWardrobeItem(id, original)
    local uid = type(id) == 'string' and id:match('^rp_hat_(%d+)$')
    local records = original and originals or rp.hats.List
    local hat = uid and records[uid]
    if not hat then return end
    local a = vg and vg.accessories
    local current = a and a.workshop
    if not models or workshop ~= current then
        models, workshop = {}, current
        for _, item in pairs(workshop or {}) do models[item.model] = item end
    end
    local model = models[hat.model]
    local maxSkin = model and model.maxSkin or math.min(originals[uid] and originals[uid].skin or 0, 255)
    local skin = hat.skin or 0
    local p, r, col = hat.offpos, hat.offang, hat.color
    return {
        id = id, legacy = true, legacyUID = uid, category = rp.hats.WardrobeCategory(hat),
        collection = hat.category, name = hat.name, model = hat.model, bone = hat.bone,
        skin = skin >= 0 and skin <= maxSkin and skin or 0, maxSkin = maxSkin,
        price = hat.price, rarity = hat.rarity or 1, canSell = false, scale = hat.scale, shape = hat.shape,
        pos = Vector(p.x, p.y, p.z), ang = Angle(r.p, r.y, r.r),
        color = col and Color(col.r, col.g, col.b) or color_white,
        materials = model and model.materials, materialsBySkin = model and model.materialsBySkin,
        eyeFit = model and model.eyeFit
    }
end
function rp.hats.Add(data)
	rp.hats.wardrobeRevision = (rp.hats.wardrobeRevision or 0) + 1
	data.model = string.lower(data.model or "")
	data.model = string.Replace(data.model, "\\", "/")
	data.model = string.gsub(data.model, "[\\/]+", "/")

	if (CLIENT) then
		util.PrecacheModel(data.model)
	end

	local dbuid = util.CRC(data.model .. (data.skin or ''))

	data.type = data.type or 1

	if (not data.slots) then
		if (data.type == 1) then 		-- Hats
			data.slots = {
				[1] = true,
				[2] = true,
			}
		elseif (data.type == 2) then 	-- Masks
			data.slots = {
				[1] = true,
				[2] = true,
				[3] = true
			}
		elseif (data.type == 3) then 	-- Glasses
			data.slots = {
				[2] = true,
				[3] = true
			}
		elseif (data.type == 4) then  	-- Scarves
			data.slots = {
				[4] = true
			}
		end

	end

	local original = {
		name 		= data.name or 'unkown',
		model 		= data.model,
		skin 		= data.skin,
		category 	= data.category or 'Misc',
		type 		= data.type,
		slots 		= data.slots,
		price 		= GetCreditsPrice(data.category) * 500,
		scale 		= data.scale or 1,
		shape		= data.shape,
		bone		= data.bone,
		offpos 		= data.offpos or Vector(0,0,0),
		offang 		= data.offang or Angle(0,0,0),
		usebounds	= (data.infooffset == nil),
		infooffset 	= data.infooffset or 5,
		UID 		= dbuid,
		ShouldRender = true //(data.game and IsMounted(data.game)) or file.Exists(data.model, 'GAME') or file.Exists(data.model, 'WORKSHOP')
	}

	originals[dbuid] = original
	rp.hats.List[dbuid] = nil
	local overrides = vg and vg.accessories and vg.accessories.legacyOverrides or rp.hats.wardrobeOverrides
	applyOverride(dbuid, overrides and overrides['rp_hat_' .. dbuid])
	--print(rp.hats.List[dbuid].ShouldRender, IsMounted(data.game))
end

function PLAYER:GetHat()
	return self:GetNetVar('Hat') and rp.hats.List[self:GetNetVar('Hat')]
end

local empty = {}
function PLAYER:GetApparel()
	return self:GetNetVar('ActiveApparel') or {}
end
function PLAYER:GetOwnApparel()
	return self:GetNetVar('OwnedApparel') or {}
end

function PLAYER:HasApparel(uid)
	local ownedApparel = self:GetNetVar('OwnedApparel')
	return ownedApparel and (ownedApparel[uid] ~= nil)
end

-- hook('rp.AddUpgrades', 'rp.Cosmetics.Hats', function()
	-- for k, v in SortedPairsByMemberValue(rp.hats.List, 'price', false) do
		-- local obj = rp.shop.Add(v.name, 'hat_' .. v.name)
			-- obj:SetCat('Hats')
			-- obj:SetDesc('Permanently gives you the ' .. v.name .. ' hat.')
			-- obj:SetPrice(v.credits)
			-- obj:SetCanBuy(function(self, pl)
				-- if (pl:HasUpgrade(pl, 'hat_' .. v.name)) or pl:HasApparel(v.UID) then
					-- return false, 'You\'ve already purchased this.'
				-- end
				-- return true
			-- end)
			-- obj:SetOnBuy(function(self, pl)
				-- rp.data.AddApparel(pl, v.UID, function()
					-- if IsValid(pl) then
						-- pl:AddOwnedApparel(v.UID)
						-- pl:AddApparel(v)
					-- end
				-- end)
			-- end)
			-- rp.hats.List[k].upgradeobj = obj
	-- end
-- end)



