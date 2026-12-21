-- oink.industries
-- lua source: lua/autorun/moneyrequest.lua
do return end

if SERVER then
    AddCSLuaFile()
else
    local BoxOpen
    local Blocked = {}

    net.Receive("moneyRequest", function()
        local ply = net.ReadEntity()
        if ply:IsValid() and ply:IsPlayer() and not Blocked[ply:SteamID()] and not BoxOpen then
            local amount = net.ReadUInt(32)
            local timeout = net.ReadFloat()
            local title = net.ReadString()
            local id = net.ReadUInt(32)

            surface.PlaySound("plats/elevbell1.wav")
            BoxOpen = true

            local w = vgui.Create("DFrame")
            w.Start = CurTime()
            w.Length = timeout
            w.LastSeconds = 0
            w.Timeout = timeout > 0
            w:SetTitle(title or "Money Request")
            w:SetBackgroundBlur(true)

            function w:Think()
                if not ply:IsValid() then
                    self:Remove()
                elseif self.Timeout then
                    local seconds = math.Round(self.Length - (CurTime() - self.Start))
                    if seconds ~= self.LastSeconds then
                        self.LastSeconds = seconds
                        surface.PlaySound("garrysmod/ui_hover.self.v")
                    end

                    self:SetTitle((title or "Money Request") .. " - " .. (seconds ~= 1 and seconds .. " seconds left" or seconds .. " second left"))

                    if seconds <= 0 then
                        self:Remove()
                        RunConsoleCommand("rp_timeoutmoney", id)
                    end
                end
            end

            w:SetSize(ScrW(), 97)
            w:Center()
            w:ShowCloseButton(false)
            w:MakePopup()

            local a = w:Add("AvatarImage")
            a:SetPos(5, 28)
            a:SetSize(64, 64)
            a:SetPlayer(ply, 64)

            local t = w:Add("DLabel")
            t:SetPos(73, 27)
            t:SetText(ply:Name() .. " is asking you for $" .. amount)
            t:SizeToContents()

            local y = w:Add("DButton")
            y:SetPos(72, 43)
            y:SetSize(0, 30)
            y:SetText("Accept")
            function y:DoClick()
                RunConsoleCommand("rp_acceptmoney", id)
                w:Remove()
            end

            local n = w:Add("DButton")
            n:SetPos(174, 43)
            n:SetSize(0, 30)
            n:SetText("Deny")
            function n:DoClick()
                RunConsoleCommand("rp_denymoney", id)
                w:Remove()
            end

            local c = w:Add("DCheckBoxLabel")
            c:SetPos(72, 77)
            c:SetText("Block " .. ply:Name() .. "'s money requests?")
            c:SetValue(Blocked[ply:SteamID()])
            c:SizeToContents()
            function c:OnChange(value)
                if value then
                    y:SetDisabled(true)
                    Blocked[ply:SteamID()] = true
                else
                    y:SetDisabled(false)
                    Blocked[ply:SteamID()] = nil
                end
            end

            function w:OnRemove()
                BoxOpen = nil
            end

            function w:PerformLayout()
                w.PerformLayout = nil
                local wide = math.max(t:GetWide(), c:GetWide())
                self:SetWide(73 + wide + 5)
                wide = wide / 2
                y:SetWide(wide)
                n:SetWide(wide)
                n.x = y.x + wide + 2
                self:Center()
            end
        end
    end)
end

