-- oink.industries
-- lua source: addons/darkrp_poleemploi/lua/autorun/client/cl_polemploi.lua
surface.CreateFont("PE_Title", { font = "Roboto", size = 26, weight = 800 })
surface.CreateFont("PE_Job",   { font = "Roboto", size = 22, weight = 700 })
surface.CreateFont("PE_Text",  { font = "Roboto", size = 16, weight = 500 })

local function OpenMenu(npc, typeKey, jobs)
    if IsValid(PolEmploi_Frame) then PolEmploi_Frame:Remove() end
    local t = PolEmploi.Types[typeKey]

    local f = vgui.Create("DFrame")
    PolEmploi_Frame = f
    f:SetSize(math.min(ScrW() - 40, 720), math.min(ScrH() - 40, 600))
    f:Center()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f:MakePopup()
    f.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(30, 30, 36, 245))
        draw.RoundedBoxEx(8, 0, 0, w, 50, Color(45, 90, 170), true, true, false, false)
        draw.SimpleText(t and t.Title or "Pôle Emploi", "PE_Title", 16, 25, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local close = vgui.Create("DButton", f)
    close:SetText("X")
    close:SetTextColor(color_white)
    close:SetSize(40, 30)
    close:SetPos(f:GetWide() - 50, 10)
    close.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, s:IsHovered() and Color(200, 60, 60) or Color(0, 0, 0, 80)) end
    close.DoClick = function() f:Remove() end

    local scroll = vgui.Create("DScrollPanel", f)
    scroll:Dock(FILL)
    scroll:DockMargin(10, 60, 10, 10)

    if #jobs == 0 then
        local l = vgui.Create("DLabel", scroll)
        l:SetFont("PE_Job") l:SetText("Aucun métier disponible ici.") l:SizeToContents() l:Dock(TOP)
    end

    for _, j in ipairs(jobs) do
        local p = vgui.Create("DPanel", scroll)
        p:Dock(TOP)
        p:SetTall(110)
        p:DockMargin(0, 0, 0, 8)
        local full = j.max > 0 and j.count >= j.max
        p.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Color(45, 45, 54))
            draw.RoundedBoxEx(6, 0, 0, 8, h, j.color or color_white, true, false, true, false)
            draw.SimpleText(j.name, "PE_Job", 100, 10, color_white)
            draw.SimpleText("Salaire : " .. DarkRP.formatMoney(j.salary), "PE_Text", 100, 38, Color(120, 220, 120))
            local places = j.max > 0 and (j.count .. "/" .. j.max) or (j.count .. "/∞")
            draw.SimpleText("Places : " .. places, "PE_Text", 100, 58, full and Color(230, 90, 90) or Color(200, 200, 200))
        end

        if j.model ~= "" then
            local m = vgui.Create("DModelPanel", p)
            m:SetPos(14, 4) m:SetSize(80, 102)
            m:SetModel(j.model)
            m:SetFOV(30)
            local bone = m.Entity:LookupBone("ValveBiped.Bip01_Head1")
            if bone then
                local pos = m.Entity:GetBonePosition(bone)
                m:SetLookAt(pos) m:SetCamPos(pos + Vector(24, 0, 0))
            end
            m.LayoutEntity = function() end
        end

        local d = vgui.Create("DLabel", p)
        d:SetPos(100, 78) d:SetSize(400, 28)
        d:SetFont("PE_Text") d:SetTextColor(Color(170, 170, 170))
        d:SetText(string.sub(j.desc, 1, 80)) d:SetWrap(true)

        local b = vgui.Create("DButton", p)
        b:SetSize(130, 40)
        b:SetText("")
        p.PerformLayout = function(s, w, h) b:SetPos(w - 140, h / 2 - 20) end
        local label = j.current and "Métier actuel" or (full and "Complet" or "Devenir")
        b.Paint = function(s, w, h)
            local col = (j.current or full) and Color(90, 90, 90) or (s:IsHovered() and Color(70, 150, 90) or Color(50, 120, 70))
            draw.RoundedBox(6, 0, 0, w, h, col)
            draw.SimpleText(label, "PE_Text", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = function()
            if j.current or full then return end
            net.Start("PolEmploi_Take")
                net.WriteEntity(npc)
                net.WriteUInt(j.id, 16)
            net.SendToServer()
            f:Remove()
        end
    end
end

net.Receive("PolEmploi_Open", function()
    local npc = net.ReadEntity()
    local typeKey = net.ReadString()
    local jobs = net.ReadTable()
    OpenMenu(npc, typeKey, jobs)
end)

