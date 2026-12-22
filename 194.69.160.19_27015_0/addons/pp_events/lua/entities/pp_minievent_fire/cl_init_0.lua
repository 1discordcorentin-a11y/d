-- oink.industries
-- lua source: addons/pp_events/lua/entities/pp_minievent_fire/cl_init.lua
include("shared.lua")

local EXTINGUISHERS = {
	weapon_extinguisher = true,
	weapon_extinguisher_infinite = true,
}
if not PP or not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end

local fireClass = "pp_minievent_fire"
local activeFires = {}
local markerOffset = Vector(0, 0, 96)

-- Existing instances may not run Initialize again after Auto-refresh.
for _, fire in ipairs(ents.FindByClass(fireClass)) do activeFires[fire] = true end

function ENT:Initialize()
	activeFires[self] = true
end

function ENT:OnRemove(fullUpdate)
	if not fullUpdate then activeFires[self] = nil end
end

-- Full updates can reintroduce a network entity without calling Initialize.
hook.Add("NotifyShouldTransmit", "pp/events/restore-fire-marker", function(ent, transmitting)
	if transmitting and IsValid(ent) and ent:GetClass() == fireClass then activeFires[ent] = true end
end)

local function extinguisherEquipped()
	local ply = LocalPlayer()
	if not IsValid(ply) then return false end

	local weapon = ply:GetActiveWeapon()

	return IsValid(weapon) and EXTINGUISHERS[weapon:GetClass()] == true
end

hook.Add("HUDPaint", "PPMiniEvents_MarkActiveFires", function()
	if next(activeFires) == nil or not extinguisherEquipped() then return end

	local pulse = (math.sin(CurTime() * 2.1) + 1) * 0.5
	for fire in pairs(activeFires) do
		if not IsValid(fire) then
			activeFires[fire] = nil
		else
			local screen = (fire:GetPos() + markerOffset):ToScreen()
			if screen.visible then PP.UI.HUD.PulseMarker(screen, "fire", "danger", pulse) end
		end
	end
end)

function ENT:DrawTranslucent() end

