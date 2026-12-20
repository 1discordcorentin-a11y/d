-- oink.industries
-- lua source: addons/cga/lua/d3a/client/cl_spectate.lua
local currentlySpectating = nil
local godModeEnabled = false

function D3A.IsCurrentlySpectating()
    return currentlySpectating ~= nil
end

net.Receive("CGA.Spectate", function()
    local target = net.ReadEntity()
    if target and target:IsValid() then
        currentlySpectating = target
    else
        currentlySpectating = nil
    end
end)

net.Receive("CGA.GodMode", function()
    godModeEnabled = net.ReadBool()
end)

-- add drawhud hook to show who we're spectating
hook.Add("HUDPaint", "CGA.SpectateHUD", function()
    -- Match `DrawHUD` in `gamemode/base/hud/cl_hud.lua`: box at bottom-left, same w/h/position.
    -- Also be above street names hud
    local scrw, scrh = ScrW(), ScrH()
    local hud_h = scrh <= 600 and 118 or 140
    local hud_w = math.Clamp(scrw * 0.2, 250, 332)
    local relative_x = 5
    local relative_y = scrh - hud_h - 5
    local streetTextGap = 35

    if currentlySpectating and currentlySpectating:IsValid() then
        local spectateText = "Spectating: " .. currentlySpectating:Name() .. " (" .. currentlySpectating:SteamID() .. ")"
        local spectateFont = "cg.font.20"

        surface.SetFont(spectateFont)
        local text_w, text_h = surface.GetTextSize(spectateText)

        local box_padding_x = 10
        local box_padding_y = 6
        local box_w = text_w + box_padding_x * 2
        local box_h = text_h + box_padding_y * 2
        local box_x = relative_x
        local box_y = relative_y - streetTextGap - box_h - 6

        draw.RoundedBox(0, box_x, box_y, box_w, box_h, Color(70, 70, 70, 178))
        draw.SimpleTextOutlined(spectateText, spectateFont, box_x + box_padding_x, box_y + box_padding_y, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0))
    end

    if godModeEnabled then
        local godText = "God mode enabled"
        local godFont = "cg.font.20"

        surface.SetFont(godFont)
        local text_w, text_h = surface.GetTextSize(godText)

        local box_padding_x = 10
        local box_padding_y = 6
        local box_w = text_w + box_padding_x * 2
        local box_h = text_h + box_padding_y * 2
        local box_x = relative_x
        local box_y = relative_y - streetTextGap - box_h - 6 - (box_h + 6)

        draw.RoundedBox(0, box_x, box_y, box_w, box_h, Color(70, 70, 70, 178))
        draw.SimpleTextOutlined(godText, godFont, box_x + box_padding_x, box_y + box_padding_y, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0))
    end
end)
