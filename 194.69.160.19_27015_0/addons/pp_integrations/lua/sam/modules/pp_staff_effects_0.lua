-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_staff_effects.lua
local command = sam.command
local CATEGORY = "Projet Patate"
local SPEED = "PP_StaffSpeedMultiplier"
local JUMP = "PP_StaffJumpMultiplier"
local MIN_MULTIPLIER, MAX_MULTIPLIER = 0.1, 5

local function hasPoweredPack(ply)
	local pack = ply:GetNW2Entity("utility_pack")
	if not IsValid(pack) or not pack.GetControllingPlayer or pack:GetControllingPlayer() ~= ply then return false end
	return (pack.GetActive and pack:GetActive()) or (pack.GetIsEmergencyBraking and pack:GetIsEmergencyBraking())
end

local function canModifyMovement(ply)
	if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or ply:IsFrozen() then return false end
	if ply:GetNW2Bool("pp_police_cuffed", false) or ply:GetNW2Bool("pp_police_stunned", false)
		or ply:GetNW2Bool("pp_police_immobilized", false) or ply:GetNWBool("PPAC130_Active", false)
		or ply:GetNWBool("PP_RopeTravel", false) or ply:GetNWBool("PPChar_NoActiveCharacter", false)
		or ply:GetNWBool("WZM_IsSleeping", false) or ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false)
		or ply:GetNWBool("pt_parachute", false) or ply:GetNW2Bool("PPTraining_Active", false)
		or ply:GetNWBool("IsRappeling", false) or ply:GetNWBool("ksus_plySatelCameraIsActive", false) then return false end
	if PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(ply) then return false end
	if ply:GetNWBool("SitAnyG_", false) or ply:GetNWInt("PP_SitGeneration", 0) ~= 0 then return false end
	if ply.GetDreamID and ply:GetDreamID() ~= 0 then return false end
	if hasPoweredPack(ply) then return false end
	if PPSpiritBond and PPSpiritBond.IsCalming and PPSpiritBond.IsCalming(ply) then return false end
	if PPLimbo and PPLimbo.InDimension and PPLimbo.InDimension(ply) then return false end
	return not (PPRaven and PPRaven.InDimension and PPRaven.InDimension(ply))
end

local function speedMultiplier(ply)
	local multiplier = ply:GetNWFloat(SPEED, 1)
	return multiplier ~= 1 and canModifyMovement(ply) and multiplier or 1
end

local speeds, jumps, pendingJumps = {}, {}, {}
local speedHook, jumpHook = "PP.StaffEffects.Speed", "PP.StaffEffects.Jump"
local function changeSpeed(ply, move)
	if not speeds[ply] then return end
	local multiplier = speedMultiplier(ply)
	if multiplier == 1 then return end
	local weapon = ply:GetActiveWeapon()
	if IsValid(weapon) and weapon.ARC9 and weapon:GetInMeleeAttack() and IsValid(weapon:GetLungeEntity()) then return end
	local maximum, clientMaximum = move:GetMaxSpeed(), move:GetMaxClientSpeed()
	if maximum <= 0 or clientMaximum <= 0 then return end
	move:SetMaxSpeed(maximum * multiplier)
	move:SetMaxClientSpeed(clientMaximum * multiplier)
	move:SetForwardSpeed(move:GetForwardSpeed() * multiplier)
	move:SetSideSpeed(move:GetSideSpeed() * multiplier)
end

local function prepareJump(ply, move)
	if not jumps[ply] then return end
	pendingJumps[ply] = nil
	local multiplier = ply:GetNWFloat(JUMP, 1)
	if multiplier == 1 or not move:KeyDown(IN_JUMP) or bit.band(move:GetOldButtons(), IN_JUMP) ~= 0 then return end
	if not ply:OnGround() or ply:WaterLevel() >= 2 or not canModifyMovement(ply) then return end
	pendingJumps[ply] = ply:GetJumpPower() * (math.sqrt(multiplier) - 1)
end

local function finishJump(ply, move)
	local extra = pendingJumps[ply]
	if not extra then return end
	pendingJumps[ply] = nil
	if ply:OnGround() then return end
	local skills = PP and PP.PassiveSkills
	if skills and skills.IsClimbing and skills.IsClimbing(ply) then return end
	local velocity = move:GetVelocity()
	if velocity.z <= 0 then return end
	velocity.z = math.max(1, velocity.z + extra)
	move:SetVelocity(velocity)
end

-- Ne garder les hooks de prédiction que le temps de l'effet. Le multiplicateur
-- et les restrictions de déplacement sont toujours relus à chaque mouvement.
local function setEffect(ply, key, _, value)
	local list = key == SPEED and speeds or jumps
	local enabled = isnumber(value) and value ~= 1 or nil
	if list[ply] == enabled then return end
	local active = next(list) ~= nil
	list[ply] = enabled
	if key == JUMP and not enabled then pendingJumps[ply] = nil end
	if active == (next(list) ~= nil) then return end
	if key == SPEED then
		if enabled then hook.Add("Move", speedHook, changeSpeed) else hook.Remove("Move", speedHook) end
	elseif enabled then
		hook.Add("SetupMove", jumpHook, prepareJump)
		hook.Add("FinishMove", jumpHook, finishJump)
	else
		hook.Remove("SetupMove", jumpHook)
		hook.Remove("FinishMove", jumpHook)
	end
end

hook.Remove("Move", speedHook)
hook.Remove("SetupMove", jumpHook)
hook.Remove("FinishMove", jumpHook)
local function readEffects(ply)
	setEffect(ply, SPEED, nil, ply:GetNWFloat(SPEED, 1))
	setEffect(ply, JUMP, nil, ply:GetNWFloat(JUMP, 1))
end

if CLIENT then
	local function watchLocal()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		ply:SetNWVarProxy(SPEED, setEffect)
		ply:SetNWVarProxy(JUMP, setEffect)
		readEffects(ply)
	end
	hook.Add("InitPostEntity", "PP.StaffEffects.Local", watchLocal)
	watchLocal()
end

local function notify(actor, target, text)
	if IsValid(actor) then
		actor:ChatPrint(target == actor and text or target:Nick() .. " · " .. text)
	else
		print(target:Nick() .. " · " .. text)
	end
	if target ~= actor then target:ChatPrint(text) end
end

local function addMovementCommand(name, key, label)
	if command.get_command(name) then return end
	command.new(name)
		:SetCategory(CATEGORY)
		:SetPermission("pp_staff_" .. name, "admin")
		:AddArg("player", {single_target = true})
		:AddArg("number", {hint = "multiplicateur", min = MIN_MULTIPLIER, max = MAX_MULTIPLIER})
		:Help(label .. " (de 0,1 à 5). Utilisez 1 pour rétablir la valeur habituelle.")
		:OnExecute(function(actor, targets, multiplier)
			local target = targets[1]
			target:SetNWFloat(key, multiplier)
			setEffect(target, key, nil, target:GetNWFloat(key, 1))
			notify(actor, target, label .. " ×" .. tostring(multiplier) .. ".")
		end)
	:End()
end

addMovementCommand("speed", SPEED, "Vitesse de déplacement")
addMovementCommand("jump", JUMP, "Hauteur de saut")

if not command.get_command("immune") then
	command.new("immune")
		:SetCategory(CATEGORY)
		:SetPermission("pp_staff_immune", "admin")
		:AddArg("player", {optional = true, single_target = true})
		:Help("Active ou retire l’immunité aux statuts. Sans cible, la commande s’applique à vous.")
		:OnExecute(function(actor, targets)
			local target = targets and targets[1] or actor
			if not IsValid(target) then return end
			local enabled = not target:GetNWBool("PP_StaffImmune", false)
			target:SetNWBool("PP_StaffImmune", enabled)
			if enabled then
				target:Extinguish()
				hook.Run("PP.Staff.StatusImmunityEnabled", target)
			else
				hook.Run("PP.Staff.StatusImmunityDisabled", target)
			end
			notify(actor, target, enabled and "Immunité aux statuts activée." or "Immunité aux statuts désactivée.")
		end)
	:End()
end

local function addVanishCommand(name, enabled)
	if command.get_command(name) then return end
	command.new(name)
		:SetCategory(CATEGORY)
		:SetPermission("pp_staff_vanish", "admin")
		:DisallowConsole()
		:Help(enabled and "Masque votre présence ou celle des joueurs ciblés dans le TAB et l’assistance staff."
			or "Rétablit votre visibilité ou celle des joueurs ciblés dans le TAB et l’assistance staff.")
		:AddArg("player", {optional = true})
		:OnExecute(function(actor, targets)
			for _, target in ipairs(targets) do
				if not IsValid(target) or not target:IsPlayer() then continue end
				if target:GetNWBool("PP_StaffVanished", false) ~= enabled then
					if not PPStaffSafety.SetVanished(target, enabled) then
						notify(actor, target, "La modification du mode vanish a échoué.")
						continue
					end
					target.PPStaffVanishTargeted = enabled and actor ~= target or nil
				end
				notify(actor, target, enabled and "Vous êtes masqué aux joueurs dans le TAB et l’assistance staff."
					or "Vous êtes visible dans le TAB et l’assistance staff.")
			end
		end)
	:End()
end

addVanishCommand("vanish", true)
addVanishCommand("unvanish", false)

if SERVER then
	PPStaffSafety = PPStaffSafety or {}
	PPStaffSafety.SpeedMultiplier = speedMultiplier
	local fireMonitor = "PP.StaffEffects.Extinguish"
	local immunePlayers = {}
	local function updateFireMonitor()
		if next(immunePlayers) then timer.UnPause(fireMonitor) else timer.Pause(fireMonitor) end
	end

	timer.Create(fireMonitor, 0.2, 0, function()
		for ply in pairs(immunePlayers) do
			if not IsValid(ply) then
				immunePlayers[ply] = nil
			elseif ply:IsOnFire() then
				ply:Extinguish()
			end
		end
		updateFireMonitor()
	end)

	for _, ply in player.Iterator() do
		readEffects(ply)
		if ply:GetNWBool("PP_StaffImmune", false) then immunePlayers[ply] = true end
	end
	updateFireMonitor()

	hook.Add("PP.Staff.StatusImmunityEnabled", "PP.StaffEffects.FireMonitor", function(ply)
		immunePlayers[ply] = true
		updateFireMonitor()
	end)
	hook.Add("PP.Staff.StatusImmunityDisabled", "PP.StaffEffects.FireMonitor", function(ply)
		immunePlayers[ply] = nil
		updateFireMonitor()
	end)
	hook.Add("PlayerDisconnected", "PP.StaffEffects.FireMonitor", function(ply)
		setEffect(ply, SPEED, nil, 1)
		setEffect(ply, JUMP, nil, 1)
		if not immunePlayers[ply] then return end
		immunePlayers[ply] = nil
		updateFireMonitor()
	end)

	local fireDamage = bit.bor(DMG_BURN, DMG_SLOWBURN)
	local flameDamage = bit.bor(fireDamage, DMG_DIRECT)
	hook.Add("EntityTakeDamage", "PP.StaffEffects.Fire", function(ent, damage)
		local damageType = damage:GetDamageType()
		if bit.band(damageType, fireDamage) == 0 then return end
		if not PPStaffSafety.HasStatusImmunity or not PPStaffSafety.HasStatusImmunity(ent) then return end
		if ent:IsOnFire() then ent:Extinguish() end
		if bit.band(damageType, bit.bnot(flameDamage)) == 0 then return true end
	end)

	hook.Add("SAM.ChangedPlayerRank", "PP.StaffEffects.Vanish", function(ply)
		if not ply.PPStaffVanishTargeted and ply:GetNWBool("PP_StaffVanished", false) and not ply:HasPermission("pp_staff_vanish") then
			PPStaffSafety.SetVanished(ply, false)
		end
	end)
end

