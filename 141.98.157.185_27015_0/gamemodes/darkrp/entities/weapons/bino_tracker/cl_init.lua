-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/bino_tracker/cl_init.lua
include('shared.lua')

local ply

hook.Add("HUDPaint", "Tracker.Draw", function()
	if IsValid(ply) && ply:Team() != TEAM_ADMIN && ply:Team() != TEAM_MOD then
		if !LocalPlayer():Alive() || !ply:Alive() || ply:IsCloaked() || Camo.IsEnabled(ply) then
			ply = nil
			return
		end
		Cloud.DrawESP(ply, true, false, true)
	end
end)

local EyePos = ENTITY.EyePos
local util_TraceLine = util.TraceLine

local trace = {
	mask 	= -1,
	filter 	= {},
}

local function InTrace(ply)
	trace.start 	= EyePos(LocalPlayer())
	trace.endpos 	= EyePos(ply)
	trace.filter[1] = LocalPlayer()
	trace.filter[2] = ply

	return !util_TraceLine(trace).Hit
end

net.Receive("BinoTracker.New", function()
	if net.ReadBit() == 0 then
		ply = nil
	else
		ply = net.ReadPlayer()
	end
end)

local player_GetAll = player.GetAll

function SWEP:DrawHUD()
	if self.Owner:KeyDown(IN_ATTACK2) then
		for _, ply in pairs(player_GetAll()) do
			if ply:IsCloaked() then continue end
			if LocalPlayer():IsLineOfSightClear(ply:EyePos()) && InTrace(ply) then
				DarkRP.DrawPlayerInfo(ply, ply:EyePos(), ply:GetPos():DistToSqr(LocalPlayer():GetPos()), true)
			end
		end
	end

	if self.Owner:KeyDown(IN_RELOAD) then
		ply = nil
	end
end

function SWEP:Reload()
end

local convar = CreateClientConVar("cg_bino_tracker_sens", 0.45, true)
function SWEP:AdjustMouseSensitivity()
	if self.Owner:KeyDown(IN_ATTACK2) then
        return convar:GetFloat() || 0.45
    else 
    	return 1
    end
end
