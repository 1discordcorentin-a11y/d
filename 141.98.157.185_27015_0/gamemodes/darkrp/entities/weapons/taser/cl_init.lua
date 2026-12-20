-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/taser/cl_init.lua
include('shared.lua')

function SWEP:Initialize()
	self:SetNextPrimaryFire(CurTime() + 1) 
	self:SetHoldType("pistol")
end

local function StopEffects()
	timer.Remove("Taser.ScreenEffect")
	hook.Remove("RenderScreenspaceEffects", "Taser")
end

local players = {}
local function SpazPlayers()
	local count = 0
	for ply, v in pairs(players) do
		count = count + 1
		if not IsValid(ply) then
			players[ply] = nil
			return
		end

		if v.endTime < CurTime() then
			players[ply] = nil
			if ply == LocalPlayer() then
				StopEffects()
			end
			return
		end
	end
	if count < 1 then
		hook.Remove("Think", "Taser.Spaz")
	end
end

local light_white = Color(220, 220, 220, 10)
local function ScreenEffect(ply)
	timer.Create("Taser.ScreenEffect", 1, 10, function()
    	ply:ScreenFade(SCREENFADE.IN, light_white, 1, 0)
	end)
	hook.Add("RenderScreenspaceEffects", "Taser", function()
		DrawBokehDOF(2, 1, 6)
	end)
end

net.Receive("Taser.Spaz", function()
	local ply = net.ReadPlayer()
	if table.Count(players) < 1 then
		hook.Add("Think", "Taser.Spaz", SpazPlayers)
	end
	players[ply] = {
		endTime = CurTime() + 10
	}
end)

net.Receive("Taser.StopSpaz", function()
	local ply = net.ReadPlayer()
	if ply == LocalPlayer() then
		StopEffects()
	end
	if players[ply] then
		players[ply] = nil
	end
end)

function SWEP:SecondaryAttack()

end
