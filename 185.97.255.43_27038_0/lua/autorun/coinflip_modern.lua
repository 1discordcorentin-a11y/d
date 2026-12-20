-- oink.industries
-- lua source: lua/autorun/coinflip_modern.lua
AddCSLuaFile()

local NET_STR = "Coinflip_Final_V4" -- Новая версия сети
local COIN_TAX = 0.90 -- Комиссия 10% (победитель получает 90% от ставки оппонента)
local MIN_BET = 1000 

if SERVER then
    util.AddNetworkString(NET_STR)
end

-----------------------------------------------------------------------
-- СЕРВЕР
-----------------------------------------------------------------------
if SERVER then
    local CoinflipRequests = {}

    hook.Add("PlayerSay", "CoinflipChatCommand", function(ply, text)
        local args = string.Explode(" ", text)
        local cmd = string.lower(args[1] or "")

        if cmd == "!coin" or cmd == "/coin" then
            local amount = tonumber(args[2])
            
            if not amount or amount < MIN_BET then
                ply:ChatPrint("[COINFLIP] Минимальная ставка: " .. MIN_BET .. " поинтов!")
                return ""
            end

            if not ply.PS_GetPoints or ply:PS_GetPoints() < amount then
                ply:ChatPrint("[COINFLIP] У тебя недостаточно поинтов!")
                return ""
            end

            local tr = ply:GetEyeTrace()
            local target = tr.Entity

            if not IsValid(target) or not target:IsPlayer() or target == ply then
                ply:ChatPrint("[COINFLIP] Смотри на игрока, чтобы бросить вызов!")
                return ""
            end

            if ply:GetPos():DistToSqr(target:GetPos()) > 160000 then
                ply:ChatPrint("[COINFLIP] Ты слишком далеко!")
                return ""
            end

            CoinflipRequests[target:SteamID()] = { challenger = ply, amount = amount }

            net.Start(NET_STR)
                net.WriteEntity(ply)
                net.WriteInt(amount, 32)
            net.Send(target)

            ply:ChatPrint("[COINFLIP] Вызов игроку " .. target:Nick() .. " на " .. amount .. " отправлен!")
            return ""
        end
    end)

    net.Receive(NET_STR, function(len, ply)
        local accepted = net.ReadBool()
        local req = CoinflipRequests[ply:SteamID()]
        
        if not req or not IsValid(req.challenger) then return end
        
        local p1 = req.challenger
        local p2 = ply
        local bet = req.amount

        if accepted then
            -- Проверка поинтов PS1
            if p1:PS_GetPoints() < bet or p2:PS_GetPoints() < bet then
                p1:ChatPrint("[COINFLIP] Ошибка: у кого-то не хватает поинтов!")
                p2:ChatPrint("[COINFLIP] Ошибка: не хватает поинтов!")
            else
                p1:PS_TakePoints(bet)
                p2:PS_TakePoints(bet)

                PrintMessage(HUD_PRINTTALK, "[COINFLIP] " .. p1:Nick() .. " и " .. p2:Nick() .. " начали игру на " .. bet .. " поинтов!")

                timer.Simple(2, function()
                    if not IsValid(p1) or not IsValid(p2) then return end
                    
                    local winner = (math.random(1, 2) == 1) and p1 or p2
                    local loser = (winner == p1) and p2 or p1
                    
                    -- Логика выигрыша: Своя ставка + ставка другого минус комиссия
                    local winAmount = math.floor(bet + (bet * COIN_TAX))

                    winner:PS_GivePoints(winAmount)
                    
                    PrintMessage(HUD_PRINTTALK, "[COINFLIP] Игрок " .. winner:Nick() .. " победил! Чистый выигрыш (с учетом комиссии 10%): " .. math.floor(bet * COIN_TAX) .. " поинтов!")
                    winner:EmitSound("buttons/button17.wav")
                end)
            end
        else
            p1:ChatPrint("[COINFLIP] " .. p2:Nick() .. " отклонил вызов.")
        end

        CoinflipRequests[ply:SteamID()] = nil
    end)
end

-----------------------------------------------------------------------
-- КЛИЕНТ
-----------------------------------------------------------------------
if CLIENT then
    net.Receive(NET_STR, function()
        local challenger = net.ReadEntity()
        local amount = net.ReadInt(32)

        if not IsValid(challenger) then return end

        chat.AddText(Color(255, 150, 0), "[COINFLIP] ", Color(255, 255, 255), challenger:Nick() .. " бросил вызов на " .. amount .. " поинтов!")

        local frame = vgui.Create("DFrame")
        frame:SetSize(350, 160)
        frame:Center()
        frame:SetTitle("")
        frame:MakePopup()
        frame:SetDraggable(false)
        frame:ShowCloseButton(false)
        
        frame.Paint = function(s, w, h)
            draw.RoundedBox(12, 0, 0, w, h, Color(15, 15, 15, 252))
            draw.RoundedBoxEx(12, 0, 0, w, 35, Color(40, 40, 40, 255), true, true, false, false)
            draw.SimpleText("ВЫЗОВ В COINFLIP", "DermaDefaultBold", w/2, 17, Color(0, 180, 255), 1, 1)
        end

        local lbl = vgui.Create("DLabel", frame)
        lbl:SetSize(330, 60)
        lbl:SetPos(10, 45)
        lbl:SetFont("DermaDefaultBold")
        lbl:SetText(challenger:Nick() .. "\nставка: " .. amount .. " поинтов\n(Комиссия 10%)")
        lbl:SetContentAlignment(5)
        lbl:SetTextColor(color_white)

        local bAcc = vgui.Create("DButton", frame)
        bAcc:SetSize(140, 35)
        bAcc:SetPos(25, 110)
        bAcc:SetText("ПРИНЯТЬ")
        bAcc:SetTextColor(color_white)
        bAcc.Paint = function(s, w, h)
            local col = s:IsHovered() and Color(46, 204, 113) or Color(39, 174, 96)
            draw.RoundedBox(8, 0, 0, w, h, col)
        end
        bAcc.DoClick = function()
            net.Start(NET_STR)
            net.WriteBool(true)
            net.SendToServer()
            frame:Close()
        end

        local bDec = vgui.Create("DButton", frame)
        bDec:SetSize(140, 35)
        bDec:SetPos(185, 110)
        bDec:SetText("ОТКЛОНИТЬ")
        bDec:SetTextColor(color_white)
        bDec.Paint = function(s, w, h)
            local col = s:IsHovered() and Color(231, 76, 60) or Color(192, 57, 43)
            draw.RoundedBox(8, 0, 0, w, h, col)
        end
        bDec.DoClick = function()
            net.Start(NET_STR)
            net.WriteBool(false)
            net.SendToServer()
            frame:Close()
        end
    end)
end
