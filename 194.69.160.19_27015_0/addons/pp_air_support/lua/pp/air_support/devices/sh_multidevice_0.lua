-- oink.industries
-- lua source: addons/pp_air_support/lua/pp/air_support/devices/sh_multidevice.lua
local D = PPTabletDevices or include("pp/air_support/devices/sh_devices.lua") or PPTabletDevices
if D.MultideviceGadgets then return D.MultideviceGadgets end

local M = {}
D.MultideviceGadgets = M

local ROOT = "models/props/finals_multidevice/"
local SND_ROOT = "finals_multidevice/"
M.Model = {
	zip = ROOT .. "zipline_pole.mdl",
	jump = ROOT .. "jump_pad.mdl",
	barricade = ROOT .. "barricade_base.mdl",
	emitter = ROOT .. "healing_emitter.mdl",
}
M.Panels = {}
for i = 1, 5 do M.Panels[i] = ROOT .. "barricade_panel_" .. i .. ".mdl" end

local sounds = {
	zipSpawn = {"gadget_zipline_spawn_", 6},
	zipExtend = {"gadget_zipline_fire_", 7},
	zipClip = {"gadget_zipline_carabiner_", 6},
	zipTravel = "gadget_zipline_travel_01",
	jumpDeploy = {"gadget_jumppad_deploy_", 3},
	jumpIdle = "gadget_jumppad_idle_01",
	jumpPlayer = {"gadget_jumppad_launch_medium_", 6},
	jumpLight = {"gadget_jumppad_launch_light_", 2},
	jumpHeavy = {"gadget_jumppad_launch_heavy_", 2},
	deploy = "gadget_default_deploy_01",
	arriving = {"ui_dissolve_item_spawn_", 5},
	healOpen = "emitter_open",
	healClose = "emitter_close",
	healHum = "emitter_idle_open",
	healStart = "emitter_start_healing",
	healLoop = "healinggun_healing_loop_01",
	healBreak = "emitter_break",
}
local fallPass
if SERVER then fallPass = setmetatable({}, {__mode = "k"}) end

function M.ModelMounted(model)
	if SERVER then return util.IsValidModel(model) end
	return file.Exists(model, "GAME")
end

function M.Printable(model)
	if not M.ModelMounted(model) then
		return false, "Ressources privées THE FINALS non montées sur ce serveur."
	end

	return true
end

function M.PlayName(event)
	local spec = sounds[event]
	if not spec then return end
	if type(spec) == "table" then spec = spec[1] .. string.format("%02d", math.random(1, spec[2])) end
	local path = SND_ROOT .. spec .. ".wav"
	if file.Exists("sound/" .. path, "GAME") then return path end
end

function M.PlayAt(pos, event, level, volume)
	local name = M.PlayName(event)
	if name then sound.Play(name, pos, level or 70, 100, volume or 1) end
end

function M.PlayLoop(ent, event, volume)
	local name = M.PlayName(event)
	if not name then return end
	local loop = CreateSound(ent, name)
	if not loop then return end
	loop:PlayEx(volume or 0.55, 100)

	return loop
end

function M.CanInteract(a, b)
	return not PPLimbo or isfunction(PPLimbo.CanInteract) and PPLimbo.CanInteract(a, b) == true
end

function M.BreakSparks(pos, up)
	local impact = EffectData()
	impact:SetOrigin(pos)
	impact:SetNormal(up)
	impact:SetMagnitude(2)
	impact:SetScale(1)
	impact:SetRadius(5)
	util.Effect("Sparks", impact, true, true)
end

if SERVER then
	function M.SpareLanding(ply)
		fallPass[ply] = CurTime() + 8
	end

	hook.Add("GetFallDamage", "projetpatate/tablet-devices/spare-landing", function(ply)
		local expires = fallPass[ply]
		if not expires then return end
		fallPass[ply] = nil
		if CurTime() <= expires and not ply:InVehicle() then return 0 end
	end)
	hook.Add("PostPlayerDeath", "projetpatate/tablet-devices/forget-landing", function(ply) fallPass[ply] = nil end)
else
	function M.DrawGrowing(ent, start, duration)
		local t = math.Clamp((CurTime() - start) / duration, 0, 1)
		if t < 1 then
			local matrix = Matrix()
			matrix:Scale(Vector(1, 1, math.max(0.02, t * (2 - t))))
			ent:EnableMatrix("RenderMultiply", matrix)
			ent.PPFinalsGrowing = true
		elseif ent.PPFinalsGrowing then
			ent:DisableMatrix("RenderMultiply")
			ent.PPFinalsGrowing = nil
		end
		ent:DrawModel()
	end
end

return M

