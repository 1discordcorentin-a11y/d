-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/arena/cl_leaderboard.lua
local cache = {
	[0] = {data=false, valid=true},
	[1] = {data=false, valid=true}
}
local nextRequest = 0

net.Receive("Arena.CacheInvalid", function()
	cache[net.ReadBit()].valid = false
end)

net.Receive("Arena.Leaderboard", function()
	for board = 0, 1 do
		cache[board].data = net.ReadTable()
		cache[board].valid = true
	end
end)

local function RequestLeaderboards()
	if nextRequest > CurTime() then return end
	nextRequest = CurTime() + 2
	net.Start("Arena.Leaderboard")
	net.SendToServer()
end

local x, y, z = 851.5, -1480, -76
local w, h = 450, 420
local pos = Vector(x, y, z)
local ang = Angle(0, 180, 90)
local gap = Vector(0, 150, 0)
local startY = 60
local new_x = -590
hook.Add("PostDrawOpaqueRenderables", "Arena.Leaderboard", function()
    local distance = pos:DistToSqr(LocalPlayer():GetPos())
    if distance > 190000 then return end
    if cache[0].data == false or !cache[0].valid or cache[1].data == false or !cache[1].valid then
        RequestLeaderboards()
        return
    end
	startY = 60
	cam.Start3D2D(pos, ang, 0.25)
        DankUI.DrawOutlinedRect(0, 0, w, h)
        draw.SimpleTextOutlined("Player Arena", "DermaLarge", w / 2, 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
        DankUI.DrawOutlinedRect(0, 50, w, h - 50)
        draw.SimpleTextOutlined("#", "DermaLarge", 50, startY, color_white, nil, nil, 1, color_black)
        draw.SimpleTextOutlined("Name", "DermaLarge", 100, startY, color_white, nil, nil, 1, color_black)
        draw.SimpleTextOutlined("Elo", "DermaLarge", 350, startY, color_white, nil, nil, 1, color_black)
        startY = startY + 50
        for k, v in ipairs(cache[0].data) do
            draw.SimpleTextOutlined(k, "cg.font.24", 50, startY, color_white, nil, nil, 1, color_black)
            draw.SimpleTextOutlined(v.name, "cg.font.24", 100, startY, color_white, nil, nil, 1, color_black)
            draw.SimpleTextOutlined(v.elo, "cg.font.24", 350, startY, color_white, nil, nil, 1, color_black)
            startY = startY + 30
        end

        DankUI.DrawOutlinedRect(new_x, 0, w, h)
        draw.SimpleTextOutlined("Gang Arena", "DermaLarge", new_x + w / 2, 10, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1, color_black)
        DankUI.DrawOutlinedRect(new_x, 50, w, h - 50)
        startY = 60
        draw.SimpleTextOutlined("#", "DermaLarge", new_x + 50, startY, color_white, nil, nil, 1, color_black)
        draw.SimpleTextOutlined("Name", "DermaLarge", new_x + 100, startY, color_white, nil, nil, 1, color_black)
        draw.SimpleTextOutlined("Elo", "DermaLarge", new_x + 350, startY, color_white, nil, nil, 1, color_black)
        startY = startY + 50
        for k, v in ipairs(cache[1].data) do
            draw.SimpleTextOutlined(k, "cg.font.24", new_x + 50, startY, color_white, nil, nil, 1, color_black)
            draw.SimpleTextOutlined(v.name, "cg.font.24", new_x + 100, startY, color_white, nil, nil, 1, color_black)
            draw.SimpleTextOutlined(v.elo, "cg.font.24", new_x + 350, startY, color_white, nil, nil, 1, color_black)
            startY = startY + 30
        end
	cam.End3D2D()
end )
