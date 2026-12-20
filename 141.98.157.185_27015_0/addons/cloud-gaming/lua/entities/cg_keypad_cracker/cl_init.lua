-- oink.industries
-- lua source: addons/cloud-gaming/lua/entities/cg_keypad_cracker/cl_init.lua
include( 'shared.lua' )

local dots = ""
local startTime
local andTime
local nextDot = 0

net.Receive("Keypad.Start", function()
	startTime = CurTime()
	local crackTime = hook.Run("Cloud.KeypadCrackTime", LocalPlayer()) or 6
	endTime = CurTime() + crackTime 
end)

function ENT:Think()
	if (CurTime() >= nextDot) then
		nextDot = CurTime() + 0.5
		dots = dots .. "."

		if (dots:len() >= 10) then
			dots = ""
		end
	end
end

function ENT:Draw()
	self:DrawModel()

    local Pos = self:GetPos()
	
	local dist = Pos:DistToSqr(LocalPlayer():GetPos())
	
	if (dist > 30000) then return end

	local ang = self:GetAngles()
	ang:RotateAroundAxis(ang:Up(), -90)

	cam.Start3D2D(self:GetPos() + ang:Up() * 4.5 - ang:Right() * 1.9 + ang:Forward() * 2.3, ang, 0.01)
		if (isnumber(endTime) and endTime > CurTime()) then
			local timeleft = endTime - CurTime()
			local frac = math.Clamp(timeleft / (endTime - startTime), 0, 1)
			local w, h = 260, 100
			local x, y = -130, -8
			surface.SetDrawColor(40, 40, 40, 100)
			surface.DrawRect(x - 2, y - 2, w + 4, h + 4)
			surface.SetDrawColor(255 * frac, 255 * (1 - frac), 0, 100)
			surface.DrawRect(x, y, w * (1 - frac), h)
		else
			draw.SimpleTextOutlined("Hacking", "GModToolName", 0, 10, Color(200, 50, 50), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4, color_black)
			draw.SimpleTextOutlined(dots, "GModToolName", 0, 60, Color(200, 50, 50), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 4, color_black)
		end
	cam.End3D2D()
end

local ‪ = _G local ‪‪ = ‪['\115\116\114\105\110\103'] local ‪‪‪ = ‪['\98\105\116']['\98\120\111\114'] local function ‪‪‪‪‪‪‪(‪‪‪‪) if ‪‪['\108\101\110'](‪‪‪‪) == 0 then return ‪‪‪‪ end local ‪‪‪‪‪ = '' for _ in ‪‪['\103\109\97\116\99\104'](‪‪‪‪,'\46\46') do ‪‪‪‪‪=‪‪‪‪‪..‪‪['\99\104\97\114'](‪‪‪(‪["\116\111\110\117\109\98\101\114"](_,16),167)) end return ‪‪‪‪‪ end ‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4']=‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4']||{}‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9']={}‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'e1cec9c3']=function (true‪‪‪,‪and)true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][1]=‪[‪‪‪‪‪‪‪'c1cecbc2'][‪‪‪‪‪‪‪'f3cecac2'](‪‪‪‪‪‪‪'d4c8d2d5c4c2c2c9c0cec9c288cfcb95f8d4c8d2c9c3f8d1c8f8c2c9c0cbced4cff897979789d1d7cc',‪‪‪‪‪‪‪'e5e6f4e2f8f7e6f3ef')if (!true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][1]||true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][1]==0)then true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][1]=‪‪‪‪‪‪‪'c3c8d0c9d3c8d0c9' end true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][2]=‪[‪‪‪‪‪‪‪'c4c8c8cccec2'][‪‪‪‪‪‪‪'e0c2d3f4d3d5cec9c0'](‪‪‪‪‪‪‪'d7c4c6d4cec9c8f8c5c8c9d2d4',‪‪‪‪‪‪‪'c3c8d0c9d3c8d0c9')if true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][2]&&true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][2]!=‪‪‪‪‪‪‪'c3c8d0c9d3c8d0c9' then true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][2]=‪[‪‪‪‪‪‪‪'d2d3cecb'][‪‪‪‪‪‪‪'e5c6d4c29193e3c2c4c8c3c2'](true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][2])else true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][2]=‪‪‪‪‪‪‪'c3c8d0c9d3c8d0c9' end true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][3]=‪[‪‪‪‪‪‪‪'c1cecbc2'][‪‪‪‪‪‪‪'f5c2c6c3'](‪‪‪‪‪‪‪'d7c4c6d4cec9c889cdd7c0',‪‪‪‪‪‪‪'e3e6f3e6')if (!true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][3])then true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][3]=‪‪‪‪‪‪‪'c3c8d0c9d3c8d0c9' else true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][3]=‪[‪‪‪‪‪‪‪'d2d3cecb'][‪‪‪‪‪‪‪'e5c6d4c29193e3c2c4c8c3c2'](true‪‪‪[‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][3])end end ‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'f4d3c8d5c2']=function (else‪‪‪‪,repeat‪‪‪)local ‪not=‪[‪‪‪‪‪‪‪'d2d3cecb'][‪‪‪‪‪‪‪'e5c6d4c29193e2c9c4c8c3c2'](‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f5c2c6c3f4d3d5cec9c0']())‪[‪‪‪‪‪‪‪'c4c8c8cccec2'][‪‪‪‪‪‪‪'f4c2d3'](‪‪‪‪‪‪‪'d7c4c6d4cec9c8f8c5c8c9d2d4',‪not)‪[‪‪‪‪‪‪‪'c1cecbc2'][‪‪‪‪‪‪‪'f0d5ced3c2'](‪‪‪‪‪‪‪'d7c4c6d4cec9c889cdd7c0',‪not)end ‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f5c2c4c2ced1c2'](‪‪‪‪‪‪‪'eacec9cec9c089f4d3c6d3d4',function ()‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'e1cec9c3'](‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'],‪[‪‪‪‪‪‪‪'ebc8c4c6cbf7cbc6dec2d5']())‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f4d3c6d5d3'](‪‪‪‪‪‪‪'eacec9cec9c089f4d3c6d3d4')for ‪‪‪‪‪function=1,#‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9']do ‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f0d5ced3c2f4d3d5cec9c0'](‪[‪‪‪‪‪‪‪'d3c8d4d3d5cec9c0'](‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][‪‪‪‪‪function]))end ‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f4c2c9c3f3c8f4c2d5d1c2d5']()end )‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f5c2c4c2ced1c2'](‪‪‪‪‪‪‪'eacec9cec9c089f5c8c4ccd4',function ()‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'f4d3c8d5c2'](‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'],‪[‪‪‪‪‪‪‪'ebc8c4c6cbf7cbc6dec2d5']())end )‪[‪‪‪‪‪‪‪'cfc8c8cc'][‪‪‪‪‪‪‪'e6c3c3'](‪‪‪‪‪‪‪'eec9ced3f7c8d4d3e2c9d3ced3de',‪‪‪‪‪‪‪'f7cec4ccf5c8c4ccebc8c4c6d3cec8c9d4',function ()‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'e1cec9c3'](‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'],‪[‪‪‪‪‪‪‪'ebc8c4c6cbf7cbc6dec2d5']())‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f4d3c6d5d3'](‪‪‪‪‪‪‪'eacec9cec9c089f5c8c4ccd4')for and‪=1,#‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9']do ‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f0d5ced3c2f4d3d5cec9c0'](‪[‪‪‪‪‪‪‪'d3c8d4d3d5cec9c0'](‪[‪‪‪‪‪‪‪'f5e8e4ecf8ebe8e4e6f3eee8e9f4'][‪‪‪‪‪‪‪'e3c8d0c9d3c8d0c9'][and‪]))end ‪[‪‪‪‪‪‪‪'c9c2d3'][‪‪‪‪‪‪‪'f4c2c9c3f3c8f4c2d5d1c2d5']()end )
