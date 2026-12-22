-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/rappel/entries/rappel_eon_shared.lua
return function(...)
if SERVER then AddCSLuaFile('pp/equipment/modules/rappel/sh_settings_contract.lua') AddCSLuaFile('pp/equipment/modules/rappel/cl_settings_access.lua') end
include('pp/equipment/modules/rappel/sh_settings_contract.lua')

eonRappelWhitelistedBases = {
    ["lvs_base_helicopter"] = true,
    ["lvs_base_fighterplane"] = true,
    ["lunasflightschool_basescript_heli"] = true,
    ["lunasflightschool_basescript"] = true
}

eonRappelSettings = eonRappelSettings or {}

if CLIENT then
    local requested=false
    hook.Add('InitPostEntity','rappelEon.Hooks.InitPostEntity',function()
        if requested then return end
        requested=true
        net.Start('Rappel.NetworkData')
        net.SendToServer()
    end)
end

function RappelGetData(key, fallback)
    if not ( key ) then
        return print("RappelGetData: Key is nil")
    end

    return eonRappelSettings[key] or fallback
end

hook.Remove("PlayerButtonDown", "rappelEon.Hooks.PlayerButtonDown")
hook.Add("KeyPress", "rappelEon.Hooks.UseCut", function(ply, btn)
    if not ( SERVER ) then
        return
    end

    if ( ply:KeyDown(IN_WALK) ) then
        if ( btn == IN_USE ) then
            if ( ply:GetNWBool("IsRappeling", false) ) then
                hook.Run("OnPlayerCutRappelRope", ply, ply:GetNWEntity("RappelRope", nil))
                ply:RemoveRope()

                ply:EmitSound(RappelGetData("ropeCutSound", "physics/surfaces/tile_impact_bullet1.wav"), 70)
            end
        end
    end
end)

local moveHook = "Rappel.Hooks.Move"
local groundHook = "rappelEon.Hooks.PlayerTick"

local NO_ANCHOR = Vector(0, 0, -16000)

local function moveRope(ply, moveData)
    if not ply:GetNWBool("IsRappeling", false) then return end

	-- L’état actif peut arriver avant l’ancre, ou survivre à son retrait.
	local anchor = ply:GetNWVector("RappelPos", false)
	if not isvector(anchor) or anchor == NO_ANCHOR then return end
	local vehicle = ply:GetNWEntity("RappelVehicle", NULL)
	local vel = moveData:GetVelocity()
	local origin = moveData:GetOrigin()
	local dir = (anchor - origin) * 0.1
    vel.x = (vel.x + dir.x) * 0.95
    vel.y = (vel.y + dir.y) * 0.95

    local falling = not ply:OnGround() and origin.z + ply:GetCurrentViewOffset().z < anchor.z
    if falling then
        local multiplier = 1
        if IsValid(vehicle) and PPAirMobility and PPAirMobility.Config then
            multiplier = math.max(1, tonumber(PPAirMobility.Config.PersonalDescendMultiplier) or 3)
        end

        if moveData:KeyDown(IN_WALK) then
            vel.z = math.max(vel.z - 16 * multiplier, -RappelGetData("slowDescendSpeed", 160) * multiplier)
        elseif moveData:KeyDown(IN_DUCK) then
            vel.z = math.max(vel.z - 16 * multiplier, -RappelGetData("fastDescendSpeed", 236) * multiplier)
        elseif moveData:KeyDown(IN_JUMP) then
            vel.z = math.max(vel.z - 16, RappelGetData("AscendSpeed", 236))
        else
            vel.z = 4.5
        end
    end

    moveData:SetVelocity(vel)

    if not SERVER then return end
    if falling then
        if ply:WaterLevel() >= 1 then ply:RemoveRope() end
        return
    end

    if (not vehicle or vehicle == NULL) and RappelGetData("shouldSnap") then
        if math.Distance(origin.x, origin.y, anchor.x, anchor.y) > RappelGetData("maxDistance", 300) then
            hook.Run("OnPlayerRappelRopeSnap", ply, ply:GetNWEntity("RappelRope", nil))
            ply:RemoveRope()
        end
    end
end

hook.Remove("PlayerTick", groundHook)
if SERVER then
    local movement = {}
    local attached = {}
    local equipped = {}
    PPRappelMovement = movement

    local function moveAttached(ply, moveData)
        if attached[ply] then moveRope(ply, moveData) end
    end

    function movement.SetAttached(ply, active)
        if active then
            if next(attached) == nil then hook.Add("Move", moveHook, moveAttached) end
            attached[ply] = true
        elseif attached[ply] then
            attached[ply] = nil
            if next(attached) == nil then hook.Remove("Move", moveHook) end
        end
    end

    local function forgetWeapon(ply, weapon)
        if not weapon or equipped[ply] ~= weapon then return end
        equipped[ply] = nil
        if next(equipped) == nil then hook.Remove("PlayerTick", groundHook) end
        return true
    end

    local function updateGround(ply)
        local weapon = equipped[ply]
        if not weapon then return end
        if not IsValid(weapon) or not ply:HasWeapon("eon_rappel") then
            forgetWeapon(ply, weapon)
            return
        end
        local onGround = ply:OnGround()
        if ply:GetNWBool("WasOnGround", false) ~= onGround then
            ply:SetNWBool("WasOnGround", onGround)
        end
    end

    local function trackWeapon(weapon, ply)
        if not IsValid(weapon) or weapon:GetClass() ~= "eon_rappel" or equipped[ply] == weapon then return end
        if next(equipped) == nil then hook.Add("PlayerTick", groundHook, updateGround) end
        equipped[ply] = weapon
        weapon:CallOnRemove(groundHook, function(removed)
            if PPRappelMovement == movement then forgetWeapon(ply, removed) end
        end)
    end

    hook.Add("WeaponEquip", groundHook, trackWeapon)
    hook.Add("PlayerDroppedWeapon", groundHook, function(ply, weapon)
        if forgetWeapon(ply, weapon) and IsValid(weapon) then weapon:RemoveCallOnRemove(groundHook) end
    end)
    hook.Add("PlayerDisconnected", groundHook, function(ply)
        forgetWeapon(ply, equipped[ply])
        movement.SetAttached(ply, false)
    end)

    hook.Remove("Move", moveHook)
    local iteratePlayers = player.Iterator or function() return ipairs(player.GetAll()) end
    for _, ply in iteratePlayers() do
        trackWeapon(ply:GetWeapon("eon_rappel"), ply)
        if ply:GetNWBool("IsRappeling", false) then movement.SetAttached(ply, true) end
    end
else
    hook.Add("Move", moveHook, moveRope)
end

end

