-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_bank.lua
AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Inventory Bank"
ENT.Author = "roast"
ENT.Base = "base_useable_ent"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Model = "models/cg/bank/bank.mdl"
ENT.ModelScale = 0.62
ENT.Name = "Inventory Bank"
ENT.TitleOffset = 200

local DOOR_SOUND = "cg/bank/door.wav"
local DOOR_RATE = 2
local SHELF_BODYGROUPS = {3, 4, 5, 6}

if CLIENT then
	function ENT:Initialize()
		self:UseClientSideAnimation()
	end
end

if SERVER then
	util.AddNetworkString("Inventory.BankClose")
	util.PrecacheSound(DOOR_SOUND)

	local function DoorTimerName(ent)
		return "npc_bank_door_" .. ent:EntIndex()
	end

	function ENT:Initialize()
		self.BaseClass.Initialize(self)

		self.Viewers = {}
		self:SetAutomaticFrameAdvance(true)
		self:SetPlaybackRate(1)

		local idle = self:LookupSequence("idle")
		if idle && idle != -1 then
			self:ResetSequence(idle)
		end

		local shown = 0
		for _, id in ipairs(SHELF_BODYGROUPS) do
			if math.random() < 0.7 then
				self:SetBodygroup(id, 1)
				shown = shown + 1
			end
		end
		while shown < 2 do
			local id = SHELF_BODYGROUPS[math.random(#SHELF_BODYGROUPS)]
			if self:GetBodygroup(id) == 0 then
				self:SetBodygroup(id, 1)
				shown = shown + 1
			end
		end
	end

	function ENT:Think()
		self:NextThink(CurTime())
		return true
	end

	function ENT:OpenDoor()
		if self.DoorOpen then return end
		local seq = self:LookupSequence("open")
		if !seq || seq == -1 then return end
		self.DoorOpen = true
		timer.Remove(DoorTimerName(self))
		self:ResetSequence(seq)
		self:SetPlaybackRate(DOOR_RATE)
		self:EmitSound(DOOR_SOUND, 75, 100, 1, CHAN_STATIC)
	end

	function ENT:CloseDoor()
		if !self.DoorOpen then return end
		local seq = self:LookupSequence("close")
		if !seq || seq == -1 then return end
		self.DoorOpen = false
		self:ResetSequence(seq)
		self:SetPlaybackRate(DOOR_RATE)
		self:EmitSound(DOOR_SOUND, 75, 100, 1, CHAN_STATIC)

		timer.Create(DoorTimerName(self), self:SequenceDuration(seq) / DOOR_RATE, 1, function()
			if !IsValid(self) || self.DoorOpen then return end
			local idle = self:LookupSequence("idle")
			if idle && idle != -1 then
				self:ResetSequence(idle)
			end
			self:SetPlaybackRate(1)
		end)
	end

	function ENT:AddViewer(ply)
		if !IsValid(ply) then return end
		self.Viewers = self.Viewers || {}
		if self.Viewers[ply] then return end
		self.Viewers[ply] = true
		self:OpenDoor()
	end

	function ENT:RemoveViewer(ply)
		if !IsValid(ply) then return end
		self.Viewers = self.Viewers || {}
		if !self.Viewers[ply] then return end
		self.Viewers[ply] = nil
		if !next(self.Viewers) then
			self:CloseDoor()
		end
	end

	function ENT:OnRemove()
		timer.Remove(DoorTimerName(self))
	end

	function ENT:AcceptInput(name, activator, caller, data)
		if caller.TokensSpam && caller.TokensSpam > CurTime() then
			return
		end
		caller.TokensSpam = CurTime() + 1
		self:AddViewer(caller)
		Inventory.BankMenu(caller, self)
	end

	Cloud.NPC.Register("bank", Vector(-2957.937500, -2390.937500, -163.437500), Angle(0, 0, 0), "Bank")
	Cloud.NPC.Register("bank", Vector(2398.812500, -2808.906250, -165.843750), Angle(0, -0.780, 0), "Beach")
	Cloud.NPC.Register("bank", Vector(36.343750, 5914.062500, -163.187500), Angle(0, 0, 0), "Extended")
	Cloud.NPC.Register("bank", Vector(-548.406250, -7997.906250, -163.250000), Angle(0, 180, 0), "Gas Station")

	net.Receive("Inventory.BankClose", function(len, ply)
		local ent = net.ReadEntity()
		if IsValid(ent) && ent:GetClass() == "npc_bank" then
			ent:RemoveViewer(ply)
		end
	end)

	hook.Add("PlayerDisconnected", "npc_bank_cleanup_viewers", function(ply)
		for _, ent in ipairs(ents.FindByClass("npc_bank")) do
			ent:RemoveViewer(ply)
		end
	end)
end

