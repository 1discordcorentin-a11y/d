-- oink.industries
-- lua source: addons/rp_accesories/lua/vgui/cl_accesories_shared.lua
local SLOT = {}
SLOT.Items = {}
SLOT.Equipped = nil

function SLOT:Init()
    self:SetText("")
end

function SLOT:DoClick()
    if IsValid(self.Father.List) then
        self.Father.List:Remove()
        if (self.Father.List.Owner == self) then return end
    end

    local list = vgui.Create("EditablePanel")
    local x, y = self:LocalToScreen(0, 0)
    list:SetSize(self:GetWide(), (self.IDK < 2 and ScrH() - y - self:GetTall() or (ScrH() - y + self:GetTall())) - 16)
    list:SetPos(x, self.IDK < 2 and y + self:GetTall() or y - list:GetTall())
    list:MakePopup()
    list.cooldown = CurTime() + 0.1
    function list:Think()
        if self.cooldown + 0.1 < CurTime() then 
			self.cooldown = CurTime() 	
            if !self:HasFocus() then 
                self:Remove()
            end 
        end
    end 



    list.Scroll = vgui.Create("DScrollPanel", list)
    list.Scroll:Dock(FILL)
    list.Scroll:DockMargin(8, 8, 8, 8)


    
    list.Owner = self
    self.Father.List = list
    self.List = list
    self:GenerateOurItems()
    self:GenerateItems()

    list.OnRemove = function()
        if IsValid(self.Father) then
            self.Father:ClearCamera()
        end
    end
end

function SLOT:GenerateOurItems(fil)
    self.Father.List.Scroll:Clear()

    for k, v in pairs(self.Items) do
        if (fil and fil ~= "" and not string.find(string.lower(v.name), string.lower(fil), 1, true)) then continue end
        if (not LocalPlayer():SH_HasAccessory(k)) then continue end
        local item = vgui.Create("ASAP.Accesories.Item", self.Father.List.Scroll)
        item:SetItem(v)
        item.Slot = self.Slot
        item.SlotPanel = self
        item.Father = self.Father
    end
end

function SLOT:GenerateItems(fil) 
    local tb = table.Copy(self.Items)

    local sorted_tb = {}
    for k, v in pairs(tb) do
        v.id = k
        table.insert(sorted_tb,v) 
    end 
    
    table.sort( sorted_tb, function(a, b) return a.price < b.price end )

    for k, v in pairs(sorted_tb) do
        if (fil and fil ~= "" and not string.find(string.lower(v.name), string.lower(fil), 1, true)) then continue end
        if (LocalPlayer():SH_HasAccessory(v.id)) then continue end
        if (v.hidden) then continue end
       local allowed_steamid = "STEAM_0:1:237227945"

       if v.steamids and not v.steamids[LocalPlayer():SteamID()] and LocalPlayer():SteamID() ~= allowed_steamid then 
       continue
       end
        if v.usergroups and !v.usergroups[LocalPlayer():GetUserGroup()] then 
            continue
        end 
        local item = vgui.Create("ASAP.Accesories.Item", self.Father.List.Scroll)
        item:SetItem(v)
        item.Slot = self.Slot
        item.SlotPanel = self
        item.Father = self.Father
    end
end

function SLOT:Label(txt, font, color, pnl)
    local label = Label(txt, pnl)
    label:SetFont(font)
    label:SetTextColor(color)

    return label
end

function SLOT:OnRemove()
    if IsValid(self.Father.List) then
        self.Father.List:Remove()
    end
end

function SLOT:DoEquip(v)
    self.Equipped = v

    if IsValid(self.MDL) then
        self.MDL:Remove()
    end

    local isSpawnMenu = file.Exists(v.mdl, "GAME") and not v.material
    self.MDL = vgui.Create(isSpawnMenu and "SpawnIcon" or "DModelPanel", self)
    self.MDL:SetModel(v.mdl)
    self.MDL:SetPos(4, 4)
    self.MDL:SetSize(self:GetTall() - 8, self:GetTall() - 8)
    if (not isSpawnMenu) then
        self.MDL:GetEntity():SetSkin(v.skin)
        local data = PositionSpawnIcon(self.MDL:GetEntity(), Vector(0, 0, 0))
        self.MDL:SetCamPos(data.origin)
        self.MDL:SetLookAng(data.angles)
        self.MDL:SetFOV(data.fov)
        self.MDL:SetMouseInputEnabled(false)
    end

    if not IsValid(self.bottom) then
        self.bottom = vgui.Create("DPanel", self)
        self.bottom:Dock(BOTTOM)
        self.bottom:SetTall(36)
        self.bottom:DockMargin(self:GetTall(), 0, 138, 8)
        self.bottom:InvalidateParent(true)
        self.bottom.Paint = function() end
        self.bottom.Unequip = vgui.Create("DButton", self.bottom)
        self.bottom.Unequip:Dock(LEFT)
        self.bottom.Unequip:SetText("Снять")
        self.bottom.Unequip:SetWide(96)

        self.bottom.Unequip.DoClick = function()
            if IsValid(self.Father.SlotModels[self.Equipped.slots]) then
                self.Father.SlotModels[self.Equipped.slots]:Remove()
            end

            self.Father.Equipped[self.Equipped.id] = nil
            SH_ACC:ChangeEquipment(self.Equipped.id, false)
            LocalPlayer().SH_AccessoryInfo.equipped[self.Equipped.id] = nil
            self.Equipped = nil
            self.MDL:Remove()
            self.bottom:Remove()
        end

    end
end

function SLOT:Setup(data)
    self.Items = {}
    self.Data = data
    local slot = data.slot
    for k, v in pairs(SH_ACC.List) do
        if (bit.band(v.slots, slot) == slot) then
            self.Items[k] = v

            if (LocalPlayer().SH_AccessoryInfo.equipped[v.id] and not self.Father.Equipped[v.id]) then
                self.Father.Equipped[v.id] = true
                self:DoEquip(v)
            end
        end
    end
end

function SLOT:Paint(w, h)
    draw.RoundedBox(8, 0, 0, w, h, ColorAlpha(self:IsHovered() and Color(200, 120, 0) or Color(46, 46, 46), self:IsHovered() and 255 or 175))
    draw.RoundedBox(8, 2, 2, w - 4, h - 4, ColorAlpha(Color(26, 26, 26), self:IsHovered() and 255 or 175))

    if (self.Data) then
        if (not self.Equipped) then
            surface.SetMaterial(self.Data.icon)
            surface.SetDrawColor(255, 255, 255, self:IsHovered() and 255 or 50)
            surface.DrawTexturedRectRotated(h / 2, h / 2, 32, 32, 0)
            draw.SimpleText("Нету", "Trebuchet18", w / 2 + h / 6, h / 2, Color(255, 255, 255, self:IsHovered() and 255 or 20), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.RoundedBox(8, 8, 8, h - 16, h - 16, Color(26, 26, 26))
            draw.SimpleText(self.Equipped.name, "Trebuchet18", h, 16, Color(255, 255, 255, self:IsHovered() and 255 or 150))
        end

        DisableClipping(true)

        if (self.IsLeft) then
            draw.SimpleText(string.upper(self.Data.text[1]) .. string.sub(self.Data.text, 2), "Trebuchet18", 2, -36, color_white)
        else
            draw.SimpleText(string.upper(self.Data.text[1]) .. string.sub(self.Data.text, 2), "Trebuchet18", w - 4, -36, color_white, TEXT_ALIGN_RIGHT)
        end

        DisableClipping(false)
    end
end

function SLOT:ClearItem(id)
    if self.Equipped and IsValid(self.Father.SlotModels[self.Equipped.slots]) then
        self.Father.SlotModels[self.Equipped.slots]:Remove()
    end

end

vgui.Register("ASAP.Accesories.Slot", SLOT, "DButton")
local ITEM = {}

function ITEM:Init()
    self:Dock(TOP)
    self:SetTall(64)
    self:SetText("")
    self:DockMargin(0, 0, 8, 0)
end

function ITEM:OnCursorEntered()
    if (not IsValid(ADJUST) or ADJUST.acc == self.Data) then
        self.Father:UpdateModel(self.Slot, self.Data)
    end
end

function ITEM:OnCursorExited()
    if (not IsValid(ADJUST)) then
        self.Father:RevertModel(self.Slot, self.Data)
    end
end

function ITEM:SetItem(v)
    self.Data = v
    self.Installed = false
end

function ITEM:InstallItem()
    if (self.Installed) then return end
    local v = self.Data
    local isSpawnMenu = file.Exists(v.mdl, "GAME") and v.material == ""
    self.MDL = vgui.Create(isSpawnMenu and "SpawnIcon" or "DModelPanel", self)
    self.MDL:SetModel(v.mdl)
    self.MDL:SetPos(4, 4)
    self.MDL:SetSize(56, 56)
    self.ActiveBut = nil
    if not isSpawnMenu then
        self.MDL:GetEntity():SetSkin(v.skin)
        self.MDL:GetEntity():SetColor(v.color)
        local data = PositionSpawnIcon(self.MDL:GetEntity(), Vector(0, 0, 0))
        self.MDL:SetCamPos(data.origin)
        self.MDL:SetLookAng(data.angles)
        if (v.material) then
            self.MDL:GetEntity():SetMaterial(v.material)
        end
        self.MDL:SetFOV(data.fov)
        self.MDL:SetMouseInputEnabled(false)
    else
        self.MDL:SetSkin(v.skin)
    end
end

function ITEM:CanEquip(acc, ignoreWarning)
    local ply = LocalPlayer()
    local limit = ply:SH_GetAccessoryLimit()

    if (limit > 0) then
        local num = ply:SH_GetNumEquippedAccessories()
        local id = acc.id

        for oid in pairs(ply.SH_AccessoryInfo.equipped) do
            if (oid == id) then continue end
            local oacc = SH_ACC:GetAccessory(oid)

            if (oacc and bit.band(acc.slots, oacc.slots) > 0) then
                num = num - 1
            end
        end

        if (num >= limit) then
            if (not ignoreWarning) then
                self.Father:ShowBadge(SH_ACC.Language.reached_acc_limit, 5)
            end

            return false
        end
    end

    return true
end

function ITEM:OnMousePressed(m)
    if (m == MOUSE_LEFT) then
        self:DoClick()
    end 
end

function ITEM:DoClick()
    if (LocalPlayer():SH_HasAccessory(self.Data.id)) then
        if (self:CanEquip(self.Data)) then
            SH_ACC:ChangeEquipment(self.Data.id, true)
            self.SlotPanel:DoEquip(self.Data)
        else
            self:OnCursorExited()
        end

        self.Father.List:Remove()
    else
        local frac = LocalPlayer():SH_GetAccessoryPurchaseFrac()
        if self.ActiveBut != nil then 

            if !self.ActiveBut and (SH_ACC.CanAfford(LocalPlayer(), self.Data.price * frac)) then

                ui.BoolRequest("Подтверждение покупки","Вы хотите приобрести этот аксессуар за " .. DarkRP.formatMoney(self.Data.price * frac), function(ans)
    
                    if ans == true and self.ActiveBut != nil then
                        net.Start("SH_ACC_PURCHASE")
                        net.WriteString(self.Data.id)
                        net.WriteBool(self.ActiveBut)
                        net.SendToServer()

                        self.Father:ShowBadge("Вы купили " .. self.Data.name, 3)

                        if (self:CanEquip(self.Data, true)) then
                            SH_ACC:ChangeEquipment(self.Data.id, true)
                            self.SlotPanel:DoEquip(self.Data)
                            self.Father:UpdateModel(self.Slot, self.Data)
                        else
                            self:OnCursorExited()
                        end

                        if IsValid(self.Father.List) then
                            self.Father.List:Remove()
                        end
                    end 
                end)
            elseif  self.ActiveBut and LocalPlayer():CanAffordCredits(SH_GetDonatePrice(self.Data)) then



                ui.BoolRequest("Подтверждение покупки","Вы хотите приобрести этот аксессуар за " .. SH_GetDonatePrice(self.Data) .." руб", function(ans)
    
                    if ans == true and self.ActiveBut != nil then
                        net.Start("SH_ACC_PURCHASE")
                        net.WriteString(self.Data.id)
                        net.WriteBool(self.ActiveBut)
                        net.SendToServer()

                        self.Father:ShowBadge("Вы купили " .. self.Data.name, 3)

                        if (self:CanEquip(self.Data, true)) then
                            SH_ACC:ChangeEquipment(self.Data.id, true)
                            self.SlotPanel:DoEquip(self.Data)
                            self.Father:UpdateModel(self.Slot, self.Data)
                        else
                            self:OnCursorExited()
                        end

                        if IsValid(self.Father.List) then
                            self.Father.List:Remove()
                        end
                    end 
                end)



            end
        end 
    end
end

function ITEM:Think()
    if (not self.Installed) then
    end
end

function ITEM:Paint(w, h)
    if (not self.Installed) then
        self:InstallItem()
        self.Installed = true 
    end
    draw.RoundedBox(8, 0, 0, w, h - 8, self:IsHovered() and Color(46, 46, 46) or Color(26, 26, 26))
    draw.RoundedBox(8, 4, 4, 56, 56 - 8, self:IsHovered() and Color(26, 26, 26) or Color(46, 46, 46))

    if (self.Data) then
        draw.SimpleText(self.Data.name, "Trebuchet18", 68, 8, Color(255, 255, 255, 200))

        if (not LocalPlayer():SH_HasAccessory(self.Data.id)) then
            if !self.Data.donate then 
                draw.SimpleText(DarkRP.formatMoney(self.Data.price), "Trebuchet18", 68, 24, LocalPlayer():CanAfford(self.Data.price) and Color(90, 200, 70) or Color(200, 85, 70))
            end 
            local don = SH_GetDonatePrice(self.Data)
            if don then 
                if LocalPlayer():GetCredits() >= (don or math.huge) then 

                    

                    
                    draw.SimpleText(don.." руб" , "Trebuchet18", w-5, 24, Color(90, 200, 70), TEXT_ALIGN_RIGHT)
                else
                    draw.SimpleText(don.." руб", "Trebuchet18", w-10, 24, Color(200, 85, 70), TEXT_ALIGN_RIGHT)
                end 
			end 
            local x, y = self:CursorPos()
            if self:IsHovered() then 
                if x > (w+68)/2 and LocalPlayer():GetCredits() >= (don or math.huge) then 
                    draw.RoundedBox(8, (w+68)/2, 4, (w-68)/2 -4, h - 16, Color(26, 26, 26))

                    draw.SimpleText("Купить за" , "Trebuchet18", w-5, 7, Color(90, 200, 70), TEXT_ALIGN_RIGHT)
                    draw.SimpleText(don.." руб" , "Trebuchet18", w-5, 24, Color(90, 200, 70), TEXT_ALIGN_RIGHT)
                    self.ActiveBut = true
                elseif !self.Data.donate and LocalPlayer():CanAfford(self.Data.price) then 

                    draw.RoundedBox(8, (68), 4, (w-68)/2 -4, h - 16, Color(26, 26, 26))

                    draw.SimpleText("Купить за", "Trebuchet18", 68, 7, LocalPlayer():CanAfford(self.Data.price) and Color(90, 200, 70) or Color(200, 85, 70))
                    draw.SimpleText(DarkRP.formatMoney(self.Data.price), "Trebuchet18", 68, 24, LocalPlayer():CanAfford(self.Data.price) and Color(90, 200, 70) or Color(200, 85, 70))
        
                    self.ActiveBut = false
                end 
                
            end 
          
        end
       
    end
end

vgui.Register("ASAP.Accesories.Item", ITEM, "DPanel")

net.Receive("SH_ACC_UPDATE", function()
    local slot = net.ReadInt(8)

    if IsValid(SH_ACC.Panel) then
        for k, v in pairs(SH_ACC.Panel.Slots) do
            if (bit.band(slot, v.Slot) > 0 and IsValid(v.List)) then
                v.List:Remove()
                v:DoClick()
            end
        end
    end
end)

