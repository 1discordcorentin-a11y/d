-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/minigames_scenarios/instagib/sh_instagib.lua
local minigames = DarkRP.Minigames
local Deathmatch = assert(minigames.scenarios.deathmatch, "Load Deathmatch before Instagib")
local Instagib = minigames.scenarios.instagib or class(Deathmatch)
local railgun = "weapon_q3_railgun"
local waterOffset = Vector(0, 0, 5)
local dashLift = 174 * 850 / 800 -- PM_CheckDash, Warsow 2.1

Deathmatch.FinishOnReload()

Instagib.static.isDefaultScenario = false
Instagib.static.railgunClass = railgun
Instagib.static.settingsDefaults = table.Copy(Deathmatch.settingsDefaults)
Instagib.settingsDefaults.scenarioId = "instagib"
Instagib.settingsDefaults.scenario.weaponClasses = {railgun}

function Instagib.static.ValidateSettings(config)
	local valid, reason = Deathmatch.ValidateSettings(config)
	if not valid then return false, reason end

	local rules = config.scenario
	if #rules.weaponClasses ~= 1 or rules.weaponClasses[1] ~= railgun or #rules.attachments ~= 0 then
		return false, "Instagib requires the Quake 3 Railgun without attachments"
	end

	return true
end

if CLIENT then
	function Instagib.static:AddSettingsFields(form)
		Deathmatch.parent.AddSettingsFields(self, form)
		form:AddScenarioField("killLimit", 1, 1000)
		form:AddScenarioField("duration", 10, 3600)
	end
end

function Instagib:OnStart()
	local started, reason = Deathmatch.methods.OnStart(self)
	if started == false or not self:IsActive() then return started, reason end

	self:Hook("Move", self.MovePlayer)
	self:Hook("CanApplySprintLimiter", function(self, pl)
		if self:HasInstagibMovement(pl) then return false end
	end)
end

function Instagib:HasInstagibMovement(pl)
	return self.state == "running" and pl:GetNWBool("match_instagib") and not pl:GetNWBool("match_round_ending")
		and pl:GetNWInt("match_instance") == (SERVER and self.id or self.serverInstanceId)
end

function Instagib:MovePlayer(pl, mv)
	if not self:HasInstagibMovement(pl) or not pl:Alive() or pl:GetMoveType() ~= MOVETYPE_WALK then return end

	-- Scale this command after SetupMove without modifying the player's saved speeds.
	mv:SetMaxSpeed(mv:GetMaxSpeed() * 1.5)
	mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * 1.5)
	mv:SetForwardSpeed(mv:GetForwardSpeed() * 1.5)
	mv:SetSideSpeed(mv:GetSideSpeed() * 1.5)

	if mv:KeyPressed(IN_ATTACK2) and pl:IsOnGround() and pl:WaterLevel() < 2 then
		local weapon = pl:GetActiveWeapon()
		if IsValid(weapon) and weapon:GetClass() == railgun and weapon:GetNextSecondaryFire() <= CurTime() then
			if SERVER then
				local record = self.combatants[pl]
				if not record or record.respawning or record.restoring or pl:TeleportQueued()
					or not record.loadout or record.loadout[railgun] ~= weapon then return end
			end

			local velocity = mv:GetVelocity()
			local forward = Angle(0, mv:GetMoveAngles().y, 0):Forward()
			local dash = forward * math.max(450, velocity:Length2D())
			dash.z = math.max(0, velocity.z) + dashLift
			weapon:SetNextSecondaryFire(CurTime() + 1)
			pl:SetGroundEntity(NULL)
			mv:SetVelocity(dash)
			return
		end
	end

	if not mv:KeyDown(IN_JUMP) or hook.Run("CanAutojump", pl) == false then return end
	if pl:WaterLevel() ~= 0 or bit.band(util.PointContents(pl:GetPos() - waterOffset), CONTENTS_WATER) ~= 0 then return end

	local weapon = pl:GetActiveWeapon()
	if IsValid(weapon) and weapon.uses_jump_button then return end

	if pl:IsOnGround() then
		local forward, side = mv:GetForwardSpeed(), mv:GetSideSpeed()
		if forward ~= 0 or side ~= 0 then
			local yaw = math.rad(mv:GetMoveAngles().y)
			local input = math.sqrt(forward * forward + side * side)
			local vx = (forward * math.cos(yaw) + side * math.sin(yaw)) / input
			local vy = (forward * math.sin(yaw) - side * math.cos(yaw)) / input
			local velocity = mv:GetVelocity()
			local gain = 48 * math.min(1, input / math.max(1, mv:GetMaxClientSpeed()))
			velocity.x, velocity.y = velocity.x + vx * gain, velocity.y + vy * gain
			mv:SetVelocity(velocity)
			local speed = velocity:Length2D()
			mv:SetMaxSpeed(math.max(mv:GetMaxSpeed(), speed))
			mv:SetMaxClientSpeed(math.max(mv:GetMaxClientSpeed(), speed))
		end

		mv:SetOldButtons(bit.band(mv:GetOldButtons(), bit.bnot(IN_JUMP)))
	else
		mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
	end
end

minigames.Register("instagib", Instagib)

