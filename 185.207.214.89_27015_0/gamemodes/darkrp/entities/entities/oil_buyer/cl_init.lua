-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/oil_buyer/cl_init.lua
include("shared.lua")

local mat = WebMaterial("sup/entities/npcs/mef.png")
local color_white = ui.col.White:Copy()
local color_black = ui.col.Black:Copy()
local complex_off = Vector(0, 0, 9)
local simple_off = Vector(0, 0, 76)
local ang = Angle(0, 90, 90)

function ENT:Draw()
	self:DrawModel()

	local inView, dist = self:InDistance(150000)
	if (not inView) then return end

	local pos
	local bone = self:LookupBone('ValveBiped.Bip01_Head1')
	if bone then
		pos = self:GetBonePosition(bone) + complex_off
	else
		pos = self:GetPos() + simple_off
	end
	ang.y = (LocalPlayer():EyeAngles().y - 90)
	local alpha = 255 - (dist/590)
	color_white.a = alpha
	color_black.a = alpha
	local x = math.sin(CurTime() * math.pi) * 30
	cam.Start3D2D(pos, ang, 0.03)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.SetMaterial(mat)
		surface.DrawTexturedRect(-64, -246 + x, 128, 128)
		draw.SimpleTextOutlined('Скупка топлива', '3d2d', 0, x, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, color_black)
	cam.End3D2D()
end


net.Receive("oilbuyer", function() 
	local w, h, ply = ScrW(), ScrH(), LocalPlayer()

	if IsValid(MainP) then return end

	MainP = vgui.Create("ui_frame")
	MainP:SetSize(300, 150)
	MainP:MakePopup()
	MainP:Center()
	MainP:SetTitle("Скупка (У вас "..(ply:GetNetVar("PlayerFuel") or 0).." топливо)")

	local but1 = vgui.Create("ui_button", MainP)
	but1:Dock(TOP)
	but1:SetText("Продать топливо 5шт за 50к")
	but1:SetTall(50)
	but1:DockMargin(0, 5, 0, 0)
	but1.DoClick = function() 
		net.Start("oilbuyer")
		net.WriteBool(true)
		net.SendToServer()
	end

	local but2 = vgui.Create("ui_button", MainP)
	but2:Dock(TOP)
	but2:SetText("Попытка получить топливо удачи\n       2 топливо + 25к (35% шанс)")
	but2:SetTall(50)
	but2:DockMargin(0, 5, 0, 0)	
	but2.DoClick = function(self)
		net.Start("oilbuyer")
		net.WriteBool(false)
		net.SendToServer()
	end
end)
