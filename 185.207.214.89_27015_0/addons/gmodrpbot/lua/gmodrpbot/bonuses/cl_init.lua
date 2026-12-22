-- oink.industries
-- lua source: addons/gmodrpbot/lua/gmodrpbot/bonuses/cl_init.lua
local fr
net.Receive( 'MB_OpenBonus', function()
    if IsValid( fr ) then
        return
    end

    local bonuses = net.ReadTable()
    if not bonuses then
        return
    end

    fr = vgui.Create( 'MB_Frame' )
    fr:SetBonuses( bonuses )
    fr:Fill()
end )

local delay = 0
hook.Add( 'PreRender', 'MB_OpenBonuses', function()
    if IsValid( fr ) then
        return
    end

    if not input.IsKeyDown( KEY_F1 ) then
        return
    end

    local allTaken = mb.taken( LocalPlayer() )
    if allTaken then
        return
    end

    if CurTime() < delay then
        return
    end

    if ( GmodRPIntro ~= nil ) and ( GmodRPIntro.CurStage ~= nil ) and ( GmodRPIntro.CurStage < 9 ) then
        return
    end

    RunConsoleCommand( 'ba', 'bonus' )
    delay = CurTime() + 0.25
end )
