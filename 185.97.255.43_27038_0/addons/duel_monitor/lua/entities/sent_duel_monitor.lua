-- oink.industries
-- lua source: addons/duel_monitor/lua/entities/sent_duel_monitor.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Admin Monitor"
ENT.Category = "Admin Tools"
ENT.Spawnable = true
ENT.AdminOnly = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "TargetPlayer")
end

if SERVER then
    util.AddNetworkString("DuelMonitor_SelectPlayer")

    function ENT:Initialize()
        self:SetModel("models/props_junk/GlassBottle01a.mdl") -- Модель нужна для коллизии
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        
        local phys = self:GetPhysicsObject()
        if IsValid(phys) then 
            phys:EnableMotion(false) 
        end

        -- СИСТЕМА PVS (Прогрузка игрока на любом расстоянии)
        local hookName = "DuelMonitor_PVS_" .. self:EntIndex()
        hook.Add("SetupPlayerVisibility", hookName, function(ply)
            if not IsValid(self) then
                hook.Remove("SetupPlayerVisibility", hookName)
                return
            end
            
            -- Синхронизируем PVS-зону цели только если смотрящий игрок ближе 500 юнитов к монитору
            -- (500 в квадрате = 250000, используем DistToSqr для оптимизации, чтобы не вычислять корень)
            if ply:GetPos():DistToSqr(self:GetPos()) > 250000 then return end
            
            local target = self:GetTargetPlayer()
            -- Если цель валидна, сервер принудительно отправляет смотрящему данные цели (скин, энтити вокруг нее), 
            -- даже если цель на другом конце карты за 10 000 юнитов.
            if IsValid(target) and target:IsPlayer() then
                AddOriginToPVS(target:GetPos())
            end
        end)
    end

    function ENT:OnRemove()
        hook.Remove("SetupPlayerVisibility", "DuelMonitor_PVS_" .. self:EntIndex())
    end

    net.Receive("DuelMonitor_SelectPlayer", function(len, ply)
        ply.NextDuelMonitorUse = ply.NextDuelMonitorUse or 0
        if ply.NextDuelMonitorUse > CurTime() then return end
        ply.NextDuelMonitorUse = CurTime() + 0.1

        local ent = net.ReadEntity()
        local target = net.ReadEntity()
        
        if IsValid(ent) and ent:GetClass() == "sent_duel_monitor" and (ply:IsAdmin() or ply:IsSuperAdmin()) then 
            ent:SetTargetPlayer(target) 
        end
    end)
end

if CLIENT then
    local screen_w, screen_h = 512, 512 
    local display_w, display_h = 1000, 600
    local scale = 0.15

    function ENT:Initialize()
        self.RTName = "DuelRT_" .. self:EntIndex()
        self.RT = GetRenderTarget(self.RTName, screen_w, screen_h)
        self.RTMat = CreateMaterial(self.RTName .. "_Mat", "UnlitGeneric", {
            ["$basetexture"] = self.RTName,
            ["$vertexcolor"] = 1,
            ["$nolod"] = 1
        })

        local hookName = "DuelMonitor_Render_" .. self:EntIndex()
        hook.Add("PreRender", hookName, function()
            if not IsValid(self) then 
                hook.Remove("PreRender", hookName)
                return 
            end
            self:UpdateBroadcast()
        end)
    end

    function ENT:OnRemove()
        hook.Remove("PreRender", "DuelMonitor_Render_" .. self:EntIndex())
    end

    function ENT:GetCursorPos()
        local ply = LocalPlayer()
        local pos = self:GetPos() + self:GetUp() * 45 
        local normal = self:GetForward()

        local intersection = util.IntersectRayWithPlane(ply:EyePos(), ply:GetAimVector(), pos, normal)
        if not intersection then return nil, nil end

        local localPos = self:WorldToLocal(intersection)
        local x = localPos.y / scale
        local y = (45 - localPos.z) / scale

        return x, y
    end

    function ENT:UpdateBroadcast()
        -- Если монитор не рисовался больше 0.1 сек (игрок отвернулся или отошел дальше 500 юнитов), 
        -- камера полностью отключается и перестает съедать FPS клиента
        if not self.LastDrawTime or (CurTime() - self.LastDrawTime) > 0.1 then return end

        local target = self:GetTargetPlayer()
        if not IsValid(target) or not target:IsPlayer() or not target:Alive() then return end

        if (self.NextUpdate or 0) > CurTime() then return end
        self.NextUpdate = CurTime() + 0.04 

        local viewPos = target:EyePos()
        local viewAng = target:EyeAngles()

        local tr = util.TraceLine({
            start = viewPos,
            endpos = viewPos - viewAng:Forward() * 120 + viewAng:Up() * 20,
            filter = target
        })
        viewPos = tr.HitPos + tr.HitNormal * 5

        render.PushRenderTarget(self.RT)
        render.Clear(0, 0, 0, 255, true, true)
        render.RenderView({
            origin = viewPos,
            angles = viewAng,
            x = 0, y = 0,
            w = screen_w, h = screen_h,
            drawhud = false,
            drawviewmodel = false,
            skybox = true
        })
        render.PopRenderTarget()
    end

    function ENT:Draw()
        -- ИСЧЕЗНОВЕНИЕ МОНИТОРА: Если игрок находится дальше 500 юнитов (500^2 = 250000), 
        -- прерываем отрисовку. Экран мгновенно пропадает из видимости.
        if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 250000 then return end

        -- Засекаем время только если мы близко и смотрим на монитор
        self.LastDrawTime = CurTime() 
        
        local target = self:GetTargetPlayer()
        local ang = self:GetAngles()
        
        ang:RotateAroundAxis(ang:Up(), 90)
        ang:RotateAroundAxis(ang:Forward(), 90)
        
        local pos = self:GetPos() + self:GetUp() * 45 

        local mx, my = self:GetCursorPos()
        local ply = LocalPlayer()

        cam.Start3D2D(pos, ang, scale)
            surface.SetDrawColor(10, 10, 10, 250)
            surface.DrawRect(-display_w/2, -display_h/2, display_w, display_h)
            
            if IsValid(target) and target:Alive() then
                surface.SetMaterial(self.RTMat)
                surface.SetDrawColor(255, 255, 255, 255)
                surface.DrawTexturedRect(-display_w/2 + 10, -display_h/2 + 10, 670, 580)
            else
                draw.SimpleText("ОЖИДАНИЕ СИГНАЛА...", "DermaLarge", -150, 0, Color(255, 100, 0), 1, 1)
            end

            if ply:IsAdmin() or ply:IsSuperAdmin() then 
                self:DrawAdminUI(mx, my) 
            end
            
            if mx and math.abs(mx) < display_w/2 and math.abs(my) < display_h/2 then
                surface.SetDrawColor(255, 0, 0, 255)
                surface.DrawRect(mx - 2, my - 2, 4, 4)
            end
        cam.End3D2D()
    end

    function ENT:DrawAdminUI(mx, my)
        local list_x = 190 
        local start_y = -display_h/2 + 15
        local bw, bh = 142, 25 

        surface.SetDrawColor(40, 40, 40, 200)
        surface.DrawRect(list_x, -display_h/2 + 10, 300, display_h - 20)
        
        draw.SimpleText("АДМИН-ПАНЕЛЬ", "DermaDefault", list_x + 10, start_y, Color(0, 255, 255))

        local plys = player.GetAll()
        
        for i, p in ipairs(plys) do
            if i > 40 then break end 
            
            local col = (i - 1) % 2
            local row = math.floor((i - 1) / 2)
            
            local px = list_x + 5 + (col * 147) 
            local py = start_y + 30 + (row * 27)
            
            local is_hover = mx and (mx > px and mx < px + bw and my > py and my < py + bh)

            if is_hover then
                surface.SetDrawColor(255, 255, 255, 20)
                surface.DrawRect(px, py, bw, bh)
                
                if LocalPlayer():KeyDown(IN_USE) and (self.NextC or 0) < CurTime() then
                    net.Start("DuelMonitor_SelectPlayer")
                        net.WriteEntity(self)
                        net.WriteEntity(p)
                    net.SendToServer()
                    self.NextC = CurTime() + 0.3
                    surface.PlaySound("buttons/button15.wav")
                end
            end

            local nickColor = (self:GetTargetPlayer() == p) and Color(0, 255, 0) or Color(200, 200, 200)
            local nick = p:Nick()

            surface.SetFont("DermaDefault")
            if surface.GetTextSize(nick) > bw - 10 then
                nick = (utf8 and utf8.sub(nick, 1, 12) or string.sub(nick, 1, 12)) .. "..."
            end

            draw.SimpleText(nick, "DermaDefault", px + 5, py + 5, nickColor)
        end
    end
end
