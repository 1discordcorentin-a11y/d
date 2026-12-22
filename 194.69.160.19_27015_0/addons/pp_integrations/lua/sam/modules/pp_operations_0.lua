-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_operations.lua
local command = sam.command
command.set_category("Projet Patate")

command.new("salleadmin")
	:SetPermission("pp_admin_room_go", "admin")
	:AddArg("player", {optional = true, single_target = true})
	:Help("Vous téléporte en salle admin avec le joueur ciblé, ou seul sans cible.")
	:OnExecute(function(staff, targets)
		if not SERVER or not IsValid(staff) then return end
		local target = istable(targets) and targets[1] or targets
		if not IsValid(target) then return end
		if not PPAdminRooms or not PPAdminRooms.GoAlone or not PPAdminRooms.GoAlone(staff, target) then
			staff:ChatPrint("Téléportation refusée ou aucune place libre en salle admin.")

			return
		end
		staff:ChatPrint(target == staff and "Vous êtes en salle admin." or "Vous êtes en salle admin avec " .. target:Nick() .. ".")
	end)
	:End()

local function configure(staff, seconds, minutes)
	if not SERVER then return end
	if not sam.isconsole(staff) and (not IsValid(staff) or not staff:HasPermission("pp_reprint_time")) then return end
	local function reply(message)
		if IsValid(staff) then staff:ChatPrint(message) else print(message) end
	end
	if not PPReprint or not PPReprint.SetDuration then return reply("Réimpression indisponible.") end
	if not PPReprint.SetDuration(seconds, minutes) then return reply("Durée invalide.") end
	if not seconds then return reply("Durée habituelle rétablie pour les prochaines réimpressions.") end
	local period = minutes > 0 and ("pendant " .. minutes .. " min") or "jusqu’au changement de carte ou redémarrage"
	reply("Les prochaines réimpressions dureront " .. seconds .. " s " .. period .. ".")
end

command.new("reimpression")
	:SetPermission("pp_reprint_time", "superadmin")
	:AddArg("number", {hint = "secondes", min = 1, max = 3600, round = true})
	:AddArg("number", {hint = "durée en minutes", optional = true, default = 0, min = 0, max = 1440, round = true})
	:Help("Règle les prochaines réimpressions. Sans durée, le réglage vaut pour cette carte.")
	:OnExecute(function(staff, seconds, minutes) configure(staff, seconds, minutes or 0) end)
	:End()

command.new("resetreimpression")
	:SetPermission("pp_reprint_time", "superadmin")
	:Help("Rétablit la durée par défaut pour les prochaines réimpressions.")
	:OnExecute(function(staff) configure(staff) end)
	:End()

