-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/posture/sit/helpers.lua
SitAnywhere = SitAnywhere or {}
SitAnywhere.NET = {
	["SitWantedAng"] = 0,
	["SitRequestExit"] = 1,
	["SitRequestDefault"] = 2,
}

function SitAnywhere.IsActor(ply,actor)
	local C=PP_Core and PP_Core.Critical
	if not C or not IsValid(ply) or not ply:IsPlayer() or not C.ValidActor(actor) then return false end
	if ply:UserID()~=actor.user_id or ply:SteamID64()~=actor.steam_id or not C.SameActor(actor,C.Actor(ply)) then return false end
	if SERVER then
		local id=Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(ply)
		id=tonumber(id) or ply:GetNWInt('PPChar_CharacterID',0)
		if id~=actor.character_id then return false end
	end
	return true
end

function SitAnywhere.Actor(ply)
	local C=PP_Core and PP_Core.Critical
	local actor=C and IsValid(ply) and C.Actor(ply)
	if not SitAnywhere.IsActor(ply,actor) then return end
	return {epoch=actor.epoch,user_id=actor.user_id,steam_id=actor.steam_id,character_id=actor.character_id,selection=actor.selection}
end

function SitAnywhere.CommandSize(bits,actor,payload)
	local expected=141+#actor.steam_id*8+payload
	return bits>=expected and bits<=expected+7
end

if SERVER then
	local budgets=setmetatable({}, {__mode='k'})
	function SitAnywhere.AdmitCommand(ply)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		local bucket=budgets[ply]
		if not bucket or bucket.uid~=ply:UserID() or bucket.steam~=ply:SteamID64() then
			bucket={uid=ply:UserID(),steam=ply:SteamID64(),tokens=16,at=CurTime()}
			budgets[ply]=bucket
		end
		local now=CurTime()
		bucket.tokens=math.min(16,bucket.tokens+math.max(0,now-bucket.at)*8) bucket.at=now
		if bucket.tokens<1 then return false end
		bucket.tokens=bucket.tokens-1
		return true
	end

	function SitAnywhere.ReadCommand(bits,ply)
		local C=PP_Core and PP_Core.Critical
		if not C or not C.ReadActor or not C.UInt(bits) or bits<153 or bits>536 or not SitAnywhere.AdmitCommand(ply) then return end
		if net.ReadUInt(8)~=C.Protocol then return end
		local actor=C.ReadActor(bits-8)
		if actor and SitAnywhere.IsActor(ply,actor) then return actor end
	end
else
	function SitAnywhere.BeginCommand(id,actor)
		actor=actor or SitAnywhere.Actor(LocalPlayer())
		if not SitAnywhere.IsActor(LocalPlayer(),actor) then return false end
		net.Start('SitAnywhere') net.WriteUInt(PP_Core.Critical.Protocol,8) PP_Core.Critical.WriteActor(actor) net.WriteInt(id,4)
		return true
	end

	function SitAnywhere.RequestDefault(actor)
		if SitAnywhere.BeginCommand(SitAnywhere.NET.SitRequestDefault,actor) then net.SendToServer() end
	end
end

SitAnywhere.ClassBlacklist = {
	["gmod_wire_keyboard"] = true,
	["prop_combine_ball"] = true
}

SitAnywhere.DoNotParent = {
	["yava_chunk"] = true
}
SitAnywhere.ModelBlacklist = {
}

local EMETA = FindMetaTable"Entity"

function SitAnywhere.GetAreaProfile(pos, resolution, simple)
	local filter = player.GetAll()
	local dists = {}
	local distsang = {}
	local ang_smallest_hori = nil
	local smallest_hori = 90000
	local angPerIt = (360 / resolution)
	for I = 0, 360, angPerIt do
		local rad = math.rad(I)
		local dir = Vector(math.cos(rad), math.sin(rad), 0)
		local trace = util.QuickTrace(pos + dir * 20 + Vector(0,0,5), Vector(0,0,-15000), filter)
		trace.HorizontalTrace = util.QuickTrace(pos + Vector(0,0,5), dir * 1000, filter)
		trace.Distance  =  trace.StartPos:Distance(trace.HitPos)
		trace.Distance2 = trace.HorizontalTrace.StartPos:Distance(trace.HorizontalTrace.HitPos)
		trace.ang = I

		if (not trace.Hit or trace.Distance > 14) and (not trace.HorizontalTrace.Hit or trace.Distance2 > 20) then
			if simple then return true end
			table.insert(dists, trace)
		end
		if trace.Distance2 < smallest_hori and (not trace.HorizontalTrace.Hit or trace.Distance2 > 3) then
			smallest_hori = trace.Distance2
			ang_smallest_hori = I
		end
		distsang[I] = trace
	end

	if simple then return false end
	return dists, distsang, ang_smallest_hori, smallest_hori
end

function SitAnywhere.CheckValidAngForSit(pos, surfaceAng, ang)
	local rad = math.rad(ang)
	local dir = Vector(math.cos(rad), math.sin(rad), 0)
	local trace2 = util.TraceLine({
		start = pos - dir * (20 - .5) + surfaceAng:Forward() * 5,
		endpos = pos - dir * (20 - .5) + surfaceAng:Forward() * -160,
		filter = player.GetAll()
	})

	local hor_trace = util.TraceLine({
		start = pos + Vector(0, 0, 5),
		endpos = pos + Vector(0, 0, 5) - dir * 1600,
		filter = player.GetAll()
	})

	return hor_trace.StartPos:Distance(hor_trace.HitPos) > 20 and trace2.StartPos:Distance(trace2.HitPos) > 14
end

local SitOnEntsMode = CreateConVar("sitting_ent_mode","3", {FCVAR_NOTIFY, FCVAR_ARCHIVE, FCVAR_REPLICATED}, "0 = No entities\n1 = World entities only\n2 = Self-Owned, World, Unowned\n3 = Any Entity", 0, 3)

local blacklist = SitAnywhere.ClassBlacklist
local model_blacklist = SitAnywhere.ModelBlacklist
function SitAnywhere.ValidSitTrace(ply, EyeTrace)
	if not EyeTrace.Hit then return false end
	if EyeTrace.HitPos:Distance(EyeTrace.StartPos) > 100 then return false end
	local t = hook.Run("CheckValidSit", ply, EyeTrace)

	if t == false or t == true then
		return t
	end

	if not EyeTrace.HitWorld and SitOnEntsMode:GetInt() == 0 then return false end
	if not EyeTrace.HitWorld and blacklist[string.lower(EyeTrace.Entity:GetClass())] then return false end
	if not EyeTrace.HitWorld and EyeTrace.Entity:GetModel() and model_blacklist[string.lower(EyeTrace.Entity:GetModel())] then return false end

	if EMETA.CPPIGetOwner and SitOnEntsMode:GetInt() >= 1 then
		if SitOnEntsMode:GetInt() == 1 then
			if not EyeTrace.HitWorld then
				local owner = EyeTrace.Entity:CPPIGetOwner()
				if type(owner) == "Player" and owner ~= nil and owner:IsValid() and owner:IsPlayer() then
					return false
				end
			end
		elseif SitOnEntsMode:GetInt() == 2 then
			if not EyeTrace.HitWorld then
				local owner = EyeTrace.Entity:CPPIGetOwner()
				if type(owner) == "Player" and owner ~= nil and owner:IsValid() and owner:IsPlayer() and owner ~= ply then
					return false
				end
			end
		end
	end
	return true
end

local seatClass = "prop_vehicle_prisoner_pod"
local PMETA = FindMetaTable"Player"
function PMETA:GetSitters()
	local seats, holders = {}, {}

	local function processSeat(seat, depth)
		depth = (depth or 0) + 1
		if IsValid(seat:GetDriver()) and seat:GetDriver() ~= self then
			table.insert(seats, seat)
		end
		for _, v in pairs(seat:GetChildren()) do
			if IsValid(v) and v:GetClass() == seatClass and IsValid(v:GetDriver()) and #v:GetChildren() > 0 and depth <= 128 then
				processSeat(v, depth)
			end
		end
	end

	local plyVehicle = self:GetVehicle()
	if IsValid(plyVehicle) and plyVehicle:GetClass() == seatClass then
		processSeat(plyVehicle)
	end

	for _, v in pairs(self:GetChildren()) do
		if IsValid(v) and v:GetClass() == seatClass then
			processSeat(v)
		end
	end

	for _, v in pairs(ents.FindByClass("sit_holder")) do
		if v.GetTargetPlayer and v:GetTargetPlayer() == self then
			table.insert(holders, v)
			if v.GetSeat and IsValid(v:GetSeat()) then
				processSeat(v:GetSeat())
			end
		end
	end
	return seats, holders
end

function PMETA:IsPlayerSittingOn(ply)
	local seats = ply:GetSitters()
	for _,v in pairs(seats) do
		if IsValid(v:GetDriver()) and v:GetDriver() == self then return true end
	end
	return false
end

function PMETA:GetSitting()
	if not IsValid(self:GetVehicle()) then return false end
	local veh = self:GetVehicle()
	if veh:GetNWBool("playerdynseat", false) then
		local parent = veh:GetParent()
		if IsValid(parent) and parent:GetClass() == "sit_holder" then
			return veh, parent
		else
			return veh
		end
	end
	return false
end

function PMETA:ExitSit(actor)
	if CLIENT then
		if self ~= LocalPlayer() then return end
		local token=self:GetNWInt('PP_SitGeneration',0)
		if token<=0 or not SitAnywhere.BeginCommand(SitAnywhere.NET.SitRequestExit,actor) then return end
			net.WriteUInt(token,32)
		net.SendToServer()
	else
		if SitAnywhere.ExitSitting then SitAnywhere.ExitSitting(self) return end
		local seat, holder = self:GetSitting()
		SafeRemoveEntity(seat)
		SafeRemoveEntity(holder)

		if SitAnywhere.GroundSit and self:GetNWBool("SitAnyG_", false) then
			self:SetNWBool("SitAnyG_", false)
		end
	end
end

function EMETA:IsSitAnywhereSeat()
	if self:GetClass() ~= "prop_vehicle_prisoner_pod" then return false end
	if SERVER and self.playerdynseat then return true end
	return self:GetNWBool("playerdynseat", false)
end

