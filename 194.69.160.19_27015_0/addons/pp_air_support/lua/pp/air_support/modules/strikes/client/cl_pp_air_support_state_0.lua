-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/client/cl_pp_air_support_state.lua
local function load()
if SERVER then return end

PPAirSupport = PPAirSupport or {}
PPAirSupport.ClientState = PPAirSupport.ClientState or {
    playerCooldownEnd = 0,
    items = {},
    restricted = false,
    restrictedUntil = 0,
    globalRestricted = false,
    globalRestrictedUntil = 0,
    lastSync = 0
}

local function applyState(value)
    local state = PPAirSupport.ClientState
    if istable(value.g) then
        local items = {}
        for _, row in ipairs(value.g.rows or {}) do
            local index = tonumber(row[1])
            if index and index >= 0 and index <= 255 then
                items[index] = {typeCooldownEnd = tonumber(row[2]) or 0, stock = tonumber(row[3]) or 0,
                    maxStock = tonumber(row[4]) or 0, nextRegen = tonumber(row[5]) or 0,
                    globalCooldownEnd = tonumber(row[6]) or 0, independent = row[7] == 1, unlimited = row[8] == 1}
            end
        end
        state.items, state.globalRevision = items, value.g.revision
    end
    if istable(value.p) then
        state.playerCooldownEnd = tonumber(value.p.cooldown) or 0
        state.personal = {}
        for _, row in ipairs(value.p.personal or {}) do
            state.personal[tonumber(row[1]) or -1] = tonumber(row[2]) or 0
        end
        state.restricted, state.restrictedUntil = value.p.restricted == true, tonumber(value.p.untilTime) or 0
        state.globalRestricted, state.globalRestrictedUntil = value.p.globalRestricted == true, tonumber(value.p.globalUntil) or 0
        state.privateRevision = value.p.revision
    end
    if istable(value.c) then
        PPAirSupport.TabletSettings.ApplyPublicCatalog(value.c)
        state.catalogVersion = (state.catalogVersion or 0) + 1
    end
    if istable(value.a) then
        local items = {}
        for index, allowed in pairs(value.a.items or {}) do items[tonumber(index) or -1] = allowed == true end
        local aircraft = {}
        for index, available in pairs(value.a.aircraft or {}) do aircraft[tonumber(index) or -1] = available == true end
        local codes = {}
        for id, allowed in pairs(value.a.codeItems or {}) do codes[tonumber(id) or -1] = allowed == true end
        value.a.items, value.a.aircraft, value.a.codeItems = items, aircraft, codes
        state.capabilities = value.a
    end
    state.lastSync = CurTime()
    hook.Run("PPAirSupport.StateChanged")
end

local stream = PP_Core.Demand.BindClient("aas", "AAS_DemandV1", "AAS_StateV1", {
    sources = {"connect", "catalogue"}, apply = applyState,
    reset = function()
        PPAirSupport.ClientState.items = {}
        PPAirSupport.ClientState.personal, PPAirSupport.ClientState.playerCooldownEnd = {}, 0
        PPAirSupport.ClientState.capabilities = nil
        PPAirSupport.ClientState.lastSync = 0
        hook.Run("PPAirSupport.StateChanged")
    end,
    failed = function() hook.Run("PPAirSupport.StateChanged") end
})
PPAirSupport.ClientStream = stream

function PPAirSupport.SetStateNeeded(source, needed) stream:SetNeeded(source, needed) end
function PPAirSupport.ClientStateReady() return stream:Ready() end
function PPAirSupport.GetClientCapabilities() return stream:Ready() and PPAirSupport.ClientState.capabilities or nil end

net.Receive("AAS_Notify", function()
    local msg = net.ReadString() or ""
    local kind = net.ReadString() or "info"
    if PPAirSupport.SafeNotify then
        PPAirSupport.SafeNotify(nil, msg, kind)
    elseif notification and notification.AddLegacy then
        notification.AddLegacy(msg, kind == "error" and NOTIFY_ERROR or NOTIFY_HINT, 4)
    end
end)

function PPAirSupport.RequestStateSync()
    if not next(stream.needed) then return end
    if stream.failed then stream.failed, stream.attempts = false, 0 end
    stream:Recover()
end

function PPAirSupport.TimeLeft(endTime)
    if PPAirSupport.IsStaffTablet and PPAirSupport.IsStaffTablet(LocalPlayer()) then return 0 end
    return math.max(0, math.ceil((tonumber(endTime or 0) or 0) - CurTime()))
end

function PPAirSupport.ItemWait(index, stock)
	local state = PPAirSupport.ClientState
	local deadline = state.playerCooldownEnd or 0
	if stock.independent then deadline = state.personal and state.personal[index] or 0 end

	return PPAirSupport.TimeLeft(math.max(stock.typeCooldownEnd or 0, stock.globalCooldownEnd or 0, deadline))
end

function PPAirSupport.RestockLabel(selected)
	local api = PPAirSupport
	if api.IsStaffTablet and api.IsStaffTablet(LocalPlayer()) then return end
	local state = api.ClientState
	local caps = state and state.capabilities
	if not caps or not caps.items then return end
	local nextTime
	local heli = api.ReinforcementStockID or 0
	if selected == "reinforcements" then selected = heli end
	for id, item in pairs(state.items or {}) do
		if selected and selected ~= id or item.unlimited then continue end
		if id == heli and not caps.reinforcements or id ~= heli and not caps.items[id] then continue end
		if item.maxStock == 0 and selected then return "Rupture de stock" end
		if item.nextRegen and item.nextRegen > 0 and item.stock < item.maxStock then
			nextTime = math.min(nextTime or math.huge, item.nextRegen)
		end
	end
	if not nextTime then return end
	local left = math.max(0, math.ceil(nextTime - CurTime()))

	return string.format("Prochain stock dans %02d:%02d", math.floor(left / 60), left % 60)
end

function PPAirSupport.GetClientItemState(index)
    if PPAirSupport.IsStaffTablet and PPAirSupport.IsStaffTablet(LocalPlayer()) then
        return {typeCooldownEnd = 0, stock = 0, maxStock = 0}
    end
    return (PPAirSupport.ClientState and PPAirSupport.ClientState.items and PPAirSupport.ClientState.items[index]) or {
        typeCooldownEnd = 0,
        stock = 0,
        maxStock = 0
    }
end

function PPAirSupport.IsClientRestricted()
	if PPAirSupport.IsTabletJailed(LocalPlayer()) then return true, 0, false end
    if PPAirSupport.IsStaffTablet and PPAirSupport.IsStaffTablet(LocalPlayer()) then return false end
    local state = PPAirSupport.ClientState or {}

    if state.globalRestricted == true then
        local globalUntil = tonumber(state.globalRestrictedUntil or 0) or 0
        if globalUntil <= 0 or CurTime() < globalUntil then
            return true, globalUntil, true
        end
        state.globalRestricted = false
        state.globalRestrictedUntil = 0
    end

    if state.restricted ~= true then return false end
    local untilTime = tonumber(state.restrictedUntil or 0) or 0
    if untilTime > 0 and CurTime() >= untilTime then
        state.restricted = false
        return false
    end
    return true, untilTime, false
end


end
load()
return true

