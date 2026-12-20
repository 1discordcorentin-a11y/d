-- oink.industries
-- lua source: addons/pulse_epicerie/lua/autorun/client/cl_npc_merchant.lua
--[[---------------------------------------------------------
    Système de PNJ Vendeurs - PULSE
-----------------------------------------------------------]]

if SERVER then return end

-- Configuration de tous tes PNJ
local merchantsConfig = {
    {
        pos = Vector(-5908.724609, 1540.031250, -17.0),
        angles = Angle(1.385583, -92.050919, 0.000000),
        model = "models/player/Group02/male_06.mdl",
        name = "Epicier",
        url = "https://www.epicerie-pulse.fr/epicerie",
        maxDist = 150,
        items = {
            { name = "Couteau", class = "tfa_l4d2mw_knife", price = 165 },
            { name = "Batte", class = "tfa_l4d2mw_bat", price = 230 },
            { name = "Hache", class = "tfa_l4d2mw_fireaxe", price = 220 },
            { name = "Club de Golf", class = "tfa_l4d2mw_golfclub", price = 300 },
            { name = "Crochet", class = "weapon_lockpick_simple", price = 100 },
            { name = "Radio", class = "weapon_pulse_radio", price = 150 },
        }
    },
    {
        pos = Vector(455.968750, 14003.734375, 130.031250),
        angles = Angle(2.773484, -2.984924, 0.000000),
        model = "models/player/Group01/male_07.mdl", -- Modèle différent pour l'épicier (optionnel)
        name = "Epicier",
        url = "https://www.epicerie-pulse.fr/epicerie",
        maxDist = 150,
        items = {
            { name = "Couteau", class = "tfa_l4d2mw_knife", price = 165 },
            { name = "Batte", class = "tfa_l4d2mw_bat", price = 230 },
            { name = "Hache", class = "tfa_l4d2mw_fireaxe", price = 220 },
            { name = "Club de Gold", class = "tfa_l4d2mw_golfclub", price = 300 },
            { name = "Crochet", class = "weapon_lockpick_simple", price = 100 },
            { name = "Radio", class = "weapon_pulse_radio", price = 150 },
        }
    }
}

local spawnedMerchants = {}

local function CreateMerchants()
    for _, data in ipairs(merchantsConfig) do
        if not IsValid(data.entity) then
            local ent = ClientsideModel(data.model, RENDERGROUP_OPAQUE)
            if IsValid(ent) then
                ent:SetPos(data.pos)
                ent:SetAngles(data.angles)
                ent:Spawn()
                
                local seq = ent:LookupSequence("idle_all_01")
                if seq <= 0 then seq = ent:LookupSequence("idle") end
                if seq > 0 then
                    ent:ResetSequence(seq)
                    ent:SetCycle(0)
                end
                
                data.entity = ent
            end
        end
    end
end

hook.Add("InitPostEntity", "SpawnAllMerchants", CreateMerchants)
CreateMerchants()

concommand.Add("newg_respawn_merchants", function()
    for _, data in ipairs(merchantsConfig) do
        if IsValid(data.entity) then data.entity:Remove() end
    end
    CreateMerchants()
    print("[PULSE] Tous les PNJ ont été réinitialisés !")
end)

hook.Add("ShutDown", "RemoveAllMerchants", function()
    for _, data in ipairs(merchantsConfig) do
        if IsValid(data.entity) then data.entity:Remove() end
    end
end)

hook.Add("Think", "Merchants_ThinkAnimation", function()
    for _, data in ipairs(merchantsConfig) do
        if IsValid(data.entity) then
            data.entity:FrameAdvance(FrameTime())
        end
    end
end)

-- Affichage overhead au-dessus des PNJ
hook.Add("PostDrawTranslucentRenderables", "DrawMerchantsOverhead", function()
    local pPos = LocalPlayer():GetPos()

    for _, data in ipairs(merchantsConfig) do
        if IsValid(data.entity) then
            if pPos:DistToSqr(data.pos) <= 500000 then
                local ang = EyeAngles()
                ang:RotateAroundAxis(ang:Forward(), 90)
                ang:RotateAroundAxis(ang:Right(), 90)

                local textPos = data.pos + Vector(0, 0, 75)

                cam.Start3D2D(textPos, Angle(0, ang.y, 90), 0.1)
                    draw.SimpleText(data.name, "DermaLarge", 0, 0, Color(255, 255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 255))
                    draw.SimpleText("[ Appuyez sur E ]", "DermaDefault", 0, 30, Color(200, 200, 200, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 255))
                cam.End3D2D()
            end
        end
    end
end)

-- Menu d'achat dynamique
local function OpenMerchantMenu(merchantData)
    local frame = vgui.Create("DFrame")
    frame:SetSize(600, 450)
    frame:Center()
    frame:SetTitle("")
    frame:SetDraggable(true)
    frame:MakePopup()
    frame:ShowCloseButton(false)

    frame.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(24, 24, 27, 255))
        draw.RoundedBoxEx(8, 0, 0, w, 40, Color(39, 39, 42, 255), true, true, false, false)
        
        draw.NoTexture()
        surface.SetDrawColor(239, 68, 68)
        surface.DrawCircle(20, 20, 6, Color(239, 68, 68))
        surface.SetDrawColor(234, 179, 8)
        surface.DrawCircle(40, 20, 6, Color(234, 179, 8))
        surface.SetDrawColor(34, 197, 94)
        surface.DrawCircle(60, 20, 6, Color(34, 197, 94))
    end

    local closeBtn = vgui.Create("DButton", frame)
    closeBtn:SetText("✕")
    closeBtn:SetPos(565, 8)
    closeBtn:SetSize(25, 25)
    closeBtn:SetFont("DermaDefaultBold")
    closeBtn:SetTextColor(Color(161, 161, 170))
    closeBtn.Paint = function(self, w, h) end
    closeBtn.DoClick = function() frame:Close() end

    local urlBar = vgui.Create("DPanel", frame)
    urlBar:SetPos(90, 8)
    urlBar:SetSize(465, 24)
    urlBar.Paint = function(self, w, h)
        draw.RoundedBox(4, 0, 0, w, h, Color(15, 15, 18, 255))
        draw.SimpleText("🔒  " .. merchantData.url, "DermaDefault", 10, h/2, Color(161, 161, 170), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local contentPanel = vgui.Create("DPanel", frame)
    contentPanel:SetPos(10, 50)
    contentPanel:SetSize(580, 390)
    contentPanel.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Color(18, 18, 20, 200))
        draw.SimpleText(merchantData.name .. " - Boutique", "DermaLarge", 20, 15, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local scroll = vgui.Create("DScrollPanel", contentPanel)
    scroll:SetPos(20, 60)
    scroll:SetSize(540, 315)

    for _, item in ipairs(merchantData.items) do
        local itemPanel = scroll:Add("DPanel")
        itemPanel:Dock(TOP)
        itemPanel:DockMargin(0, 0, 0, 10)
        itemPanel:SetTall(70)
        itemPanel.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Color(30, 30, 35, 255))
        end

        local icon = vgui.Create("DImage", itemPanel)
        icon:SetPos(10, 10)
        icon:SetSize(50, 50)
        local matPath = item.iconMaterial or ("vgui/hud/" .. item.class)
        if matPath ~= "" then icon:SetImage(matPath) end

        local lblName = vgui.Create("DLabel", itemPanel)
        lblName:SetPos(75, 12)
        lblName:SetSize(300, 20)
        lblName:SetText(item.name)
        lblName:SetFont("DermaDefaultBold")
        lblName:SetTextColor(Color(244, 244, 245))

        local lblPrice = vgui.Create("DLabel", itemPanel)
        lblPrice:SetPos(75, 36)
        lblPrice:SetSize(300, 20)
        lblPrice:SetText("Prix : " .. item.price .. " $")
        lblPrice:SetFont("DermaDefault")
        lblPrice:SetTextColor(Color(34, 197, 94))

        local buyBtn = vgui.Create("DButton", itemPanel)
        buyBtn:SetText("Acheter")
        buyBtn:SetPos(430, 17)
        buyBtn:SetSize(95, 36)
        buyBtn:SetFont("DermaDefaultBold")
        buyBtn:SetTextColor(Color(255, 255, 255))
        buyBtn.Paint = function(self, w, h)
            local col = self:IsHovered() and Color(37, 99, 235) or Color(29, 78, 216)
            draw.RoundedBox(4, 0, 0, w, h, col)
        end
        buyBtn.DoClick = function()
            net.Start("Merchant_BuyItem")
            net.WriteString(item.class)
            net.WriteInt(item.price, 32)
            net.SendToServer()
            frame:Close()
        end
    end
end

-- Détection de l'interaction "E" pour tous les PNJ configurés
hook.Add("PlayerBindPress", "Merchant_E_Interact", function(ply, bind, pressed)
    if pressed and bind == "+use" then
        local pPos = LocalPlayer():GetPos()
        for _, data in ipairs(merchantsConfig) do
            if IsValid(data.entity) then
                if pPos:Distance(data.pos) < data.maxDist then
                    OpenMerchantMenu(data)
                    return true
                end
            end
        end
    end
end)
