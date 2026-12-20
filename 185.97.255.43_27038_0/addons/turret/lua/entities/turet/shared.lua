-- oink.industries
-- lua source: addons/turret/lua/entities/turet/shared.lua
AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Админ-Мультитурель"
ENT.Category = "Custom"
ENT.Spawnable = true
ENT.AdminOnly = true 

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "TurretRange")
end

if SERVER then

    util.AddNetworkString("turret_open_menu")
    util.AddNetworkString("turret_apply_settings")

    function ENT:SpawnFunction(ply, tr)
        if not IsValid(ply) or not ply:IsSuperAdmin() then 
            return nil 
        end

        if not tr.Hit then return end

        local ent = ents.Create(self.ClassName or "turet")
        if not IsValid(ent) then return end

        ent:SetPos(tr.HitPos + Vector(0, 0, 30))
        ent:Spawn()
        ent:Activate()

        ent.Owner = ply
        return ent
    end

    function ENT:Initialize()
        self:SetModel("models/props_combine/combine_mine01.mdl")

        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_VPHYSICS)

        local phys = self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end

        self:SetTurretRange(2500)
        self:SetMaxHealth(3000)
        self:SetHealth(3000)

        self.Targets = {} 
        self.NextRocket = 0
        self.NextShoot = 0
    end

    function ENT:OnTakeDamage(dmg)
        self:SetHealth(math.max(self:Health() - dmg:GetDamage(), 0))

        if self:Health() <= 0 then
            local effect = EffectData()
            effect:SetOrigin(self:GetPos())
            util.Effect("Explosion", effect)
            self:Remove()
        end
    end

    function ENT:Think()
        local range = self:GetTurretRange()
        local startPos = self:GetPos() + self:GetUp() * 35

        local closestRocketTar = nil
        local closestRocketDist = range

        local closestGunTar = nil
        local closestGunDist = range

        for tgt, mode in pairs(self.Targets) do
            -- Проверяем, что цель вообще существует (не ливнула с сервера)
            if IsValid(tgt) and tgt:IsPlayer() then
                -- Стреляем ТОЛЬКО если игрок жив
                if tgt:Alive() then
                    local dist = self:GetPos():Distance(tgt:GetPos())
                    if dist <= range then
                        if mode == "rocket" then
                            if dist < closestRocketDist then
                                closestRocketDist = dist
                                closestRocketTar = tgt
                            end
                        elseif mode == "autogun" then
                            if dist < closestGunDist then
                                closestGunDist = dist
                                closestGunTar = tgt
                            end
                        end
                    end
                end
                -- Если игрок мертв, ничего не делаем, он остаётся в таблице и турель продолжит бить его после спавна
            else
                -- Если игрок вышел с сервера - очищаем память
                self.Targets[tgt] = nil 
            end
        end

        if IsValid(closestRocketTar) and CurTime() > self.NextRocket then
            self.NextRocket = CurTime() + 1.5
            self:FireTargetedRocket(closestRocketTar)
        end

        if IsValid(closestGunTar) and CurTime() > self.NextShoot then
            self.NextShoot = CurTime() + 0.08
            
            local dir = (closestGunTar:WorldSpaceCenter() - startPos):GetNormalized()
            self:SetAngles(dir:Angle())
            
            self:FireTargetedBullet(startPos, dir)
        elseif IsValid(closestRocketTar) then
            local dir = (closestRocketTar:WorldSpaceCenter() - startPos):GetNormalized()
            self:SetAngles(dir:Angle())
        end

        self:NextThink(CurTime() + 0.05) 
        return true
    end

    function ENT:FireTargetedRocket(target)
        local rocket = ents.Create("prop_physics")
        if not IsValid(rocket) then return end
        
        rocket:SetModel("models/weapons/w_missile_closed.mdl")
        rocket:SetPos(self:GetPos() + self:GetUp() * 45)
        rocket:Spawn()

        rocket.Owner = self.Owner
        rocket.Target = target

        local phys = rocket:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end

        local timerID = "turr_rtrack_" .. rocket:EntIndex()
        timer.Create(timerID, 0.03, 0, function()
            if not IsValid(rocket) then timer.Remove(timerID) return end
            if not IsValid(rocket.Target) or not rocket.Target:Alive() then 
                rocket:Remove() 
                timer.Remove(timerID) 
                return 
            end

            local rPhys = rocket:GetPhysicsObject()
            if not IsValid(rPhys) then return end

            local rDir = (rocket.Target:WorldSpaceCenter() - rocket:GetPos()):GetNormalized()
            rPhys:SetVelocity(rDir * 1500)
            rocket:SetAngles(rDir:Angle())
        end)

        rocket:AddCallback("PhysicsCollide", function(ent, data)
            local explode = ents.Create("env_explosion")
            explode:SetPos(ent:GetPos())
            explode:SetOwner(ent.Owner)
            explode:SetKeyValue("iMagnitude", "150")
            explode:Spawn()
            explode:Fire("Explode", 0, 0)

            ent:Remove()
        end)
    end

    function ENT:FireTargetedBullet(startPos, dir)
        local bullet = {}
        bullet.Num = 1
        bullet.Src = startPos
        bullet.Dir = dir
        bullet.Spread = Vector(0.015, 0.015, 0)
        bullet.Tracer = 1
        bullet.TracerName = "Tracer"
        bullet.Damage = 25
        bullet.Attacker = self.Owner or self

        self:FireBullets(bullet)
        self:EmitSound("Weapon_AR2.Single")
    end

    hook.Add("PlayerSay", "turret_omni_command", function(ply, text)
        local cleanText = string.lower(string.Trim(text))
        
        if cleanText == "!турель" or cleanText == "турель" then
            if not ply:IsSuperAdmin() then
                return ""
            end

            local nearestTurret = nil
            local minDist = math.huge
            local plyPos = ply:GetPos()

            -- Надежный поиск, как в старой рабочей версии (без вызова self внутри хука)
            for _, ent in ipairs(ents.GetAll()) do
                -- ent.SetTurretRange является уникальным идентификатором нашей турели
                if IsValid(ent) and ent.SetTurretRange and ent.Owner == ply then
                    local dist = plyPos:Distance(ent:GetPos())
                    if dist < minDist then
                        minDist = dist
                        nearestTurret = ent
                    end
                end
            end

            if IsValid(nearestTurret) then
                net.Start("turret_open_menu")
                net.WriteEntity(nearestTurret)
                net.WriteInt(nearestTurret:GetTurretRange(), 32)
                
                local validTargets = {}
                for t, m in pairs(nearestTurret.Targets) do
                    if IsValid(t) then validTargets[t] = m end
                end

                net.WriteUInt(table.Count(validTargets), 8)
                for t, m in pairs(validTargets) do
                    net.WriteEntity(t)
                    net.WriteString(m)
                end
                
                net.Send(ply)
            else
                ply:ChatPrint("[Турель] Ошибка: Турель не найдена на карте. Сначала установите её!")
            end
            
            return "" 
        end
    end)

    net.Receive("turret_apply_settings", function(len, ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end

        local turret = net.ReadEntity()
        if not IsValid(turret) or not turret.SetTurretRange then return end

        local newRange = net.ReadInt(32)
        turret:SetTurretRange(math.Clamp(newRange, 300, 10000))

        turret.Targets = {}
        local count = net.ReadUInt(8)
        for i = 1, count do
            local targetPlayer = net.ReadEntity()
            local mode = net.ReadString()
            if IsValid(targetPlayer) and targetPlayer:IsPlayer() and mode ~= "none" then
                turret.Targets[targetPlayer] = mode
            end
        end
    end)

end

if CLIENT then

    function ENT:Draw()
        self:DrawModel()
    end

    net.Receive("turret_open_menu", function()
        local turret = net.ReadEntity()
        local currentRange = net.ReadInt(32)
        if not IsValid(turret) then return end

        local selectedTargets = {}
        local count = net.ReadUInt(8)
        for i = 1, count do
            local p = net.ReadEntity()
            local m = net.ReadString()
            if IsValid(p) then selectedTargets[p] = m end
        end

        local frame = vgui.Create("DFrame")
        frame:SetSize(500, 650)
        frame:SetTitle("Управление Мультитурелью")
        frame:Center()
        frame:MakePopup()
        frame.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(20, 20, 25, 240))
            draw.RoundedBoxEx(8, 0, 0, w, 35, Color(32, 32, 40, 255), true, true, false, false)
        end

        local sliderPnl = vgui.Create("DPanel", frame)
        sliderPnl:Dock(TOP)
        sliderPnl:SetHeight(50)
        sliderPnl:DockMargin(10, 10, 10, 5)
        sliderPnl.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, Color(38, 38, 45, 255)) end

        local radiusSlider = vgui.Create("DNumSlider", sliderPnl)
        radiusSlider:Dock(FILL)
        radiusSlider:DockMargin(10, 0, 10, 0)
        radiusSlider:SetText("Радиус атаки")
        radiusSlider:SetMin(300)
        radiusSlider:SetMax(10000)
        radiusSlider:SetDecimals(0)
        radiusSlider:SetValue(currentRange)
        radiusSlider.Label:SetTextColor(Color(240, 240, 240))
        radiusSlider.Label:SetFont("DermaDefaultBold")

        local scroll = vgui.Create("DScrollPanel", frame)
        scroll:Dock(FILL)
        scroll:DockMargin(10, 10, 10, 70)

        local rows = {}

        for _, ply in ipairs(player.GetAll()) do
            local pnl = scroll:Add("DPanel")
            pnl:Dock(TOP)
            pnl:SetHeight(50)
            pnl:DockMargin(0, 0, 0, 6)
            pnl.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, Color(32, 32, 38, 255)) end

            local nameLabel = vgui.Create("DLabel", pnl)
            nameLabel:SetText(ply:Nick())
            nameLabel:SetFont("DermaDefaultBold")
            nameLabel:SetTextColor(Color(230, 230, 235))
            nameLabel:Dock(LEFT)
            nameLabel:DockMargin(12, 0, 0, 0)
            nameLabel:SizeToContents()

            local btnContainer = vgui.Create("DPanel", pnl)
            btnContainer:Dock(RIGHT)
            btnContainer:SetWidth(210)
            btnContainer.Paint = nil

            local btnRocket = vgui.Create("DButton", btnContainer)
            btnRocket:SetText("Ракеты")
            btnRocket:Dock(LEFT)
            btnRocket:SetWidth(100)
            btnRocket:DockMargin(2, 10, 2, 10)
            btnRocket:SetFont("DermaDefaultBold")

            local btnGun = vgui.Create("DButton", btnContainer)
            btnGun:SetText("Пулемет")
            btnGun:Dock(RIGHT)
            btnGun:SetWidth(100)
            btnGun:DockMargin(2, 10, 2, 10)
            btnGun:SetFont("DermaDefaultBold")

            pnl.UpdateStyles = function()
                local activeMode = selectedTargets[ply] or "none"

                if activeMode == "rocket" then
                    btnRocket:SetTextColor(Color(255, 255, 255))
                    btnRocket.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(231, 76, 60)) end
                else
                    btnRocket:SetTextColor(Color(170, 170, 170))
                    btnRocket.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(50, 50, 60)) end
                end

                if activeMode == "autogun" then
                    btnGun:SetTextColor(Color(255, 255, 255))
                    btnGun.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(41, 128, 185)) end
                else
                    btnGun:SetTextColor(Color(170, 170, 170))
                    btnGun.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(50, 50, 60)) end
                end
            end

            btnRocket.DoClick = function()
                if selectedTargets[ply] == "rocket" then
                    selectedTargets[ply] = nil
                else
                    selectedTargets[ply] = "rocket"
                end
                for _, r in ipairs(rows) do r.UpdateStyles() end
            end

            btnGun.DoClick = function()
                if selectedTargets[ply] == "autogun" then
                    selectedTargets[ply] = nil
                else
                    selectedTargets[ply] = "autogun"
                end
                for _, r in ipairs(rows) do r.UpdateStyles() end
            end

            table.insert(rows, pnl)
            pnl.UpdateStyles()
        end

        local btnConfirm = vgui.Create("DButton", frame)
        btnConfirm:SetText("ПРИМЕНИТЬ НАСТРОЙКИ К ТУРЕЛИ")
        btnConfirm:Dock(BOTTOM)
        btnConfirm:SetHeight(45)
        btnConfirm:DockMargin(10, 0, 10, 10)
        btnConfirm:SetFont("DermaDefaultBold")
        btnConfirm:SetTextColor(Color(255, 255, 255))
        btnConfirm.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, Color(39, 174, 96)) end

        btnConfirm.DoClick = function()
            net.Start("turret_apply_settings")
            net.WriteEntity(turret)
            net.WriteInt(math.Round(radiusSlider:GetValue()), 32)
            
            local sendCount = 0
            for p, m in pairs(selectedTargets) do if IsValid(p) then sendCount = sendCount + 1 end end
            
            net.WriteUInt(sendCount, 8)
            for p, m in pairs(selectedTargets) do
                if IsValid(p) then
                    net.WriteEntity(p)
                    net.WriteString(m)
                end
            end
            net.SendToServer()
            frame:Close()
        end
    end)

end
