-- oink.industries
-- lua source: addons/pp_arsenal/lua/weapons/arc9_base/sh_inspect.lua
local weapon = FindMetaTable("Weapon")
local entity = FindMetaTable("Entity")

local function inspectGetters(self)
	if not SERVER or not entity.GetTable then return self end
	-- Les méthodes définies sur les métatables du moteur priment sur la table de l’instance.
	if weapon.GetInSights or weapon.GetReloading or weapon.GetBipod or weapon.GetUBGL
		or weapon.GetGrenadePrimed or weapon.GetInspecting or entity.GetInSights or entity.GetReloading
		or entity.GetBipod or entity.GetUBGL or entity.GetGrenadePrimed or entity.GetInspecting then
		return self
	end
	local data = entity.GetTable(self)
	if not data or not data.GetInSights or not data.GetReloading or not data.GetBipod
		or not data.GetUBGL or not data.GetGrenadePrimed or not data.GetInspecting then return self end

	return data
end

function SWEP:ThinkInspect()
	if self.NoInspect then return end
    -- Au repos le dernier état est déjà faux. Seule une demande d'entrée
    -- ou une inspection en cours nécessite les contrôles de transition.
    if SERVER and self.dt and self.dt.Inspecting == false and not self.dt.UBGL then
        local owner = self:GetOwner()
        if not owner:KeyDown(ARC9.IN_INSPECT)
            and not (owner:KeyDown(IN_USE) and owner:KeyDown(IN_RELOAD)) then return end
    end
	if self:StillWaiting() then return end
	local data = inspectGetters(self)
	if data.GetInSights(self) then return end
	if data.GetReloading(self) or data.GetBipod(self) then self:SetInspecting(false) return end
    if self.NextUBGLSwitch and self.NextUBGLSwitch > CurTime() then return end
    if data.GetUBGL(self) and not self:HasAnimation("inspect_ubgl") then return end
    if data.GetGrenadePrimed(self) then return end

    local owner = self:GetOwner()
    local inspecting = data.GetInspecting(self)

    -- self:PlayAnimation("inspect", 1, true)
    if (owner:KeyDown(IN_USE) and owner:KeyDown(IN_RELOAD)) or owner:KeyDown(ARC9.IN_INSPECT) then
        if !self:HasAnimation("enter_inspect") and !inspecting then
            self:PlayAnimation("inspect", 1, true)
            self:SetInspecting(true)
            return
        end

        if inspecting then
            self:PlayAnimation("idle_inspect", 1, true)
        else
            self:SetInspecting(true)
            self:PlayAnimation("enter_inspect", 1, true)
        end
    elseif inspecting then
        self:SetInspecting(false)
        self:PlayAnimation("exit_inspect", 1, true)
    else
        self:SetInspecting(false)
    end
end

function SWEP:CancelInspect()
    if !self:GetInspecting() then return end
    self:SetInspecting(false)

    -- local vm = self:GetVM()
    -- vm:SetSequence(0)
    -- vm:SetCycle(0)
    self:SetAnimLockTime(0)
    self:PlayAnimation("idle")
    self:CancelSoundTable()
    self:SetIKTimeLineStart(0)
    self:SetIKTime(0)
end
