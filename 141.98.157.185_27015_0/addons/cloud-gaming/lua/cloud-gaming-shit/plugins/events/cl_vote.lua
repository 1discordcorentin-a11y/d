-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/events/cl_vote.lua
local keys = {
    [KEY_1] = 1,
    [KEY_2] = 2,
    [KEY_3] = 3,
    [KEY_4] = 4,
    [KEY_5] = 5
}
local voted = false
local frame

local function SendVote(option)
    voted = true
    net.Start("Event.Vote")
        net.WriteUInt(option, 3)
    net.SendToServer()
    if IsValid(frame) then
        if frame.Options[option] then
            frame.Options[option].Style = function(self, w, h, col)
                DankUI.Element.InnerGradientBorder(self, w, h, col, false, false, true, true)
            end
            frame.Options[option].Selected = true
        end
        surface.PlaySound("buttons/blip1.wav")
        timer.Simple(1.5, function()
            if IsValid(frame) then
                frame:Close()
            end
        end)
    end
end

local function KeyPress()
    hook.Remove("PlayerButtonDown", "Event.Vote")
    hook.Add("PlayerButtonDown", "Event.Vote", function(ply, key)
        if keys[key] and !voted then
            SendVote(keys[key])
            hook.Remove("KeyPress", "Event.Vote")
        end
    end)
end
hook.Remove("PlayerButtonDown", "Event.Vote")

net.Receive("Event.Vote", function()
    if IsValid(frame) then frame:Remove() end
    voted = false
    local options = net.ReadTable()
    frame = vgui.Create("dank_ui.frame")
    frame:SetTitle("Event Vote")
    frame:SetSize(280, 200)
    frame:SetPos(ScrW() - 280, 0)
    frame.NoPopUp = true
    frame.Options = {}
    local y = 30
    local h = (frame:GetTall() - 30 )/ 5
    for k, v in pairs(options) do
        local pnl = vgui.Create("DButton", frame)
        pnl:SetSize(frame:GetWide(), h)
        pnl:SetPos(0, y + h * (k - 1))
        pnl:SetText("(" .. k .. ") " .. string.StripExtension(v))
        pnl.DoClick = function()
            SendVote(k)
        end
        frame.Options[k] = pnl
    end

    KeyPress()

    timer.Simple(35, function()
        hook.Remove("PlayerButtonDown", "Event.Vote")
        if IsValid(frame) then
            frame:Close()
        end
    end)
end)
