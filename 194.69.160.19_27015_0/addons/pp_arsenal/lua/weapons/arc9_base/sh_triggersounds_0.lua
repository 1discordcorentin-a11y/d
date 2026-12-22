-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_triggersounds.lua
function SWEP:ThinkTriggerSounds()
    local down = self.TriggerDownSound
    if not down or down == "" then
        local up = self.TriggerUpSound
        if not up or up == "" then return end
    end

    local owner = self:GetOwner()
    if not IsValid(owner) then return end
    local released = owner:KeyReleased(IN_ATTACK)
    if not released and not owner:KeyPressed(IN_ATTACK) then return end

    if self:GetAnimLockTime() > CurTime() then return end
    if self:StillWaiting() then return end
    if self:SprintLock() then return end
    if self:GetSafe() then return end
    local processedValue = self.GetProcessedValue

    if processedValue(self,"Throwable", true) then return end
    if processedValue(self,"PrimaryBash", true) then return end

    if released then

		if self.RecentMelee then 
			return 
		end

        local soundtab = {
            name = "triggerup",
            sound = self:RandomChoice(self.TriggerUpSound),
            channel = ARC9.CHAN_TRIGGER+7
        }

        self:PlayTranslatedSound(soundtab)
    else
        if processedValue(self,"Bash", true) and owner:KeyDown(IN_USE) and !self:GetInSights() then return end

        local soundtab = {
            name = "triggerdown",
            sound = self:RandomChoice(self.TriggerDownSound),
            channel = ARC9.CHAN_TRIGGER+7
        }

        self:PlayTranslatedSound(soundtab)
    end
end
