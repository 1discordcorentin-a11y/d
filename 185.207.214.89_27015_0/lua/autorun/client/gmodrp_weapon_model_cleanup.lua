-- oink.industries
-- lua source: lua/autorun/client/gmodrp_weapon_model_cleanup.lua
-- Workshop SCK bases (notably clout_gun_base) do not always remove their
-- clientside models. Keep ownership independent of their OnRemove overrides.

local ENTITY = FindMetaTable('Entity')
local GetTable = ENTITY.GetTable
local IsDormant = ENTITY.IsDormant

local SWEEP_PERIOD = 2
local SWEEP_STEP = 0.1
local SWEEP_MIN_BATCH = 8

local tracked = {}

local function addElements(elements, models)
    if type(elements) ~= 'table' then return end
    for _, element in pairs(elements) do
        if type(element) == 'table' then
            local model = element.modelEnt
            if model and IsValid(model) and model:EntIndex() == -1 then models[model] = true end
        end
    end
end

local function collect(tab, models)
    if not tab then return models end
    addElements(tab.VElements, models)
    addElements(tab.WElements, models)
    local wm = tab.WMEnt
    if wm and IsValid(wm) and wm:EntIndex() == -1 then models[wm] = true end
    return models
end

local function removeOwned(weapon)
    local models = tracked[weapon] or {}
    if IsValid(weapon) then collect(GetTable(weapon), models) end
    for model in pairs(models) do if IsValid(model) then model:Remove() end end
    tracked[weapon] = nil
end

local function ownsModels(tab)
    return tab.VElements ~= nil or tab.WElements ~= nil or tab.WM ~= nil or tab.WMEnt ~= nil
end

local function track(weapon)
    if not IsValid(weapon) or not weapon:IsWeapon() then return end
    local tab = GetTable(weapon)
    if not tab or not (tab.GmodRPOwnedModels or ownsModels(tab) or weapon.CreateModels) then return end

    local models = tracked[weapon]
    if not models then
        models = tab.GmodRPOwnedModels or {}
        tab.GmodRPOwnedModels = models
        tracked[weapon] = models
        weapon:CallOnRemove('GmodRPWeaponModels', removeOwned)
    end
    collect(tab, models)
end

hook.Add('OnEntityCreated', 'GmodRPWeaponModels', function(ent)
    if not IsValid(ent) or not ent:IsWeapon() then return end
    track(ent)
    -- Initialize builds VElements/WElements after entity creation.
    timer.Simple(0, function() track(ent) end)
end)

hook.Add('NetworkEntityCreated', 'GmodRPWeaponModels', track)

local pending = {}

hook.Add('NotifyShouldTransmit', 'GmodRPWeaponModels', function(ent, shouldTransmit)
    if not shouldTransmit then
        pending[ent] = nil
        return
    end
    if not IsValid(ent) or not ent:IsWeapon() then return end
    if not ent.CreateModels and not (isstring(ent.WM) and not IsValid(ent.WMEnt)) then return end
    pending[ent] = RealTime() + 0.15
end)

hook.Add('EntityRemoved', 'GmodRPWeaponModels', function(ent)
    pending[ent] = nil
    if tracked[ent] or not IsValid(ent) or not ent:IsWeapon() then return end
    local tab = GetTable(ent)
    if tab and not tab.GmodRPOwnedModels and ownsModels(tab) then removeOwned(ent) end
end)

local function needsModels(elements)
    if type(elements) ~= 'table' then return false end
    for _, v in pairs(elements) do
        if type(v) == 'table' then
            if v.type == 'Model' and isstring(v.model) and v.model ~= '' then
                if not IsValid(v.modelEnt) or v.createdModel ~= v.model then return true end
            elseif v.type == 'Sprite' and isstring(v.sprite) and v.sprite ~= '' then
                if not v.spriteMaterial or v.createdSprite ~= v.sprite then return true end
            end
        end
    end
    return false
end

local function restoreModels(ent)
    local tab = GetTable(ent)
    if not tab or not ownsModels(tab) then return end
    if ent.CreateModels then
        if needsModels(tab.VElements) then ent:CreateModels(tab.VElements) end
        if needsModels(tab.WElements) then ent:CreateModels(tab.WElements) end
    end
    if isstring(tab.WM) and not IsValid(tab.WMEnt) then
        tab.WMEnt = ClientsideModel(tab.WM, RENDERGROUP_BOTH)
        if IsValid(tab.WMEnt) then tab.WMEnt:SetNoDraw(true) end
    end
    track(ent)
end

hook.Add('Think', 'GmodRPWeaponModels', function()
    if not next(pending) then return end
    local now, me, budget = RealTime(), LocalPlayer(), 4
    for ent, due in pairs(pending) do
        if not IsValid(ent) or IsDormant(ent) then
            pending[ent] = nil
        else
            local owner = ent:GetOwner()
            local spare = IsValid(owner) and owner ~= me and owner:IsPlayer()
                and ent:GetMoveParent() == owner and owner:GetActiveWeapon() ~= ent
            if not spare or (now >= due and budget > 0) then
                pending[ent] = nil
                if spare then budget = budget - 1 end
                restoreModels(ent)
            end
        end
    end
end)

local function trackExisting()
    for _, ent in ents.Iterator() do track(ent) end
end

hook.Add('InitPostEntity', 'GmodRPWeaponModels', trackExisting)
if IsValid(LocalPlayer()) then trackExisting() end

-- Retain replaced models until they can be explicitly released. This also
-- covers reinitialization by workshop code without replacing its functions.
local function sweep(weapon)
    local previous = tracked[weapon]
    if not previous then return end

    local valid = IsValid(weapon)
    if valid and IsDormant(weapon) then return end

    local tab = valid and GetTable(weapon)
    local current = collect(tab, {})
    for model in pairs(previous) do
        if not current[model] and IsValid(model) then model:Remove() end
    end
    if tab then tab.GmodRPOwnedModels = current end
    tracked[weapon] = valid and current or nil
end

local queue, queued, cursor = {}, 0, 1
local nextSweep = 0

timer.Create('GmodRPWeaponModels', SWEEP_STEP, 0, function()
    if cursor > queued then
        local now = CurTime()
        if now < nextSweep then return end
        nextSweep = now + SWEEP_PERIOD

        local n = 0
        for weapon in pairs(tracked) do
            n = n + 1
            queue[n] = weapon
        end
        for i = n + 1, queued do queue[i] = nil end
        queued, cursor = n, 1
        if n == 0 then return end
    end

    local batch = math.max(SWEEP_MIN_BATCH, math.ceil(queued * SWEEP_STEP / SWEEP_PERIOD))
    local last = math.min(queued, cursor + batch - 1)
    for i = cursor, last do
        sweep(queue[i])
        queue[i] = false
    end
    cursor = last + 1
end)

do
	local id = "GmodRP.Holstered"
	local hidden, cursor = {}, 0

	local function show(w)
		if not hidden[w] then return end
		hidden[w] = nil
		if IsValid(w) then w:RemoveEffects(EF_NODRAW) end
	end

	local function scan()
		local me = LocalPlayer()
		if not IsValid(me) then return end
		local list = player.GetAll()
		if #list == 0 then return end
		for _, p in ipairs(list) do show(p:GetActiveWeapon()) end
		for i = 1, math.min(5, #list) do
			cursor = cursor % #list + 1
			local p = list[cursor]
			if p ~= me and not p:IsDormant() and p:Alive() and not p:GetNoDraw() then
				local active = p:GetActiveWeapon()
				for _, w in ipairs(p:GetWeapons()) do
					if w ~= active and w:GetOwner() == p and w:GetMoveParent() == p
						and not w:IsDormant() and not w:IsEffectActive(EF_NODRAW) then
						w:AddEffects(EF_NODRAW)
						hidden[w] = p
					end
				end
			end
		end
	end

	local function reset()
		for w in pairs(hidden) do show(w) end
	end

	local previous = (hook.GetTable().ShutDown or {})[id]
	if previous then previous() end
	hook.Add("Think", id, scan)
	hook.Add("PlayerSwitchWeapon", id, function(_, _, w) show(w) end)
	hook.Add("NotifyShouldTransmit", id, show)
	hook.Add("EntityRemoved", id, function(w) hidden[w] = nil end)
	hook.Add("ShutDown", id, reset)
	timer.Create(id, 0.15, 0, function()
		for w, p in pairs(hidden) do
			if not IsValid(w) or not IsValid(p) or w:GetOwner() ~= p
				or w:GetMoveParent() ~= p or w:IsDormant() then show(w) end
		end
	end)
end

