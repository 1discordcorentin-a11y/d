-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_pac3.lua
local PERMISSION = "pp_pac3"
local ACCESS = "PP.PAC3.Allowed"
local DENIED = "Votre rang SAM ne permet pas d’utiliser PAC3."

sam.permissions.add(PERMISSION, "Projet Patate", SERVER and "superadmin" or nil)

if SERVER then
	local function allowed(ply)
		return IsValid(ply) and ply:IsPlayer() and ply.sam_get_nwvar
			and ply:sam_get_nwvar("is_authed", false) == true
			and ply.HasPermission and ply:HasPermission(PERMISSION) == true
	end

	local function refresh(ply)
		if not IsValid(ply) or not ply:IsPlayer() then return end
		local access = allowed(ply) == true
		if ply:GetNWBool(ACCESS, false) == access then return end
		ply:SetNWBool(ACCESS, access)
		if access then return end
		if pace and pace.ClearOutfit then pace.ClearOutfit(ply) end
		local mutators = pac and pac.emut
		if mutators and mutators.RemoveMutationsForPlayer then mutators.RemoveMutationsForPlayer(ply) end
	end

	local function refreshRanks()
		for _, ply in player.Iterator() do refresh(ply) end
	end

	local function refreshPermission(_, permission)
		if permission == PERMISSION then refreshRanks() end
	end

	hook.Add("SAM.AuthedPlayer", "pp/pac3/authenticated", refresh)
	hook.Add("SAM.ChangedPlayerRank", "pp/pac3/player-rank", refresh)
	hook.Add("SAM.RankPermissionTaken", "pp/pac3/revoke", refreshPermission)
	hook.Add("SAM.RankPermissionGiven", "pp/pac3/grant", refreshPermission)
	for _, event in ipairs({"SAM.ChangedInheritRank", "SAM.LoadedRanks", "SAM.RemovedRank", "SAM.RankNameChanged"}) do
		hook.Add(event, "pp/pac3/ranks", refreshRanks)
	end
	timer.Simple(0, refreshRanks)

	hook.Add("pac_CanWearParts", "pp/pac3/wear", function(ply)
		if not allowed(ply) then return false, DENIED end
	end)

	-- PAC3 repasse ici après réception du flux et lors des duplications.
	-- Une chaîne identifie une suppression, y compris le nettoyage sur révocation.
	hook.Add("PrePACConfigApply", "pp/pac3/apply", function(ply, data)
		if istable(data) and isstring(data.part) then return end
		if not allowed(ply) then return false, DENIED end
	end)

	hook.Add("PACMutateEntity", "pp/pac3/mutations", function(ply)
		if IsValid(ply) and ply:IsPlayer() and not allowed(ply) then return false end
	end)
else
	local function checkLocalAccess()
		local ply = LocalPlayer()
		if not IsValid(ply) or not ply:GetNWBool(ACCESS, false) then return false, DENIED end
	end

	hook.Add("PrePACEditorOpen", "pp/pac3/editor", function()
		if checkLocalAccess() == false then
			notification.AddLegacy(DENIED, NOTIFY_ERROR, 4)
			return false
		end
	end)
	hook.Add("pac_CanWearParts", "pp/pac3/wear", checkLocalAccess)
	hook.Add("PrePACLoadOutfit", "pp/pac3/load", checkLocalAccess)
	hook.Add("PAC3Autoload", "pp/pac3/automatic", checkLocalAccess)
	local function watchAccess()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		ply:SetNWVarProxy(ACCESS, function(_, _, old, access)
			if not old or access then return end
			if pace and pace.Active and pace.CloseEditor then pace.CloseEditor() end
		end)
	end

	hook.Add("InitPostEntity", "pp/pac3/close", watchAccess)
	watchAccess()
end

