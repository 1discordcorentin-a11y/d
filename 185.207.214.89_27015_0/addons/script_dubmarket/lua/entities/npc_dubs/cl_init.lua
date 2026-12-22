-- oink.industries
-- lua source: addons/script_dubmarket/lua/entities/npc_dubs/cl_init.lua
include 'shared.lua'

surface.CreateFont('dubmarket.title', {font = 'Actay Light', extended = true, size = 130, weight = 700, antialias = true})
surface.CreateFont('dubmarket.text', {font = 'Actay Light', extended = true, size = 74, weight = 500, antialias = true})

local col_white = Color(255, 255, 255, 255)
local col_grey = Color(255, 255, 255, 160)

local complex_off = Vector(0, 0, 9)
local simple_off = Vector(0, 0, 75)
local ang = Angle(0, 90, 90)

function ENT:Draw()
	self:DrawModel()

	local inView, dist = self:InDistance(150000)
	if not inView then return end

	local pos
	local bone = self:LookupBone 'ValveBiped.Bip01_Head1'

	if bone then
		pos = self:GetBonePosition(bone) + complex_off
	else
		pos = self:GetPos() + simple_off
	end

	ang.y = LocalPlayer():EyeAngles().y - 90

	local alpha = math.Clamp(255 - dist / 590, 0, 255)

	col_white.a = alpha
	col_grey.a = alpha * 0.62

	local y = -250 + math.sin(CurTime() * math.pi) * 20

	cam.Start3D2D(pos, ang, 0.03)
		draw.SimpleText('Магазин дубликатов', 'dubmarket.title', 0, y + 66, col_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText('Нажми E, чтобы открыть', 'dubmarket.text', 0, y + 142, col_grey, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

