-- oink.industries
-- lua source: addons/addons_misc/lua/entities/ch_christmas_tree/cl_init.lua
include("shared.lua")

local SPRITE = CreateMaterial("ch_christmas_tree_bulb", "UnlitGeneric", {
	["$basetexture"] = "sprites/light_glow01",
	["$nocull"] = "1",
	["$additive"] = "1",
	["$vertexalpha"] = "1",
	["$vertexcolor"] = "1",
})
local SPRITE_SIZE = 64
local TWINKLE_TIME = 1
local BASE_CHECK = Vector(0, 0, 10)
local BASE_CHECK_RADIUS = 50
local TOP_CHECK = Vector(0, 0, 110)
local TOP_CHECK_RADIUS = 4
local GLOW_OFFSET = Vector(0, 0, 65)
local GLOW_COLOR = Color(255, 215, 0)
local THINK_TIME = 0.2

local BULB_SPOTS = {
	Vector(4.42529296875, 10.972198486328, 100.4209747314453),
	Vector(1.208679199219, 7.2928161621094, 100.3309936523438),
	Vector(7.989624023438, 11.992919921875, 100.8339767456055),
	Vector(5.251953125, 17.400024414063, 100.6355056762695),
	Vector(-20.134338378906, 24.302856445313, 20.259651184082),
	Vector(-15.920471191406, 26.269104003906, 30.499183654785),
	Vector(-10.391784667969, 27.411376953125, 30.659912109375),
	Vector(6.109130859375, 26.604461669922, 30.018966674805),
	Vector(16.642944335938, 25.262756347656, 25.120162963867),
	Vector(23.162719726563, 21.671661376953, 25.01823425293),
	Vector(27.927551269531, 20.58203125, 25.180931091309),
	Vector(31.676513671875, 15.477600097656, 25.844680786133),
	Vector(34.794250488281, 11.310485839844, 21.374801635742),
	Vector(35.551513671875, 4.0789489746094, 17.948364257813),
	Vector(34.816650390625, 0.15493774414063, 24.426086425781),
	Vector(20.461181640625, -16.994415283203, 26.416290283203),
	Vector(14.097961425781, -20.899841308594, 27.89981842041),
	Vector(10.618774414063, -23.367858886719, 35.112075805664),
	Vector(5.2052001953125, -23.622711181641, 34.364585876465),
	Vector(-0.1947021484375, -24.987945556641, 39.555572509766),
	Vector(-5.4299926757813, -16.284454345703, 44.557258605957),
	Vector(-10.424255371094, -20.83837890625, 51.898170471191),
	Vector(-15.334167480469, -14.480529785156, 49.005386352539),
	Vector(-16.228576660156, 0.34127807617188, 63.597873687744),
	Vector(-13.497741699219, 7.8968505859375, 57.919490814209),
	Vector(-6.6436157226563, 9.2406616210938, 60.549564361572),
	Vector(-0.77587890625, 12.643920898438, 61.414127349854),
	Vector(4.37109375, 10.288513183594, 68.674514770508),
	Vector(9.6497192382813, 16.738403320313, 67.787490844727),
	Vector(18.835083007813, 7.29736328125, 71.423439025879),
	Vector(14.360717773438, 0.257568359375, 70.326057434082),
	Vector(14.384765625, -5.9978637695313, 78.91104888916),
	Vector(7.3597412109375, -11.404388427734, 82.069137573242),
	Vector(1.4829711914063, -13.515380859375, 82.424819946289),
	Vector(-2.7940673828125, -4.688232421875, 84.310440063477),
	Vector(-9.3790283203125, -2.7623596191406, 89.931640625),
	Vector(-1.1517944335938, 2.3499755859375, 87.328765869141),
	Vector(3.823974609375, 2.0662231445313, 92.531173706055),
	Vector(34.970764160156, 11.394989013672, 21.364730834961),
	Vector(-16.621948242188, -12.075531005859, 59.136539459229),
	Vector(-17.682556152344, -5.6815795898438, 54.531063079834),
	Vector(-17.987243652344, -5.8161315917969, 54.224422454834),
}

local function MakeBulbs()
	local list = {}
	for i, pos in ipairs(BULB_SPOTS) do
		list[i] = {pos = pos, color = Color(math.random(0, 255), math.random(0, 255), math.random(0, 255)), on = true, nextTurn = 0}
	end
	return list
end

local bulbs = MakeBulbs()

local function Twinkle(bulb, now)
	if bulb.nextTurn > now then return end
	bulb.nextTurn = now + TWINKLE_TIME
	bulb.on = math.random(0, 1) == 1
end

function ENT:Initialize()
	self.BaseVisHandle = util.GetPixelVisibleHandle()
	self.TopVisHandle = util.GetPixelVisibleHandle()
end

function ENT:UpdateVisible(pos)
	self.Visible = util.PixelVisible(pos + BASE_CHECK, BASE_CHECK_RADIUS, self.BaseVisHandle) > 0 || util.PixelVisible(pos + TOP_CHECK, TOP_CHECK_RADIUS, self.TopVisHandle) > 0
end

function ENT:DrawBulbs(pos, now)
	local ang = self:GetAngles()
	local forward, right, up = ang:Forward(), ang:Right(), ang:Up()
	render.SetMaterial(SPRITE)
	for _, bulb in ipairs(bulbs) do
		Twinkle(bulb, now)
		if bulb.on then
			render.DrawSprite(pos + forward * bulb.pos.x - right * bulb.pos.y + up * bulb.pos.z, SPRITE_SIZE, SPRITE_SIZE, bulb.color)
		end
	end
end

function ENT:DrawTranslucent()
	self:DrawModel()

	local pos = self:GetPos()
	self:UpdateVisible(pos)
	if !self.Visible then return end

	self:DrawBulbs(pos, CurTime())
end

function ENT:Think()
	self:SetNextClientThink(CurTime() + THINK_TIME)
	if !self.Visible then return true end

	local glow = DynamicLight(self:EntIndex())
	if glow then
		glow.Pos = self:GetPos() + GLOW_OFFSET
		glow.r = GLOW_COLOR.r
		glow.g = GLOW_COLOR.g
		glow.b = GLOW_COLOR.b
		glow.Brightness = 10
		glow.Decay = 8
		glow.Size = 25
		glow.DieTime = CurTime() + 1
	end

	return true
end

