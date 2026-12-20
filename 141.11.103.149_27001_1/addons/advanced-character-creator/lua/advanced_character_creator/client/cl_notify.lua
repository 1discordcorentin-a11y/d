-- oink.industries
-- lua source: addons/advanced-character-creator/lua/advanced_character_creator/client/cl_notify.lua
/*
    Addon id: 00690769-9ce4-49c1-bc5f-802f53225f58
    Version: v1.5.6 (stable)
*/

ACC2 = ACC2 or {}
KBLibrary = KBLibrary or {}
KBLibrary.Notify = KBLibrary.Notify or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276765

function ACC2.Notification(time, msg)
    if ACC2.GetSetting("useCustomNotification", "boolean") then
        KBLibrary.Notify[#KBLibrary.Notify + 1] = {
            ["Message"] = msg,
            ["Time"] = CurTime() + (time or 5),
            ["Material"] = ACC2.Materials["notify_bell"], 
        }
    else
        notification.AddLegacy(msg, NOTIFY_GENERIC, time)
    end
end

function ACC2.DrawNotification()
    if KBLibrary.Notify and #KBLibrary.Notify > 0 then 
        for k,v in ipairs(KBLibrary.Notify) do 
            surface.SetFont("ACC2:Font:09")
            local SizeText = surface.GetTextSize(v.Message)

            if not isnumber(v.RLerp) then v.RLerp = -SizeText end 
            if not isnumber(v.RLerpY) then v.RLerpY = (ACC2.ScrH*0.055*k)-ACC2.ScrH*0.038 end

            if v.Time > CurTime() then
                v.RLerp = Lerp(FrameTime()*3, v.RLerp, ACC2.ScrW*0.02)
            else
                v.RLerp = Lerp(FrameTime()*3, v.RLerp, (-ACC2.ScrW*0.25 - SizeText))
                if v.RLerp < (-ACC2.ScrW*0.15 - SizeText) then 
                    KBLibrary.Notify[k] = nil 
                    KBLibrary.Notify = table.ClearKeys(KBLibrary.Notify) 
                end
            end 
            
            v.RLerpY = Lerp(FrameTime()*8, v.RLerpY, (ACC2.ScrH*0.055*k)-ACC2.ScrH*0.038)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 37c6207f776dda736a617d005fb4a05fd79677f50fe191a0e646768de12a4f98
 
            local posy = v.RLerpY
            local incline = ACC2.ScrH*0.055

            local leftPart = {
                {x = v.RLerp, y = posy},
                {x = v.RLerp + incline + SizeText + ACC2.ScrH*0.043, y = posy},
                {x = v.RLerp + ACC2.ScrH*0.043 + SizeText + ACC2.ScrH*0.043, y = posy + ACC2.ScrH*0.043},
                {x = v.RLerp, y = posy + ACC2.ScrH*0.043},
            }
            
            surface.SetDrawColor(ACC2.Colors["black18220"])
            draw.NoTexture()
            surface.DrawPoly(leftPart)

            local rightPart = {
                {x = v.RLerp, y = posy},
                {x = v.RLerp + incline, y = posy},
                {x = v.RLerp + ACC2.ScrH*0.043, y = posy + ACC2.ScrH*0.043},
                {x = v.RLerp, y = posy + ACC2.ScrH*0.043},
            }
            
            surface.SetDrawColor(ACC2.Colors["purple"])
            draw.NoTexture()
            surface.DrawPoly(rightPart)

            surface.SetDrawColor(ACC2.Colors["white"])
            surface.SetMaterial(v.Material)
            surface.DrawTexturedRect(v.RLerp + ACC2.ScrW*0.006, v.RLerpY + ACC2.ScrH*0.007, ACC2.ScrH*0.027, ACC2.ScrH*0.027)

            draw.SimpleText(v.Message, "ACC2:Font:09", v.RLerp + ACC2.ScrW*0.037, v.RLerpY + ACC2.ScrH*0.041/2, ACC2.Colors["white"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end 
    end
end

hook.Add("DrawOverlay", "ACC2:DrawOverlay:Notify", function()
    if IsValid(ACC2MainFrame) then return end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fbb654c7b91f67b0fb62a462b8464ead378de038c4567d3536e2f505d9065bd0

    ACC2.DrawNotification()
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

net.Receive("ACC2:Notification", function()
    local time = net.ReadUInt(3)
    local msg = net.ReadString()
    
    if ACC2.GetSetting("useCustomNotification", "boolean") then
        ACC2.Notification(time, msg)
    else
        notification.AddLegacy(msg, NOTIFY_GENERIC, time)
    end
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199062276740

