-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/votes/cl_votes.lua
local keys = {
    [KEY_1] = 1,
    [KEY_2] = 2,
    [KEY_3] = 3,
    [KEY_4] = 4,
    [KEY_5] = 5
}
local voted = false
local frame

local function SendVote(vote_id, option)
    voted = true
    net.Start("Votes.Vote")
		net.WriteUInt(vote_id, 3)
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

local function KeyPress(vote_id)
    hook.Remove("PlayerButtonDown", "Cloud.Vote")
    hook.Add("PlayerButtonDown", "Cloud.Vote", function(ply, key)
        if keys[key] and !voted then
            SendVote(vote_id, keys[key])
            hook.Remove("KeyPress", "Cloud.Vote")
        end
    end)
end
hook.Remove("PlayerButtonDown", "Cloud.Vote")

net.Receive("Votes.New", function()
    if IsValid(frame) then frame:Remove() end
    voted = false
	local vote_id = net.ReadUInt(3)
    local options = net.ReadTable()
    frame = vgui.Create("dank_ui.frame")
    frame:SetTitle(Votes.Registered[vote_id] && Votes.Registered[vote_id].Title || "Vote")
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
        pnl:SetText("(" .. k .. ") " .. v)
        pnl.DoClick = function()
            SendVote(vote_id, k)
        end
        frame.Options[k] = pnl
    end

    KeyPress(vote_id)

    timer.Simple(35, function()
        hook.Remove("PlayerButtonDown", "Cloud.Vote")
        if IsValid(frame) then
            frame:Close()
        end
    end)
end)
