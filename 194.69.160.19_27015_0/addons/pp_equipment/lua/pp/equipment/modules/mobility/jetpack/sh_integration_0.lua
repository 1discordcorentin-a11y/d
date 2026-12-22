-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/mobility/jetpack/sh_integration.lua
local I = {}
local TOGGLE_NETWORK = "pp/equipment/toggle-pack"
local DISABLED_VAR = "PP_UtilityPackDisabled"

function I.IsImmobilized(ply)
    if ply:GetNWBool("IsRappeling", false) or ply:GetNWBool("PP_RopeTravel", false) then return true end
    return ProjetPatatePolice and ProjetPatatePolice.IsImmobilized and ProjetPatatePolice.IsImmobilized(ply)
end

function I.IsPropulsionBlocked(ply, pack)
	local emp = PPGM and PPGM.EMP
	if emp and (emp.Active(ply) or pack and emp.Active(pack)) then return true end
	return ply:GetNWBool(DISABLED_VAR, false) or I.IsImmobilized(ply) or false
end

local function equippedPack(ply)
	local pack = ply:GetNW2Entity("utility_pack")
	if not IsValid(pack) then return end

	local class = pack:GetClass()
	if (class == "jetpack_spectre" or class == "jumppack_spectre") and pack:IsCarriedBy(ply) then
		return pack
	end
end

if SERVER then
	hook.Add("PP_EMPStarted", "PP.Equipment.SuspendPropulsion", function(ent)
		if ent:IsPlayer() then
			local pack = equippedPack(ent)
			if pack then pack:ClearPropulsionEffects() end
			ent.PP_JumpPackBoostUntil = nil
		elseif ent.ClearPropulsionEffects then
			ent:ClearPropulsionEffects()
		end
	end)
	util.AddNetworkString(TOGGLE_NETWORK)
	net.Receive(TOGGLE_NETWORK, function(bits, ply)
		if bits ~= 0 or not ply:Alive() or (ply.PPNextPackToggle or 0) > CurTime() then return end
		ply.PPNextPackToggle = CurTime() + 0.25
		local pack = equippedPack(ply)
		if not pack or PPGM.EMP.Active(ply) or PPGM.EMP.Active(pack) then return end

		local disabled = not ply:GetNWBool(DISABLED_VAR, false)
		ply:SetNWBool(DISABLED_VAR, disabled)
		if disabled then pack:ClearPropulsionEffects() end
		ply:ChatPrint(disabled and "Propulseur désactivé." or "Propulseur activé.")
	end)

	hook.Add("InitPostEntity", "PP.Equipment.JumpJetModel", function()
		local model = "models/halo_jetpack.mdl"
		if file.Exists(model, "GAME") then util.PrecacheModel(model) end
	end)

	local hookID = "PP.Equipment.JumpJetOwner"
	local packsByPlayer, ownerByPack = {}, {}
	-- Le gamemode peut exclure les joueurs sans équipement sans exposer la table de propriété.
	PP = PP or {}
	function PP.HasPropulsionPack(ply)
		return packsByPlayer[ply] ~= nil
	end

	local packCount = 0
	I.PlayerHooks = {
		StartCommand = true,
		SetupMove = true,
		Move = true,
		PlayerTick = true,
		FinishMove = true,
		OnPlayerHitGround = true,
		PlayerButtonDown = true,
		PlayerButtonUp = true,
		CalcMainActivity = true,
		UpdateAnimation = true,
		DoAnimationEvent = true,
	}
	local entityMeta = FindMetaTable("Entity")
	local initialIndex = entityMeta and entityMeta.__index
	local initialGetTable = entityMeta and entityMeta.GetTable
	local indexInfo = isfunction(initialIndex) and debug and isfunction(debug.getinfo) and debug.getinfo(initialIndex, "S")
	local standardIndex = indexInfo and indexInfo.source == "@lua/includes/extensions/entity.lua" and isfunction(initialGetTable)
	local dispatchers = {}
	for event in pairs(I.PlayerHooks) do
		dispatchers[event] = function(ply, ...)
			local packs = packsByPlayer[ply]
			if not packs then return end
			local members = packs.members
			local pack = packs.single or next(members)
			while pack do
				if IsValid(pack) then
					local fields = pack
					if standardIndex and getmetatable(pack) == entityMeta and entityMeta.__index == initialIndex
						and entityMeta.GetTable == initialGetTable and entityMeta.PPHookStates == nil
						and entityMeta.HandledHooks == nil and entityMeta.HookEquippedPrediction == nil
						and entityMeta.HookEquipped == nil then
						fields = initialGetTable(pack) or pack
					end
					local states, groups = fields.PPHookStates, fields.HandledHooks
					local predicted = fields.HookEquippedPrediction
					local handler = states[predicted] and groups[predicted][event]
					if not handler then
						local equipped = fields.HookEquipped
						handler = states[equipped] and groups[equipped][event]
					end
					if handler then
						local a, b, c, d, e, f = handler(pack, ply, ...)
						if a ~= nil then return a, b, c, d, e, f end
					end
				end
				if not members then return end
				pack = next(members, pack)
			end
		end
	end

	local optionalUsers = {StartCommand = 0, DoAnimationEvent = 0}
	local optionalByPack = {}
	for event in pairs(optionalUsers) do hook.Remove(event, hookID) end
	local function adjustOptionalHook(event, hadHook, wantsHook)
		if hadHook == wantsHook then return end
		local previous = optionalUsers[event]
		local count = previous + (wantsHook and 1 or -1)
		optionalUsers[event] = count
		if count == 0 then hook.Remove(event, hookID)
		elseif previous == 0 then hook.Add(event, hookID, dispatchers[event]) end
	end

	function I.SetOptionalPackHooks(pack, startCommand, animation)
		local mask = ownerByPack[pack] and ((startCommand and 1 or 0) + (animation and 2 or 0)) or 0
		local previous = optionalByPack[pack] or 0
		if mask == previous then return end
		optionalByPack[pack] = mask ~= 0 and mask or nil
		adjustOptionalHook("StartCommand", previous % 2 == 1, mask % 2 == 1)
		adjustOptionalHook("DoAnimationEvent", previous >= 2, mask >= 2)
	end

	function I.SetPackOwner(pack, owner)
		local previous = ownerByPack[pack]
		if previous == owner then return end

		local wasEmpty = packCount == 0
		if previous then
			local packs = packsByPlayer[previous]
			local members = packs.members
			if members then
				members[pack] = nil
				local remaining = next(members)
				if not next(members, remaining) then packs.single, packs.members = remaining, nil end
			else
				packsByPlayer[previous] = nil
			end
			packCount = packCount - 1
		end
		ownerByPack[pack] = owner
		if not owner then I.SetOptionalPackHooks(pack, false, false) end
		if owner then
			local packs = packsByPlayer[owner]
			if not packs then
				packsByPlayer[owner] = {single = pack}
			elseif packs.members then
				packs.members[pack] = true
			else
				packs.members = {[packs.single] = true, [pack] = true}
				packs.single = nil
			end
			packCount = packCount + 1
		end
		if wasEmpty and packCount > 0 then
			for event, dispatcher in pairs(dispatchers) do
				if optionalUsers[event] == nil then hook.Add(event, hookID, dispatcher) end
			end
		elseif packCount == 0 then
			for event in pairs(dispatchers) do
				if optionalUsers[event] == nil then hook.Remove(event, hookID) end
			end
		end
	end
else
	hook.Add("PP.Equipment.TogglePack", "pp/equipment/toggle-pack", function(ply)
		if not ply:Alive() or not equippedPack(ply) then return end
		net.Start(TOGGLE_NETWORK)
		net.SendToServer()
	end)
end

return I

