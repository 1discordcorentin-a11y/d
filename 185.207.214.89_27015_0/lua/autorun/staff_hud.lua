-- oink.industries
-- lua source: lua/autorun/staff_hud.lua
if SERVER then
	AddCSLuaFile()
end

if SERVER then
	util.AddNetworkString 'staff.hudoff'

	concommand.Add('gmodrp_hudoff', function(pl, _, args)
		if not IsValid(pl) or not pl:IsServerStaff() then return end

		local state = args[1]

		net.Start 'staff.hudoff'
			net.WriteBool(state ~= nil)
			net.WriteBool(state == '1' or state == 'true')
		net.Send(pl)
	end)

	return
end

local EVENTS = {
	'HUDPaint',
	'HUDPaintBackground',
	'PostDrawHUD',
	'DrawOverlay',
	'HUDDrawTargetID',
	'HUDDrawPickupHistory',
	'DrawDeathNotice',
	'PostRenderVGUI'
}

local WORLD = {
	PostDrawTranslucentRenderables = { 'GmodRP_HUD' }
}

_G.StaffHud = _G.StaffHud or {}

local state = _G.StaffHud

local frames, framesSince = 0, RealTime()

hook.Add('Think', 'staff.hudoff.fps', function()
	frames = frames + 1
end)

---@return integer
local function takeFPS()
	local elapsed = RealTime() - framesSince
	local fps = (elapsed > 0) and (frames / elapsed) or 0

	frames, framesSince = 0, RealTime()

	return math.Round(fps)
end

local keepDrawn = {
	NetGraph = true
}

---@param name string
---@return boolean|nil
local function hideAll(name)
	if keepDrawn[name] then return end

	return false
end

---@param pnl Panel
---@return boolean
local function isMenu(pnl)
	return pnl:IsKeyboardInputEnabled() or pnl:HasHierarchicalFocus()
end

local function panelsOff()
	local hidden = {}
	state.hidden = hidden

	local root = _G.RootPanel
	if IsValid(root) and root:IsVisible() then
		hidden[#hidden + 1] = root
		root:SetVisible(false)
	end

	local world = vgui.GetWorldPanel()
	if not IsValid(world) then return end

	for _, pnl in ipairs(world:GetChildren()) do
		if IsValid(pnl) and pnl ~= root and pnl:IsVisible() and not isMenu(pnl) then
			hidden[#hidden + 1] = pnl
			pnl:SetVisible(false)
		end
	end
end

local function panelsOn()
	for _, pnl in ipairs(state.hidden or {}) do
		if IsValid(pnl) then
			pnl:SetVisible(true)
		end
	end

	if IsValid(_G.RootPanel) then
		_G.RootPanel:SetVisible(true)
	end

	state.hidden = nil
end

local function hudOff()
	if state.stash then return end

	local stash = {}
	state.stash = stash

	for _, event in ipairs(EVENTS) do
		local hooks = hook.GetTable()[event]
		if not hooks then continue end

		stash[event] = {}

		for name, fn in pairs(hooks) do
			stash[event][name] = fn
			hook.Remove(event, name)
		end
	end

	for event, names in pairs(WORLD) do
		local hooks = hook.GetTable()[event]
		if not hooks then continue end

		for _, name in ipairs(names) do
			if hooks[name] == nil then continue end

			stash[event] = stash[event] or {}
			stash[event][name] = hooks[name]
			hook.Remove(event, name)
		end
	end

	hook.Add('HUDShouldDraw', 'staff.hudoff', hideAll)

	panelsOff()
end

local function hudOn()
	panelsOn()

	hook.Remove('HUDShouldDraw', 'staff.hudoff')

	for event, hooks in pairs(state.stash or {}) do
		for name, fn in pairs(hooks) do
			hook.Add(event, name, fn)
		end
	end

	state.stash = nil
end

net.Receive('staff.hudoff', function()
	local explicit = net.ReadBool()
	local wanted = net.ReadBool()

	if not explicit then
		wanted = (state.stash == nil)
	end

	local fps = takeFPS()

	if wanted then
		hudOff()
	else
		hudOn()
	end

	MsgC(Color(147, 200, 0), '[hud] ',
		color_white, (wanted and 'выключен' or 'включен') ..
		', fps с прошлого замера: ' .. fps .. '\n')
end)

