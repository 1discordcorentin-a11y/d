-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/advanced_weapon_license/client/cl_admin.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

local function W(x) return x/1920*ScrW() end
local function H(y) return y/1080*ScrH() end

local AWLFrame, AWLModifyFrame, AWLQuestionFrame, AWLQuest
local AWLIDChoose = AWLIDChoose or 1 
local AWLTable = AWLTable or {}

local function AWLDtextEntryFocus(Panel, Text)
    Panel.AWLText = Text
    Panel.OnGetFocus = function(self)
        if self:GetValue() == self.AWLText then
            self:SetValue("")
        end
    end
    Panel.OnLoseFocus = function(self)
        if self:GetText() == "" then  
            self:SetText(self.AWLText)
        end
    end 
end 

function AWLicense.AdminMenu()
    if not AWLicense.AdminRank[LocalPlayer():GetUserGroup()] then return end 
    
    if IsValid(AWLFrame) then AWLFrame:Remove() end 
    AWLFrame = vgui.Create("DFrame")
    AWLFrame:SetSize(W(1100), H(650))
    AWLFrame:SetTitle("")
    AWLFrame:SetDraggable(false)
    AWLFrame:ShowCloseButton(false)
    AWLFrame:Center()
    AWLFrame:MakePopup()
    AWLFrame.Paint = function(self,w,h)
        draw.RoundedBoxEx(8, W(300), 0, w-W(300), h, AWLicense.Colors["whitegray239"], false, true, false, true)
        draw.RoundedBoxEx(8, 0, 0, W(300), h, AWLicense.Colors["white"], true, false, true, false)
        draw.SimpleText(AWLicense.GetSentence("configuration"), "awl_font_1", W(150), H(70/2), AWLicense.Colors["red223"], 1, 1)
    end

    local AWLScroll = vgui.Create("DScrollPanel", AWLFrame)
    AWLScroll:SetSize(W(280), H(400))
    AWLScroll:GetVBar():SetSize(0,0)
    AWLScroll:SetPos(W(10), H(70))

    for k,v in pairs(AWLicense.Theory) do 
        local AWLButton = vgui.Create("DButton", AWLScroll) 
        AWLButton:SetSize(0, H(60))
        AWLButton:Dock(TOP)
        AWLButton:SetText(v.Name)
        AWLButton:SetFont("awl_font_20")
        AWLButton.Paint = function(self,w,h)
            draw.RoundedBox(0,0,h-2,w,1,AWLicense.Colors["black100100"])
            AWLButton:SetText(v.Name)
            if AWLIDChoose == k then 
                AWLButton:SetTextColor(AWLicense.Colors["red223"])
            else 
                AWLButton:SetTextColor(AWLicense.Colors["gray150"])
            end 
        end 
        AWLButton.DoClick = function()
            AWLIDChoose = k 
            AWLQuest:Clear()
            AWLQuest:SetText(AWLicense.GetSentence("chooseQuestion"))
            for k,v in pairs(AWLicense.Theory[AWLIDChoose]["Questions"]) do
                if v.Base != true then  
                    AWLQuest:AddChoice(v.Statement)
                end 
            end 
            AWLicense.ModifyTest()
        end 
    end 

    local AWLEdit = vgui.Create("DButton", AWLFrame)
    AWLEdit:SetSize(W(50), H(50))
    AWLEdit:SetPos(W(305), H(5))
    AWLEdit:SetText("")
    AWLEdit.Paint = function(self,w,h)
        draw.RoundedBox(0, 0, 0, w, h, AWLicense.Colors["white"])
        surface.SetDrawColor(AWLicense.Colors["gray150150"])
        surface.SetMaterial(AWLicense.Materials["pen"])
        surface.DrawTexturedRect(W(12.5),H(12.5),W(25),H(25))
    end
    AWLEdit.DoClick = function()
        if IsValid(AWLModifyFrame) then 
            AWLModifyFrame:SlideUp(0.5) 
            timer.Simple(0.5, function() if IsValid(AWLModifyFrame) then AWLModifyFrame:Remove() end end)
        else 
            AWLicense.ModifyTest() 
        end 
    end 

    AWLQuest = vgui.Create("DComboBox", AWLFrame)
    AWLQuest:SetSize(W(730), H(50))
    AWLQuest:SetPos(W(360), H(5))
    AWLQuest:SetText(AWLicense.GetSentence("chooseQuestion"))
    AWLQuest:SetFont("awl_font_19")
    AWLQuest:SetTextColor(AWLicense.Colors["red223"])
    AWLQuest.Paint = function(self,w,h)
        draw.RoundedBoxEx(5, 0, 0, w, h, AWLicense.Colors["white"], false, true, false, true)
    end
    for k,v in ipairs(AWLicense.Theory[AWLIDChoose]["Questions"]) do
        if v.Base != true then  
            AWLQuest:AddChoice(v.Statement, k)
        end 
    end 
    AWLQuest.OnSelect = function(pnl, id)
        AWLicense.CreateQuestion(AWLicense.Theory[AWLIDChoose]["Questions"][id])
    end

    local AWLDelete = vgui.Create("DButton", AWLFrame)
    AWLDelete:SetSize(W(391.5), H(50))
    AWLDelete:SetPos(W(305), H(60))
    AWLDelete:SetText(AWLicense.GetSentence("deleteQuestion"))
    AWLDelete:SetFont("awl_font_19")
    AWLDelete:SetTextColor(AWLicense.Colors["white200"])
    AWLDelete.DoClick = function() end 
    AWLDelete.Paint = function(self,w,h)
        draw.RoundedBox(6,0,0,w,h,self:IsHovered() and AWLicense.Colors["red255"] or AWLicense.Colors["red223"])
    end 
    AWLDelete.DoClick = function()
        AWLQuest:SetText(AWLicense.GetSentence("chooseQuestion"))
        AWLQuest:SetSelected(nil)
        if IsValid(AWLQuestionFrame) then 
            AWLQuestionFrame:SlideUp(0.5) 
            if isnumber(select(2, AWLQuest:GetSelected())) then 
                net.Start("AWL:AdminConfiguration")
                    net.WriteUInt(3,5)
                    net.WriteUInt(AWLIDChoose,5)
                    net.WriteUInt(select(2, AWLQuest:GetSelected()),32)
                net.SendToServer()
            end 
            timer.Simple(0.5, function() if IsValid(AWLQuestionFrame) then AWLQuestionFrame:Remove() end end)
        end 
    end 
    
    local AWLCreate = vgui.Create("DButton", AWLFrame)
    AWLCreate:SetSize(W(391.5), H(50))
    AWLCreate:SetPos(W(698.5), H(60))
    AWLCreate:SetText(AWLicense.GetSentence("createQuestion"))
    AWLCreate:SetFont("awl_font_19")
    AWLCreate:SetTextColor(AWLicense.Colors["white200"])
    AWLCreate.DoClick = function()
        AWLQuest:SetText(AWLicense.GetSentence("chooseQuestion"))
        AWLQuest:SetSelected(nil)
        if IsValid(AWLQuestionFrame) then 
            AWLQuestionFrame:SlideUp(0.5) 
            timer.Simple(0.5, function() if IsValid(AWLQuestionFrame) then AWLQuestionFrame:Remove() end end)
        else 
            AWLicense.CreateQuestion() 
        end 
    end 
    AWLCreate.Paint = function(self,w,h)
        draw.RoundedBox(6,0,0,w,h,self:IsHovered() and AWLicense.Colors["red255"] or AWLicense.Colors["red223"])
    end 

    local AWLClose = vgui.Create("DButton", AWLFrame)
    AWLClose:SetSize(W(280), H(50))
    AWLClose:SetPos(W(10), H(590))
    AWLClose:SetText(AWLicense.GetSentence("close"))
    AWLClose:SetFont("awl_font_19")
    AWLClose:SetTextColor(AWLicense.Colors["white200"])
    AWLClose.DoClick = function()
        AWLFrame:Remove()
    end 
    AWLClose.Paint = function(self,w,h)
        draw.RoundedBox(6,0,0,w,h,self:IsHovered() and AWLicense.Colors["red255"] or AWLicense.Colors["red223"])
    end 
    AWLicense.ModifyTest()
end

function AWLicense.ModifyTest()
    if IsValid(AWLQuestionFrame) then AWLQuestionFrame:Remove() end 
    if IsValid(AWLModifyFrame) then AWLModifyFrame:Remove() end 
    AWLQuest:SetText(AWLicense.GetSentence("chooseQuestion"))

    AWLModifyFrame = vgui.Create("DPanel", AWLFrame)
    AWLModifyFrame:SetSize(W(785),H(525))
    AWLModifyFrame:SetPos(W(305), H(115))
    AWLModifyFrame:SlideDown(0.5)
    AWLModifyFrame.Paint = function() end 

    local AWLScroll = vgui.Create("DScrollPanel", AWLModifyFrame)
    AWLScroll:GetVBar():SetSize(0,0)
    AWLScroll:Dock(FILL)

    local AWLPrice = vgui.Create("DTextEntry", AWLScroll) 
    AWLPrice:SetSize(0, H(55))
    AWLPrice:Dock(TOP)
    AWLPrice:SetText(AWLicense.Theory[AWLIDChoose]["Price"])
    AWLPrice:SetNumeric(true)
    AWLPrice:SetFont("awl_font_19")
    AWLPrice:SetDrawLanguageID( false )
    AWLPrice.Paint = function(self,w,h)
        draw.RoundedBox(5, 0, 0, w, h, AWLicense.Colors["white"])
        self:DrawTextEntryText(AWLicense.Colors["gray150"], AWLicense.Colors["gray150"], AWLicense.Colors["gray150"])
    end
    AWLDtextEntryFocus(AWLPrice," "..AWLicense.GetSentence("licensePrice"))

    local AWLName = vgui.Create("DTextEntry", AWLScroll) 
    AWLName:SetSize(0, H(55))
    AWLName:Dock(TOP)
    AWLName:SetText(AWLicense.Theory[AWLIDChoose]["Name"])
    AWLName:SetFont("awl_font_19")
    AWLName:DockMargin(0,2,0,0)
    AWLName:SetDrawLanguageID( false )
    AWLName.Paint = function(self,w,h)
        draw.RoundedBox(5, 0, 0, w, h, AWLicense.Colors["white"])
        self:DrawTextEntryText(AWLicense.Colors["gray150"], AWLicense.Colors["gray150"], AWLicense.Colors["gray150"])
    end
    AWLDtextEntryFocus(AWLName," "..AWLicense.GetSentence("licenseName"))

    local AWLActivate = vgui.Create("DComboBox", AWLScroll) 
    AWLActivate:SetSize(0, H(55))
    AWLActivate:Dock(TOP)
    AWLActivate:SetText(AWLicense.GetSentence("activateDesactivateLicense"))
    AWLActivate:SetFont("awl_font_19")
    AWLActivate:SetTextColor(AWLicense.Colors["gray150"])
    AWLActivate:DockMargin(0,2,0,0)
    AWLActivate:AddChoice(AWLicense.GetSentence("activateLicense"), 1)
    AWLActivate:AddChoice(AWLicense.GetSentence("desactiveLicense"), 2)
    AWLActivate.Paint = function(self,w,h)
        draw.RoundedBox(5, 0, 0, w, h, AWLicense.Colors["white"])
    end
    AWLActivate:ChooseOption(tonumber(AWLicense.Theory[AWLIDChoose]["Activate"]) == 1 and AWLicense.GetSentence("licenseIsActivate") or AWLicense.GetSentence("licenseIsDisable"), AWLicense.Theory[AWLIDChoose]["Activate"])

    local AWLWeapon = vgui.Create("DComboBox", AWLScroll) 
    AWLWeapon:SetSize(0, H(55))
    AWLWeapon:Dock(TOP)
    AWLWeapon:SetText(AWLicense.GetSentence("chooseWeapon"))
    AWLWeapon:SetFont("awl_font_19")
    AWLWeapon:SetTextColor(AWLicense.Colors["gray150"])
    AWLWeapon:DockMargin(0,2,0,0)
    AWLWeapon.Paint = function(self,w,h)
        draw.RoundedBox(5, 0, 0, w, h, AWLicense.Colors["white"])
    end
    for k,v in pairs(weapons.GetList()) do 
        AWLWeapon:AddChoice(v.PrintName, v.ClassName)
        if v.ClassName == AWLicense.Theory[AWLIDChoose]["WeaponClass"] then 
            AWLWeapon:ChooseOption(v.PrintName)
        end 
    end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5ad33aec4aac76d05cffc36a7a7e0a7f0c48faf25ae23d1dbc1e3cf2df0c5a25

    local AWLGive = vgui.Create("DScrollPanel", AWLScroll) 
    AWLGive:SetSize(0, H(230))
    AWLGive:Dock(TOP)
    AWLGive:DockMargin(0,3,0,0)
    AWLGive:GetVBar():SetSize(0,0)
    AWLGive.Paint = function(self,w,h)
        draw.RoundedBox(5, 0, 0, w, h, AWLicense.Colors["white"])
    end
    for k,v in pairs(player.GetAll()) do 
        local DButton = vgui.Create("DButton", AWLGive)
        DButton:Dock(TOP)
        DButton:SetText(v:Name())
        DButton:SetFont("awl_font_20")
        DButton:SetTextColor(AWLicense.Colors["white200"])
        DButton:DockMargin(3,5,0,0)
        DButton.Paint = function(self,w,h) 
            if AWLicense.CheckLicense(AWLicense.Theory[AWLIDChoose]["Name"], "practice", v) then 
                draw.RoundedBox(5, 0, 0, w-3, h, AWLicense.Colors["green"])
            else 
                draw.RoundedBox(5, 0, 0, w-3, h, AWLicense.Colors["red223200"])
            end 
        end 
        DButton.DoClick = function()
            net.Start("AWL:License")
                net.WriteUInt(AWLIDChoose, 5)
                net.WriteEntity(v)
            net.SendToServer()
        end
    end 
    
    print(select(1, AWLWeapon:GetSelected()))
    local AWLUpdate = vgui.Create("DButton", AWLModifyFrame)
    AWLUpdate:SetSize(W(785), H(50))
    AWLUpdate:SetPos(0, H(474))
    AWLUpdate:SetText(AWLicense.GetSentence("update"))
    AWLUpdate:SetFont("awl_font_19")
    AWLUpdate:SetTextColor(AWLicense.Colors["white200"])
    AWLUpdate.DoClick = function() 
        local TableToSend = {
            ["Price"] = isnumber(tonumber(AWLPrice:GetValue())) and AWLPrice:GetValue() or nil, 
            ["Name"] = (isstring(AWLName:GetText()) && AWLName:GetText() != " "..AWLicense.GetSentence("licenseName")) and AWLName:GetText() or nil, 
            ["Activate"] = isnumber(select(2, AWLActivate:GetSelected())) and select(2, AWLActivate:GetSelected()) or nil, 
            ["WeaponClass"] = isstring(select(2, AWLWeapon:GetSelected())) && select(2, AWLWeapon:GetSelected()) != AWLicense.GetSentence("chooseWeapon") and select(2, AWLWeapon:GetSelected()) or nil, 
        }
        net.Start("AWL:AdminConfiguration")
            net.WriteUInt(1, 5)
            net.WriteUInt(AWLIDChoose, 5)
            net.WriteTable(TableToSend)
        net.SendToServer()

        AWLModifyFrame:SlideUp(0.5)
        AWLQuest:SetSelected(nil)
        timer.Simple(0.5, function() if IsValid(AWLModifyFrame) then AWLModifyFrame:Remove() end end)
    end 
    AWLUpdate.Paint = function(self,w,h)
        draw.RoundedBox(6,0,0,w,h,self:IsHovered() and AWLicense.Colors["red255"] or AWLicense.Colors["red223"])
    end 
end 

local function Response(AWLScroll2, Bool, AWLGoodRep, TblResponse)
    if Bool && #AWLTable < 4 then AWLTable[#AWLTable + 1] = true end 
    AWLGoodRep:Clear()
    AWLGoodRep:SetText(AWLicense.GetSentence("chooseGoodAnswer"))
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 92f345c3b4728531517fbf8e1718d13d5ea191821e27d5e5c74797e367c212bd
    
    for k,v in pairs(AWLTable) do 
        AWLGoodRep:AddChoice(k, k)
        if istable(TblResponse) && isnumber(tonumber(TblResponse["GoodAnswer"])) then AWLGoodRep:ChooseOption(TblResponse["GoodAnswer"], tonumber(TblResponse["GoodAnswer"])) end 
        local AWLRepDpanel = vgui.Create("DPanel", AWLScroll2)
        AWLRepDpanel:SetSize(0, H(50))
        AWLRepDpanel:Dock(TOP)
        AWLRepDpanel:DockMargin(0,5,0,0)
        AWLRepDpanel.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, W(50), h, AWLicense.Colors["white"])
            draw.SimpleText(k, "awl_font_1", W(25), H(25), AWLicense.Colors["gray150150"], 1, 1)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d432b1b59ec095486fc9652104f727d9eaf6412226d18f96dc4abe2260c4844

        local AWLResponse = vgui.Create("DTextEntry", AWLRepDpanel)
        AWLResponse:SetSize(W(672), H(50))
        AWLResponse:SetPos(W(55), 0)
        AWLResponse:SetValue((istable(TblResponse) and TblResponse["Answers"][k] or AWLicense.GetSentence("enterResponse")))
        AWLResponse:SetFont("awl_font_19")
        AWLResponse:SetTextColor(AWLicense.Colors["gray150150"])
        AWLResponse:SetDrawLanguageID(false)
        AWLResponse.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, w, h, AWLicense.Colors["white"])
            self:DrawTextEntryText(AWLicense.Colors["gray150150"], AWLicense.Colors["gray150150"], AWLicense.Colors["gray150150"])
        end
        AWLDtextEntryFocus(AWLResponse, AWLicense.GetSentence("enterResponse"))
        AWLTable[k] = AWLResponse

        local AWLDelete = vgui.Create("DButton", AWLRepDpanel)
        AWLDelete:SetSize(W(50), W(50))
        AWLDelete:SetPos(W(730), 0)
        AWLDelete:SetText("✕")
        AWLDelete:SetTextColor(AWLicense.Colors["gray150150"])
        AWLDelete:SetFont("awl_font_19")
        AWLDelete.Paint = function(self,w,h)
            draw.RoundedBox(0, 0, 0, w, h, AWLicense.Colors["white"])
        end 
        AWLDelete.DoClick = function(self)
            table.remove(AWLTable, k)

            local TblString = {}
            TblString["Answers"] = {}
            for k,v in ipairs(AWLTable) do
                TblString["Answers"][k] = (v:GetText() or "")
            end 

            AWLScroll2:Clear()
            Response(AWLScroll2, nil, AWLGoodRep, TblString)
        end 
    end 
end 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

function AWLicense.CreateQuestion(tbl)
    if IsValid(AWLModifyFrame) then AWLModifyFrame:Remove() end 
    if IsValid(AWLQuestionFrame) then AWLQuestionFrame:Remove() end 
    AWLTable = {}

    AWLQuestionFrame = vgui.Create("DPanel", AWLFrame)
    AWLQuestionFrame:SetSize(W(785), H(525))
    AWLQuestionFrame:SetPos(W(305), H(115))
    AWLQuestionFrame:SlideDown(0.5)
    AWLQuestionFrame.Paint = function() end 

    local AWLScroll = vgui.Create("DScrollPanel", AWLQuestionFrame)
    AWLScroll:SetSize(W(391.5), H(209))
    AWLScroll:GetVBar():SetSize(0,0)
    AWLScroll.Paint = function() end 

    local AWLHTML = vgui.Create( "DHTML" , AWLQuestionFrame )
    AWLHTML:SetSize(W(391.5), H(206))
    AWLHTML:SetPos(W(394.5), 0)
    AWLHTML:SetHTML([[<img src="]].."https://images-ext-2.discordapp.net/external/o0V9qpLpb2NobYoESpmF3vIasvf5TRJCCtMUUnjXF7U/https/cdn.pixabay.com/photo/2015/04/23/22/00/tree-736885__340.jpg"..[[" style="width: 100%; height: 100%"><style>*{margin:0;padding:0}html {overflow: hidden}</style>]])

    local AWLTitle = vgui.Create("DTextEntry", AWLScroll) 
    AWLTitle:SetSize(0, H(50))
    AWLTitle:Dock(TOP)
    AWLTitle:SetText(" "..AWLicense.GetSentence("enterTitle"))
    AWLTitle:SetFont("awl_font_19")
    AWLTitle:SetDrawLanguageID( false )
    AWLTitle.Paint = function(self,w,h)
        draw.RoundedBox(5, 0, 0, w, h, AWLicense.Colors["white"])
        self:DrawTextEntryText(AWLicense.Colors["gray150"], AWLicense.Colors["gray150"], AWLicense.Colors["gray150"])
    end
    AWLDtextEntryFocus(AWLTitle," "..AWLicense.GetSentence("enterTitle"))

    local AWLImage = vgui.Create("DTextEntry", AWLScroll) 
    AWLImage:SetSize(0, H(50))
    AWLImage:Dock(TOP)
    AWLImage:DockMargin(0,3,0,0)
    AWLImage:SetText(" "..AWLicense.GetSentence("imageLink"))
    AWLImage:SetFont("awl_font_19")
    AWLImage:SetDrawLanguageID( false )
    AWLImage.Paint = function(self,w,h)
        draw.RoundedBox(5, 0, 0, w, h, AWLicense.Colors["white"])
        self:DrawTextEntryText(AWLicense.Colors["gray150"], AWLicense.Colors["gray150"], AWLicense.Colors["gray150"])
    end
    AWLImage.OnChange = function(self)
        AWLHTML:SetHTML([[<img src="]]..self:GetText()..[[" style="width: 100%; height: 100%"><style>*{margin:0;padding:0}html {overflow: hidden}</style>]])
    end 
    AWLDtextEntryFocus(AWLImage," "..AWLicense.GetSentence("imageLink"))

    local AWLGoodRep = vgui.Create("DComboBox", AWLScroll) 
    AWLGoodRep:SetSize(0, H(50))
    AWLGoodRep:Dock(TOP)
    AWLGoodRep:DockMargin(0,3,0,0)
    AWLGoodRep:SetText(AWLicense.GetSentence("chooseGoodAnswer"))
    AWLGoodRep:SetFont("awl_font_19")
    AWLGoodRep:SetTextColor(AWLicense.Colors["gray150"])
    AWLGoodRep.Paint = function(self,w,h)
        draw.RoundedBox(5, 0, 0, w, h, AWLicense.Colors["white"])
    end

    local AWLValidate = vgui.Create("DButton", AWLQuestionFrame)
    AWLValidate:SetSize(W(785), H(50))
    AWLValidate:SetPos(0, H(474))
    AWLValidate:SetText(AWLicense.GetSentence("validate"))
    AWLValidate:SetFont("awl_font_19")
    AWLValidate:SetTextColor(AWLicense.Colors["white200"])
    AWLValidate.Paint = function(self,w,h)
        draw.RoundedBox(6,0,0,w,h,self:IsHovered() and AWLicense.Colors["red255"] or AWLicense.Colors["red223"])
    end 
    AWLValidate.DoClick = function() 
        if not isstring(AWLTitle:GetText()) or AWLTitle:GetText() == "" or AWLTitle:GetText() == " "..AWLicense.GetSentence("enterTitle") then AWLicense.Notify(AWLicense.GetSentence("admin01"), 5) return end 
        if not isstring(AWLImage:GetText()) or AWLImage:GetText() == "" or AWLImage:GetText() == " "..AWLicense.GetSentence("imageLink") then AWLicense.Notify(AWLicense.GetSentence("admin02"), 5) return end 
        if not istable(AWLTable) or #AWLTable == 0 then AWLicense.Notify(AWLicense.GetSentence("admin03"), 5) return end 
        if not isnumber(select(2, AWLGoodRep:GetSelected())) then AWLicense.Notify(AWLicense.GetSentence("admin04"), 5) return end 
 
        local TableToSave = {
            ["Image"] = AWLImage:GetText(),
            ["Statement"] = AWLTitle:GetText(),
            ["Answers"] = {
                [1] = IsValid(AWLTable[1]) and AWLTable[1]:GetText() or "",
                [2] = IsValid(AWLTable[2]) and AWLTable[2]:GetText() or "",
                [3] = IsValid(AWLTable[3]) and AWLTable[3]:GetText() or "",
                [4] = IsValid(AWLTable[4]) and AWLTable[4]:GetText() or "",
            },
            ["GoodAnswer"] = select(2, AWLGoodRep:GetSelected()),
        }

        net.Start("AWL:AdminConfiguration")
            net.WriteUInt(2,5)
            net.WriteUInt(AWLIDChoose,5)
            net.WriteTable(TableToSave)
            if isnumber(select(2, AWLQuest:GetSelected())) && AWLQuest:GetText() != AWLicense.GetSentence("chooseQuestion") then 
                net.WriteUInt(select(2, AWLQuest:GetSelected()), 32)
            end 
        net.SendToServer()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cdd0b1d1a6df05999ab1623abdbc4afa3f55feb2df2cf31561d3f4e3d025443

        AWLQuestionFrame:SlideUp(0.5)
        timer.Simple(0.5, function() if IsValid(AWLQuestionFrame) then AWLQuestionFrame:Remove() end  end )  
    end 

    local AWLScroll2 = vgui.Create("DScrollPanel", AWLQuestionFrame)
    AWLScroll2:SetSize(W(785), H(220))
    AWLScroll2:SetPos(0,AWLScroll:GetTall()+H(3))
    AWLScroll2:GetVBar():SetSize(0,0)
    AWLScroll2.Paint = function() end 

    if istable(tbl) then 
        AWLTitle:SetText(tbl["Statement"])
        AWLImage:SetText(tbl["Image"])
        AWLHTML:SetHTML([[<img src="]]..tbl["Image"]..[[" style="width: 100%; height: 100%"><style>*{margin:0;padding:0}html {overflow: hidden}</style>]])
        for k,v in pairs(tbl["Answers"]) do 
            AWLScroll2:Clear()
            Response(AWLScroll2, true, AWLGoodRep, tbl)
        end 
    end 

    local AWLAddQuest = vgui.Create("DButton", AWLScroll) 
    AWLAddQuest:SetSize(0, H(50))
    AWLAddQuest:Dock(TOP)
    AWLAddQuest:DockMargin(0,5,0,0)
    AWLAddQuest:SetText(AWLicense.GetSentence("addReponse"))
    AWLAddQuest:SetTextColor(AWLicense.Colors["white200"])
    AWLAddQuest:SetFont("awl_font_19")
    AWLAddQuest.DoClick = function()
        if #AWLTable >= 4 then return end 

        local TblString = {}
        TblString["Answers"] = {}
        for k,v in ipairs(AWLTable) do
            TblString["Answers"][k] = (v:GetText() or "")
        end 

        AWLScroll2:Clear()
        Response(AWLScroll2, true, AWLGoodRep, TblString)
    end
    AWLAddQuest.Paint = function(self,w,h)
        draw.RoundedBox(6,0,0,w,h,self:IsHovered() and AWLicense.Colors["red255"] or AWLicense.Colors["red223"])
    end 
end

local function ChangeConfigInfo(tbl)
    for id, tbl in pairs(tbl) do 
        for k,v in pairs(tbl) do 
            AWLicense.Theory[id][k] = v
        end
    end 
end 

net.Receive("AWL:AdminConfiguration", function()
    local Uint = net.ReadUInt(5)
    if Uint == 1 then 
        AWLicense.AdminMenu()
    elseif Uint == 2 then 
        local tbl = net.ReadTable() or {}
        ChangeConfigInfo(tbl)
        if IsValid(AWLQuest) && AWLQuest != nil then 
            AWLQuest:Clear()
            AWLQuest:SetText(AWLicense.GetSentence("chooseQuestion"))
            AWLQuest:SetSelected(nil)
            for k,v in pairs(AWLicense.Theory[AWLIDChoose]["Questions"]) do
                if v.Base != true then  
                    AWLQuest:AddChoice(v.Statement, k)
                end 
            end
        end 
    elseif Uint == 3 then 
        local tbl = net.ReadTable()
        for k,v in pairs(tbl) do 
            AWLicense.PlayerLicense[k] = v
        end 
    end     
end ) 

