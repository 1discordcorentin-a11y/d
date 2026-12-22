-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_0_stats.lua
--[[ Class Cache ]]--

SWEP.StatCache = {}
SWEP.PV_CacheLong = {} -- ProcessedStatCache
SWEP.PV_Cache = {} -- ProcessedDynamicStatCache

SWEP.AttTableCache = {}
SWEP.GetSubSlotListCache = nil
SWEP.CacheLastInvalidation = 0

SWEP.HookCache = {}
SWEP.AffectorsCache = nil
SWEP.HasNoAffectors = {}

SWEP.ExcludeFromRawStats = {
    ["PrintName"] = true,
}

SWEP.DynamicConditions = { -- Never cache these conditions because they will always change
    ["Recoil"] = true,
}

SWEP.PV_Tick = 0
SWEP.PV_Move = 0
SWEP.PV_Shooting = 0
SWEP.PV_Melee = 0

SWEP.WantToInvalidateCache = false


--[[ Variables ]]--

local singleplayer = game.SinglePlayer()
local entityGetTable = FindMetaTable("Entity").GetTable
local ARC9HeatCapacityGPVOverflow = false



--[[ Helpers ]]--

local Lerp = function(a, v1, v2)
    return v1 + (a * (v2 - v1))
end



--[[ Class Methods ]]--

function SWEP:ClearLongCache() -- would rename this to "ClearProcessedCache" or smth i dunno
    self.PV_Cache = {}
    self.PV_CacheLong = {}
end


function SWEP:InvalidateCache()
    self.AttachmentMenuCache = nil
    if singleplayer and self:GetOwner():IsPlayer() then
        self:CallOnClient("InvalidateCache")
    end

    self.WantToInvalidateCache = true
end


function SWEP:DoInvalidateCache()
    self.AttachmentMenuCache = nil
    self.WantToInvalidateCache = false

    self.StatCache = {}
    self:ClearLongCache()

    self.AttTableCache = {}
    
    self.HookCache = {}
    self.AttPosCache = {}
    self.AdvancedCamoCache = nil
    self.AffectorsCache = nil
    self.ElementsCache = nil
    self.ElementTablesCache = nil
    self.RecoilPatternCache = {}
    self.CachedToggleAttsStatus = nil
    -- self.ScrollLevels = {} -- moved to PostModify
    self.HasNoAffectors = {}
    self.ListOfToggleableAttSlots = nil

    self.GetSubSlotListCache = nil
    self.CacheLastInvalidation = CurTime()

    self:SetBaseSettings()
end


function SWEP:GetFinalAttTableFromAddress(address)
    return self:GetFinalAttTable(self:LocateSlotFromAddress(address))
end


local function getFinalAttTable(self, slot)
    if !slot or !slot.Installed then return {} end

    local cache = self.AttTableCache[slot]
    if cache then
        local result = table.Copy(cache) -- Create a copy so we don't mutate the cache
        if result.ToggleStats then
            table.Merge(result, result.ToggleStats[slot.ToggleNum or 1] or {})
        end
        return result
    end

    local atttbl = table.Copy(ARC9.GetAttTable(slot.Installed) or {})

    if self.AttachmentTableOverrides and self.AttachmentTableOverrides[slot.Installed] then
        atttbl = table.Merge(atttbl, self.AttachmentTableOverrides[slot.Installed])
    end

    self.AttTableCache[slot] = atttbl

    local result = table.Copy(atttbl) -- Create a copy of the new cache
    if result.ToggleStats then
        table.Merge(result, result.ToggleStats[slot.ToggleNum or 1] or {})
    end

    return result
end

function SWEP:GetFinalAttTable(slot)
    return getFinalAttTable(self, slot)
end


local getAllAffectors
do

    getAllAffectors = function(self)
        if self.AffectorsCache then return self.AffectorsCache end

        -- local aff = {table.Copy(self:GetTable())}
        local aff = {self:GetTable()}

        local affLength = 1

        if not ARC9.OverrunSights then
            ARC9.OverrunSights = true
            local originalSightTable = self:GetSight().OriginalSightTable

            if originalSightTable then
                affLength = affLength + 1
                aff[affLength] = originalSightTable
            end

            ARC9.OverrunSights = false
        end

        local subSlotList = self:GetSubSlotList()
        local subSlotListLength = #subSlotList

        for i = 1, subSlotListLength do
            local atttbl = getFinalAttTable(self, subSlotList[i])

            if atttbl then
                affLength = affLength + 1
                aff[affLength] = atttbl
            end
        end

        if not ARC9.OverrunFiremodes then
            ARC9.OverrunFiremodes = true
            affLength = affLength + 1
            aff[affLength] = self:GetCurrentFiremodeTable()
            ARC9.OverrunFiremodes = false
        end

        if not ARC9.OverrunAttElements then
            ARC9.OverrunAttElements = true

            local eles = self:GetAttachmentElements()

            for _, eletable in ipairs(eles) do
                if eletable then
                    affLength = affLength + 1
                    aff[affLength] = eletable
                end
            end

            ARC9.OverrunAttElements = false
        end

        self.AffectorsCache = aff

        return aff
    end
end

function SWEP:GetAllAffectors()
    return getAllAffectors(self)
end


local function runHook(self, cacheOwner, val, data)
    local any = false
    local hookCache = (cacheOwner.HookCache or self.HookCache)[val]

    if hookCache then
        for i = 1, #hookCache do
            local d = hookCache[i](self, data)

            if d ~= nil then
                data = d
            end

            any = true
        end

        local data2 = hook.Run("ARC9_" .. val, self, data)
        if data2 ~= nil then
            data = data2
        end

        return data, any
    end

    local cacheLen = 0
    local newCache = {}
    local allAffectors = getAllAffectors(self)
    local affectorsCount = #allAffectors

    for i = 1, affectorsCount do
        local elem = allAffectors[i]
        local mod = elem[val]

        if mod and isfunction(mod) then
            any = true
            cacheLen = cacheLen + 1
            newCache[cacheLen] = mod

            local d = mod(self, data)
            if d ~= nil then
                data = d
            end
        end
    end

    self.HookCache[val] = newCache
    local data2 = hook.Run("ARC9_" .. val, self, data)
    if data2 ~= nil then
        data = data2
    end

    return data, any
end

function SWEP:RunHook(val, data)
    return runHook(self, self, val, data)
end


local function getValue(self, cacheOwner, val, base, condition, amount, donotcache) -- preventing .__index overhead i guess
    condition = condition or ""
    amount = amount or 1

    -- Les vues de validation ont un __index qui prépare leurs propres données.
    -- Sur une instance, la lecture brute est inutile si la condition est en cache.
    local stat = base
    local deferred = base == nil and cacheOwner ~= self
    if base == nil and not deferred then stat = self[val] end
    local valContCondition = val .. condition
    if (cacheOwner.HasNoAffectors or self.HasNoAffectors)[valContCondition] then
        if deferred then return self[val] end
        return stat
    end

    local unaffected = true
    
    local baseContValContCondition = base and (base == 1 and "1" or tostring(base)) .. valContCondition or valContCondition

    if not (cacheOwner.DynamicConditions or self.DynamicConditions)[condition] and not donotcache then
        local cache = (cacheOwner.StatCache or self.StatCache)[baseContValContCondition]
    
        if cache ~= nil then
            -- Les hooks peuvent encore changer la valeur à chaque lecture.
            local hookstat = runHook(self, cacheOwner, val .. "Hook" .. condition, cache)
            if hookstat ~= nil then cache = hookstat end

            return cache
        end
    end

    if deferred then stat = self[val] end
    if type(stat) == "table" then stat.BaseClass = nil end

    local priority = 0
    local allAffectors = getAllAffectors(self)
    local affectorsCount = #allAffectors

    if not self.ExcludeFromRawStats[val] then
        local priorityKey = valContCondition .. "_Priority"
        for i = 1, affectorsCount do
            local elem = allAffectors[i]
            if elem == nil then continue end
            local att_priority = elem[priorityKey] or 1
            
            local mod = elem[valContCondition]
            if mod == nil then continue end

            if att_priority >= priority then
                -- if this is the base weapon and we passed a modified base, scale relative to base stat
                if i == 1 and base ~= nil and condition ~= "" and type(stat) == "number" and type(elem[val]) == "number" and elem[val] ~= 0 and type(mod) == "number" then
                    stat = base * (mod / elem[val])
                else
                    stat = mod
                end
                priority = att_priority
                unaffected = false
            end
        end
    end

	local keyName = val .. "Override" .. condition
	local priorityKey = keyName .. "_Priority"
    for i = 1, affectorsCount do -- overriding
        local elem = allAffectors[i]
        local mod = elem[keyName]
        local att_priority = elem[priorityKey] or 1
        
        if mod ~= nil then
            if att_priority >= priority then
                stat = mod
                priority = att_priority
                unaffected = false
            end
        end
    end

    if type(stat) == "number" then
		local additive, multiplier = val .. "Add" .. condition, val .. "Mult" .. condition
        for i = 1, affectorsCount do -- addition
            local elem = allAffectors[i]
            local mod = elem[additive]
            if type(mod) == "number" then
                stat = stat + mod * amount
            
                unaffected = false
            end
        end

        for i = 1, affectorsCount do -- multiplication
            local elem = allAffectors[i]
            local mod = elem[multiplier]
            if type(mod) == "number" then
                stat = stat * (amount == 1 and mod or (1 + (mod - 1) * amount))

                unaffected = false
            end
        end
    end

    if type(stat) == 'table' then stat.BaseClass = nil end -- ???

    local preHookStat = stat
    local hookstat, any = runHook(self, cacheOwner, val .. "Hook" .. condition, stat)
    if hookstat ~= nil then stat = hookstat end
    if any then unaffected = false end
    local ughhh = not self.DynamicConditions[condition] and not donotcache

	if ughhh then
		self.HasNoAffectors[valContCondition] = unaffected
		self.StatCache[baseContValContCondition] = preHookStat
	end

    return stat
end

function SWEP:GetValue(val, base, condition, amount, donotcache)
    local cacheOwner = self
    if entityGetTable and self.GetTable == entityGetTable then cacheOwner = entityGetTable(self) or self end
    return getValue(self, cacheOwner, val, base, condition, amount, donotcache)
end

-- Les noms des conditions sont indépendants du joueur. Les valeurs et
-- les modificateurs restent ceux de l'instance et de la commande courante.
local conditions, nameCount = {}, 0
local suffixes = {
    "FirstShot", "EvenShot", "OddShot", "Empty", "EmptyUBGL",
    "Reload", "EvenReload", "OddReload", "Bipod", "Sighted",
    "Sights", "HipFire", "Hot", "Heated", "Melee", "Shooting",
    "Recoil", "Move"
}
local function namesFor(val)
    local names = {}
    for _, suffix in ipairs(suffixes) do
        names[suffix] = val .. suffix
    end
    if type(val) == "string" and #val <= 80 then
        if nameCount >= 256 then conditions, nameCount = {}, 0 end
        conditions[val] = names
        nameCount = nameCount + 1
    end
    return names
end

function SWEP:GetProcessedValue(val, isstatic, base)
	-- Utiliser les tables déjà invalidées par ARC9. Une lecture de valeur
	-- statique en cache ne doit pas interroger les variables de simulation.
	local cacheOwner = self
	if entityGetTable and self.GetTable == entityGetTable then cacheOwner = entityGetTable(self) or self end
	local swepDt
	if val == "Malfunction" or val == "Overheat" then
		swepDt = cacheOwner.dt or self.dt
		if val == "Malfunction" and swepDt.Jammed or val == "Overheat" and swepDt.HeatLockout then return true end
	end

	local processedValueName = base and val .. (base == 1 and "1" or tostring(base)) or val
	local ticks
	if isstatic and not (cacheOwner.DynamicConditions or self.DynamicConditions)[val] then
		local cache = (cacheOwner.PV_CacheLong or self.PV_CacheLong)[processedValueName]
		if cache ~= nil then return cache end
	else
		ticks = engine.TickCount()
		local values = cacheOwner.PV_Cache or self.PV_Cache
		if (cacheOwner.PV_Tick or self.PV_Tick) >= ticks then
			local cache = values[processedValueName]
			if cache ~= nil then return cache end
		elseif next(values) ~= nil then
            -- Une seule valeur dynamique est fréquente en déplacement.
            -- Réutiliser uniquement la table privée créée pour cette instance.
            if cacheOwner ~= self and cacheOwner.PV_Cache == values and not getmetatable(values) then
                for field in pairs(values) do values[field] = nil end
            else
                self.PV_Cache = {}
            end
		end
	end

	swepDt = swepDt or cacheOwner.dt or self.dt
    local stat = getValue(self, cacheOwner, val, base)
    -- if true then return stat end

    local curTime = CurTime()
    local owner = self:GetOwner()
    local isOwnerValid = owner:IsValid()
    local isOwnerNPC = owner:IsNPC()

    if isOwnerNPC then
        stat = getValue(self, cacheOwner, val, stat, "NPC", nil, isstatic) -- isstatic to avoid caching unnecessary data, since the processed value will be cached itself
    end


    if not swepDt.UBGL then
        if getValue(self, cacheOwner, "Silencer") then stat = getValue(self, cacheOwner, val, stat, "Silenced", nil, isstatic) end
    else
        stat = getValue(self, cacheOwner, val, stat, "UBGL", nil, isstatic)
    end

    if not isstatic and not isOwnerNPC then -- nobody is gonna fucking notice that npcs process these stats either way
		local names = conditions[val] or namesFor(val)
		-- Un affixe déjà reconnu sans effet renvoie la valeur d’entrée.
		-- Relire la table après les hooks, qui peuvent invalider les modificateurs.
		if (stat == nil or not (cacheOwner.HasNoAffectors or self.HasNoAffectors)[names.FirstShot]) and swepDt.BurstCount == 0 then
			stat = getValue(self, cacheOwner, val, stat, "FirstShot")
		end
		local parity = swepDt.NthShot % 2 == 0 and "EvenShot" or "OddShot"
		if (stat == nil or not (cacheOwner.HasNoAffectors or self.HasNoAffectors)[names[parity]]) then stat = getValue(self, cacheOwner, val, stat, parity) end
		if self:Clip1() == 0 and (stat == nil or not (cacheOwner.HasNoAffectors or self.HasNoAffectors)[names.Empty]) then
			stat = getValue(self, cacheOwner, val, stat, "Empty")
		end
		if swepDt.UBGL and self:Clip2() == 0 and (stat == nil or not (cacheOwner.HasNoAffectors or self.HasNoAffectors)[names.EmptyUBGL]) then
			stat = getValue(self, cacheOwner, val, stat, "EmptyUBGL")
		end
		if (stat == nil or not (cacheOwner.HasNoAffectors or self.HasNoAffectors)[names.Reload]) and swepDt.Reloading then
			stat = getValue(self, cacheOwner, val, stat, "Reload")
		end
		local reload = swepDt.NthReload % 2 == 0 and "EvenReload" or "OddReload"
		if (stat == nil or not (cacheOwner.HasNoAffectors or self.HasNoAffectors)[names[reload]]) then stat = getValue(self, cacheOwner, val, stat, reload) end
		if (stat == nil or not (cacheOwner.HasNoAffectors or self.HasNoAffectors)[names.Bipod]) and swepDt.Bipod then
			stat = getValue(self, cacheOwner, val, stat, "Bipod")
		end

		local hasNoAffectors = cacheOwner.HasNoAffectors or self.HasNoAffectors
        local sightedbruh = hasNoAffectors[names.Sighted] -- les deux noms existent dans des extensions

        if not hasNoAffectors[names.Sights] or not hasNoAffectors[names.HipFire] or !sightedbruh then
            local sightAmount = swepDt.SightAmount

            if type(stat) == 'number' then
                if sightAmount >= 1 and sightedbruh then
                    stat = getValue(self, cacheOwner, val, stat, "Sighted")
                else
                    local hipfire = getValue(self, cacheOwner, val, stat, "HipFire")
                    local sights = getValue(self, cacheOwner, val, stat, "Sights")

                    if isnumber(hipfire) and isnumber(sights) then
                        stat = Lerp(sightAmount, hipfire, sights)
                    end
                end
            else
                if sightAmount >= 1 then
                    if !sightedbruh then
                        stat = getValue(self, cacheOwner, val, stat, "Sighted")
                    else
                        stat = getValue(self, cacheOwner, val, stat, "Sights")
                    end
                else
                    stat = getValue(self, cacheOwner, val, stat, "HipFire")
                end
            end
        end

        if not ARC9HeatCapacityGPVOverflow and (not hasNoAffectors[names.Hot] or not hasNoAffectors[names.Heated]) then
            local heatAmount = swepDt.HeatAmount
            local hasHeat = heatAmount > 0

            if hasHeat and base ~= "HeatCapacity" then
                ARC9HeatCapacityGPVOverflow = true
                local cap = self:GetProcessedValue("HeatCapacity")
                ARC9HeatCapacityGPVOverflow = false

                if type(stat) == 'number' then
                    local hot = getValue(self, cacheOwner, val, stat, "Hot")

                    if heatAmount >= cap then
                        local heated = getValue(self, cacheOwner, val, stat, "Heated")
                        stat = (heated == stat and hot ~= stat) and hot or heated
                    elseif hasHeat then
                        stat = Lerp(heatAmount / cap, stat, hot)
                    end

                else
                    if heatAmount >= cap then
                        local heated = getValue(self, cacheOwner, val, stat, "Heated")
                        stat = (heated == stat and hot ~= stat) and hot or heated
                    elseif hasHeat then
                        stat = getValue(self, cacheOwner, val, stat, "Hot")
                    end
                end
            end
        end

        local lastMeleeTime = not hasNoAffectors[names.Melee] and swepDt.LastMeleeTime
        if lastMeleeTime and lastMeleeTime < curTime then
            local pft = curTime - lastMeleeTime
            local d = pft / (getValue(self, cacheOwner, "PreBashTime") + getValue(self, cacheOwner, "PostBashTime"))
            d = 1 - math.Clamp(d, 0, 1)

            if type(stat) == 'number' then
                stat = Lerp(d, stat, getValue(self, cacheOwner, val, stat, "Melee"))
            elseif d > 0 then
                stat = getValue(self, cacheOwner, val, stat, "Melee")
            end
        end

        if not hasNoAffectors[names.Shooting] then
            local nextPrimaryFire = self:GetNextPrimaryFire()

            if nextPrimaryFire + 0.1 > curTime then
                local pft = (nextPrimaryFire + 0.1) - curTime
                local d = math.Clamp(pft / 0.1, 0, 1)

                if type(stat) == 'number' then
                    stat = Lerp(d, stat, getValue(self, cacheOwner, val, stat, "Shooting"))
                elseif d > 0 then
                    stat = getValue(self, cacheOwner, val, stat, "Shooting")
                end
            end
        end

		-- À zéro, le plafond ne peut pas donner un poids positif au modificateur.
		if val ~= "RecoilModifierCap" and not hasNoAffectors[names.Recoil]
			and (CLIENT or swepDt.RecoilAmount > 0) then
			local recoilAmount = math.min(self:GetProcessedValue("RecoilModifierCap"), swepDt.RecoilAmount)
			if recoilAmount > 0 then stat = getValue(self, cacheOwner, val, stat, "Recoil", recoilAmount) end
		end

        if --[[not isOwnerNPC and]] isOwnerValid then
            if owner:OnGround() and owner:GetMoveType() ~= MOVETYPE_NOCLIP then
                if owner:IsSprinting() and !self:StillWaiting() then
                    stat = getValue(self, cacheOwner, val, stat, "Sprint")
                elseif owner:Crouching() then
                    stat = getValue(self, cacheOwner, val, stat, "Crouch")
                end
                
            else
                stat = getValue(self, cacheOwner, val, stat, "MidAir")
            end
        end

        if not hasNoAffectors[names.Move] and isOwnerValid then
            local maxspd = owner:IsPlayer() and owner:GetWalkSpeed() or 250
            local spd = math.min(owner:GetAbsVelocity():Length2D(), maxspd) / maxspd
            self.PV_Move = spd

            if type(stat) == 'number' then
                stat = Lerp(spd, stat, getValue(self, cacheOwner, val, stat, "Move"))
            else
                if spd > 0 then
                    stat = getValue(self, cacheOwner, val, stat, "Move")
                end
            end
        end

        if swepDt.GrenadeTossing then
            stat = getValue(self, cacheOwner, val, stat, "Toss")
        end
    end

    if isstatic and not self.DynamicConditions[val] then
        self.PV_CacheLong[processedValueName] = stat
    else
		-- Un hook peut transformer une valeur statique en valeur dynamique pendant la lecture.
		if ticks == nil then
			ticks = engine.TickCount()
			if self.PV_Tick < ticks then self.PV_Cache = {} end
		end
        local current = cacheOwner.PV_Cache or self.PV_Cache
        current[processedValueName] = stat
        if (cacheOwner.PV_Tick or self.PV_Tick) < ticks then self.PV_Tick = ticks + (isOwnerNPC and 16 or 0) end
    end

    return stat
end

local canonicalGetProcessedValue = SWEP.GetProcessedValue

function SWEP:GetCachedARC9ImpactStats(processedGetter)
    if processedGetter ~= canonicalGetProcessedValue then return end
    local dynamic, values = self.DynamicConditions, self.PV_CacheLong
    if not istable(dynamic) or not istable(values) or getmetatable(dynamic) or getmetatable(values) then return end
    if dynamic.DamageMax or dynamic.Penetration then return end
    local damage, penetration = values.DamageMax, values.Penetration
    if isnumber(damage) and isnumber(penetration) then return damage, penetration end
end

