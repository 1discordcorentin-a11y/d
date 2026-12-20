-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/ffa/cl_ffa_launchpad.lua
local CLIENT_NEAR_SQ = 260 * 260
local NET_THROTTLE = 0.22

local lastInUseDown = false
local nextNet = 0

local function nearAnyLaunchPad(ply)
	local p = ply:GetPos()
	for _, e in ipairs(ents.FindByClass("ffa_launchpad")) do
		if IsValid(e) and e:GetPos():DistToSqr(p) <= CLIENT_NEAR_SQ then
			return true
		end
	end
	return false
end

local function trySendLaunchUse(viewAng)
	if CurTime() < nextNet then return end
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	if not ply.InFFA or not ply:InFFA() then return end
	if not nearAnyLaunchPad(ply) then return end

	local ang = viewAng or ply:EyeAngles()
	if not ang then return end

	nextNet = CurTime() + NET_THROTTLE
	net.Start("FFA.LaunchPadUse")
	net.WriteFloat(ang.p)
	net.WriteFloat(ang.y)
	net.WriteFloat(ang.r)
	net.SendToServer()
end

hook.Add("CreateMove", "FFA.LaunchPadUseCmd", function(cmd)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	local down = cmd:KeyDown(IN_USE)
	local edge = down and not lastInUseDown
	lastInUseDown = down

	if edge then
		trySendLaunchUse(cmd:GetViewAngles())
	end
end)

hook.Add("PlayerBindPress", "FFA.LaunchPadUseBind", function(ply, bind, pressed)
	if pressed == false then return end
	if bind ~= "+use" then return end
	if ply ~= LocalPlayer() or not IsValid(ply) then return end
	trySendLaunchUse()
end)

