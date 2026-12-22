-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/cuffs_sh.lua
hook.Add("CuffsCanHandcuff", "AntiGreenZoneCuff", function(cuffer, target)
	if (not IsValid(cuffer)) or (not IsValid(target)) then
		return
	end

	if cuffer:WithinGreenZone() then
		return false
	end

	if target:WithinGreenZone() then
		return false
	end
end)

hook.Add("Move", "PoliceCuffsSpeed", function(ply, mv)
	if not ply:GetNWBool('isHandcuffed') then return end

	local speed = (mv:KeyDown(IN_SPEED) and rp.cfg.RunSpeed or rp.cfg.WalkSpeed) / 2.5
	speed = math.min(speed, mv:GetMaxClientSpeed(), mv:GetMaxSpeed())
	mv:SetMaxClientSpeed(speed)
	mv:SetMaxSpeed(speed)
end)

