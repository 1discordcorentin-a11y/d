-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/ent_thrown_flashbang/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Flashbang"
ENT.Author = "CG"
ENT.Spawnable = false

if SERVER then
	AddCSLuaFile()
end

local FUSE_TIME = 1.5
local FLASH_RADIUS = 1200
local FULL_BLIND_DURATION = 4
local PARTIAL_BLIND_DURATION = 2

function ENT:Initialize()
	if SERVER then
		self:SetModel(IsMounted("cstrike") and "models/weapons/w_eq_smokegrenade_thrown.mdl" or "models/weapons/2_eq_smokegrenade_thrown.mdl")
		self:PhysicsInit(SOLID_VPHYSICS)
		self:SetMoveType(MOVETYPE_VPHYSICS)
		self:SetSolid(SOLID_VPHYSICS)
		self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

		local phys = self:GetPhysicsObject()
		if IsValid(phys) then
			phys:Wake()
			phys:SetBuoyancyRatio(0)
		end

		timer.Simple(FUSE_TIME, function()
			if IsValid(self) then
				self:Detonate()
			end
		end)
	end
end

function ENT:PhysicsCollide(data)
	if data.Speed > 50 then
		self:EmitSound("physics/metal/metal_canister_impact_soft" .. math.random(1, 3) .. ".wav", 60)
	end
end

if SERVER then
	util.AddNetworkString("Flashbang.Blind")

	function ENT:Detonate()
		local pos = self:GetPos()
		local owner = self:GetOwner()

		local effectdata = EffectData()
		effectdata:SetOrigin(pos)
		effectdata:SetScale(2)
		util.Effect("cball_explode", effectdata)

		sound.Play("impacts/explosion2.wav", pos, 90, 110)

		for _, ply in ipairs(player.GetAll()) do
			if not IsValid(ply) or not ply:Alive() then continue end

			local dist = ply:GetPos():Distance(pos)
			if dist > FLASH_RADIUS then continue end

			local tr = util.TraceLine({
				start = pos,
				endpos = ply:EyePos(),
				filter = self,
				mask = MASK_SOLID_BRUSHONLY
			})

			if tr.Hit and tr.Entity ~= ply then continue end

			local dir_to_flash = (pos - ply:EyePos()):GetNormalized()
			local dot = ply:EyeAngles():Forward():Dot(dir_to_flash)
			local distance_factor = 1 - (dist / FLASH_RADIUS)

			local duration
			if dot > 0.3 then
				duration = FULL_BLIND_DURATION * distance_factor
			else
				duration = PARTIAL_BLIND_DURATION * distance_factor * 0.6
			end

			if IsValid(owner) and owner:IsPlayer() and ply ~= owner then
				local same_team = GAMEMODE.CivilProtection and GAMEMODE.CivilProtection[ply:Team()] and GAMEMODE.CivilProtection[owner:Team()]
				if same_team then
					duration = duration * 0.5
				end
			end

			if duration > 0.3 then
				net.Start("Flashbang.Blind")
					net.WriteFloat(duration)
					net.WriteFloat(dot > 0.3 and 1 or 0.5)
				net.Send(ply)
			end
		end

		self:Remove()
	end
end

if CLIENT then
	local blindEnd = 0
	local blindIntensity = 0
	local blindStart = 0

	net.Receive("Flashbang.Blind", function()
		local duration = math.Clamp(net.ReadFloat(), 0, 10)
		local intensity = math.Clamp(net.ReadFloat(), 0, 1)

		if CurTime() >= blindEnd then
			blindIntensity = 0
		end

		blindStart = CurTime()
		blindEnd = math.max(blindEnd, CurTime() + duration)
		blindIntensity = math.max(blindIntensity, intensity)
		LocalPlayer().FlashbangBlindEnd = blindEnd
	end)

	hook.Add("RenderScreenspaceEffects", "Flashbang.BlindEffect", function()
		if CurTime() >= blindEnd then return end

		local elapsed = CurTime() - blindStart
		local total = blindEnd - blindStart
		local progress = elapsed / total
		local alpha = (1 - progress) * blindIntensity

		DrawColorModify({
			["$pp_colour_addr"] = alpha * 0.8,
			["$pp_colour_addg"] = alpha * 0.8,
			["$pp_colour_addb"] = alpha * 0.8,
			["$pp_colour_brightness"] = alpha * 2,
			["$pp_colour_contrast"] = 1 - (alpha * 0.5),
			["$pp_colour_colour"] = 1 - alpha,
			["$pp_colour_mulr"] = 0,
			["$pp_colour_mulg"] = 0,
			["$pp_colour_mulb"] = 0
		})

		if alpha > 0.3 then
			DrawMotionBlur(0.1, alpha * 0.8, 0.01)
		end
	end)

	hook.Add("DrawOverlay", "Flashbang.WhiteOverlay", function()
		if CurTime() >= blindEnd then return end

		local elapsed = CurTime() - blindStart
		local total = blindEnd - blindStart
		local progress = elapsed / total
		local alpha = math.Clamp((1 - progress) * blindIntensity * 255, 0, 255)

		surface.SetDrawColor(255, 255, 255, alpha)
		surface.DrawRect(0, 0, ScrW(), ScrH())
	end)
end

