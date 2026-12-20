-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/modules/prop_protection/cl_menus.lua
local function OpenShareMenu()
	local fr = DarkRP.FriendliesMenu("ShareProps", "Props", "r_share_props", DarkRP.SortByNick(), false, DarkRP.IsValidPlayer)
	local btn = vgui.Create("DButton", fr)
	btn:SetSize(150, 30)
	btn:SetPos(fr.btnClose.x - btn:GetWide(), 0)
	btn:SetText("Toggle Gang Access")
	btn.DoClick = function()
		RunConsoleCommand("r_share_props", "gang")
	end
end
concommand.Add("share_props", OpenShareMenu)

local function FilterFunction(rankNeeded)
    return function(self, ent, ply)
        if not IsValid(ent) or ent:IsPlayer() then return false end
        return !rankNeeded and true or ply:GetUserGroup() == rankNeeded or ply:GetUserGroup() == "owner"
    end
end

local share = {
	MenuLabel =	"Share props",
	Order =	1,
	MenuIcon = "icon16/user.png",
	Filter = FilterFunction(false),
	Action = function(self, ent) OpenShareMenu() end
}
properties.Add("share_props", share)

local function WhitelistProp(self, ent)
    if not IsValid(ent) then return end
    RunConsoleCommand("r_whitelist", ent:GetModel())
end

local whitelist = {
	MenuLabel =	"Add/Remove from whitelist",
	Order =	2,
	MenuIcon = "icon16/arrow_refresh.png",
	Filter = FilterFunction("superadmin"),
	Action = WhitelistProp
}
properties.Add("whitelist", whitelist)

hook.Add( "PopulateToolMenu", "DarkRP.ShareProps", function()
    spawnmenu.AddToolMenuOption( "Utilities", "Cloud Gaming", "Cloud Gaming", "Share Props", "share_props", "", function() end)
end)

local next_copy = 0
hook.Add("PhysgunDrop", "DarkRP.CopySteamID", function(ply, ent)
    if ((!ply || ply == LocalPlayer()) && ent:IsPlayer() && LocalPlayer():KeyDown(IN_ATTACK2) && CurTime() > next_copy) then
        SetClipboardText(ent:SteamID())
        LocalPlayer():ChatPrint("SteamID Copied.")
        next_copy = CurTime() + 0.5
    end
end)
