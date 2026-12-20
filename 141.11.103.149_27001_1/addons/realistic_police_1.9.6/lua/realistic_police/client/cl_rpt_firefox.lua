-- oink.industries
-- lua source: addons/realistic_police_1.9.6/lua/realistic_police/client/cl_rpt_firefox.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: 1.9.6 (stable)
*/

function Realistic_Police.FireFox(RPTFrame)
    local RpRespX, RpRespY = ScrW(), ScrH()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

    local RPTValue = 100
    local RPTTarget = 300
    local speed = 4

    local RPTMenu = vgui.Create("DFrame", RPTFrame)
	RPTMenu:SetSize(RpRespX*0.794, RpRespY*0.8)
    RPTMenu:SetPos(0, 0)
	RPTMenu:ShowCloseButton(false)
	RPTMenu:SetDraggable(false)
	RPTMenu:SetTitle("")
    RPTMenu.Paint = function(self,w,h)
        RPTValue = Lerp( speed * FrameTime(), RPTValue, RPTTarget )
        surface.SetDrawColor( Color(Realistic_Police.Colors["black25"].r, Realistic_Police.Colors["black25"].g, Realistic_Police.Colors["black25"].b, RPTValue) )
        surface.DrawRect( 0, 0, w, h )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 0a0c4b63763c6e2371636b05178eeeea74bd9af5300d20527dfb3b5fb1057670
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- b3d4dfc5dda1a7be6386a1784a569443ebda3730acf3be1b1261c15969ffa28b

        surface.SetDrawColor( Color(Realistic_Police.Colors["black15"].r, Realistic_Police.Colors["black15"].g, Realistic_Police.Colors["black15"].b, RPTValue) )
        surface.DrawRect( 0, 0, w + 10, h*0.05 )
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5157d923f067c31c8a8bade97c4eb89b2a760d4d68dd053ca862a8a92a1e5e38

    local html = vgui.Create("DHTML", RPTMenu)
    html:Dock(FILL)
    html:OpenURL("https://www.google.com/")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

    local RPTClose = vgui.Create("DButton", RPTMenu)
    RPTClose:SetSize(RpRespX*0.0295, RpRespY*0.025)
    RPTClose:SetPos(RPTMenu:GetWide()*0.96, RPTMenu:GetTall()*0.005)
    RPTClose:SetText("")
    RPTClose.Paint = function(self,w,h) 
        surface.SetDrawColor( Realistic_Police.Colors["red"] )
        surface.DrawRect( 0, 0, w, h )
    end 
    RPTClose.DoClick = function()
        RPTMenu:Remove()
        Realistic_Police.Clic()
    end   
end 

