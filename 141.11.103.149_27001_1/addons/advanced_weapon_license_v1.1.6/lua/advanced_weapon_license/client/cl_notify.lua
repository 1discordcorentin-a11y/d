-- oink.industries
-- lua source: addons/advanced_weapon_license_v1.1.6/lua/advanced_weapon_license/client/cl_notify.lua
/*
    Addon id: 298e22d1-de1d-4fc5-8779-0cba05488946
    Version: v1.1.6 (stable)
*/

Kobralost = Kobralost or {}
Kobralost.NotifyTable = Kobralost.NotifyTable or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6392f6dcb0886a10e8e5ecf8d8bbe8ad1e584d8514a38c8b72837a6359aa9c9

function AWLicense.Notify(msg, time)
    Kobralost.NotifyTable[#Kobralost.NotifyTable + 1] = {
        ["Message"] = msg,
        ["Time"] = CurTime() + time, 
        ["Color1"] = AWLicense.Colors["black41200"], 
        ["Color2"] = AWLicense.Colors["red240"], 
        ["Material"] = "advanced_weapon_license/awl_ak47_notify.png", 
        ["Font"] = "awl_font_2",
    }
end 

hook.Add("DrawOverlay", "AWL:DrawOverlayNotify", function()
    if Kobralost.NotifyTable && #Kobralost.NotifyTable > 0 then 
        for k,v in pairs(Kobralost.NotifyTable) do 
            if not isnumber(v.RLerp) then v.RLerp = -(ScrW()*0.25 + #v.Message*ScrW()*0.0057) end 

            if v.Time > CurTime() then 
                v.RLerp = math.Round(Lerp(3*FrameTime(), v.RLerp, ScrW()*0.03))
            else 
                v.RLerp = math.Round(Lerp(3*FrameTime(), v.RLerp, -(ScrW()*0.25 + #v.Message*ScrW()*0.0057+ScrW()*0.032)))
                if v.RLerp < -(ScrW()*0.1 + #v.Message*ScrW()*0.0057+ScrW()*0.032) then Kobralost.NotifyTable[k] = nil Kobralost.NotifyTable = table.ClearKeys( Kobralost.NotifyTable ) end 
            end 
            
            draw.RoundedBox(4, v.RLerp, (ScrH()*0.055*k)-ScrH()*0.038, #v.Message*ScrW()*0.0055+ScrW()*0.032, ScrH()*0.043, v.Color1)
            draw.RoundedBox(4, v.RLerp, (ScrH()*0.055*k)-ScrH()*0.038, ScrH()*0.043, ScrH()*0.043, v.Color2)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5ad33aec4aac76d05cffc36a7a7e0a7f0c48faf25ae23d1dbc1e3cf2df0c5a25
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d432b1b59ec095486fc9652104f727d9eaf6412226d18f96dc4abe2260c4844

            surface.SetDrawColor( AWLicense.Colors["white240"] )
            surface.SetMaterial(Material(v.Material))
		    surface.DrawTexturedRect( v.RLerp + ScrW()*0.001, (ScrH()*0.055*k)-ScrH()*0.0365, ScrH()*0.04, ScrH()*0.04 )

            draw.SimpleText(v.Message, v.Font, v.RLerp+ScrW()*0.03, (ScrH()*0.055*k) + ScrH()*0.043/2-ScrH()*0.038, AWLicense.Colors["white"], TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end 
    end 
end ) 

net.Receive("AWL:Notification", function()
    local Time = net.ReadUInt(5)
    local msg = net.ReadString()
    AWLicense.Notify(msg, Time)
end) 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5ad33aec4aac76d05cffc36a7a7e0a7f0c48faf25ae23d1dbc1e3cf2df0c5a25

