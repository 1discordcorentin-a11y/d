-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/darkrp_laws/cl_init.lua

include("shared.lua")

local Laws = Laws or {}
local BOARD_WIDTH = 1000
local BOARD_HEIGHT = 656
local BOARD_SCALE = 0.25
local BOARD_OFFSET = Vector(1, -125, 82)
local PADDING = 24
local TITLE_Y = 44
local DIVIDER_Y = 88
local STAT_TOP = 104
local STAT_HEIGHT = 76
local STAT_GAP = 12
local LAWS_HEADER_Y = 210
local LAWS_HEADER_GAP = 14
local LAWS_TOP = 106
local LAWS_TOP_WITH_STATS = 232
local LAW_ROW_PADDING = 2
local LAW_NUMBER_RIGHT = PADDING + 34
local LAW_TEXT_X = PADDING + 48
local LAW_PAGE_SECONDS = 8
local lawPages = {}
local lawLineHeight = 0

local function wrapLaw(law, width)
    local lines = {}
    for _, line in ipairs(DankUI.WordWrap("dank_ui.20", string.Replace(tostring(law), "\n", " "), width)) do
        line = string.Trim(line)
        if line ~= "" then
            lines[#lines + 1] = line
        end
    end
    return lines
end

local function buildLawPages(top)
    surface.SetFont("dank_ui.20")
    local _, lineHeight = surface.GetTextSize("Ag")
    local pages = {}
    local page = {}
    local y = top
    for index, law in ipairs(Laws) do
        local lines = wrapLaw(law, BOARD_WIDTH - PADDING - LAW_TEXT_X)
        local height = #lines * lineHeight + LAW_ROW_PADDING * 2
        if #page > 0 and y + height > BOARD_HEIGHT - PADDING then
            pages[#pages + 1] = page
            page = {}
            y = top
        end
        page[#page + 1] = { number = tostring(index), lines = lines, height = height }
        y = y + height
    end
    if #page > 0 then
        pages[#pages + 1] = page
    end
    return pages, lineHeight
end

local function currentLawPages(top)
    if not lawPages[top] then
        lawPages[top], lawLineHeight = buildLawPages(top)
    end
    return lawPages[top]
end

local function clearLawPages()
    lawPages = {}
end

hook.Add("addLaw", "Laws.BoardPages", clearLawPages)
hook.Add("removeLaw", "Laws.BoardPages", clearLawPages)
hook.Add("resetLaws", "Laws.BoardPages", clearLawPages)

local function drawTitle(title)
    draw.SimpleText(title, "dank_ui.large", BOARD_WIDTH / 2, TITLE_Y, DankUI.TextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    surface.SetDrawColor(DankUI.Outline)
    surface.DrawRect(PADDING, DIVIDER_Y, BOARD_WIDTH - PADDING * 2, 2)
    surface.SetFont("dank_ui.large")
    local titleWidth = surface.GetTextSize(title)
    surface.SetDrawColor(DankUI.CloudBlue)
    surface.DrawRect(math.floor((BOARD_WIDTH - titleWidth) / 2), DIVIDER_Y - 1, titleWidth, 3)
end

local function drawStats(stats, mutedColor)
    local tileWidth = math.floor((BOARD_WIDTH - PADDING * 2 - STAT_GAP * (#stats - 1)) / #stats)
    for index, stat in ipairs(stats) do
        local x = PADDING + (index - 1) * (tileWidth + STAT_GAP)
        local centerX = x + tileWidth / 2
        surface.SetDrawColor(DankUI.Panel)
        surface.DrawRect(x, STAT_TOP, tileWidth, STAT_HEIGHT)
        surface.SetDrawColor(DankUI.Outline)
        surface.DrawOutlinedRect(x, STAT_TOP, tileWidth, STAT_HEIGHT)
        draw.SimpleText(stat.label, "dank_ui.small", centerX, STAT_TOP + 12, mutedColor, TEXT_ALIGN_CENTER)
        draw.SimpleText(stat.value, "dank_ui.medium", centerX, STAT_TOP + 34, stat.color or DankUI.TextColor, TEXT_ALIGN_CENTER)
    end
end

local function drawLawsHeader(mutedColor, pager)
    surface.SetFont("dank_ui.small")
    local labelWidth = surface.GetTextSize("Laws")
    local labelLeft = math.floor((BOARD_WIDTH - labelWidth) / 2)
    local rightEnd = BOARD_WIDTH - PADDING
    if pager then
        rightEnd = rightEnd - surface.GetTextSize(pager) - LAWS_HEADER_GAP
        draw.SimpleText(pager, "dank_ui.small", BOARD_WIDTH - PADDING, LAWS_HEADER_Y, mutedColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    surface.SetDrawColor(DankUI.Outline)
    surface.DrawRect(PADDING, LAWS_HEADER_Y, labelLeft - LAWS_HEADER_GAP - PADDING, 1)
    surface.DrawRect(labelLeft + labelWidth + LAWS_HEADER_GAP, LAWS_HEADER_Y, rightEnd - labelLeft - labelWidth - LAWS_HEADER_GAP, 1)
    draw.SimpleText("Laws", "dank_ui.small", BOARD_WIDTH / 2, LAWS_HEADER_Y, mutedColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawLaws(top, mutedColor)
    local pages = currentLawPages(top)
    if #pages == 0 then
        draw.SimpleText("No laws posted.", "dank_ui.20", BOARD_WIDTH / 2, top + LAW_ROW_PADDING, mutedColor, TEXT_ALIGN_CENTER)
        return 1, 1
    end
    local pageIndex = math.floor(CurTime() / LAW_PAGE_SECONDS) % #pages + 1
    local numberColor = ColorAlpha(DankUI.TextColor, 110)
    local stripeColor = ColorAlpha(DankUI.Panel, 110)
    local y = top
    for rowIndex, row in ipairs(pages[pageIndex]) do
        if rowIndex % 2 == 1 then
            surface.SetDrawColor(stripeColor)
            surface.DrawRect(PADDING, y, BOARD_WIDTH - PADDING * 2, row.height)
        end
        draw.SimpleText(row.number, "dank_ui.20", LAW_NUMBER_RIGHT, y + LAW_ROW_PADDING, numberColor, TEXT_ALIGN_RIGHT)
        for lineIndex, line in ipairs(row.lines) do
            draw.SimpleText(line, "dank_ui.20", LAW_TEXT_X, y + LAW_ROW_PADDING + (lineIndex - 1) * lawLineHeight, DankUI.TextColor)
        end
        y = y + row.height
    end
    return pageIndex, #pages
end

function DarkRP.drawLawBoard(ent, title, stats)
    local pos = ent:LocalToWorld(BOARD_OFFSET)
    local ang = ent:GetAngles()
    ang:RotateAroundAxis(ent:GetAngles():Forward(), 90)
    ang:RotateAroundAxis(ent:GetAngles():Up(), 90)
    local mutedColor = ColorAlpha(DankUI.TextColor, 140)

    cam.Start3D2D(pos, ang, BOARD_SCALE)

        surface.SetDrawColor(DankUI.Background)
        surface.DrawRect(0, 0, BOARD_WIDTH, BOARD_HEIGHT)

        drawTitle(title)

        if stats then
            drawStats(stats, mutedColor)
            local pageIndex, pageCount = drawLaws(LAWS_TOP_WITH_STATS, mutedColor)
            drawLawsHeader(mutedColor, pageCount > 1 and (pageIndex .. " / " .. pageCount) or nil)
        else
            local pageIndex, pageCount = drawLaws(LAWS_TOP, mutedColor)
            if pageCount > 1 then
                draw.SimpleText(pageIndex .. " / " .. pageCount, "dank_ui.small", BOARD_WIDTH - PADDING, TITLE_Y, mutedColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            end
        end

    cam.End3D2D()
end

function ENT:Draw()
    self:DrawModel()

	local dist = LocalPlayer():GetPos():DistToSqr(self:GetPos())
	if dist > 1250000 then return end

    DarkRP.drawLawBoard(self, "Laws Of Downtown")
end

local cvar = CreateClientConVar("cg_chat_laws", 1)

local function TextChat(msg)
end

hook.Add("Cloud.PlayerDataLoaded", "Laws.TextChat", function()
	TextChat = function(msg)
		if cvar:GetBool() then
			chat.AddText(Color(220, 50, 50), "Laws | ", color_white, msg)
		end
	end
end)

local function addLaw(inLaw)
    local law = DarkRP.textWrap(inLaw, "TargetID", 522)

    local lawNumber = table.insert(Laws, law)
    hook.Run("addLaw", lawNumber, inLaw)
end

local function AddLaw(l, ply)
	local law = net.ReadString()
    addLaw(law)
	TextChat("Added: " .. law)
end
net.Receive("DRP_AddLaw", AddLaw)

local function RemoveLaw(l, ply)
    local i = net.ReadUInt(6)

    local removed = table.remove(Laws, i)
    hook.Run("removeLaw", i, removed)
	TextChat("Removed: " .. removed)
end
net.Receive("DRP_RemoveLaw", RemoveLaw)

local function ResetLaws(l, ply)
	TextChat("Laws reset.")
    Laws = {}
    fn.Foldl(function(val,v) addLaw(v) end, nil, GAMEMODE.Config.DefaultLaws)
    hook.Run("resetLaws")
end
net.Receive("DRP_ResetLaws", ResetLaws)

function DarkRP.getLaws()
    return Laws
end
