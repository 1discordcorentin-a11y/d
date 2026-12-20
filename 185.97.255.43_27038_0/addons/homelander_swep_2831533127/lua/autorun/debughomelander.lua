-- oink.industries
-- lua source: addons/homelander_swep_2831533127/lua/autorun/debughomelander.lua
if SERVER then
    util.AddNetworkString("Homelander_UpdateEyes")

    net.Receive("Homelander_UpdateEyes", function(len, ply)
        if not IsValid(ply) then return end

        ply:SetNWVector("HLLASER_OFFSET_L", net.ReadVector())
        ply:SetNWVector("HLLASER_OFFSET_R", net.ReadVector())
        
        -- Фиксируем толщину луча на стороне сервера.
        -- Уязвимость устранена: клиент больше не может менять размер луча.
        ply:SetNWFloat("HLLASER_SIZE_L", 1.0)
        ply:SetNWFloat("HLLASER_SIZE_R", 1.0)
        
        ply:SetNWVector("HLLASER_COLOR", net.ReadVector())
        ply:SetNWInt("HLLASER_SOUND", net.ReadInt(4))
        ply:SetNWBool("HLLASER_IMPACT", net.ReadBool())
        
        ply:SetNWBool("HLLASER_SHOWRINGS", net.ReadBool())
        ply:SetNWBool("HLLASER_SHOWBOOM", net.ReadBool())
        
        -- Серверная валидация критических параметров (защита от изменения пакетов)
        ply:SetNWFloat("HLLASER_DAMAGE", math.Clamp(net.ReadFloat(), 0, 30))
        ply:SetNWFloat("HLSLAM_DAMAGE", math.Clamp(net.ReadFloat(), 0, 30))
        ply:SetNWFloat("HLLASER_KNOCKBACK", math.Clamp(net.ReadFloat(), 0, 1.0))
    end)
end

if CLIENT then
    local matGlowBar = CreateMaterial("HL_GlowBar_3D_Preview", "UnlitGeneric", {
        ["$basetexture"] = "effects/lensflare/bar",
        ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 1
    })
    local matGlowBar3 = CreateMaterial("HL_GlowBar3_3D_Preview", "UnlitGeneric", {
        ["$basetexture"] = "effects/lensflare/bar_3",
        ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 1
    })
    
    local matGlowBar_Impact = CreateMaterial("HL_GlowBar_Impact_Preview", "UnlitGeneric", {
        ["$basetexture"] = "effects/lensflare/bar",
        ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 0 
    })
    local matGlowBar3_Impact = CreateMaterial("HL_GlowBar3_Impact_Preview", "UnlitGeneric", {
        ["$basetexture"] = "effects/lensflare/bar_3",
        ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 0
    })

    local matLaser1 = CreateMaterial("HL_Laser1_3D_Preview", "UnlitGeneric", {
        ["$basetexture"] = "sprites/whitelaser1",
        ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 0
    })
    local matLaser2 = CreateMaterial("HL_Laser2_3D_Preview", "UnlitGeneric", {
        ["$basetexture"] = "sprites/whitelaser2",
        ["$additive"] = 1, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$ignorez"] = 0
    })

    local PRESET_FILE = "homelander_eyes_presets_v9.txt"

    local function GetPresets()
        if file.Exists(PRESET_FILE, "DATA") then
            return util.JSONToTable(file.Read(PRESET_FILE, "DATA")) or {}
        end
        return {}
    end

    local function SavePreset(model, offL, offR, color, soundInt, doImpact, showRings, showBoom, dmgLaser, dmgSlam, knockback)
        local presets = GetPresets()
        presets[model] = { offL = offL, offR = offR, color = color, soundInt = soundInt, doImpact = doImpact, showRings = showRings, showBoom = showBoom, dmgLaser = dmgLaser, dmgSlam = dmgSlam, knockback = knockback }
        file.Write(PRESET_FILE, util.TableToJSON(presets, true))
    end

    local function ApplyAndNetworkPreset(offL, offR, color, soundInt, doImpact, showRings, showBoom, dmgLaser, dmgSlam, knockback)
        if soundInt == nil then soundInt = 2 end
        if doImpact == nil then doImpact = false end
        if showRings == nil then showRings = true end
        if showBoom == nil then showBoom = true end
        if dmgLaser == nil then dmgLaser = 30 end
        if dmgSlam == nil then dmgSlam = 25 end
        if knockback == nil then knockback = 1.0 end

        net.Start("Homelander_UpdateEyes")
            net.WriteVector(offL)
            net.WriteVector(offR)
            net.WriteVector(color)
            net.WriteInt(soundInt, 4)
            net.WriteBool(doImpact)
            net.WriteBool(showRings)
            net.WriteBool(showBoom)
            net.WriteFloat(dmgLaser)
            net.WriteFloat(dmgSlam)
            net.WriteFloat(knockback)
        net.SendToServer()
    end

    local function LoadPresetForModel(model)
        local presets = GetPresets()
        if presets[model] then
            local p = presets[model]
            ApplyAndNetworkPreset(p.offL or Vector(0,0,0), p.offR or Vector(0,0,0), p.color or Vector(255,0,0), p.soundInt or 2, p.doImpact == nil and false or p.doImpact, p.showRings == nil and true or p.showRings, p.showBoom == nil and true or p.showBoom, p.dmgLaser or 30, p.dmgSlam or 25, p.knockback or 1.0)
            return true
        end
        ApplyAndNetworkPreset(Vector(0,0,0), Vector(0,0,0), Vector(255,0,0), 2, false, true, true, 30, 25, 1.0)
        return false
    end

    local lastModel = ""
    hook.Add("Think", "Homelander_AutoLoadPresets", function()
        local ply = LocalPlayer()
        if IsValid(ply) then
            local currentModel = ply:GetModel()
            if currentModel and currentModel ~= lastModel then
                lastModel = currentModel
                LoadPresetForModel(currentModel)
            end
        end
    end)

    local function OpenHomelanderEditor()
        local ply = LocalPlayer()
        local curModel = ply:GetModel()
        
        local cOffL = ply:GetNWVector("HLLASER_OFFSET_L", Vector(0,0,0))
        local cOffR = ply:GetNWVector("HLLASER_OFFSET_R", Vector(0,0,0))
        
        local cColVec = ply:GetNWVector("HLLASER_COLOR", Vector(255,0,0))
        local curColor = Color(cColVec.x, cColVec.y, cColVec.z)
        
        local cSoundInt = ply:GetNWInt("HLLASER_SOUND", 2)
        local cDoImpact = ply:GetNWBool("HLLASER_IMPACT", false)
        local cShowRings = ply:GetNWBool("HLLASER_SHOWRINGS", true)
        local cShowBoom = ply:GetNWBool("HLLASER_SHOWBOOM", true)
        
        local cDmgLaser = ply:GetNWFloat("HLLASER_DAMAGE", 30)
        local cDmgSlam = ply:GetNWFloat("HLSLAM_DAMAGE", 25)
        local cKnockback = ply:GetNWFloat("HLLASER_KNOCKBACK", 1.0)
        
        local isMirrored = true
        local previewShooting = false

        local frame = vgui.Create("DFrame")
        frame:SetSize(900, 600)
        frame:Center()
        frame:SetTitle("Настройки способностей Хоумлендера")
        frame:MakePopup()

        local mdlPanel = vgui.Create("DModelPanel", frame)
        mdlPanel:SetSize(500, 560)
        mdlPanel:SetPos(10, 30)
        mdlPanel:SetModel(curModel)
        
        local headBone = mdlPanel.Entity:LookupBone("ValveBiped.Bip01_Head1")
        local headPos = headBone and mdlPanel.Entity:GetBonePosition(headBone) or Vector(0,0,64)
        local defCamPos = headPos + Vector(35, 0, 0)
        local defLookAt = headPos
        local curCamPos, curLookAt, modelRotation = defCamPos, defLookAt, 45

        mdlPanel:SetCamPos(curCamPos)
        mdlPanel:SetLookAt(curLookAt)
        mdlPanel.LayoutEntity = function(self, ent) ent:SetAngles(Angle(0, modelRotation, 0)) end

        mdlPanel.OnMouseWheeled = function(self, delta)
            local fwd = (curLookAt - curCamPos):GetNormalized()
            curCamPos = curCamPos + fwd * (delta * 3)
            self:SetCamPos(curCamPos)
        end
        mdlPanel.OnMousePressed = function(self, btn)
            if btn == MOUSE_LEFT then self.Rotating = true self.PressX = gui.MousePos() end
            if btn == MOUSE_RIGHT then self.Panning = true self.PressX, self.PressY = gui.MousePos() end
        end
        mdlPanel.OnMouseReleased = function(self, btn)
            if btn == MOUSE_LEFT then self.Rotating = false end
            if btn == MOUSE_RIGHT then self.Panning = false end
        end
        mdlPanel.OnCursorMoved = function(self, x, y)
            local mx, my = gui.MousePos()
            if self.Rotating then
                modelRotation = modelRotation + (mx - self.PressX)
                self.PressX = mx
            elseif self.Panning then
                local dx = (mx - self.PressX) * 0.05
                local dy = (my - self.PressY) * 0.05
                local fwd = (curLookAt - curCamPos):GetNormalized()
                local right = fwd:Cross(Vector(0,0,1)):GetNormalized()
                local up = right:Cross(fwd):GetNormalized()
                local move = right * -dx + up * dy
                curCamPos = curCamPos + move
                curLookAt = curLookAt + move
                self:SetCamPos(curCamPos)
                self:SetLookAt(curLookAt)
                self.PressX, self.PressY = mx, my
            end
        end

        mdlPanel.PostDrawModel = function(s, ent)
            local headFwd, headRight, headUp
            local eyesAtt = ent:LookupAttachment("eyes")
            if eyesAtt > 0 then
                local att = ent:GetAttachment(eyesAtt) 
                headFwd, headRight, headUp = att.Ang:Forward(), att.Ang:Right(), att.Ang:Up()
            else 
                headFwd, headRight, headUp = ent:GetForward(), ent:GetRight(), ent:GetUp() 
            end

            local lefteye, righteye
            local attLeft, attRight = ent:LookupAttachment("lefteye"), ent:LookupAttachment("righteye")
            if attLeft > 0 and attRight > 0 then 
                lefteye, righteye = ent:GetAttachment(attLeft).Pos, ent:GetAttachment(attRight).Pos
            else
                local center = (eyesAtt > 0) and ent:GetAttachment(eyesAtt).Pos or ent:EyePos()
                lefteye, righteye = center - (headRight * 1.5), center + (headRight * 1.5)
            end

            local fwdPush = headFwd * 1.5
            lefteye = lefteye + fwdPush + (headFwd * cOffL.x) + (headRight * cOffL.y) + (headUp * cOffL.z)
            righteye = righteye + fwdPush + (headFwd * cOffR.x) + (headRight * cOffR.y) + (headUp * cOffR.z)

            local O_W, O_H = previewShooting and 13.32 or 4.14, previewShooting and 99.46 or 33.29
            local T_W, T_H = previewShooting and 3.81 or 2.67, previewShooting and 2.19 or 1.45
            local Th_W, Th_H = previewShooting and 5.38 or 2.76, previewShooting and 0.78 or 0.28
            local lightColBase = Color(math.min(curColor.r + 100, 255), math.min(curColor.g + 100, 255), math.min(curColor.b + 100, 255))

            if previewShooting then
                local hitPos = headPos + headFwd * 100
                local pulse = (math.sin(CurTime() * 38) + 1) * 0.5

                render.SetMaterial(matLaser1)
                render.DrawBeam(righteye, hitPos, (2 + math.Rand(0.01, 1)), 0, 12.5, curColor)
                render.DrawBeam(lefteye, hitPos, (2 + math.Rand(0.01, 1)), 0, 12.5, curColor)

                render.SetMaterial(matLaser2)
                render.DrawBeam(righteye, hitPos, (3 + math.Rand(0.01, 1)), 0, 12.5, curColor)
                render.DrawBeam(lefteye, hitPos, (3 + math.Rand(0.01, 1)), 0, 12.5, curColor)

                local hitSize = 65 
                render.SetMaterial(matGlowBar_Impact)
                render.DrawSprite(hitPos, hitSize * 4, hitSize * 1.2, Color(curColor.r, curColor.g, curColor.b, 190 + pulse * 45))
                render.SetMaterial(matGlowBar3_Impact)
                render.DrawSprite(hitPos, hitSize * 0.6, hitSize * 0.6, Color(lightColBase.r, lightColBase.g, lightColBase.b, 230 + pulse * 25))
                render.SetMaterial(matGlowBar_Impact)
                render.DrawSprite(hitPos, hitSize * 1.5, hitSize * 0.4, color_white)
            end

            local camDirL = (curCamPos - lefteye):GetNormalized()
            local camDirR = (curCamPos - righteye):GetNormalized()

            local alphaFwdL = math.Clamp((camDirL:Dot(headFwd) + 0.3) / 0.4, 0, 1)
            local alphaFwdR = math.Clamp((camDirR:Dot(headFwd) + 0.3) / 0.4, 0, 1)
            local alphaNoseL = math.Clamp(1 - (camDirL:Dot(headRight) - 0.85) / 0.15, 0, 1)
            local alphaNoseR = math.Clamp(1 - (-camDirR:Dot(headRight) - 0.85) / 0.15, 0, 1)

            local finalAlphaL = alphaFwdL * alphaNoseL
            local finalAlphaR = alphaFwdR * alphaNoseR
            local coreAlphaL = finalAlphaL * finalAlphaL
            local coreAlphaR = finalAlphaR * finalAlphaR

            if finalAlphaL > 0 then
                local cBaseL = Color(curColor.r, curColor.g, curColor.b, 255 * finalAlphaL)
                local cLghtL = Color(lightColBase.r, lightColBase.g, lightColBase.b, 255 * coreAlphaL)
                local cWhteL = Color(255, 255, 255, 255 * coreAlphaL)

                for i = 1, 6 do 
                    render.SetMaterial(matGlowBar) render.DrawSprite(lefteye, O_W, O_H, cBaseL)
                    render.SetMaterial(matGlowBar3) render.DrawSprite(lefteye, T_W, T_H, cLghtL)
                    render.DrawSprite(lefteye, Th_W, Th_H, cWhteL)
                end
            end
            if finalAlphaR > 0 then
                local cBaseR = Color(curColor.r, curColor.g, curColor.b, 255 * finalAlphaR)
                local cLghtR = Color(lightColBase.r, lightColBase.g, lightColBase.b, 255 * coreAlphaR)
                local cWhteR = Color(255, 255, 255, 255 * coreAlphaR)

                for i = 1, 6 do 
                    render.SetMaterial(matGlowBar) render.DrawSprite(righteye, O_W, O_H, cBaseR)
                    render.SetMaterial(matGlowBar3) render.DrawSprite(righteye, T_W, T_H, cLghtR)
                    render.DrawSprite(righteye, Th_W, Th_H, cWhteR)
                end
            end
        end

        local pnlControls = vgui.Create("DScrollPanel", frame)
        pnlControls:SetSize(370, 560)
        pnlControls:SetPos(520, 30)

        local lblPresets = pnlControls:Add("DLabel")
        lblPresets:Dock(TOP)
        lblPresets:DockMargin(5, 5, 5, 0)
        lblPresets:SetText("--- ЗАГРУЗИТЬ НАСТРОЙКИ ---")
        lblPresets:SetTextColor(Color(255, 200, 0))

        local cbPresets = pnlControls:Add("DComboBox")
        cbPresets:Dock(TOP)
        cbPresets:DockMargin(5, 5, 5, 15)
        cbPresets:SetValue("Выберите сохраненную модель...")
        for mdl, _ in pairs(GetPresets()) do
            cbPresets:AddChoice(mdl)
        end
        
        local sliders = {}
        local colorMixer
        local cbSound
        local cbImpact
        local cbRings
        local cbBoom
        
        cbPresets.OnSelect = function(self, index, value)
            local p = GetPresets()[value]
            if p then
                local wasMirrored = isMirrored
                isMirrored = false

                sliders.lx:SetValue(p.offL.x or 0)
                sliders.ly:SetValue(p.offL.y or 0)
                sliders.lz:SetValue(p.offL.z or 0)
                
                sliders.rx:SetValue(p.offR.x or 0)
                sliders.ry:SetValue(p.offR.y or 0)
                sliders.rz:SetValue(p.offR.z or 0)
                
                if p.color then
                    colorMixer:SetColor(Color(p.color.x, p.color.y, p.color.z))
                end
                
                cSoundInt = p.soundInt or 2
                cbSound:ChooseOptionID(cSoundInt)
                
                cDoImpact = (p.doImpact == nil) and false or p.doImpact
                cbImpact:SetValue(cDoImpact)
                
                cShowRings = (p.showRings == nil) and true or p.showRings
                cbRings:SetValue(cShowRings)
                
                cShowBoom = (p.showBoom == nil) and true or p.showBoom
                cbBoom:SetValue(cShowBoom)
                
                cDmgLaser = p.dmgLaser or 30
                sliders.dmgL:SetValue(cDmgLaser)
                
                cDmgSlam = p.dmgSlam or 25
                sliders.dmgS:SetValue(cDmgSlam)
                
                cKnockback = p.knockback or 1.0
                sliders.kb:SetValue(cKnockback)
                
                isMirrored = wasMirrored
                surface.PlaySound("buttons/blip1.wav")
            end
        end
        
        local btnResetView = pnlControls:Add("DButton")
        btnResetView:Dock(TOP) btnResetView:SetTall(25) btnResetView:SetText("Сбросить вид камеры")
        btnResetView.DoClick = function()
            curCamPos = defCamPos curLookAt = defLookAt modelRotation = 45
            mdlPanel:SetCamPos(curCamPos) mdlPanel:SetLookAt(curLookAt)
        end

        local cbPreview = pnlControls:Add("DCheckBoxLabel")
        cbPreview:Dock(TOP) cbPreview:DockMargin(0, 10, 0, 0) 
        cbPreview:SetText("Предпросмотр стрельбы") cbPreview.OnChange = function(s, val) previewShooting = val end

        local cbMirror = pnlControls:Add("DCheckBoxLabel")
        cbMirror:Dock(TOP) cbMirror:DockMargin(0, 10, 0, 10)
        cbMirror:SetText("Симметрия левого и правого глаза") cbMirror:SetValue(isMirrored)
        cbMirror.OnChange = function(s, val) isMirrored = val end

        cbImpact = pnlControls:Add("DCheckBoxLabel")
        cbImpact:Dock(TOP) cbImpact:DockMargin(0, 5, 0, 10)
        cbImpact:SetText("Звук искр при попадании") cbImpact:SetValue(cDoImpact)
        cbImpact.OnChange = function(s, val) cDoImpact = val end
        
        cbRings = pnlControls:Add("DCheckBoxLabel")
        cbRings:Dock(TOP) cbRings:DockMargin(0, 5, 0, 10)
        cbRings:SetText("Показывать сверхзвуковые кольца") cbRings:SetValue(cShowRings)
        cbRings.OnChange = function(s, val) cShowRings = val end
        
        cbBoom = pnlControls:Add("DCheckBoxLabel")
        cbBoom:Dock(TOP) cbBoom:DockMargin(0, 5, 0, 10)
        cbBoom:SetText("Показывать вспышку звукового удара") cbBoom:SetValue(cShowBoom)
        cbBoom.OnChange = function(s, val) cShowBoom = val end
        
        lblSound = pnlControls:Add("DLabel")
        lblSound:Dock(TOP) lblSound:DockMargin(5, 5, 5, 0)
        lblSound:SetText("Стиль звука лазера:") lblSound:SetTextColor(Color(200, 200, 255))
        
        cbSound = pnlControls:Add("DComboBox")
        cbSound:Dock(TOP) cbSound:DockMargin(5, 5, 5, 10)
        cbSound:AddChoice("Стандартный", 1)
        cbSound:AddChoice("Плавный", 2)
        cbSound:ChooseOptionID(cSoundInt)
        cbSound.OnSelect = function(s, idx, val, data) cSoundInt = data end
        
        local btnResetMisc = pnlControls:Add("DButton")
        btnResetMisc:Dock(TOP) btnResetMisc:DockMargin(0, 10, 0, 10) btnResetMisc:SetTall(25) 
        btnResetMisc:SetText("Сбросить настройки эффектов")
        btnResetMisc.DoClick = function()
            cDoImpact = false cbImpact:SetValue(false)
            cShowRings = true cbRings:SetValue(true)
            cShowBoom = true cbBoom:SetValue(true)
            cSoundInt = 2 cbSound:ChooseOptionID(2)
        end
        
        local function AddSlider(label, min, max, default, OnChange)
            local slider = pnlControls:Add("DNumSlider")
            slider:Dock(TOP) slider:DockMargin(5, 5, 5, 0)
            slider:SetText(label) slider:SetMinMax(min, max) slider:SetDecimals(2) slider:SetValue(default)
            slider.OnValueChanged = function(s, val) OnChange(val) end
            return slider
        end

        local lblL = pnlControls:Add("DLabel") lblL:Dock(TOP) lblL:DockMargin(0,10,0,0) lblL:SetText("--- ЛЕВЫЙ ГЛАЗ ---") lblL:SetTextColor(Color(255,100,100))
        sliders.lx = AddSlider("Вперед/Назад (X)", -10, 10, cOffL.x, function(v) cOffL.x = v if isMirrored then sliders.rx:SetValue(v) end end)
        sliders.ly = AddSlider("Влево/Вправо (Y)", -10, 10, cOffL.y, function(v) cOffL.y = v if isMirrored then sliders.ry:SetValue(-v) end end)
        sliders.lz = AddSlider("Вверх/Вниз (Z)", -10, 10, cOffL.z, function(v) cOffL.z = v if isMirrored then sliders.rz:SetValue(v) end end)

        local lblR = pnlControls:Add("DLabel") lblR:Dock(TOP) lblR:DockMargin(0,10,0,0) lblR:SetText("--- ПРАВЫЙ ГЛАЗ ---") lblR:SetTextColor(Color(100,255,100))
        sliders.rx = AddSlider("Вперед/Назад (X)", -10, 10, cOffR.x, function(v) cOffR.x = v if isMirrored then sliders.lx:SetValue(v) end end)
        sliders.ry = AddSlider("Влево/Вправо (Y)", -10, 10, cOffR.y, function(v) cOffR.y = v if isMirrored then sliders.ly:SetValue(-v) end end)
        sliders.rz = AddSlider("Вверх/Вниз (Z)", -10, 10, cOffR.z, function(v) cOffR.z = v if isMirrored then sliders.lz:SetValue(v) end end)

        local lblDmg = pnlControls:Add("DLabel") lblDmg:Dock(TOP) lblDmg:DockMargin(0,10,0,0) lblDmg:SetText("--- НАСТРОЙКИ УРОНА ---") lblDmg:SetTextColor(Color(255,150,50))
        sliders.dmgL = AddSlider("Урон лазера (в секунду)", 0, 30, cDmgLaser, function(v) cDmgLaser = v end)
        sliders.kb = AddSlider("Сила отбрасывания", 0, 1, cKnockback, function(v) cKnockback = v end)
        sliders.dmgS = AddSlider("Урон при падении (Slam)", 0, 30, cDmgSlam, function(v) cDmgSlam = v end)
        
        local btnResetEyes = pnlControls:Add("DButton")
        btnResetEyes:Dock(TOP) btnResetEyes:DockMargin(0, 10, 0, 10) btnResetEyes:SetTall(25) btnResetEyes:SetText("Сбросить настройки глаз")
        btnResetEyes.DoClick = function()
            sliders.lx:SetValue(0) sliders.ly:SetValue(0) sliders.lz:SetValue(0)
            sliders.rx:SetValue(0) sliders.ry:SetValue(0) sliders.rz:SetValue(0)
        end
        
        local btnResetDmg = pnlControls:Add("DButton")
        btnResetDmg:Dock(TOP) btnResetDmg:DockMargin(0, 10, 0, 10) btnResetDmg:SetTall(25) 
        btnResetDmg:SetText("Сбросить настройки урона")
        btnResetDmg.DoClick = function()
            sliders.dmgL:SetValue(30)
            sliders.dmgS:SetValue(25)
            sliders.kb:SetValue(1.0)
        end

        colorMixer = pnlControls:Add("DColorMixer")
        colorMixer:Dock(TOP) colorMixer:SetPalette(true) colorMixer:SetAlphaBar(false) colorMixer:SetWangs(true) colorMixer:SetColor(curColor)
        colorMixer.ValueChanged = function(s, col) curColor = col end

        local btnSave = pnlControls:Add("DButton")
        btnSave:Dock(TOP) btnSave:DockMargin(0, 15, 0, 10) btnSave:SetTall(40)
        btnSave:SetText("СОХРАНИТЬ И ПРИМЕНИТЬ") btnSave:SetIcon("icon16/disk.png")
        btnSave.DoClick = function()
            local col = Vector(curColor.r, curColor.g, curColor.b)
            SavePreset(curModel, cOffL, cOffR, col, cSoundInt, cDoImpact, cShowRings, cShowBoom, cDmgLaser, cDmgSlam, cKnockback)
            ApplyAndNetworkPreset(cOffL, cOffR, col, cSoundInt, cDoImpact, cShowRings, cShowBoom, cDmgLaser, cDmgSlam, cKnockback)
            surface.PlaySound("buttons/button14.wav")
            ply:ChatPrint("[Homelander] Настройки сохранены для модели " .. curModel)
            
            cbPresets:Clear()
            cbPresets:SetValue("Выберите сохраненную модель...")
            for mdl, _ in pairs(GetPresets()) do
                cbPresets:AddChoice(mdl)
            end
        end
    end
    
    concommand.Add("homelander_editor", OpenHomelanderEditor)

    list.Set("DesktopWindows", "HomelanderEditor", {
        title = "Настройки Хоумлендера",
        icon = "materials/vgui/entities/sm_weapon_homelander.png",
        init = function(icon, window)
            window:Remove()
            OpenHomelanderEditor()
        end
    })
end
