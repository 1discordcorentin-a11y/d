-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/smallscripts/callpolice_cl.lua
surface.CreateFont("Delivery | Distance", {font = "Montserrat", extended = true, antialias = true, size = 20})
surface.CreateFont("Delivery | PosName", {font = "Montserrat Medium", extended = true, antialias = true, size = 25})

local ply = LocalPlayer() 
local dist_topos = 0 -- Дистанция до точки, когда цель назначения достигнута
local sound_pos = 'garrysmod/content_downloaded.wav'
local dist_text = "Дистанция: "
local metr_text = "м"

hook.Add("HUDPaint", "GetGPS", function()
    ply = LocalPlayer() 

    if ply.GetGPS and next(ply.GetGPS) != nil then
        for k, v in pairs(ply.GetGPS) do
            local pos = v.pos
            local d = math.floor(ply:GetPos():Distance(pos)/100)
            local pos = pos:ToScreen()
            local x, y = math.Clamp(pos.x, 0, ScrW()), math.Clamp(pos.y, 0, ScrH())

            if d <= dist_topos then 
                ply.GetGPS[k] = nil
                surface.PlaySound(sound_pos)
                chat.AddText(color_white, 'Вы прибыли в пункт назначения: ', Color(28,204,81), v.name)
            end

            if pos.x > 0 and pos.x < ScrW() and pos.y > 0 and pos.y < ScrH() then
                surface.SetDrawColor(255, 255, 255)
                --surface.SetMaterial(v.icon or nil_icon)
                surface.DrawTexturedRect(pos.x + 16, pos.y, 32, 32)
                draw.SimpleText(v.name, 'Delivery | PosName', pos.x + 30, pos.y + 35, color_white, 1, 0)
                draw.SimpleText( dist_text..d..metr_text, 'Delivery | Distance', pos.x + 30, pos.y + 60, color_white, 1, 0)
            end
        end
    end
end)

net.Receive('SendPoliceHelp', function()
    local pos = net.ReadVector()
    local name = net.ReadString()
    if not pos then return end
    if not name then return end
    if not ply:IsCP() then return end

    ply.GetGPS = ply.GetGPS or {}

    local GpsPointPolice = {
        name = 'Запрос о помощи',
        icon = Material('indiana_store/911.png'),
        pos = pos,
    }

    GpsPointPolice['name'] = name
    ply.GetGPS[name] = GpsPointPolice
    timer.Create('DeleteGPS_'..name, 50, 1, function()
        if IsValid(ply) then
            ply.GetGPS[name] = nil
        end
    end)
end)





local function callpol()
	 if not NextCall then NextCall = 0 end
			if NextCall > CurTime() then rp.Notify(NOTIFY_ERROR, 'Подождите '..math.Round(NextCall-CurTime())..' сек. чтобы следать повторный вызов!') return end
			if LocalPlayer():IsCP() then
				Derma_StringRequest('Запрос сотрудникам', 'Укажите причину вызова', 'Требуется подкрепление!', function(a)
            	    net.Start('SendPoliceHelp')
            	        net.WriteString(a)
            	    net.SendToServer()
            		rp.Notify(3, 'Ваш запрос передан в полицию!')
            		NextCall = CurTime() + 100
            	end)
			else
				Derma_StringRequest('Вызов полиции', 'Укажите причину вызова', '', function(a)
            	    net.Start('SendPoliceHelp')
            	        net.WriteString(a)
            	    net.SendToServer()
            		rp.Notify(3, 'Ваш запрос передан в полицию, пожалуйста, ожидайте ее!')
            		NextCall = CurTime() + 100
            	end)
			
	end
	end

concommand.Add('call911', callpol)
