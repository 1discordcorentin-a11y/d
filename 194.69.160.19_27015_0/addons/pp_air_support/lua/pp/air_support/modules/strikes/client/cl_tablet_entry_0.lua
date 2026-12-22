-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/modules/strikes/client/cl_tablet_entry.lua
if SERVER then return false end

local A = PPAirSupport
local screen = A.TabletScreen
local NETWORK_OPEN = "pp/air-support/open-tablet"
local REQUEST_ALERTS = "RDV.DEFCON.REQUEST_TABLET_MENU"
local REQUEST_REINFORCEMENTS = "pp/air-support/reinforcements"
local ALERT_TIMEOUT = 8
local ALERT_RATE = 1.05
local REINFORCEMENT_RATE = 0.5
local alertRoute, alertRequest
local nextAlertRequest, nextReinforcementRequest = 0, 0
local lastCapabilities, lastOptions

local function closeAlerts()
	local route = alertRoute
	if not route then return end
	alertRoute = nil
	screen.Back(route.page)
end
A.CloseTabletAlerts = closeAlerts

local function waitAlerts(route)
	local now = RealTime()
	if now >= route.deadline then return "Pas de réponse. Revenez en arrière pour réessayer." end
	local previous = alertRequest
	if not route.sent and route == alertRoute and now >= nextAlertRequest
		and (not previous or now >= previous.deadline) then
		route.sent, route.deadline = true, now + ALERT_TIMEOUT
		alertRequest, nextAlertRequest = route, now + ALERT_RATE
		net.Start(REQUEST_ALERTS)
		net.SendToServer()
	end

	return "Vérification des autorisations."
end

local function codesAllowed(id)
	local caps = A.GetClientCapabilities()

	return caps and caps.codes == true and (id == nil or caps.codeItems and caps.codeItems[id] == true)
end

local function alertRows(route)
	if not route.entries then return nil, waitAlerts(route) end
	local rows = {}
	local active = route.current()
	local available = codesAllowed()
	for _, entry in ipairs(route.entries) do
		if not codesAllowed(entry.id) then continue end
		local current = entry.id == active
		rows[#rows + 1] = {
			"alert", entry.name, current and "Statut actuel" or entry.description,
			available and not current and entry.select or nil, entry.color, current,
		}
	end

	return rows
end

local function firstLine(text, role)
	local ui = PP.UI.Modern or PP.UI
	local lines = ui.Wrap(text or "", role, 648)
	if #lines > 1 then return lines[1] .. "." end

	return lines[1] or ""
end

function A.ReceiveTabletAlerts(entries, current, onSelect)
	local route = alertRequest
	alertRequest = nil
	if not route or route ~= alertRoute or route.entries or RealTime() >= route.deadline then return end
	local function submit(id)
		if route ~= alertRoute or route.submitted or id == current() or not codesAllowed(id) then return end
		route.submitted = true
		onSelect(id)
		closeAlerts()
	end

	route.current, route.entries, route.submit = current, {}, submit
	for _, entry in ipairs(entries) do
		local id = entry.id
		route.entries[#route.entries + 1] = {
			id = id,
			name = firstLine(entry.name, "worldCaption"),
			description = firstLine(entry.description, "worldSmall"),
			color = entry.color,
			select = function() submit(id) end,
		}
	end
end

function A.RefreshTabletAlerts()
	local route = alertRoute
	if not route or not route.entries or not route.submit or not RDV.DEFCON.TabletEntries then return end
	local rows = {}
	for _, entry in ipairs(RDV.DEFCON.TabletEntries()) do
		local id = entry.id
		rows[#rows + 1] = {
			id = id, name = firstLine(entry.name, "worldCaption"),
			description = firstLine(entry.description, "worldSmall"), color = entry.color,
			select = function() route.submit(id) end,
		}
	end
	route.entries = rows
end

local function openAlerts()
	if not screen.IsOpen() or not codesAllowed() then return end
	if alertRoute then closeAlerts() end
	local now = RealTime()
	local route = {deadline = math.max(now, alertRequest and alertRequest.deadline or 0) + ALERT_TIMEOUT}
	route.page = screen.OpenPage("Codes d'alerte", function() return alertRows(route) end, function()
		if alertRoute == route then alertRoute = nil end
	end)
	if not route.page then return end
	alertRoute = route
	waitAlerts(route)
end

local function requestReinforcements()
	local now = CurTime()
	if now < nextReinforcementRequest or not screen.CoversGameplayHUD() then return false end
	local caps = A.GetClientCapabilities()
	if not caps or caps.reinforcements ~= true or A.IsClientRestricted() then return false end
	nextReinforcementRequest = now + REINFORCEMENT_RATE
	net.Start(REQUEST_REINFORCEMENTS)
	net.SendToServer()
	return true
end

local function options()
	local caps = A.GetClientCapabilities()
	if not caps then
		return nil, A.ClientStream and A.ClientStream.failed and "Liaison indisponible. Rallumez la tablette."
			or "Synchronisation des autorisations."
	end

	if caps ~= lastCapabilities then
		lastCapabilities = caps
		lastOptions = {
			alerts = codesAllowed() and openAlerts or nil,
			settings = caps.settings and function() A.TabletSettings.Open() end or nil,
			reinforcements = caps.reinforcements and requestReinforcements or nil,
			reinforcementReason = caps.reinforcementReason,
		}
	end

	return lastOptions
end

local function setDemand(needed)
	A.SetStateNeeded("connect", needed)
end

function A.OpenTablet()
	if not screen then return false end

	return screen.Open(options, setDemand, closeAlerts)
end

net.Receive(NETWORK_OPEN, function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	local weapon = ply:GetActiveWeapon()
	if not IsValid(weapon) or not weapon.PPTabletScreen then return end
	if not A.OpenTablet() then A.SafeNotify(nil, "Écran de la tablette indisponible.", "error") end
end)

return true

