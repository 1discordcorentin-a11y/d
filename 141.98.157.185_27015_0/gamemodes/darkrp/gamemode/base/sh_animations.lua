-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/base/sh_animations.lua
local function DropItem()
    local ply = net.ReadPlayer()
    if not IsValid(ply) then return end
    ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_DROP, true)
end
net.Receive("anim_dropitem", DropItem)

local function GiveItem()
    local ply = net.ReadPlayer()
    if not IsValid(ply) then return end
    ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_GIVE, true)
end
net.Receive("anim_giveitem", GiveItem)

local acts = {
    [0] = ACT_GMOD_GESTURE_ITEM_PLACE,
    [1] = ACT_HL2MP_GESTURE_RANGE_ATTACK_FIST
}

local anims = {"robot", "dance", "forward", "pers", "agree", "wave", "cheer", "laugh", "muscle", "zombie", "becon", "disagree", "salute"}
local fr
function DarkRP.OpenAnimationMenu()
    if IsValid(fr) then return end
    fr = vgui.Create("dank_ui.frame")
    fr:SetSize(120, (#anims * 29) + 30)
    fr:SetPos(0, 0)
    fr:SetTitle("Animations")
    fr.OnClose = function()
        fr = nil
    end
    for k,v in ipairs(anims) do
        local button = vgui.Create("DButton", fr)
        button:SetHeight(30)
        button:SetWide(fr:GetWide())
        button:SetPos(0, (k * 29))
        button:SetText(v)
        button.DoClick = function()
            RunConsoleCommand("act", v)
        end
    end
end
