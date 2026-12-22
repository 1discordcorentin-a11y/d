-- oink.industries
-- lua source: addons/dev_render_libs/lua/autorun/!paint_autorun_sh.lua
local function load(path)
	AddCSLuaFile(path)
	if CLIENT then
		include(path)
	end
end

if CLIENT then
	-- GLua: create a material equivalent to the provided VMT via CreateMaterial

	local matName = "screenspace_general"

	_G.PAINT_LIB_SHADER = CreateMaterial(matName, "UnlitGeneric", {
		["$pixshader"]                 = "simple_shader_ps30",
		["$vertexshader"]              = "simple_shader_vs30",

		["$basetexture"]               = "",
		["$texture1"]                  = "",
		["$texture2"]                  = "",
		["$texture3"]                  = "",

		["$x360appchooser"]            = "0",
		["$vertexcolor"]               = "1",
		["$vertextransform"]           = "1",
		-- ["<dx90"] = {
		-- 	["$no_draw"] = "1"
		-- },
		["$translucent"]               = "1", -- материал считается прозрачным движком
		["$vertexalpha"]               = "1",
		["$copyalpha"]                 = "0",
		["$alpha_blend_color_overlay"] = "0",
		["$alpha_blend"]               = "1",
		["$linearwrite"]               = "1",
		["$linearread_basetexture"]    = "0",
		["$linearread_texture1"]       = "0",
		["$linearread_texture2"]       = "0",
		["$linearread_texture3"]       = "0",

		["$c0_x"]                      = "0.0",
		["$c0_y"]                      = "0.0",
		["$c0_z"]                      = "0.0",
		["$c0_w"]                      = "0.0",

		["$c1_x"]                      = "0.0",
		["$c1_y"]                      = "0.0",
		["$c1_z"]                      = "0.0",
		["$c1_w"]                      = "0.0",

		["$c2_x"]                      = "0.0",
		["$c2_y"]                      = "0.0",
		["$c2_z"]                      = "0.0",
		["$c2_w"]                      = "0.0",

		["$c3_x"]                      = "0.0",
		["$c3_y"]                      = "0.0",
		["$c3_z"]                      = "0.0",
		["$c3_w"]                      = "0.0",
	})

	local PAINT_SHADER_GMA = [[R01BRAMAAAAAAAAAAEtXE2kAAAAAAHBpemRlYwB7CgkiZGVzY3JpcHRpb24iOiAiRGVzY3Jp
cHRpb24iLAoJInR5cGUiOiAic2VydmVyY29udGVudCIsCgkidGFncyI6IFsKCQkiZnVuIgoJ
XQp9AEF1dGhvciBOYW1lAAEAAAABAAAAc2hhZGVycy9meGMvc2ltcGxlX3NoYWRlcl9wczMw
LnZjcwClAAAAAAAAANmEk6MCAAAAc2hhZGVycy9meGMvc2ltcGxlX3NoYWRlcl92czMwLnZj
cwClAQAAAAAAAGsVTFQAAAAABgAAAAEAAAABAAAAAAAAAAAAAAACAAAAe/39KgAAAAAwAAAA
/////6UAAAAAAAAAbQAAQExaTUF8AAAAXAAAAF0AAAABAABom3+be9lSsc17sKI5XNAohJPP
PEOBKTZ1ujw4nZ4QxGx42rcQTqjC0lTHGu+82wVW5D4rfZSify97T07fsHGj9a5vlJIWFssV
/Zo6pI+2YVym1ea7cBqRYAD/////BgAAAAEAAAABAAAAAAAAAAAAAAACAAAAd0NCmQAAAAAw
AAAA/////6UBAAAAAAAAbQEAQExaTUFkBAAAXAEAAF0AAAABAABolV40hb/sYxmqXjiqEuDk
8NO4yZxTSAcUCob/7yUIJxLpOkvIvYiDmf3DZ5e/5KWyAYMj4IBq5+ElGgjuMDDNrmgajRQe
Fjwpa91thYnG4Y8qJ0Ou0OqGGhBLuE7te8RO6So0wTA9bJBanGRZZqrg4VU+XFSqqLqHVXZc
tlK1upOYrEu2VmGSXWkH6lQFjhfFauUd/ObQB7Cxh+TPjfhAmaSb+UqWMQpNTC8UgdJ79/9z
M/o5Qs92vAhFPyFkpepbeAFS7RKH1D+ngk70BdrNhV0a7RKUByPQQLhEAanLfkbnrXpTwsWX
Wqi8YHleqoW7IWphL1FjbtZQ8+AnyxxrIwOVYUIF1QWXRrU1sU6VEBL3Rd8KoZUhORElrhz/
yiCMT8Aigi0rh/BPedj3aOAvg0bmg7xra9cx34HNWxUgYCly7w1CsTnMaM1A9cpr0ltRWwB/
qjWoS4QA/////3HQLec=]]
	file.Write('paint_shader_white.gma', util.Base64Decode(PAINT_SHADER_GMA))
	print(game.MountGMA('data/paint_shader_white.gma'))
end

if CLIENT and not surface.GetPanelPaintState then
	---@class paint.PanelPaintState
	---@field translate_x integer
	---@field translate_y integer
	---@field scissor_enabled boolean
	---@field scissor_left integer
	---@field scissor_top integer
	---@field scissor_right integer
	---@field scissor_bottom integer
	local panelState = {
		translate_x = 0,
		translate_y = 0,
		scissor_enabled = false,
		scissor_left = 0,
		scissor_bottom = 0,
		scissor_right = 0,
		scissor_top = 0
	}

	---@return paint.PanelPaintState
	---@diagnostic disable-next-line: duplicate-set-field
	function surface.GetPanelPaintState()
		return panelState
	end

	MsgC(Color(255, 20, 20), '[Warning] ', color_white, 'Paint library made a stub for surface.GetPanelPaintState.\n',
		Color(100, 255, 100),
		'It will likely break stuff. Sorry for that.\nWill be removed when surface.GetPanelPaintState will be implemented in gmod\n')
end

load('paint/main_cl.lua')
load('paint/batch_cl.lua')
load('paint/lines_cl.lua')
load('paint/rects_cl.lua')
load('paint/rounded_boxes_cl.lua')
load('paint/outlines_cl.lua')
load('paint/blur_cl.lua')
load('paint/circles_cl.lua')
load('paint/api_cl.lua')
load('paint/svg_cl.lua')
load('paint/masks_cl.lua')
load('paint/downsampling_cl.lua')

local VERSION = 1.12

local function coloredMsgC(text)
	local prevRandom
	for i = 1, #text do
		local nowRandom = math.random(0, 360)
		nowRandom = (nowRandom + (prevRandom or nowRandom)) / 2
		prevRandom = nowRandom

		MsgC(HSVToColor(nowRandom, 0.5, 1), string.sub(text, i, i))
	end
	MsgC('\n')
end

-- coloredMsgC('paint library has been loaded. Version is: ' .. VERSION)
-- coloredMsgC('copyright @jaffies, aka @mikhail_svetov')
-- MsgC(Color(255, 20, 20), '[Warning] ', color_white,
-- 	'paint library in recent update (1.1) removed safeguards for radius in outlines/roundedboxes.\n',
-- 	Color(100, 255, 100), 'It will likely break stuff. Sorry for that.\n')

