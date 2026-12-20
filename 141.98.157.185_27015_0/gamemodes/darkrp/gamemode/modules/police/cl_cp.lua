-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/police/cl_cp.lua
local sounds = {
	"npc/metropolice/vo npc/metropolice/vo/11-99officerneedsassistance.wav",
	"npc/metropolice/takedown.wav",
	"npc/metropolice/vo/backup.wav",
	"npc/metropolice/vo/backmeupImout.wav"
}

local bounty
net.Receive("CP.Bounty", function()
	if net.ReadBit() == 0 then
		bounty = nil
	else
		bounty = net.ReadPlayer()
	end
end)

function CP.GetBounty()
	return bounty
end

net.Receive("CP.BountyHunter", function()
	if net.ReadBit() == 0 then
		bounty_hunter = nil
		hook.Run("CP.NewBountyHunter", LocalPlayer(), false)
	else
		bounty_hunter = net.ReadPlayer()
		hook.Run("CP.NewBountyHunter", LocalPlayer(), bounty_hunter)
	end
end)

function CP.GetBountyHunter()
	return bounty_hunter
end

local cvar = CreateClientConVar("cg_officer_down", 1)
local deaths = {}
local delete = Material("icon16/exclamation.png")
local info = Material("icon16/information.png")
local black = Color(10, 10, 10, 200)
local closest = 5000
local function AddHook()
	hook.Add("HUDPaint", "PoliceDeath.Point", function()
		if !LocalPlayer():Alive() then return end
		if IsValid(bounty) then
			Cloud.DrawDistanceToEnt(bounty, 2)
		end
		if !cvar:GetBool() then return end
		local holding_dna_kit = IsValid(LocalPlayer():GetActiveWeapon()) && LocalPlayer():GetActiveWeapon():GetClass() == "dna_kit"
		if CP.DNAFocus && !holding_dna_kit then
			CP.DNAFocus = nil
		end
		for ply, posi in pairs(deaths) do
			local point = posi:ToScreen()
			local msg = "Officer Down!"
			if ply == CP.DNAFocus then
				surface.SetDrawColor(255,255,255)
				surface.SetMaterial(info)
				msg = "Investigate"
			else
				surface.SetDrawColor(255,255,255)
				surface.SetMaterial(delete)
			end
			surface.DrawTexturedRect(point.x - 10, point.y - 20, 20, 20)
			draw.SimpleTextOutlined(msg, "dank_ui.small",point.x, point.y - 40, color_white, TEXT_ALIGN_CENTER, nil, 1, black)

			if holding_dna_kit then
				local dist = LocalPlayer():GetPos():DistToSqr(posi)
				if dist < 4000 && dist < closest then
					CP.DNAFocus = ply
					closest = dist
				end
			end
		end
	end)
end

hook.Add("OnPlayerChangedTeam", "PoliceDeath.AddHook", function(ply, before, after)
	if GAMEMODE.CivilProtection[after] then
		AddHook()
	elseif GAMEMODE.CivilProtection[before] then
		hook.Remove("HUDPaint", "PoliceDeath.Point")
		CP.DNAFocus = nil
		closest = 5000
	end
end)

net.Receive("PoliceDeath", function( len, pl )
	local ply = net.ReadPlayer()
	local pos = net.ReadVector()

	if ply == LocalPlayer() then
		return
	end
	
	if IsValid(ply) then 
		if cvar:GetBool() then
			surface.PlaySound(sounds[math.random(#sounds)])
		end
		local index = ply:EntIndex()
		deaths[ply] = pos

		timer.Create("PoliceDeath_Point_Remove"..index, 45, 1, function()
			deaths[ply] = nil
		end)
	end
end)
