-- oink.industries
-- lua source: lua/entities/q3_pickup_powerup_base/cl_init.lua
include('shared.lua')

function ENT:DoSpin()
	self.Spin = (CurTime() - self.SpinTime)*180 %360
	self:SetAngles(Angle(0, self.Spin, 0))
	self:ManipulateBoneAngles(1, Angle(-self.Spin*3, 0, 0))
end

net.Receive("Q3PowerupsClient", function()
	local ply, t = net.ReadEntity(), net.ReadTable()
	if IsValid(ply) then
		ply.Q3Powerups = t
	end
end)
net.Receive("Q3PowerupsGlobalSound", function()
	surface.PlaySound(net.ReadString())
end)

local icons = {
	[1] = {surface.GetTextureID("q3hud/quad"), 1},
	[2] = {surface.GetTextureID("q3hud/envirosuit"), 1},
	[3] = {surface.GetTextureID("q3hud/haste"), 1},
	[5] = {surface.GetTextureID("q3hud/regen"), 1}
}

local hud_style = GetConVar("q3_hud_style")
local iconBounceTime = 0

hook.Add("HUDPaint", "Q3Powerups_HUD", function()
	local ply = LocalPlayer()
	local t = ply.Q3Powerups
    if !t then return end
	
	local font = "Q3HUD"
	local iconsize = ScrH()/12
	local x, y = ScrW() - iconsize, ScrH() / 1.35
	local col = Color(220, 50, 50, 255)
	
	if hud_style then
		if hud_style:GetInt() == 0 then return
		elseif hud_style:GetInt() == 2 then
			iconsize = ScrH()/18
			font = "Q3HUD_2"
			x, y = ScrW() - iconsize * 1.3, ScrH() / 1.33
		end
	end

	for id, ptime in pairs(t) do
		if ptime > CurTime() then
			local countdown = math.floor(ptime - CurTime())
			
			local textY = y - iconsize / 3
			draw.SimpleText(countdown, font, x+1, textY+1, color_black, TEXT_ALIGN_RIGHT)
			draw.SimpleText(countdown, font, x, textY, col, TEXT_ALIGN_RIGHT)
			
			if icons[id] then
				if id == 5 then
					local RegenTime = ply:GetNW2Int("Q3RegenTime")
					if iconBounceTime != RegenTime then
						iconBounceTime = RegenTime
						icons[id][2] = 1.75
					else
						icons[id][2] = Lerp(FrameTime() * 7, icons[id][2], 1)
					end
				end
				local scaleOffset = (icons[id][2] - 1) * iconsize
				surface.SetTexture(icons[id][1])
				surface.SetDrawColor(255, 255, 255, 255)
				surface.DrawTexturedRect(x - scaleOffset, y - scaleOffset / 2, iconsize * icons[id][2], iconsize * icons[id][2])
			end			
			
			y = y - iconsize
		end
	end	
end)

local pLights = {
	[1] = {0, 60, 255}
}

local function MakeLight(ply, col)
	if !cvars.Bool("q3_dynlight") then return end
	local dlight = DynamicLight(ply:EntIndex())
	if dlight then
		dlight.Pos = ply:WorldSpaceCenter()
		dlight.R = col[1]
		dlight.G = col[2]
		dlight.B = col[3]
		dlight.Brightness = 5
		dlight.Decay = 512
		dlight.Size = 160
		dlight.DieTime = CurTime() + 1
	end
end

local pMatPlayer = {
	[1] = Material("models/effects/quake3/player_quad"),
	[2] = Material("models/effects/quake3/player_enviro"),
	[5] = Material("models/effects/quake3/player_regen")
}

local function ShouldDrawRegenEffect(ply)
	local RegenTime = ply:GetNW2Int("Q3RegenTime")
	if !ply.Q3RegenTime or ply.Q3RegenTime != RegenTime then
		ply.Q3RegenTime = RegenTime
		ply.Q3RegenDrawTime = CurTime() + .25
	end
	return ply.Q3RegenDrawTime > CurTime()
end

hook.Add("PostRender", "Q3Powerups_LocalPlayerLight", function()
	local ply = LocalPlayer()
	local t = ply.Q3Powerups
    if !t or ply:ShouldDrawLocalPlayer() then return end	
	for pid, ptime in pairs(t) do
		if ptime > CurTime() and pLights[pid] then
			MakeLight(ply, pLights[pid])
		end
	end
end)

local drawModelEffects = false
hook.Add("PostPlayerDraw", "Q3Powerups_Player", function(ply)
	local t = ply.Q3Powerups
    if !t or drawModelEffects then return end
	drawModelEffects = true
	local boneCount = ply:GetBoneCount()
	for pid, ptime in pairs(t) do
		if ptime > CurTime() then
			if pMatPlayer[pid] then
				if pid == 5 and !ShouldDrawRegenEffect(ply) then
					continue
				end
				for i = 0, boneCount - 1 do
					local m = ply:GetBoneMatrix(i)
					if m then
						m:Scale(Vector(1.3,1.3,1.3))
						ply:SetBoneMatrix(i, m)
					end
				end
				render.MaterialOverride(pMatPlayer[pid])
				ply:DrawModel()
				render.MaterialOverride(nil)
				ply:SetupBones()
			end
			if pLights[pid] then
				MakeLight(ply, pLights[pid])
			end
		end
	end
	drawModelEffects = false
end)

local drawModelEffects = false
hook.Add("PostDrawViewModel", "Q3Powerups_Viewmodel", function(vm, ply, wep)
	local t = ply.Q3Powerups
    if !t or drawModelEffects then return end	
	drawModelEffects = true
	local boneCount = vm:GetBoneCount()
	for pid, ptime in pairs(t) do
		if ptime > CurTime() and pMatPlayer[pid] then
			if pid == 5 then
				continue
			end
			for i = 0, boneCount - 1 do
				local m = vm:GetBoneMatrix(i)
				if m then
					m:Scale(Vector(1.1,1.1,1.1))
					vm:SetBoneMatrix(i, m)
				end
			end
			render.OverrideColorWriteEnable( true, false )
			render.ClearDepth()
			vm:DrawModel()
			render.OverrideColorWriteEnable( false, false )
			render.MaterialOverride(pMatPlayer[pid])
			vm:DrawModel()
			render.MaterialOverride(nil)
			vm:SetupBones()
		end
	end
	drawModelEffects = false
end)

local drawModelEffects = false
hook.Add("PostDrawPlayerHands", "Q3Powerups_Hands", function(hands, vm, ply, wep)
	local t = ply.Q3Powerups
    if !t or drawModelEffects then return end	
	drawModelEffects = true
	local boneCount = hands:GetBoneCount()
	for pid, ptime in pairs(t) do
		if ptime > CurTime() and pMatPlayer[pid] then
			if pid == 5 then
				if !ShouldDrawRegenEffect(ply) then
					continue
				else
					for i = 0, boneCount - 1 do
						local m = hands:GetBoneMatrix(i)
						if m then
							m:Scale(Vector(1.2,1.2,1.2))
							hands:SetBoneMatrix(i, m)
						end
					end
				end
			end
			render.MaterialOverride(pMatPlayer[pid])
			hands:DrawModel()
			render.MaterialOverride(nil)
			hands:SetupBones()
		end
	end
	drawModelEffects = false
end)
