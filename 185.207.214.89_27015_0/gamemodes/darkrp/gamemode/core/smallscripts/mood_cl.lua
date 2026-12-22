-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/mood_cl.lua
local PLAYER = FindMetaTable( "Player" );

function PLAYER:GetMood()
    return self:GetPData( "urf_mood_"..util.CRC(game.GetIPAddress()), PLAYER_MOOD_NORMAL );
end

function PLAYER:SetMood( mood, nosave )
    print(1)
    net.Start( "net.rp.mood" );
        net.WriteUInt( isbool(mood) and 0 or mood, 4 );
        if not nosave then
            self:SetPData( "urf_mood_" .. util.CRC(game.GetIPAddress()), mood );
        end
    net.SendToServer();
end

hook.Add( "OnEntityCreated", "hook.rp.MoodInitialize", function( ent )
    if ent == LocalPlayer() then
        LocalPlayer():SetMood( LocalPlayer():GetMood() );
    end

    hook.Remove( "OnEntityCreated", "hook.rp.MoodInitialize" );
end );

function rp.SetMood(ply, mood)
	ply:SetMood(mood)
end

function MoodMenu()
    moodmenu = vgui.Create("ui_frame")
    moodmenu:SetSize(300, 400)
    moodmenu:Center()
    moodmenu:MakePopup()
    moodmenu:SetTitle("Меню анимаций")

    local moodmenuscroll = vgui.Create("DScrollPanel", moodmenu)
    moodmenuscroll:Dock(FILL)

    for k, v in pairs(rp.Mood.HoldTypes) do
        local moodmenulist = vgui.Create("ui_button", moodmenuscroll)
        moodmenulist:SetSize(moodmenuscroll:GetWide(), 25)
        moodmenulist:Dock(TOP)
        moodmenulist:DockMargin(5, 2, 5, 0)
        moodmenulist:SetFontInternal("ui.10")
        moodmenulist:SetText(v[2])

        moodmenulist.DoClick = function()
            print(k)
            LocalPlayer():SetMood(k)
        end
    end
end

