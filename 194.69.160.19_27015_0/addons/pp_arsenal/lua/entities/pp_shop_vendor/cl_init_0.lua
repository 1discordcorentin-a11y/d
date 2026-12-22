-- oink.industries
-- lua source: addons/pp_arsenal/lua/entities/pp_shop_vendor/cl_init.lua
include("shared.lua")

function ENT:OnReloaded()
	self.PPIdleModel, self.PPIdleFrame = nil, nil
end

local function advanceIdle(ent)
	local frame = FrameNumber()
	if ent.PPIdleFrame == frame then return end
	ent.PPIdleFrame = frame
	local model, now = ent:GetModel(), CurTime()
	if not model or model == "" then return end
	if ent.PPIdleModel ~= model or (not ent.PPIdleSequence and now >= ent.PPIdleRetry) then
		local sequence, duration = ent:LookupSequence("idle_all_01")
		if sequence < 0 or duration <= 0 then
			sequence = ent:SelectWeightedSequence(ACT_HL2MP_IDLE)
			if sequence < 0 then sequence = ent:SelectWeightedSequence(ACT_IDLE) end
			duration = sequence >= 0 and ent:SequenceDuration(sequence) or 0
		end
		ent.PPIdleSequence = sequence >= 0 and duration > 0 and sequence or nil
		ent.PPIdleModel, ent.PPIdleDuration, ent.PPIdleStart, ent.PPIdleRetry = model, duration, now, now + .5
	end
	if not ent.PPIdleSequence then return end
	if ent:GetSequence() ~= ent.PPIdleSequence then ent:ResetSequence(ent.PPIdleSequence) end
	ent:SetCycle(((now - ent.PPIdleStart) / ent.PPIdleDuration) % 1)
	ent:InvalidateBoneCache()
end

function ENT:Draw()
	advanceIdle(self)
	self:DrawModel()
	local world = PP and PP.UI and PP.UI.World
	if world and world.ServiceLabel then world.ServiceLabel(self, "Magasin", "shop") end
end

