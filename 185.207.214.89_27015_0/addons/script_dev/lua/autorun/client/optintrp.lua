-- oink.industries
-- lua source: addons/script_dev/lua/autorun/client/optintrp.lua
hook.Add("InitPostEntity", "RateState", function()
	local localplayer = LocalPlayer()

	localplayer:ConCommand("rate 2097152")

	hook.Remove("InitPostEntity", "RateState")
end)

local math_floor = math.floor
local math_sin = math.sin
local math_ceil = math.ceil
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local surface_SetTextColor = surface.SetTextColor
local surface_SetTextPos = surface.SetTextPos
local surface_DrawText = surface.DrawText

local FONT = "ui.32"
local rain2 = Color(0, 0, 0)
local rain10 = Color(0, 0, 0)
local afk_red = Color(255, 0, 0)

local function Rainbow(color, frequency, curtime)
	color.r = math_floor(math_sin(curtime * frequency + 0) * 127 + 128)
	color.g = math_floor(math_sin(curtime * frequency + 2) * 127 + 128)
	color.b = math_floor(math_sin(curtime * frequency + 4) * 127 + 128)
end

local function Outlined(text, y, color)
	surface_SetFont(FONT)
	local w, h = surface_GetTextSize(text)

	surface_SetTextColor(0, 0, 0, 255)
	for ox = -1, 1 do
		for oy = -1, 1 do
			surface_SetTextPos(math_ceil(50 + ox - w / 2), math_ceil(y + oy - h / 2))
			surface_DrawText(text)
		end
	end

	surface_SetTextColor(color.r, color.g, color.b, color.a)
	surface_SetTextPos(math_ceil(50 - w / 2), math_ceil(y - h / 2))
	surface_DrawText(text)
end

local function text_donate()
	Outlined("Действует X10 пополнение в донат", 1, rain2)
	Outlined("Нажми F6 для покупки!", 40, rain10)
end

local function text_afk()
	Outlined("Действует X10 пополнение в донат", 1, rain2)
	Outlined("Нажми F6 для покупки!", 40, rain10)
	Outlined("AFK ЗОНА", 80, afk_red)
end

surface.CreateFont('ul.100', { font = 'Roboto', size = 75, weight = 550, extended = true, })
surface.CreateFont('ul.80', { font = 'Roboto', size = 55, weight = 550, extended = true })


local texts = {
	{
		rp_bangclaw_bonus = {
			Pos = Vector(-1292.479126, -1199.981567, 128.031250),
			Ang = Angle(0, 90, 90)
		},
		rp_downtown_tits_v2 = {
			Pos = Vector(-1474, -1547, -131),
			Ang = Angle(0, -90, 90)
		},
		func = text_donate
	},
	{
		rp_bangclaw_bonus = {
			Pos = Vector(-1308.300903, -1170.647705, 128.031250),
			Ang = Angle(0, -90, 90)
		},
		rp_downtown_tits_v2 = {
			Pos = Vector(-1474, -1598.25, -131),
			Ang = Angle(0, 90, 90)
		},
		func = text_donate
	},
	{
		rp_bangclaw_bonus = {
			Pos = Vector(377.761292, -2700.936035, 139.407852),
			Ang = Angle(0, -90, 90)
		},
		func = text_afk
	},
	{
		rp_bangclaw_bonus = {
			Pos = Vector(377.761292, -2740.936035, 139.407852),
			Ang = Angle(0, 90, 90)
		},
		func = text_afk
	}
}

local NAMETAG_MAP = game.GetMap()
local NAMETAG_DIST = 1500 * 1500

local here = {}
for _, v in ipairs(texts) do
	local data = v[NAMETAG_MAP]
	if data then
		here[#here + 1] = { data.Pos, data.Ang, v.func }
	end
end

hook.Add("PostDrawTranslucentRenderables", "NameTags", function(depth, _, skybox3d)
	if depth or skybox3d then return end
	if #here == 0 then return end

	local client = LocalPlayer()
	if not IsValid(client) then return end
	local lPos = client:GetPos()

	local eye = EyePos()
	local fwd = EyeAngles():Forward()
	local ex, ey, ez = eye.x, eye.y, eye.z
	local fx, fy, fz = fwd.x, fwd.y, fwd.z

	local colored = false
	for i = 1, #here do
		local sign = here[i]
		local pos = sign[1]
		if pos:DistToSqr(lPos) <= NAMETAG_DIST and (pos.x - ex) * fx + (pos.y - ey) * fy + (pos.z - ez) * fz >= -64 then
			if not colored then
				local curtime = CurTime()
				Rainbow(rain2, 2, curtime)
				Rainbow(rain10, 10, curtime)
				colored = true
			end

			cam.Start3D2D(pos, sign[2], 0.5)
			sign[3]()
			cam.End3D2D()
		end
	end
end)

net.Receive("PlayerDisplayChat", function()
	local args = net.ReadTable()
	chat.AddText(unpack(args))
end)

hook.Add("Think", "Donate", function()
	if input.IsKeyDown(KEY_F6) then
		IGS.UI()
	end
end)

timer.Create("lerp_timer1", 1, 0, function()
	local ratio = 3
	local lerp = 120
	local online = #player.GetAll()
	if online > 75 then
		lerp = math.Clamp(online * ratio, 60, 250)
	end
	RunConsoleCommand("cl_interp", lerp / 1000)
end)

