-- oink.industries
-- lua source: addons/script_dev/lua/autorun/client/cl_render.lua
function render.SupportsHDR()
	return false
end

function render.SupportsPixelShaders_2_0()
	return false
end

function render.SupportsPixelShaders_1_4()
	return false
end

function render.SupportsVertexShaders_2_0()
	return false
end

function render.GetDXLevel()
	return 80
end

local id = "GmodRP.DistanceVisibility"
local enabled = CreateClientConVar("gmodrp_distance_cull", "1", true, false)
local rangeSqr = 2560 * 2560
local hidden, shadows, owners = {}, {}, {}
local generation, nextUpdate, lastOrigin = 0, 0

local function attached(ent, owner)
	if ent:IsWeapon() then return ent:GetOwner() == owner and owner:GetActiveWeapon() == ent end
	return ent:GetMoveParent() == owner
end

local function skipChild(ent)
	local owner = owners[ent]
	if not IsValid(owner) or not hidden[owner] or not attached(ent, owner) then
		if ent.RenderOverride == skipChild then ent.RenderOverride = nil end
	end
end

local function release(ent)
	if IsValid(ent) then
		if owners[ent] and ent.RenderOverride == skipChild then ent.RenderOverride = nil end
		if shadows[ent] and ent:IsEffectActive(EF_NOSHADOW) then ent:RemoveEffects(EF_NOSHADOW) end
	end
	hidden[ent], owners[ent], shadows[ent] = nil, nil, nil
end

local function reset()
	for ent in pairs(hidden) do release(ent) end
	nextUpdate, lastOrigin = 0, nil
end

local function hide(ent, owner)
	if owner then
		if ent.RenderOverride and ent.RenderOverride ~= skipChild then return end
		if not ent.RenderOverride then ent.RenderOverride = skipChild end
		owners[ent] = owner
	end
	hidden[ent] = generation
	if not ent:IsEffectActive(EF_NOSHADOW) then
		ent:AddEffects(EF_NOSHADOW)
		shadows[ent] = true
	end
end

local function normalView(me, fov)
	if not enabled:GetBool() or not IsValid(me) or not me:Alive() then return false end
	if GetViewEntity() ~= me or me:GetObserverMode() ~= OBS_MODE_NONE or IsValid(me:GetObserverTarget()) then return false end
	if FSpectate and FSpectate.isSpectating then return false end
	if not fov or fov < 75 or me:GetFOV() < 70 or me:KeyDown(IN_ZOOM) then return false end
	local weapon = me:GetActiveWeapon()
	if IsValid(weapon) then
		if weapon:GetClass() == "gmod_camera" then return false end
		if SWB_AIMING and weapon.SWBWeapon and weapon.dt and weapon.dt.State == SWB_AIMING then return false end
	end
	return true
end

local function update(origin, _, fov)
	local me = LocalPlayer()
	if not normalView(me, fov) then
		if lastOrigin then reset() end
		return
	end

	local now = RealTime()
	if now < nextUpdate and lastOrigin and origin:DistToSqr(lastOrigin) < 128 * 128 then return end
	nextUpdate, lastOrigin = now + 0.1, origin
	generation = generation + 1
	for _, ply in player.Iterator() do
		if ply ~= me and IsValid(ply) and not ply:IsDormant() and ply:Alive()
			and origin:DistToSqr(ply:GetPos()) >= rangeSqr and not ply:GetNoDraw()
			and not ply.RenderOverride and not ply:GetNWBool("InvisibleBA") then
			local rescan = not hidden[ply] or (ply:EntIndex() + generation) % 6 == 0
			hide(ply)
			local active = ply:GetActiveWeapon()
			if IsValid(active) and active:GetOwner() == ply and not active:IsDormant() and not active:GetNoDraw() then
				hide(active, ply)
			end
			if rescan then
				for _, child in ipairs(ply:GetChildren()) do
					if IsValid(child) and not child:IsWeapon() and not child:IsPlayer()
						and not child:GetNoDraw() and child:GetClass() ~= "physgun_beam" and not child:IsDormant() then
						hide(child, ply)
					end
				end
			end
		end
	end
	for ent, stamp in pairs(hidden) do
		if stamp ~= generation then
			local owner = owners[ent]
			if owner and hidden[owner] == generation and IsValid(ent) and not ent:IsWeapon()
				and ent.RenderOverride == skipChild and attached(ent, owner) and not ent:GetNoDraw() then
				hidden[ent] = generation
			else
				release(ent)
			end
		end
	end
end

local function skipPlayer(ply)
	if hidden[ply] then return true end
end

local previous = (hook.GetTable().ShutDown or {})[id]
if previous then previous() end
hook.Add("RenderScene", id, update)
hook.Add("PrePlayerDraw", id, skipPlayer)
hook.Add("EntityRemoved", id, function(ent)
	if hidden[ent] then release(ent) end
end)
hook.Add("PostCleanupMap", id, reset)
hook.Add("ShutDown", id, reset)

