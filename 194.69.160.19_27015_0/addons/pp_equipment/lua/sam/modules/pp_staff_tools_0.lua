-- oink.industries
-- lua source: addons/pp_equipment/lua/sam/modules/pp_staff_tools.lua
if SAM_LOADED then return end

local sam, command = sam, sam.command

command.set_category("Projet Patate")

local function privateMessage(ply, message, data)
	if IsValid(ply) and ply:IsPlayer() then
		ply:sam_send_message(message, data)
	else
		MsgN("[SAM] " .. tostring(message))
	end
end

local function addStatus(name, help, apply, duration)
	if command.get_command(name) then return end
	local cmd = command.new(name)
		:SetPermission("pp_" .. name, "admin")
		:AddArg("player")
		:Help(help)
	if duration then
		cmd:AddArg("number", {hint = "secondes", optional = true, default = 30, min = 5, max = 300, round = true})
	end
	cmd:OnExecute(function(actor, targets, seconds)
		local count = 0
		for _, target in ipairs(targets) do
			if IsValid(target) and target:IsPlayer() and not target:GetNWBool("PPChar_NoActiveCharacter", false)
				and apply(target, seconds, actor) then count = count + 1 end
		end
		privateMessage(actor, string.format("Commande %s appliquée sur %d des %d cibles.", name, count, #targets))
	end):End()
end

addStatus("bandeau", "Bande les yeux des joueurs ciblés. Utilisez retirerbandeau pour les libérer.", function(target, _, actor)
	local police = ProjetPatatePolice
	return police and police.ForceBlindfold and police.ForceBlindfold(target, actor)
end)

addStatus("cuff", "Menotte les joueurs ciblés. Utilisez uncuff pour les libérer.", function(target, _, actor)
	local police = ProjetPatatePolice
	return police and police.Cuff and police.Cuff(target, nil, actor)
end)

addStatus("coma", "Plonge les joueurs ciblés dans le coma pendant 5 à 300 secondes (30 par défaut).", function(target, seconds, actor)
	return PPTranq and PPTranq.Sleep and PPTranq.Sleep(target, seconds or 30, nil, nil, false, nil, actor)
end, true)

command.new("uncuff")
	:SetPermission("pp_uncuff", "admin")

	:AddArg("player", {optional = true})

	:Help("Force le démenottage du joueur ciblé (vous-même par défaut).")

	:OnExecute(function(ply, targets)
		if not ProjetPatatePolice or not isfunction(ProjetPatatePolice.UnCuff) then
			privateMessage(ply, "Le système de menottes est indisponible.")
			return
		end

		local uncuffed = {}
		for i = 1, #targets do
			local target = targets[i]
			if ProjetPatatePolice.IsCuffed(target) and ProjetPatatePolice.UnCuff(target, IsValid(ply) and ply or nil) then
				uncuffed[#uncuffed + 1] = target
			end
		end

		if #uncuffed == 0 then
			privateMessage(ply, "Aucun joueur ciblé n'est menotté.")
			return
		end

		sam.player.send_message(nil, "{A} a forcé le démenottage de {T}.", {
			A = ply,
			T = uncuffed
		})
	end)
:End()

command.new("stripweapon")
	:SetPermission("pp_stripweapon", "admin")

	:AddArg("player")
	:AddArg("text", {hint = "classe du SWEP"})

	:Help("Retire uniquement le SWEP indiqué de l'inventaire du joueur ciblé.")

	:OnExecute(function(ply, targets, requestedClass)
		requestedClass = string.lower(string.Trim(tostring(requestedClass or "")))
		if requestedClass == "" then
			privateMessage(ply, "Indiquez la classe exacte du SWEP à retirer.")
			return
		end

		local stripped = {}
		for i = 1, #targets do
			local target = targets[i]
			local actualClass
			for _, weapon in ipairs(target:GetWeapons()) do
				if IsValid(weapon) and string.lower(weapon:GetClass()) == requestedClass then
					actualClass = weapon:GetClass()
					break
				end
			end

			if actualClass then
				target:StripWeapon(actualClass)
				stripped[#stripped + 1] = target
			end
		end

		if #stripped == 0 then
			privateMessage(ply, "Aucun joueur ciblé ne possède le SWEP {S Red}.", {S = requestedClass})
			return
		end

		sam.player.send_message(nil, "{A} a retiré le SWEP {V Red} à {T}.", {
			A = ply,
			T = stripped,
			V = requestedClass
		})
	end)
:End()

