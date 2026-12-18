-- oink.industries
-- lua source: addons/rp_dev/lua/autorun/client/cl_fastrp_npcname.lua
-- [FastRP] Единый вид подписи над NPC: один шрифт, размер, высота и затухание.
-- Зовут ENT:Draw у npc_rp_*, npc_shop_1, npc_shop, eml_buyer_text, bp_pill_market.

surface.CreateFont('FastRP.NPCName', {
	font = 'Roboto',
	size = 110,
	weight = 800,
	extended = true,
	antialias = true,
})

local HEAD_BONE  = 'ValveBiped.Bip01_Head1'
local HEAD_OFF   = 14          -- над макушкой
local SCALE      = 0.035
local FADE_START = 350 * 350
local FADE_END   = 500 * 500
local OUTLINE    = 2
local ACCENT_H   = 7

local col_text    = Color(255, 255, 255)
local col_outline = Color(0, 0, 0)
local col_accent  = Color(51, 128, 255)

local up = Vector(0, 0, 1)
local ang = Angle(0, 0, 90)
local widths = {}

local function textWidth(text)
	local w = widths[text]
	if not w then
		surface.SetFont('FastRP.NPCName')
		w = surface.GetTextSize(text)
		widths[text] = w
	end
	return w
end

function FastRP_DrawNPCName(ent, text)
	if not IsValid(ent) or not text or text == '' then return end

	local eye = EyePos()
	local distSqr = eye:DistToSqr(ent:GetPos())
	if distSqr > FADE_END then return end

	local alpha = 255
	if distSqr > FADE_START then
		alpha = 255 * (1 - (distSqr - FADE_START) / (FADE_END - FADE_START))
	end

	local pos
	local bone = ent:LookupBone(HEAD_BONE)
	if bone then pos = ent:GetBonePosition(bone) end
	if pos then
		pos = pos + up * HEAD_OFF
	else
		pos = ent:GetPos() + up * (ent:OBBMaxs().z + 6)
	end

	ang.y = EyeAngles().y - 90

	col_text.a, col_outline.a, col_accent.a = alpha, alpha * 0.85, alpha

	local w = textWidth(text)
	cam.Start3D2D(pos, ang, SCALE)
		draw.SimpleTextOutlined(text, 'FastRP.NPCName', 0, 0, col_text, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, OUTLINE, col_outline)
		local aw = w -- [FastRP] 11.12.2026: полоска во всю длину названия
		surface.SetDrawColor(col_accent)
		surface.DrawRect(-aw / 2, 6, aw, ACCENT_H)
	cam.End3D2D()
end

