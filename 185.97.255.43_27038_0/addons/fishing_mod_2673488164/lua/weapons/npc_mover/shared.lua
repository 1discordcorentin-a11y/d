-- oink.industries
-- lua source: addons/fishing_mod_2673488164/lua/weapons/npc_mover/shared.lua
SWEP.PrintName			= "NPC Mover"
SWEP.DrawAmmo			= false
SWEP.DrawCrosshair		= true
SWEP.ViewModelFOV		= 55
SWEP.ViewModelFlip		= false
SWEP.CSMuzzleFlashes	= true
SWEP.Slot				= 1
SWEP.SlotPos			= 2

SWEP.Author				= "ByPoLaT"
SWEP.Purpose			= "NPC Movement"
SWEP.Instructions		= "ЛКМ: выберите NPC | ПКМ: переместить NPC | R: сбросить выбор"

SWEP.Spawnable			= true
SWEP.AdminSpawnable		= true
SWEP.ViewModel			= "models/weapons/v_pistol.mdl"
SWEP.WorldModel			= "models/weapons/w_pistol.mdl"

SWEP.Primary.ClipSize		= -1
SWEP.Primary.DefaultClip	= -1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "none"
SWEP.Category				= "Рыбалка Мод"
SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo			= "none"

local ShootSound = Sound("Airboat.FireGunRevDown")
local selected_npcs_movement = {}

function SWEP:Initialize()
end

function SWEP:PrimaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	self:EmitSound(ShootSound)

	local trace = owner:GetEyeTrace()

	local effectdata = EffectData()
	effectdata:SetOrigin(trace.HitPos)
	effectdata:SetStart(owner:GetShootPos())
	effectdata:SetAttachment(1)
	effectdata:SetEntity(self)
	util.Effect("ToolTracer", effectdata)

	if SERVER then
		if not selected_npcs_movement[owner] then
			selected_npcs_movement[owner] = {}
		end

		local ent = trace.Entity
		if not IsValid(ent) or not ent:IsNPC() then return end

		if selected_npcs_movement[owner][ent] then
			selected_npcs_movement[owner][ent] = nil
			owner:PrintMessage(HUD_PRINTTALK, "NPC убран из списка выбора")
		else
			selected_npcs_movement[owner][ent] = ent
			owner:PrintMessage(HUD_PRINTTALK, "NPC выбран")
		end
	end

	if CLIENT then
		if IsValid(trace.Entity) and trace.Entity:IsNPC() then
			owner:PrintMessage(HUD_PRINTTALK, "Selected NPC")
		end
	end

	return true
end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	self:EmitSound(ShootSound)

	local trace = owner:GetEyeTrace()

	local effectdata = EffectData()
	effectdata:SetOrigin(trace.HitPos)
	effectdata:SetStart(owner:GetShootPos())
	effectdata:SetAttachment(1)
	effectdata:SetEntity(self)
	util.Effect("ToolTracer", effectdata)

	if SERVER then
		if not selected_npcs_movement[owner] then
			selected_npcs_movement[owner] = {}
		end

		if trace.Hit and not trace.HitSky then
			local action = SCHED_FORCED_GO_RUN
			for k, v in pairs(selected_npcs_movement[owner]) do
				if IsValid(v) and v:IsNPC() then
					v:SetLastPosition(trace.HitPos)
					v:SetSchedule(action)
				else
					selected_npcs_movement[owner][k] = nil
				end
			end
		end
	end

	return true
end

function SWEP:Reload()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end

	if SERVER and selected_npcs_movement[owner] then
		selected_npcs_movement[owner] = nil
		owner:PrintMessage(HUD_PRINTTALK, "Выбор NPC сброшен")
	end
end

function SWEP:Think()
end
