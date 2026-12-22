-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_fall_damage.lua
if not sam or not sam.command then return end

sam.command.set_category("Projet Patate")

if SERVER then
	hook.Add("EntityTakeDamage", "PP.Staff.FallProtection", function(target, damage)
		if not target:IsPlayer() or not damage:IsFallDamage() then return end
		local expiry = target.PPStaffFallProtectionUntil
		if not expiry then return end
		if expiry ~= 0 and CurTime() >= expiry then
			target.PPStaffFallProtectionUntil = nil
			return
		end
		damage:SetDamage(0)
		return true
	end)
end

sam.command.new("nofall")
	:SetPermission("pp_nofall", "admin")
	:AddArg("player", {optional = true})
	:AddArg("length", {optional = true, default = 0, min = 0})
	:Help("Bloque les dégâts de chute. Sans durée, la protection reste active jusqu’à la commande fall.")
	:OnExecute(function(actor, targets, minutes)
		for _, target in ipairs(targets) do
			target.PPStaffFallProtectionUntil = minutes > 0 and CurTime() + minutes * 60 or 0
		end
		sam.player.send_message(nil, "{A} a bloqué les dégâts de chute de {T}.", {A = actor, T = targets})
	end)
:End()

sam.command.new("fall")
	:SetPermission("pp_nofall", "admin")
	:AddArg("player", {optional = true})
	:Help("Rétablit les dégâts de chute des joueurs ciblés.")
	:OnExecute(function(actor, targets)
		for _, target in ipairs(targets) do target.PPStaffFallProtectionUntil = nil end
		sam.player.send_message(nil, "{A} a rétabli les dégâts de chute de {T}.", {A = actor, T = targets})
	end)
:End()

