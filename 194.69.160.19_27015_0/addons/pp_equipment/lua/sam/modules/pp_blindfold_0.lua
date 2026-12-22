-- oink.industries
-- lua source: addons/pp_equipment/lua/sam/modules/pp_blindfold.lua
local command = sam.command
if command.get_command("retirerbandeau") then return end

command.new("retirerbandeau")
	:SetCategory("Projet Patate")
	:SetPermission("pp_retirer_bandeau", "admin")
	:Help("Retire le bandeau des joueurs ciblés.")
	:AddArg("player")
	:OnExecute(function(actor, targets)
		local count = 0
		for _, target in ipairs(targets) do
			if ProjetPatatePolice.RemoveBlindfold(target) then count = count + 1 end
		end
		if IsValid(actor) then
			actor:ChatPrint(string.format("Bandeaux retirés sur %d des %d cibles.", count, #targets))
		end
	end)
:End()

