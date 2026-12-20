-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/day_nd_night/cl_sky.lua
local SIZE = 200

local FACES = {
	{"rt", Vector(1, 1, 1), Vector(1, -1, 1), Vector(1, -1, -1), Vector(1, 1, -1)},
	{"lf", Vector(-1, -1, 1), Vector(-1, 1, 1), Vector(-1, 1, -1), Vector(-1, -1, -1)},
	{"bk", Vector(-1, 1, 1), Vector(1, 1, 1), Vector(1, 1, -1), Vector(-1, 1, -1)},
	{"ft", Vector(1, -1, 1), Vector(-1, -1, 1), Vector(-1, -1, -1), Vector(1, -1, -1)},
	{"up", Vector(-1, 1, 1), Vector(-1, -1, 1), Vector(1, -1, 1), Vector(1, 1, 1)},
	{"dn", Vector(1, 1, -1), Vector(1, -1, -1), Vector(-1, -1, -1), Vector(-1, 1, -1)},
}

local function LoadSkybox(name)
	if Material(name .. "up"):IsError() then return end

	local skybox = {}
	for i, face in ipairs(FACES) do
		skybox[i] = {Material(name .. face[1]), face[2] * SIZE, face[3] * SIZE, face[4] * SIZE, face[5] * SIZE}
	end
	return skybox
end

local XMAS_DAY = Cloud.Season == "christmas" && LoadSkybox("skybox/cg_xmas_day")
local XMAS_NIGHT = Cloud.Season == "christmas" && LoadSkybox("skybox/cg_xmas_night")
local DAY_SKY = LoadSkybox("skybox/realsky1")
local NIGHT_SKY = LoadSkybox("skybox/sky_night")

hook.Add("PostDraw2DSkyBox", "DayNight.Skybox", function()
	local skybox = XMAS_DAY || DAY_SKY
	if GetGlobal2Bool("DayNight.Night") then
		skybox = XMAS_NIGHT || NIGHT_SKY
	end
	if !skybox then return end

	render.OverrideDepthEnable(true, false)
	cam.Start3D(vector_origin, EyeAngles())
	for _, face in ipairs(skybox) do
		render.SetMaterial(face[1])
		render.DrawQuad(face[2], face[3], face[4], face[5])
	end
	hook.Run("DayNight.PostDrawSky")
	cam.End3D()
	render.OverrideDepthEnable(false, false)
end)

