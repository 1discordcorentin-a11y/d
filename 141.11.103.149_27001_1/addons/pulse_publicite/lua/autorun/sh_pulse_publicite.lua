-- oink.industries
-- lua source: addons/pulse_publicite/lua/autorun/sh_pulse_publicite.lua
--[[---------------------------------------------------------
    PULSE - Publicité (DarkRP)
    Entité : pulse_publicite  (cabine téléphonique)

    Le joueur appuie sur E, écrit son annonce, paie le prix,
    et elle s'affiche dans le chat de tout le monde :
        [PUBLICITÉ] Prénom Nom : annonce
-----------------------------------------------------------]]

if SERVER then AddCSLuaFile() end

PULSE_PUB = PULSE_PUB or {}
local C = PULSE_PUB

---------------------------------------------------------
-- CONFIG
---------------------------------------------------------
C.Model         = "models/props_trainstation/payphone001a.mdl"
C.Price         = 70      -- prix d'une publicité ($)
C.Cooldown      = 30      -- secondes entre deux publicités d'un même joueur (0 = aucun)
C.MinLen        = 3       -- longueur min de l'annonce
C.MaxLen        = 150     -- longueur max de l'annonce
C.UseDistance   = 130     -- distance max pour utiliser la cabine
C.FreezeOnSpawn = true    -- la cabine est figée quand elle est posée

-- Couleurs du chat
C.Tag     = "[PUBLICITÉ]"
C.ColTag  = Color(60, 255, 60)   -- vert
C.ColName = Color(0, 140, 0)     -- vert foncé
C.ColText = Color(255, 40, 40)   -- rouge

C.Accent  = Color(150, 90, 255)  -- couleur du texte 3D et du menu

---------------------------------------------------------
-- SERVEUR
---------------------------------------------------------
if SERVER then
    util.AddNetworkString("PULSE_PUB_Open")
    util.AddNetworkString("PULSE_PUB_Send")
    util.AddNetworkString("PULSE_PUB_Broadcast")

    local lastAd = setmetatable({}, { __mode = "k" })

    function C.Notify(ply, msg, kind)
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, kind or 0, 5, msg)
        else
            ply:ChatPrint(msg)
        end
    end

    -- Le joueur peut-il passer une pub maintenant ? (cooldown + argent)
    function C.Check(ply)
        local left = math.ceil((lastAd[ply] or 0) + C.Cooldown - CurTime())
        if left > 0 then
            return false, "Tu dois attendre encore " .. left .. " s avant de passer une nouvelle publicité."
        end

        -- sans DarkRP, pas de système d'argent : la pub est gratuite
        if ply.canAfford and not ply:canAfford(C.Price) then
            return false, "Tu n'as pas assez d'argent : une publicité coûte " .. C.Price .. "$."
        end

        return true
    end

    local function GetAdvertiserName(ply)
        local name = ply.getDarkRPVar and ply:getDarkRPVar("rpname")
        if not isstring(name) or name == "" then name = ply:Nick() end
        return name
    end

    local function CleanText(text)
        text = string.gsub(text, "%c", "")     -- caractères de contrôle
        text = string.gsub(text, "%s+", " ")   -- espaces multiples
        return string.Trim(text)
    end

    net.Receive("PULSE_PUB_Send", function(_, ply)
        if not IsValid(ply) or not ply:Alive() then return end

        local ent  = net.ReadEntity()
        local text = net.ReadString()

        if not IsValid(ent) or ent:GetClass() ~= "pulse_publicite" then return end
        if ply:GetPos():DistToSqr(ent:GetPos()) > (C.UseDistance * 2) ^ 2 then
            return C.Notify(ply, "Tu es trop loin de la cabine.", 1)
        end

        local ok, err = C.Check(ply)
        if not ok then return C.Notify(ply, err, 1) end

        text = CleanText(text)
        local len = utf8.len(text)
        if not len then return end -- texte invalide
        if len < C.MinLen then
            return C.Notify(ply, "Ton annonce est trop courte (" .. C.MinLen .. " caractères minimum).", 1)
        end
        if len > C.MaxLen then
            text = string.sub(text, 1, (utf8.offset(text, C.MaxLen + 1) or (#text + 1)) - 1)
        end

        -- paiement
        if ply.addMoney then ply:addMoney(-C.Price) end
        lastAd[ply] = CurTime()

        local name = GetAdvertiserName(ply)

        net.Start("PULSE_PUB_Broadcast")
            net.WriteString(name)
            net.WriteString(text)
        net.Broadcast()

        ServerLog(string.format("[PUBLICITE] %s (%s) : %s\n", name, ply:SteamID(), text))
        C.Notify(ply, "Ta publicité a été diffusée (-" .. C.Price .. "$).", 0)
    end)
end

---------------------------------------------------------
-- CLIENT
---------------------------------------------------------
if CLIENT then
    surface.CreateFont("PULSE_PUB_MenuTitle", { font = "Roboto", size = 28, weight = 800, extended = true })
    surface.CreateFont("PULSE_PUB_Menu",      { font = "Roboto", size = 20, weight = 500, extended = true })
    surface.CreateFont("PULSE_PUB_MenuSmall", { font = "Roboto", size = 16, weight = 500, extended = true })

    -- Réception d'une publicité : [PUBLICITÉ] Nom : annonce
    net.Receive("PULSE_PUB_Broadcast", function()
        local name = net.ReadString()
        local text = net.ReadString()
        chat.AddText(C.ColTag, C.Tag .. " ", C.ColName, name .. " : ", C.ColText, text)
    end)

    -- Menu de saisie
    function C.OpenMenu(ent)
        if IsValid(C.Menu) then C.Menu:Remove() end

        local accent = C.Accent
        local f = vgui.Create("DFrame")
        C.Menu = f
        f:SetSize(540, 230)
        f:Center()
        f:SetTitle("")
        f:ShowCloseButton(false)
        f:SetDraggable(false)
        f:MakePopup()

        f.Paint = function(s, w, h)
            draw.RoundedBox(10, 0, 0, w, h, Color(14, 12, 20, 250))
            surface.SetDrawColor(accent)
            surface.DrawRect(12, 0, w - 24, 2)
            draw.SimpleText("Publicité", "PULSE_PUB_MenuTitle", 20, 14, accent)
            draw.SimpleText("Prix de la publicité : " .. C.Price .. "$", "PULSE_PUB_Menu", w - 20, 20, color_white, TEXT_ALIGN_RIGHT)
            draw.SimpleText("Ton annonce sera envoyée dans le chat de tous les joueurs.", "PULSE_PUB_MenuSmall", 20, 60, Color(150, 150, 165))
        end

        local entry = vgui.Create("DTextEntry", f)
        entry:SetPos(20, 90)
        entry:SetSize(500, 40)
        entry:SetFont("PULSE_PUB_Menu")
        entry:SetAllowNonAsciiCharacters(true)
        entry:SetPlaceholderText("Écris ton annonce ici...")

        local counter = vgui.Create("DLabel", f)
        counter:SetPos(20, 134)
        counter:SetSize(500, 20)
        counter:SetFont("PULSE_PUB_MenuSmall")
        counter:SetTextColor(Color(120, 120, 135))
        counter:SetContentAlignment(6)
        counter:SetText("0/" .. C.MaxLen)

        entry.OnChange = function(s)
            local txt = s:GetText()
            local len = utf8.len(txt) or #txt
            if len > C.MaxLen then
                txt = string.sub(txt, 1, (utf8.offset(txt, C.MaxLen + 1) or (#txt + 1)) - 1)
                s:SetText(txt)
                s:SetCaretPos(utf8.len(txt) or #txt)
                len = C.MaxLen
            end
            counter:SetText(len .. "/" .. C.MaxLen)
        end

        local function Send()
            if not IsValid(ent) then return f:Remove() end
            local txt = string.Trim(entry:GetText())
            if (utf8.len(txt) or #txt) < C.MinLen then
                surface.PlaySound("buttons/button10.wav")
                return
            end

            net.Start("PULSE_PUB_Send")
                net.WriteEntity(ent)
                net.WriteString(txt)
            net.SendToServer()
            f:Remove()
        end

        entry.OnEnter = Send
        entry.OnKeyCodeTyped = function(s, code)
            if code == KEY_ESCAPE then
                f:Remove()
                gui.HideGameUI()
            elseif code == KEY_ENTER or code == KEY_PAD_ENTER then
                Send()
            end
        end

        local function StyleButton(btn, col)
            btn:SetFont("PULSE_PUB_Menu")
            btn:SetTextColor(color_white)
            btn.Paint = function(s, w, h)
                local c = s:IsHovered() and Color(col.r + 25, col.g + 25, col.b + 25) or col
                draw.RoundedBox(8, 0, 0, w, h, c)
            end
        end

        local cancel = vgui.Create("DButton", f)
        cancel:SetPos(20, 170)
        cancel:SetSize(160, 40)
        cancel:SetText("Annuler")
        StyleButton(cancel, Color(60, 56, 76))
        cancel.DoClick = function() f:Remove() end

        local send = vgui.Create("DButton", f)
        send:SetPos(300, 170)
        send:SetSize(220, 40)
        send:SetText("Envoyer  (" .. C.Price .. "$)")
        StyleButton(send, accent)
        send.DoClick = Send

        entry:RequestFocus()
    end

    net.Receive("PULSE_PUB_Open", function()
        C.OpenMenu(net.ReadEntity())
    end)
end

