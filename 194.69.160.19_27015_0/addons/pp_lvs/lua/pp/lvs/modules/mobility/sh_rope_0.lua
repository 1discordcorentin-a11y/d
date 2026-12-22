-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/mobility/sh_rope.lua
local M=PPAirMobility
function M.Helicopter(ent)
    for _=1,6 do
        if not IsValid(ent) then return end
        if ent.GetDriverSeat and ent.GetPassengerSeats then
            local class=ent:GetClass()
			if M.Config.Transports[class] then return ent end
            for _=1,12 do
                if class=="lvs_base_helicopter" or class=="lunasflightschool_basescript_heli" then return ent end
                local def=scripted_ents.GetStored(class)
                class=def and def.t.Base
                if not class then break end
            end
            if ent.Base=="lvs_base_helicopter" then return ent end
            return
        end
        ent=ent:GetParent()
    end
end
-- Le rappel individuel reste indépendant du dispositif collectif du pilote.
function M.CollectiveAllowed(heli)
	return IsValid(heli) and M.Config.Transports[heli:GetClass()] ~= nil
		and isfunction(heli.GetDriverSeat) and isfunction(heli.GetPassengerSeats)
end
function M.PassengerSeat(heli,seat)
    if not IsValid(heli) or not IsValid(seat) or seat==heli:GetDriverSeat() then return false end

    local index=seat.lvsGetPodIndex and seat:lvsGetPodIndex() or seat:GetNWInt("pPodIndex",0)
	local class = heli:GetClass()
	local transport = M.Config.Transports[class]
	local restricted = M.Config.RestrictedSeats[class]
	if not index or index <= 1 or restricted and restricted[index] then return false end
	if transport then
		if index < transport.first or index > transport.last or seat:GetParent() ~= heli then return false end
		if heli.WEAPONS and heli.WEAPONS[index] and next(heli.WEAPONS[index]) then return false end
		if seat.lvsGetWeapon and IsValid(seat:lvsGetWeapon()) then return false end
	end
    for _,other in pairs(heli:GetPassengerSeats()) do if other==seat then return true end end
    return CLIENT and seat:GetClass()=="prop_vehicle_prisoner_pod" and seat:GetParent()==heli
end
function M.EmptySeat(heli,traveller)
    for _,seat in ipairs(heli:GetPassengerSeats()) do
        if M.PassengerSeat(heli,seat) and not IsValid(seat:GetDriver())
            and (not IsValid(seat.PPRopeReserved) or seat.PPRopeReserved==traveller)
            and (not PPVehicleAccess or PPVehicleAccess.CanOccupySeat(traveller,seat,heli)) then return seat end
    end
end
-- Le passager reçoit la trajectoire complète en une fois. Les autres joueurs
-- n’ont besoin que de PP_RopeTravel pour l’animation et des positions Source.
local ROUTE = "pp/lvs/rope-path"
local ownTrajectory
if SERVER then
	util.AddNetworkString(ROUTE)

	function M.SendTrajectory(p, trajectory)
		net.Start(ROUTE)
		net.WriteBool(trajectory ~= nil)
		if trajectory then
			net.WriteFloat(trajectory.started)
			net.WriteFloat(trajectory.duration)
			net.WriteFloat(trajectory.from.x)
			net.WriteFloat(trajectory.from.y)
			net.WriteFloat(trajectory.from.z)
			net.WriteFloat(trajectory.to.x)
			net.WriteFloat(trajectory.to.y)
			net.WriteFloat(trajectory.to.z)
		end
		net.Send(p)
	end
else
	net.Receive(ROUTE, function()
		ownTrajectory = nil
		if not net.ReadBool() then return end

		ownTrajectory = {
			started = net.ReadFloat(), duration = net.ReadFloat(),
			from = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat()),
			to = Vector(net.ReadFloat(), net.ReadFloat(), net.ReadFloat()),
		}
	end)
end

function M.TravelPosition(p, now)
	local state = SERVER and M.Travels and M.Travels[p]
	local trajectory = state and state.trajectory or ownTrajectory
	if not trajectory or trajectory.duration <= 0 then return end
	if CLIENT and (p ~= LocalPlayer() or now > trajectory.started + trajectory.duration + 0.5) then return end

	local frac = math.Clamp((now - trajectory.started) / trajectory.duration, 0, 1)

	return LerpVector(frac, trajectory.from, trajectory.to), frac
end

local function moveTraveller(p, mv)
	if not p:GetNWBool("PP_RopeTravel", false) or p:GetMoveType() ~= MOVETYPE_FLY then return end
	local position = M.TravelPosition(p, CurTime())
	if position then mv:SetOrigin(position) end
	mv:SetVelocity(vector_origin)

	return true
end
local function holdTraveller(p,cmd)
    if not p:GetNWBool("PP_RopeTravel", false) or p:GetMoveType() ~= MOVETYPE_FLY then return end
    cmd:ClearMovement() cmd:ClearButtons()
end
local ropeSequences=setmetatable({},{__mode="k"})
local ropeSequenceNames={"ladder_climb","ladderup","ladder"}
local function travelActivity(p)
    if not p:GetNWBool("PP_RopeTravel",false) then ropeSequences[p]=nil return end
    local model=p:GetModel()
    local cached=ropeSequences[p]
    if cached and cached.model==model then return ACT_HL2MP_SWIM_PASSIVE,cached.sequence end
    for _,name in ipairs(ropeSequenceNames) do
        local seq=p:LookupSequence(name)
        if seq and seq>=0 then
            ropeSequences[p]={model=model,sequence=seq}
            return ACT_HL2MP_SWIM_PASSIVE,seq
        end
    end
    -- Do not cache a failed lookup; a newly loaded model may become ready.
    ropeSequences[p]=nil
    return ACT_HL2MP_SWIM_PASSIVE,-1
end
local function updateTravelAnimation(p)
    if p:GetNWBool("PP_RopeTravel",false) then p:SetPlaybackRate(.8) return true end
end

local travelHooksActive
local function setTravelHooks(active)
    if travelHooksActive==active then return end
    travelHooksActive=active
    if active then
        hook.Add("Move","PP.Rope.Travel",moveTraveller)
        hook.Add("StartCommand","PP.Rope.Controls",holdTraveller)
        hook.Add("CalcMainActivity","PP.Rope.Animation",travelActivity)
        hook.Add("UpdateAnimation","PP.Rope.Animation",updateTravelAnimation)
    else
        hook.Remove("Move","PP.Rope.Travel")
        hook.Remove("StartCommand","PP.Rope.Controls")
        hook.Remove("CalcMainActivity","PP.Rope.Animation")
        hook.Remove("UpdateAnimation","PP.Rope.Animation")
        table.Empty(ropeSequences)
    end
end
if SERVER then
    M.SetTravelHooks=setTravelHooks
    setTravelHooks(M.Travels~=nil and next(M.Travels)~=nil)
else
    setTravelHooks(true)
end

