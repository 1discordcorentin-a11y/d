-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/advanced_weapon_license/client/cl_main.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

AWLicense.Variables = AWLicense.Variables or {
    ["AWLQuestionId"] = 1, 
    ["AWLResponseId"] = nil, 
    ["AWLTheoryId"] = nil,
    ["AWLResponse"] = "", 
    ["awl_theory"] = "",
    ["awl_practice"] = "",  
    ["awl_score"] = "",  
}

-- Tell the server we are loaded so it can send our licenses (retry until we receive them)
local function AWLAskLicenses()
    net.Start("AWL:Ready")
    net.SendToServer()
end
hook.Add("InitPostEntity", "AWL:ClientReady", function()
    AWLAskLicenses()
    timer.Create("AWL:ClientReadyRetry", 5, 3, function()
        if AWLicense.LicensesReceived then return end
        AWLAskLicenses()
    end)
end)

net.Receive("AWL:Variables", function()
    AWLicense.LicensesReceived = true
    local key = net.ReadString()
    local value = net.ReadString()
    AWLicense.Variables[key] = value
end )

function AWLicense.CheckLicense(Name, String, ply)
    if not isstring(String) then return end 
    if (IsValid(ply) && ply ~= LocalPlayer()) then
        return AWLicense.Split((AWLicense.PlayerLicense[ply:SteamID64()] or ""), "$¤&!")[Name]
    else 
        return AWLicense.Split((AWLicense.Variables["awl_"..String] or ""), "$¤&!")[Name]
    end
end 

local function AWLComputerView(ply, pos, angles, fov) 
    local view = {}
    view.origin = pos
    view.angles = angles
    view.fov = fov
    view.drawviewer = true
    return view
end

local AWLBaseFrame, AWLFrame, AWLPanel, AWLDScroll, AWLHTML, W, H, PosX, PosY
local AWLLerp, ColorLerp1, AWLText = 0, 255, ""
function AWLicense.OpenMenu(AWLEntComputer, OpenX, OpenY, OpenW, OpenH, Bool)
	local AWLAngle = AWLEntComputer:GetAngles() + Angle(-AWLEntComputer:GetAngles().pitch * 2, 180,-AWLEntComputer:GetAngles().roll *2)
	local AWLAng = AWLEntComputer:GetAngles()
	local AWLPos = AWLEntComputer:GetPos() + AWLAng:Up() * 19.5 + AWLAng:Right() * -1 + AWLAng:Forward() * 8
	local AWLStartTime = CurTime()
    
    W, H, PosX, PosY = OpenW, OpenH, OpenX, OpenY
    
    hook.Add("CalcView", "AWLCalcView", function(ply, pos, angles, fov) 
        if Bool then 
            AWLAngleOrigin = LerpVector( math.Clamp(CurTime()-AWLStartTime,0,1), LocalPlayer():EyePos(), AWLPos)
            AWLAngleAngles = LerpAngle( math.Clamp(CurTime()-AWLStartTime,0,1), LocalPlayer():GetAngles(), AWLAngle)
            return AWLComputerView(LocalPlayer(), AWLAngleOrigin, AWLAngleAngles, 90) 
        end 
    end )
    
    if IsValid(AWLBaseFrame) then AWLBaseFrame:Remove() end 
    AWLBaseFrame = vgui.Create("DFrame")
	AWLBaseFrame:SetSize(ScrW(), ScrH())
    AWLBaseFrame:SetPos(0, 0)
	AWLBaseFrame:MakePopup()
	AWLBaseFrame:ShowCloseButton(false)
	AWLBaseFrame:SetDraggable(false)
	AWLBaseFrame:SetTitle("")
    AWLBaseFrame.Paint = function() end 
    
    timer.Simple((Bool and 1 or 0), function()
        if not IsValid(AWLBaseFrame) then return end 

        AWLFrame = vgui.Create("DPanel", AWLBaseFrame) 
        AWLFrame:SetSize(W*0.794, H*0.793)
        AWLFrame:SetPos(PosX, PosY)
        AWLFrame.Paint = function(self,w,h)
            surface.SetDrawColor( AWLicense.Colors["white"] )
            surface.SetMaterial( AWLicense.Materials["background"] )
            surface.DrawTexturedRect( 0, 0, w, h )
            
            surface.SetDrawColor( AWLicense.Colors["white"] )
            surface.SetMaterial( AWLicense.Materials["logo"] )
            surface.DrawTexturedRect( w/2-((W*0.46508)/2), h*0.011, W*0.46508, H*0.0821947 )

            draw.DrawText(AWLicense.GetSentence("chooselicense"), "awl_font_17", w/2, h*0.16, AWLicense.Colors["whitegray"], TEXT_ALIGN_CENTER)
            draw.DrawText(AWLicense.GetSentence("wep"), "awl_font_16", w*0.0155, h*0.231, AWLicense.Colors["red200"], TEXT_ALIGN_LEFT)
            draw.DrawText(AWLicense.GetSentence("license"), "awl_font_16", w*0.0785, h*0.231, AWLicense.Colors["white200"], TEXT_ALIGN_LEFT)
        end 

        local TableTheory = {}
        for k,v in pairs(AWLicense.Theory) do 
            if tonumber(v.Activate) == 1 then 
                TableTheory[#TableTheory + 1] = v 
            end 
        end

        local sp, size = W*0.035, W*0.14
        local space = (AWLFrame:GetWide() - (#TableTheory-1) * sp - #TableTheory * size) / 2
        
        for k,v in pairs(TableTheory) do 
            local AWLDPanel = vgui.Create("DPanel", AWLFrame)
            AWLDPanel:SetSize(W*0.14, H*0.325)
            AWLDPanel:SetPos(space + (k-1) * sp + (k-1) * AWLDPanel:GetWide(), H*0.285)
            AWLDPanel:DockMargin(0, 0, W*0.035, 0)
            AWLDPanel.Paint = function(self,w,h)
                surface.SetDrawColor( AWLicense.Colors["white"] )
                surface.SetMaterial( AWLicense.Materials["case"] )
                surface.DrawTexturedRect( 0, 0, w, h )

                surface.SetDrawColor( AWLicense.Colors["white"] )
                surface.SetMaterial( v.LogoMat )
                surface.DrawTexturedRect( 0, 0, w, h )
                
                draw.RoundedBox(0, 0, h*0.8, w, 100, AWLicense.Colors["black100"])
                
                draw.DrawText(v.Name, "awl_font_15", w*0.04, h*0.83, AWLicense.Colors["whitegray230"], TEXT_ALIGN_LEFT)
                draw.DrawText(DarkRP.formatMoney(tonumber(v.Price)), "awl_font_16", w*0.04, h*0.91, AWLicense.Colors["red200"], TEXT_ALIGN_LEFT)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740
                
                surface.SetDrawColor( AWLicense.Colors["black25"]  )
                surface.DrawOutlinedRect( 0, 0, w, h, 2 )
            end 
            
            local AWLDButton = vgui.Create("DButton", AWLDPanel)
            AWLDButton:SetSize(W*0.03, H*0.03)
            AWLDButton:SetPos(W*0.1, H*0.28)
            AWLDButton:SetText(AWLicense.GetSentence("get"))
            AWLDButton:SetTextColor(AWLicense.Colors["whitegray220"])
            AWLDButton:SetFont("awl_font_14")
            AWLDButton.Paint = function(self,w,h)   
                draw.RoundedBox(0, 0, 0, w, h, self:IsHovered() and AWLicense.Colors["red200"] or AWLicense.Colors["red220"])
                if AWLicense.CheckLicense(v.Name, "theory") && not AWLicense.CheckLicense(v.Name, "practice") then 
                    AWLDButton:SetText(AWLicense.GetSentence("pass"))
                elseif AWLicense.CheckLicense(v.Name, "practice") then 
                    AWLDButton:SetText("☑")
                end 
            end 
            AWLDButton.DoClick = function()
                if not AWLicense.CheckLicense(v.Name, "practice") then 
                    if not AWLicense.CheckLicense(v.Name, "theory") then
                        net.Start("AWL:MainComputer")
                            net.WriteUInt(1, 5)
                            net.WriteUInt(v.Information, 5)
                        net.SendToServer()
                        AWLicense.Variables["AWLTheoryId"] = v.Information
                    else 
                        net.Start("AWL:Practice")
                            net.WriteUInt(v.Information, 5)
                        net.SendToServer()
                    end
                else 
                    AWLicense.Notify(AWLicense.GetSentence("alreadylicense"), 5)
                end 
            end 
        end

        local AWLClose = vgui.Create("DButton", AWLFrame)
        AWLClose:SetSize(W*0.071,H*0.08)
        AWLClose:SetPos(AWLFrame:GetWide()*0.9, AWLFrame:GetTall()*0.016)
        AWLClose:SetText(AWLicense.GetSentence("close"))
        AWLClose:SetTextColor(AWLicense.Colors["white"])
        AWLClose:SetFont("awl_font_9")
        AWLClose.Paint = function(self,w,h)
            draw.RoundedBox(8, 0, 0, w, h, AWLicense.Colors["red166"])
        end 
        AWLClose.DoClick = function()
            hook.Remove("CalcView", "AWLCalcView")
            AWLBaseFrame:Remove()
            LocalPlayer():SetNoDraw(false)
            AWLText = ""
        end 
    end) 
    LocalPlayer():SetNoDraw(true)
end

local function AWLActualize(tbl)
    AWLDScroll:Clear()
    for k,v in pairs(tbl) do 
        local AWLDButton = vgui.Create("DButton", AWLDScroll)
        AWLDButton:SetSize(0,H*0.045)
        AWLDButton:Dock(TOP)
        AWLDButton:DockMargin(0,1,0,-2)
        AWLDButton:SetText("")
        AWLDButton.Paint = function(self,w,h)
            surface.SetDrawColor( 127, 123, 114, AWLLerp - 135 )
	        surface.DrawOutlinedRect( 0, 0, w, h )
            if AWLicense.Variables["AWLResponseId"] != nil && k == AWLicense.Variables["AWLResponseId"] then draw.RoundedBox(0, 0, 0, w, h, Color(0,0,0,AWLLerp-205)) end 
            draw.SimpleText(k..") "..v, "awl_font_18", w*0.03, h/2, Color(75,75,75,AWLLerp), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end 
        AWLDButton.DoClick = function()
            AWLicense.Variables["AWLResponseId"] = k 
            AWLicense.Variables["AWLResponse"] = v 
        end 
    end 
end 

function AWLicense.StartTest()
    AWLicense.Variables["AWLQuestionId"] = 1
    AWLicense.Variables["AWLResponse"] = ""
    AWLicense.Variables["AWLResponseId"] = nil

    AWLLerp, ColorLerp1 = 0, 255
    
    AWLFrame = vgui.Create("DPanel", AWLBaseFrame) 
    AWLFrame:SetSize(W*0.794, H*0.793)
    AWLFrame:SetPos(PosX, PosY)
    AWLFrame.Paint = function(self,w,h)
        AWLLerp = Lerp( FrameTime()*4, AWLLerp, ColorLerp1 )

        surface.SetDrawColor( AWLicense.Colors["white"] )
        surface.SetMaterial( AWLicense.Materials["background"] )
        surface.DrawTexturedRect( 0, 0, w, h )
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cdd0b1d1a6df05999ab1623abdbc4afa3f55feb2df2cf31561d3f4e3d025443

        surface.SetDrawColor( AWLicense.Colors["white"] )
        surface.SetMaterial( AWLicense.Materials["logo"] )
        surface.DrawTexturedRect( w/2-((W*0.46508)/2), h*0.011, W*0.46508, H*0.0821947 )

        draw.DrawText(IsValid(AWLPanel) and AWLicense.Theory[tonumber(AWLicense.Variables["AWLTheoryId"])]["Questions"][AWLicense.Variables["AWLQuestionId"]]["Statement"] or AWLText, "awl_font_17", w/2, h*0.16, Color(200,200,200,AWLLerp2), TEXT_ALIGN_CENTER)
        draw.DrawText(AWLicense.GetSentence("wep"), "awl_font_16", w*0.0155, h*0.231, AWLicense.Colors["red200"], TEXT_ALIGN_LEFT)
        draw.DrawText(AWLicense.GetSentence("license"), "awl_font_16", w*0.0785, h*0.231, AWLicense.Colors["white200"], TEXT_ALIGN_LEFT)
    end    

    AWLPanel = vgui.Create("DPanel", AWLBaseFrame) 
    AWLPanel:SetSize(W*0.794, H*0.793)
    AWLPanel:SetPos(PosX, PosY)
    AWLPanel.Paint = function(self,w,h) 
        surface.SetDrawColor( Color(255,255,255,AWLLerp) )
        surface.SetMaterial( AWLicense.Materials["back"] )
        surface.DrawTexturedRect( w/2-W*0.237/2, H*0.24, W*0.237, H*0.492 )
    end   
    
    AWLHTML = vgui.Create("DHTML", AWLPanel)
    AWLHTML:SetSize(W*0.2124, H*0.2245)
    AWLHTML:SetPos((AWLPanel:GetWide()/2)-W*0.2126/2, H*0.265)
    timer.Simple(0.1, function()
        if IsValid(AWLHTML) then 
            AWLHTML:SetHTML([[<img src="]]..AWLicense.Theory[AWLicense.Variables["AWLTheoryId"]]["Questions"][AWLicense.Variables["AWLQuestionId"]]["Image"]..[[" style="width: 100%; height: 100%;]].."opacity: "..(AWLLerp/100)..[["><style>html {overflow: hidden}</style>]]) 
        end 
    end ) 

    AWLDScroll = vgui.Create("DScrollPanel", AWLPanel)
    AWLDScroll:SetSize(W*0.205, H*0.18)
    AWLDScroll:SetPos(W/2-W*0.205, H*0.495)
    AWLDScroll.Paint = function() end 
    AWLDScroll.OnRemove = function() AWLHTML:Remove() end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765
    
    local AWLNext = vgui.Create("DButton", AWLPanel)
    AWLNext:SetSize(W*0.075,H*0.03)
    AWLNext:SetPos(AWLPanel:GetWide()/2 - AWLNext:GetWide()/2, AWLPanel:GetTall()*0.87)
    AWLNext:SetFont("awl_font_10")
    AWLNext.Paint = function(self,w,h)
        AWLNext:SetText(AWLicense.GetSentence("next").." ( "..AWLicense.Variables["AWLQuestionId"].." / "..#AWLicense.Theory[AWLicense.Variables["AWLTheoryId"]]["Questions"].." )")

        AWLNext:SetTextColor(Color(255,255,255,AWLLerp))
        draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and Color(166, 59, 57, AWLLerp) or Color(146, 59, 57, AWLLerp))
    end 
    AWLNext.DoClick = function()
        if not isnumber(AWLicense.Variables["AWLQuestionId"]) or not isstring(AWLicense.Variables["AWLResponse"]) or not isnumber(AWLicense.Variables["AWLResponseId"]) then return end 
        net.Start("AWL:MainComputer")
            net.WriteUInt(3, 5)
            net.WriteUInt(AWLicense.Variables["AWLQuestionId"], 32)
            net.WriteString(AWLicense.Variables["AWLResponse"])
            net.WriteUInt(AWLicense.Variables["AWLResponseId"], 5)
        net.SendToServer()
    end 

    local AWLClose = vgui.Create("DButton", AWLPanel)
    AWLClose:SetSize(W*0.071,H*0.08)
    AWLClose:SetPos(AWLPanel:GetWide()*0.9, AWLPanel:GetTall()*0.016)
    AWLClose:SetText(AWLicense.GetSentence("close"))
    AWLClose:SetTextColor(AWLicense.Colors["white"])
    AWLClose:SetFont("awl_font_9")
    AWLClose.Paint = function(self,w,h)
        draw.RoundedBox(8, 0, 0, w, h, AWLicense.Colors["red166"])
    end 
    AWLClose.DoClick = function()
        AWLFrame:Remove()
        AWLPanel:Remove()
        AWLText = ""
        net.Start("AWL:MainComputer")
            net.WriteUInt(2, 5)
        net.SendToServer()
    end 
end 

function AWLicense.PracticeHud()
    local TimeStart = CurTime() + 3 
    local TimePractice = CurTime() + 3 + AWLicense.TimePractice
    surface.PlaySound(AWLicense.Sounds["sound02"])

    local DFrame = vgui.Create("DFrame")
    DFrame:SetSize(ScrW(), ScrH()*0.2)
    DFrame:SetTitle("")
    DFrame:ShowCloseButton(false)
    DFrame.Paint = function(self,w,h)
        draw.RoundedBox(0, 0, 0, w, h, AWLicense.Colors["black100"])
        draw.DrawText(AWLicense.GetSentence("practice"), "awl_font_8", w/2, h*0.1, AWLicense.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        if math.Round(TimeStart-CurTime(), 0) >= 0 then 
            draw.DrawText(AWLicense.GetSentence("teststart").." "..math.Round(TimeStart-CurTime(), 0).." "..AWLicense.GetSentence("seconds"), "awl_font_13", w/2, h*0.5, AWLicense.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif math.Round(TimePractice-CurTime(), 0) >= 0 then 
            draw.DrawText(AWLicense.GetSentence("time").." "..math.Round(TimePractice-CurTime(),0).." "..AWLicense.GetSentence("seconds"), "awl_font_12", w/2, h*0.5, AWLicense.Colors["red20020"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.DrawText("[ "..AWLicense.GetSentence("targettouch").." : "..AWLicense.Variables["awl_score"].." ]", "awl_font_12", w/2, h*0.7, AWLicense.Colors["white"], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else 
            DFrame:Remove()
            RunConsoleCommand("stopsound")
        end 
    end 
    timer.Simple((AWLicense.TimePractice*80/100), function()
        surface.PlaySound(AWLicense.Sounds["sound01"])
    end )

    LocalPlayer():SetNoDraw(false)
end

local License 
function AWLicense.WeaponLicense(ply)
    local W,H = ScrW(), ScrH()
    if IsValid(License) then return end 
    License = vgui.Create("DFrame")
    License:SetSize(W*0.285, H*0.245)
    License:Center()
    License:SetTitle("")
    License:ShowCloseButton(false)
    License.Paint = function(self,w,h)
        surface.SetMaterial(AWLicense.Materials["card"])
        surface.SetDrawColor(AWLicense.Colors["white"])
        surface.DrawTexturedRect(0, 0, w, h)

        draw.SimpleText(AWLicense.GetSentence("namelicense"), "awl_font_1", w/2, h*0.02, AWLicense.Colors["whitegray220"], TEXT_ALIGN_CENTER)
        draw.SimpleText("ID : "..(ply:SteamID64() or ""), "awl_font_3", w*0.3, h*0.27, AWLicense.Colors["black"], TEXT_ALIGN_LEFT)
        draw.SimpleText((ply:Name() or ""), "awl_font_3", w*0.3, h*0.38, AWLicense.Colors["black"], TEXT_ALIGN_LEFT)

        for i=1, 4 do 
            surface.SetMaterial(AWLicense.Theory[i]["Icon"])
            surface.SetDrawColor(AWLicense.Colors["white"])
            surface.DrawTexturedRect(i < 3 and W*0.085 or W*0.195, H*0.08 + (i < 3 and i*H*0.045 or i*H*0.045-H*0.091), W*0.025, W*0.025)
        end  
    end 

    for i=1, 4 do 
        local DButton = vgui.Create("DButton", License)
        DButton:SetSize(W*0.012, W*0.012)
        DButton:SetPos(i < 3 and W*0.12 or W*0.235, i < 3 and H*0.0845+i*H*0.05 or H*-0.015+i*H*0.05 )
        DButton:SetFont("awl_font_4")
        DButton.Paint = function() 
            DButton:SetText(AWLicense.CheckLicense(AWLicense.Theory[i]["Name"], "practice", ply) and "☑" or "☒")
            DButton:SetTextColor(AWLicense.CheckLicense(AWLicense.Theory[i]["Name"], "practice", ply) and AWLicense.Colors["green"] or AWLicense.Colors["red"])
        end 
        DButton.DoClick = function()
            net.Start("AWL:License")
                net.WriteUInt(i, 5)
                net.WriteEntity(ply)
            net.SendToServer()
        end 
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

    local AWLModel = vgui.Create( "ModelImage", License )
    AWLModel:SetSize(W*0.066, W*0.066)
    AWLModel:SetPos(W*0.02, H*0.07)
    AWLModel:SetModel(ply:GetModel())

    local AWLClose = vgui.Create("DButton", License)
    AWLClose:SetSize(W*0.02, W*0.02)
    AWLClose:SetPos(License:GetWide()*0.9, H*0.0065)
    AWLClose:SetText("X")
    AWLClose:SetFont("awl_font_3")
    AWLClose:SetTextColor(AWLicense.Colors["whitegray220"])
    AWLClose.Paint = function() end 
    AWLClose.DoClick = function()
        AWLText = ""
        License:Remove()
    end 
end

local function ResultTest(bool)
    local AWLLerp2, ColorLerp2, Wait = 0, 255, true
    if IsValid(AWLPanel) then AWLPanel:Remove() end 
    
    local AWLPanel = vgui.Create("DPanel", AWLFrame)
    AWLPanel:SetSize(W*0.38, H*0.6)
    AWLPanel:SetPos(AWLFrame:GetWide()/2-W*0.34/2,H*0.25)
    AWLPanel.Paint = function(self,w,h)
        AWLLerp2 = Lerp( FrameTime()*5, AWLLerp2, ColorLerp2 )
        if Wait then 
            draw.DrawText(AWLicense.GetSentence("wait"), "awl_font_7", w/2, h*0.15, Color(200,200,200,AWLLerp2), TEXT_ALIGN_CENTER)
            surface.SetDrawColor( Color(255,255,255,AWLLerp2) )
            surface.SetMaterial( AWLicense.Materials["load"] )
            surface.DrawTexturedRect( w/2-w*0.25/2, h*0.25, w*0.25, w*0.25 )
        end 
    end 
    timer.Simple(3, function()
        if IsValid(AWLPanel) then AWLPanel:Remove() end 
        ColorLerp2 = 0 
        timer.Simple(0.2, function()
            if not IsValid(AWLFrame) then return end 
            AWLLerp, ColorLerp1 = 0,255
            
            local AWLResult = vgui.Create("DPanel", AWLFrame)
            AWLResult:SetSize(W*0.3,H*0.52)
            AWLResult:SetPos(AWLFrame:GetWide()/2-W*0.3/2,H*0.23)
            AWLResult.Paint = function(self,w,h)
                AWLLerp = Lerp( FrameTime()*5, AWLLerp, ColorLerp1 )
                
                surface.SetDrawColor( Color(255,255,255,AWLLerp) )
                surface.SetMaterial( AWLicense.Materials["finish_"..AWLicense.Variables["AWLTheoryId"]]  )
                surface.DrawTexturedRect( 0, 0, w, h )
                
                surface.SetDrawColor( Color(255,255,255,AWLLerp) )
                surface.SetMaterial( bool and AWLicense.Materials["valid"] or AWLicense.Materials["refuse"] )
                surface.DrawTexturedRect( W*0.063, H*0.35, W*0.07, H*0.09 )
            end 
            
            local AWLLeave = vgui.Create("DButton", AWLResult)
            AWLLeave:SetSize(W*0.06, H*0.03)
            AWLLeave:SetPos(AWLResult:GetWide()/1.95-W*0.06/2, AWLResult:GetTall()*0.84)
            AWLLeave:SetText(AWLicense.GetSentence("leave"))
            AWLLeave:SetFont("awl_font_11")
            AWLLeave:SetTextColor(AWLicense.Colors["black200"])
            AWLLeave.Paint = function() end 
            AWLLeave.DoClick = function()
                if IsValid(AWLFrame) then AWLFrame:Remove() end 
            end 
            AWLText = bool and AWLicense.GetSentence("congratulation") or AWLicense.GetSentence("fail")
        end) 
    end)
    ColorLerp1 = 0
end 

net.Receive("AWL:MainComputer", function()
    local UInt = net.ReadUInt(5)
    if UInt == 1 then 
        local ent = net.ReadEntity()
        AWLicense.OpenMenu(ent, ScrW()*0.1, ScrH()*0.06, ScrW()*1, ScrH()*1, true)
    elseif UInt == 2 then 
        local tbl = net.ReadTable()
        AWLicense.StartTest(tbl)
        AWLActualize(tbl)
    elseif UInt == 3 then 
        if IsValid(AWLFrame) then AWLFrame:Remove() end 
    elseif UInt == 4 then 
        local tbl = net.ReadTable()
        AWLActualize(tbl)
        AWLicense.Variables["AWLQuestionId"] = AWLicense.Variables["AWLQuestionId"] + 1 
        AWLicense.Variables["AWLResponseId"] = nil 
        AWLHTML:SetHTML([[<img src="]]..AWLicense.Theory[AWLicense.Variables["AWLTheoryId"]]["Questions"][AWLicense.Variables["AWLQuestionId"]]["Image"]..[[" style="width: 100%; height: 100%;]].."opacity: 1"..[["><style>html {overflow: hidden}</style>]]) 
    elseif UInt == 5 then 
        local bool = net.ReadBool()
        ResultTest(bool)
        lerpStart = SysTime()
        lerpColor = 0
        lerpColor2 = 255
        timer.Simple(1, function()
            if IsValid(AWLDScroll) then 
                AWLDScroll:Remove()
            end 
        end)
    end 
end) 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

net.Receive("AWL:Practice", function() 
    if IsValid(AWLBaseFrame) then AWLBaseFrame:Remove() end 
    hook.Remove("CalcView", "AWLCalcView")
    AWLicense.PracticeHud()
end)

net.Receive("AWL:License", function()
    local ply = net.ReadEntity()
    AWLicense.WeaponLicense(ply)
end)

