-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/sh_subject.lua
local police = ProjetPatatePolice
local BODY = "PP.Police.Body"
local OWNER = "PP.Police.Owner"

-- Visée et portée se rapportent au corps physique. Une arme, un ragdoll
-- de décoration ou une ancienne dépouille ne désignent jamais un joueur.
function police.InteractionEntity(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return end
	if CLIENT and PPChar and PPChar.ReadPlayerState then
		if PPChar.ReadPlayerState(ply, "PPChar_NoActiveCharacter", false) then return end
	elseif ply:GetNWBool("PPChar_NoActiveCharacter", false) then return end
	local body = ply:GetNW2Entity(BODY)
	if IsValid(body) and body:GetNW2Entity(OWNER) == ply and body:GetClass() == "prop_ragdoll" then
		if CLIENT then return body end
		if body:IsMarkedForDeletion() or not police.SameActor(ply, body.PPPoliceActor) then return end
		if not ply:Alive() then
			if CH_AdvMedic and CH_AdvMedic.CanMedicallyRevive(ply) and not ply.CH_AdvMedic_IsBeingRevived
				and ply:GetNW2Entity("CH_AdvMedic_Ragdoll") == body and CH_AdvMedic.GetRagdollVictim(body) == ply then return body end
		elseif ply.TranqRagdoll == body and body.PP_TranqPlayer == ply and ply.WakeTime then
			return body
		elseif ply.GNarc_ComaRagdoll == body and body.GNarcOwner == ply and ply:GetNW2Bool("GNarc_PassedOut", false) then
			return body
		elseif police.Stuns[ply] and police.Stuns[ply].rag == body then
			return body
		end

		return
	end
	if not ply:Alive() or ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false) or ply:GetNWBool("WZM_IsSleeping", false)
		or ply:GetNW2Bool("GNarc_PassedOut", false) or police.IsStunned(ply) then return end
	if SERVER and (ply.WakeTime or ply:GetObserverMode() ~= OBS_MODE_NONE) then return end

	return ply
end

function police.Subject(ent)
	if not IsValid(ent) then return end
	local ply = ent:IsPlayer() and ent or ent:GetNW2Entity(OWNER)
	if not IsValid(ply) or police.InteractionEntity(ply) ~= ent then return end

	return ply, ent
end

function police.InReach(actor, target, contact, distance)
	if not IsValid(contact) or police.InteractionEntity(target) ~= contact then return false end
	if PPLimbo and not PPLimbo.CanInteract(actor, target) then return false end
	local from = actor:GetShootPos()
	local to = contact == target and target:WorldSpaceCenter() or contact:NearestPoint(from)
	if from:DistToSqr(to) > distance * distance then return false end
	if CLIENT then return true end
	local tr = util.TraceLine({start = from, endpos = to, mask = MASK_SHOT, filter = actor})

	return not tr.StartSolid and (not tr.Hit or tr.Entity == contact)
end

if CLIENT then return end

function police.Returning(ply)
	return ply.MedicRevive == true or ply.CH_AdvMedic_IsBeingRevived == true
		or ply.WZM_IsWakingUp == true or ply.GNarc_WakingUp == true
end

function police.ContinuingDeath(ply)
	return ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false) and ply:GetNW2Int("CH_AdvMedic_UnrevivableState", 0) == 0
end

function police.AlliedAction(target, source)
	if not IsValid(source) or source == target or not source:IsPlayer() then return false end
	local policy = PPGM and PPGM.TargetClassification

	return policy and policy.ArePlayersAllied(source, target) or false
end

function police.SyncRestraints(ply)
	local body = ply:GetNW2Entity(BODY)
	if not IsValid(body) or body:GetNW2Entity(OWNER) ~= ply then return end
	body:SetNW2Bool("PP.Blindfold", ply:GetNW2Bool("PP.Blindfold", false))
	body:SetNW2Bool("PP.Gag", ply:GetNW2Bool("PP.Gag", false))
	body:SetNW2Bool("pp_police_cuffed", police.IsCuffed(ply))
end

local function register(ply, body)
	if not IsValid(ply) or not ply:IsPlayer() or not IsValid(body) or body:GetClass() ~= "prop_ragdoll" then return end
	-- Plusieurs systèmes peuvent annoncer le même corps pendant sa création.
	if ply:GetNW2Entity(BODY) == body and body:GetNW2Entity(OWNER) == ply
		and body.PPPoliceActor and police.SameActor(ply, body.PPPoliceActor) then
		police.SyncRestraints(ply)
		return
	end
	local actor = police.CaptureActor(ply)
	if not actor then return end
	body.PPPoliceActor = actor
	body:SetNW2Entity(OWNER, ply)
	ply:SetNW2Entity(BODY, body)
	body:CallOnRemove("PP.Police.Contact", function(removed)
		if IsValid(ply) and ply:GetNW2Entity(BODY) == removed then ply:SetNW2Entity(BODY, NULL) end
	end)
	police.SyncRestraints(ply)
end

hook.Add("PP.Augmentations.BodyCreated", "pp/police/body", register)
hook.Add("CH_AdvMedic_ManagedCorpseCreated", "pp/police/body", register)
hook.Add("PPTranq_Slept", "pp/police/body", register)

-- Le moteur passe aussi par PlayerCanPickupWeapon pour un Give. N'autoriser
-- que le retour de la classe exacte, jamais un ramassage libre sous menottes.
local restoring = setmetatable({}, {__mode = "k"})
function police.Restoring(ply, class)
	return restoring[ply] == class
end

function police.RestoreWeapon(ply, class, noAmmo)
	if class == "weapon_rpt_cuffed" then return end
	if not police.IsCuffed(ply) then return ply:Give(class, noAmmo == true) end
	local previous = restoring[ply]
	restoring[ply] = class
	local ok, weapon = pcall(ply.Give, ply, class, noAmmo == true)
	restoring[ply] = previous
	if not ok then error(weapon) end

	return weapon
end

