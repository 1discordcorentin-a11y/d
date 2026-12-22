-- oink.industries
-- lua source: addons/gmodrp_content/lua/weapons/weapon_unoreverse.lua
if (SERVER) then
    AddCSLuaFile()
    util.AddNetworkString"UnoTimer"
end

if (CLIENT) then
    SWEP.PrintName = "UNO Reverse"
    SWEP.Slot = 2
    SWEP.SlotPos = 7
    SWEP.ViewModelFOV = 65
    SWEP.WepSelectIcon = surface.GetTextureID("vgui/entities/weapon_unoreverse")

    language.Add("weapon_unoreverse", "UNO Reverse")
    killicon.Add("weapon_unoreverse", "vgui/entities/weapon_unoreverse", color_white)
end

SWEP.Purpose = "Makes u invincible."
SWEP.Instructions = "Simply hold it and any attacker recieves thier damage."
SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.Category = "Other"
SWEP.UseHands = true
SWEP.HoldType = "magic"

SWEP.ViewModel = "models/jaanus/c_shuriken.mdl"
SWEP.WorldModel = "models/weapons/w_grenade.mdl"

SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.ShowViewModel = true
SWEP.ShowWorldModel = false

SWEP.ViewModelBoneMods = {
    ["ValveBiped.Bip01_R_UpperArm"] = {
        scale = Vector(1, 1, 1),
        pos = Vector(0, 0, 0),
        angle = Angle(-52.432, -34.477, 49.641)
    },
    ["shuriken"] = {
        scale = Vector(0.009, 0.009, 0.009),
        pos = Vector(0, 0, 0),
        angle = Angle(0, 0, 0)
    }
}

SWEP.VElements = {
    ["v_element"] = {
        type = "Model",
        model = "models/hunter/plates/plate1x1.mdl",
        bone = "shuriken",
        rel = "",
        pos = Vector(-1.159, 1.25, 0.5),
        angle = Angle(-136.754, -15.195, 127.732),
        size = Vector(0.1, 0.05, 0.02),
        color = color_white,
        surpresslightning = false,
        material = "models/unoreverse",
        skin = 0,
        bodygroup = {}
    }
}

SWEP.WElements = {
    ["w_element"] = {
        type = "Model",
        model = "models/hunter/plates/plate1x1.mdl",
        bone = "ValveBiped.Bip01_R_Hand",
        rel = "",
        pos = Vector(3.944, 0.808, 0),
        angle = Angle(112.514, 0, 90),
        size = Vector(0.15, 0.079, 0.02),
        color = color_white,
        surpresslightning = false,
        material = "models/unoreverse",
        skin = 0,
        bodygroup = {}
    }
}

if (CLIENT) then
    function SWEP:GetViewModelPosition(pos, ang)
        pos = pos + ang:Forward() * 4
        return pos, ang
    end
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    self:SetWeaponHoldType(self.HoldType)
    if (CLIENT) then
        dmg_uno_lol = 0
        self.VElements = table.FullCopy(self.VElements)
        self.WElements = table.FullCopy(self.WElements)
        self.ViewModelBoneMods = table.FullCopy(self.ViewModelBoneMods)
        self:SetWeaponHoldType(self.HoldType)

        self:CreateModels(self.VElements) -- create viewmodels
        self:CreateModels(self.WElements) -- create worldmodels

        if (IsValid(self:GetOwner()) and (!self:GetOwner():IsNPC())) then
            local vm = self:GetOwner():GetViewModel()
            if (IsValid(vm)) then
                self:ResetBonePositions(vm)

                if (self.ShowViewModel == nil or self.ShowViewModel) then
                    vm:SetColor(color_white)
                else
                    vm:SetColor(ColorAlpha(color_white, 1))
                    vm:SetMaterial("Debug/hsv")
                end
            end
        end
    end
end

if (CLIENT) then
    SWEP.vRenderOrder = nil
    function SWEP:ViewModelDrawn()
        local vm = self:GetOwner():GetViewModel()
        if (!IsValid(vm)) then
            return
        end

        if (!self.VElements) then
            return
        end

        self:UpdateBonePositions(vm)

        if (!self.vRenderOrder) then
            self.vRenderOrder = {}
            for k, v in pairs(self.VElements) do
                if (v.type == "Model") then
                    table.insert(self.vRenderOrder, 1, k)
                elseif (v.type == "Sprite" or v.type == "Quad") then
                    table.insert(self.vRenderOrder, k)
                end
            end
        end

        for k, name in ipairs(self.vRenderOrder) do
            local v = self.VElements[name]
            if (!v) then
                self.vRenderOrder = nil
                break
            end

            if (v.hide) then
                continue
            end

            local model = v.modelEnt
            local sprite = v.spriteMaterial

            if (!v.bone) then
                continue
            end

            local pos, ang = self:GetBoneOrientation(self.VElements, v, vm)
            if (!pos) then
                continue
            end

            if (v.type == "Model" and IsValid(model)) then
                model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
                ang:RotateAroundAxis(ang:Up(), v.angle.y)
                ang:RotateAroundAxis(ang:Right(), v.angle.p)
                ang:RotateAroundAxis(ang:Forward(), v.angle.r)

                model:SetAngles(ang)
                local matrix = Matrix()
                matrix:Scale(v.size)
                model:EnableMatrix("RenderMultiply", matrix)

                if (v.material == "") then
                    model:SetMaterial("")
                elseif (model:GetMaterial() != v.material) then
                    model:SetMaterial(v.material)
                end

                if (v.skin and v.skin != model:GetSkin()) then
                    model:SetSkin(v.skin)
                end

                if (v.bodygroup) then
                    for b, g in pairs(v.bodygroup) do
                        if (model:GetBodygroup(b) != g) then
                            model:SetBodygroup(b, g)
                        end
                    end
                end

                if (v.surpresslightning) then
                    render.SuppressEngineLighting(true)
                end

                render.SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
                render.SetBlend(v.color.a / 255)
                model:DrawModel()
                render.SetBlend(1)
                render.SetColorModulation(1, 1, 1)

                if (v.surpresslightning) then
                    render.SuppressEngineLighting(false)
                end
            elseif (v.type == "Sprite" and sprite) then
                local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
                render.SetMaterial(sprite)
                render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
            elseif (v.type == "Quad" and v.draw_func) then
                local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
                ang:RotateAroundAxis(ang:Up(), v.angle.y)
                ang:RotateAroundAxis(ang:Right(), v.angle.p)
                ang:RotateAroundAxis(ang:Forward(), v.angle.r)

                cam.Start3D2D(drawpos, ang, v.size)
                    v.draw_func(self)
                cam.End3D2D()
            end
        end
    end

    SWEP.wRenderOrder = nil
    function SWEP:DrawWorldModel()
        if (self.ShowWorldModel == nil or self.ShowWorldModel) then
            self:DrawModel()
        end

        if (!self.WElements) then
            return
        end

        if (!self.wRenderOrder) then
            self.wRenderOrder = {}

            for k, v in pairs(self.WElements) do
                if (v.type == "Model") then
                    table.insert(self.wRenderOrder, 1, k)
                elseif (v.type == "Sprite" or v.type == "Quad") then
                    table.insert(self.wRenderOrder, k)
                end
            end
        end

        if (IsValid(self:GetOwner())) then
            bone_ent = self:GetOwner()
        else
            bone_ent = self -- when the weapon is dropped
        end

        for k, name in pairs(self.wRenderOrder) do
            local v = self.WElements[name]
            if (!v) then
                self.wRenderOrder = nil
                break
            end

            if (v.hide) then
                continue
            end

            local pos, ang

            if (v.bone) then
                pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent)
            else
                pos, ang = self:GetBoneOrientation(self.WElements, v, bone_ent, "ValveBiped.Bip01_R_Hand")
            end

            if (!pos) then
                continue
            end

            local model = v.modelEnt
            local sprite = v.spriteMaterial

            if (v.type == "Model" and IsValid(model)) then
                model:SetPos(pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z)
                ang:RotateAroundAxis(ang:Up(), v.angle.y)
                ang:RotateAroundAxis(ang:Right(), v.angle.p)
                ang:RotateAroundAxis(ang:Forward(), v.angle.r)

                model:SetAngles(ang)
                local matrix = Matrix()
                matrix:Scale(v.size)
                model:EnableMatrix("RenderMultiply", matrix)

                if (v.material == "") then
                    model:SetMaterial("")
                elseif (model:GetMaterial() != v.material) then
                    model:SetMaterial(v.material)
                end

                if (v.skin and v.skin != model:GetSkin()) then
                    model:SetSkin(v.skin)
                end

                if (v.bodygroup) then
                    for b, g in pairs(v.bodygroup) do
                        if (model:GetBodygroup(b) != g) then
                            model:SetBodygroup(b, g)
                        end
                    end
                end

                if (v.surpresslightning) then
                    render.SuppressEngineLighting(true)
                end

                render.SetColorModulation(v.color.r / 255, v.color.g / 255, v.color.b / 255)
                render.SetBlend(v.color.a / 255)

                model:DrawModel()

                render.SetBlend(1)
                render.SetColorModulation(1, 1, 1)

                if (v.surpresslightning) then
                    render.SuppressEngineLighting(false)
                end
            elseif (v.type == "Sprite" and sprite) then
                local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
                render.SetMaterial(sprite)
                render.DrawSprite(drawpos, v.size.x, v.size.y, v.color)
            elseif (v.type == "Quad" and v.draw_func) then
                local drawpos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
                ang:RotateAroundAxis(ang:Up(), v.angle.y)
                ang:RotateAroundAxis(ang:Right(), v.angle.p)
                ang:RotateAroundAxis(ang:Forward(), v.angle.r)

                cam.Start3D2D(drawpos, ang, v.size)
                    v.draw_func(self)
                cam.End3D2D()
            end
        end
    end

    function SWEP:GetBoneOrientation(basetab, tab, ent, bone_override)
        local bone, pos, ang
        if (tab.rel and tab.rel != "") then
            local v = basetab[tab.rel]
            if (!v) then
                return
            end

            pos, ang = self:GetBoneOrientation(basetab, v, ent)
            if (!pos) then
                return
            end

            pos = pos + ang:Forward() * v.pos.x + ang:Right() * v.pos.y + ang:Up() * v.pos.z
            ang:RotateAroundAxis(ang:Up(), v.angle.y)
            ang:RotateAroundAxis(ang:Right(), v.angle.p)
            ang:RotateAroundAxis(ang:Forward(), v.angle.r)
        else
            bone = ent:LookupBone(bone_override or tab.bone)
            if (!bone) then
                return
            end

            pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)
            local m = ent:GetBoneMatrix(bone)
            if (m) then
                pos, ang = m:GetTranslation(), m:GetAngles()
            end

            if (IsValid(self:GetOwner()) and self:GetOwner():IsPlayer() and (!self:GetOwner():IsNPC()) and
                ent == self:GetOwner():GetViewModel() and self.ViewModelFlip) then
                ang.r = -ang.r -- fixes mirrored models
            end
        end

        return pos, ang
    end

    function SWEP:CreateModels(tab)
        if (!tab) then
            return
        end

        for k, v in pairs(tab) do
            if (v.type == "Model" and v.model and v.model != "" and (!IsValid(v.modelEnt) or v.createdModel != v.model) and string.find(v.model, ".mdl") and file.Exists(v.model, "GAME")) then
                v.modelEnt = ClientsideModel(v.model, RENDER_GROUP_VIEW_MODEL_OPAQUE)
                if (IsValid(v.modelEnt)) then
                    v.modelEnt:SetPos(self:GetPos())
                    v.modelEnt:SetAngles(self:GetAngles())
                    v.modelEnt:SetParent(self)
                    v.modelEnt:SetNoDraw(true)
                    v.createdModel = v.model
                else
                    v.modelEnt = nil
                end
            elseif (v.type == "Sprite" and v.sprite and v.sprite != "" and (!v.spriteMaterial or v.createdSprite != v.sprite) and file.Exists("materials/" .. v.sprite .. ".vmt", "GAME")) then
                local name = v.sprite .. "-"
                local params = {
                    ["$basetexture"] = v.sprite
                }

                -- make sure we create a unique name based on the selected options
                local tocheck = {
                    "nocull",
                    "additive",
                    "vertexalpha",
                    "vertexcolor",
                    "ignorez"
                }

                for i, j in pairs(tocheck) do
                    if (v[j]) then
                        params["$" .. j] = 1
                        name = name .. "1"
                    else
                        name = name .. "0"
                    end
                end

                v.createdSprite = v.sprite
                v.spriteMaterial = CreateMaterial(name, "UnlitGeneric", params)
            end
        end
    end

    local allbones
    local hasGarryFixedBoneScalingYet = false
    function SWEP:UpdateBonePositions(vm)
        if (self.ViewModelBoneMods) then
            if (!vm:GetBoneCount()) then
                return
            end

            local loopthrough = self.ViewModelBoneMods
            if (!hasGarryFixedBoneScalingYet) then
                allbones = {}
                for i = 0, vm:GetBoneCount() do
                    local bonename = vm:GetBoneName(i)
                    if (self.ViewModelBoneMods[bonename]) then
                        allbones[bonename] = self.ViewModelBoneMods[bonename]
                    else
                        allbones[bonename] = {
                            scale = Vector(1, 1, 1),
                            pos = Vector(0, 0, 0),
                            angle = Angle(0, 0, 0)
                        }
                    end
                end

                loopthrough = allbones
            end

            for k, v in pairs(loopthrough) do
                local bone = vm:LookupBone(k)
                if (!bone) then
                    continue
                end

                local s = Vector(v.scale.x,v.scale.y,v.scale.z)
                local p = Vector(v.pos.x,v.pos.y,v.pos.z)
                local ms = Vector(1, 1, 1)
                if (!hasGarryFixedBoneScalingYet) then
                    local cur = vm:GetBoneParent(bone)
                    while (cur >= 0) do
                        local pscale = loopthrough[vm:GetBoneName(cur)].scale
                        ms = ms * pscale
                        cur = vm:GetBoneParent(cur)
                    end
                end

                s = s * ms

                if (vm:GetManipulateBoneScale(bone) != s) then
                    vm:ManipulateBoneScale(bone, s)
                end

                if (vm:GetManipulateBoneAngles(bone) != v.angle) then
                    vm:ManipulateBoneAngles(bone, v.angle)
                end

                if (vm:GetManipulateBonePosition(bone) != p) then
                    vm:ManipulateBonePosition(bone, p)
                end
            end
        else
            self:ResetBonePositions(vm)
        end
    end

    function SWEP:ResetBonePositions(vm)
        if (!vm:GetBoneCount()) then
            return
        end

        for i = 0, vm:GetBoneCount() do
            vm:ManipulateBoneScale(i, Vector(1, 1, 1))
            vm:ManipulateBoneAngles(i, Angle(0, 0, 0))
            vm:ManipulateBonePosition(i, Vector(0, 0, 0))
        end
    end

    function table.FullCopy(tab)
        if not tab then return nil end

        local cache = {}
        local function Copy(obj)
            if type(obj) ~= "table" then
                if type(obj) == "Vector" then
                    return Vector(obj.x, obj.y, obj.z)
                elseif type(obj) == "Angle" then
                    return Angle(obj.p, obj.y, obj.r)
                else
                    return obj
                end
            end

            if cache[obj] then return cache[obj] end

            local new_table = {}
            cache[obj] = new_table

            for k, v in pairs(obj) do
                new_table[Copy(k)] = Copy(v)
            end

            return new_table
        end

        return Copy(tab)
    end
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Deploy()
    if CLIENT then
        dmg_uno_lol = 0
        local timerunopls = 3
        timer.Create("UnoFix By otecgmod", 1, 3, function()
            timerunopls = timerunopls - 1
        end)
        hook.Add("HUDPaint", "UnoReverse otecgmod FIX", function()
            if timerunopls <= 0 then return hook.Remove("HUDPaint", "UnoReverse otecgmod FIX") end
            draw.SimpleText("Начнет действовать через: "..tostring(timerunopls), "ui.22", ScrW() / 2, ScrH() / 1.05, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        end)
    end

    if SERVER then
        if not self.DamageTaken then self.DamageTaken = 0 end
        self.DamageTaken = 0
        timer.Create("UnoFix By otecgmod"..self:GetOwner():SteamID64(), 3, 1, function()
            if not IsValid(self:GetOwner()) then return end
            self:GetOwner().UnoReverseGod = true
        end)
    end

    self:SendWeaponAnim(ACT_VM_DRAW)
    return true
end

function SWEP:Holster()
    if SERVER then
        self:GetOwner().UnoReverseGod = false
        if IsValid(self:GetOwner()) then
            timer.Remove("UnoFix By otecgmod"..self:GetOwner():SteamID64())
        end
    end
    if (CLIENT and IsValid(self:GetOwner()) and (!self:GetOwner():IsNPC())) then
        local vm = self:GetOwner():GetViewModel()
        if (IsValid(vm)) then
            self:ResetBonePositions(vm)
        end
        self:GetOwner():SetFOV(0, 0.25)
        timer.Remove("UnoFix By otecgmod")
        hook.Remove("HUDPaint", "UnoReverse otecgmod FIX")
    end
    return true
end

function SWEP:OnRemove()
    self:Holster()
end

function SWEP:OnDrop()
    self:Holster()
end

hook.Remove("PlayerShouldTakeDamage", "UNO", function(pl)
    local wep = pl:GetActiveWeapon()
    if (IsValid(wep) and wep:GetClass() == "weapon_unoreverse" and pl.UnoReverseGod) then
        return false
    end
end)

hook.Add("EntityTakeDamage", "UNODamageTracker", function(p, dmg)
    if not p:IsPlayer() then return end
    local wep = p:GetActiveWeapon()
    if IsValid(wep) and wep:GetClass() == 'weapon_unoreverse' then

        if p.UnoReverseGod then
            wep.DamageTaken = wep.DamageTaken + dmg:GetDamage()
            -- print("Получил урон: ", wep.DamageTaken, dmg:GetDamage())
            net.Start"UnoTimer"
            net.WriteInt(2, 4)
            net.WriteInt(wep.DamageTaken, 13)
            net.Send(p)
        end

        if wep.DamageTaken >= 3000 then
            p.UnoReverseGod = false
            p:EmitSound("uno_off.mp3")
            -- print("Отключился ГОД МОД В EntityTakeDamage УРОН ПРИВЫСИЛ 30", wep.DamageTaken, p.UnoReverseGod)

            timer.Create("UnoDamageTracker"..p:SteamID64(), 3, 1, function()
                p.UnoReverseGod = true
                wep.DamageTaken = 0
                p.FirstDamageUnoTrackerDamage = false
                -- print("Включился год мод", p.UnoReverseGod, wep.DamageTaken, p.FirstDamageUnoTrackerDamage)
            end)

            net.Start"UnoTimer"
            net.WriteInt(1, 4)
            net.WriteInt(wep.DamageTaken, 13)
            net.Send(p)

            if not p.FirstDamageUnoTrackerDamage then p.FirstDamageUnoTrackerDamage = true; return true end
        end

        if p.UnoReverseGod then
            return true
        -- elseif not p.UnoReverseGod then
        -- 	print(p.UnoReverseGod, p, "false?")
        -- 	return false
        end

    end
end)

if CLIENT then
    local math_Round = math.Round
    local math_Clamp = math.Clamp

    dmg_uno_lol = 0

    surface.CreateFont("dadadada", {
        font = "ui.40",
        size = 13,
        weight = 1300,
    })

    net.Receive("UnoTimer", function()
        local typeee = net.ReadInt(4)
        if typeee == 1 then
            local timerunopls = 3
            timer.Create("UnoDamageTracker By dan", 1, 3, function()
                timerunopls = timerunopls - 1
            end)
            hook.Add("HUDPaint", "UnoReverse damage tracker dan FIX", function()
                if timerunopls <= 0 then dmg_uno_lol = 0 return hook.Remove("HUDPaint", "UnoReverse damage tracker dan FIX") end
                draw.SimpleText("Восстановится через: "..tostring(timerunopls), "ui.22", ScrW() / 2, ScrH() / 1.05, Color( 255, 255, 255, 255 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
            end)
        elseif typeee == 2 then
            dmg_uno_lol = net.ReadInt(13)
        end
    end)

    local w, h = ScrW(), ScrH()
    local lvlWide, lvlHight = 150, 10

    local MaxEXP = 3000
    local LerpedEXP = dmg_uno_lol

    hook.Add("HUDPaint", "UnoReverse damage tracker dan FIX___", function()
        local wep = LocalPlayer():GetActiveWeapon()
        if IsValid(wep) and wep:GetClass() == 'weapon_unoreverse' then

            if dmg_uno_lol ~= math_Round(LerpedEXP) then
                LerpedEXP = Lerp((FrameTime() * 3) / 0.33, LerpedEXP, dmg_uno_lol)
            end

            draw.SimpleText(dmg_uno_lol, "dadadada", w * 0.5 - lvlWide / 2 - 5, h / 1.032, Color(255, 255, 255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

            draw.RoundedBoxEx(15, w * 0.5 - lvlWide / 2, h / 1.035, lvlWide, lvlHight, Color(0, 0, 0, 124), true, true, true, true)
            draw.RoundedBoxEx(15, w * 0.5 - lvlWide / 2, h / 1.035, math_Clamp((LerpedEXP * lvlWide) / MaxEXP, 0, lvlWide), lvlHight, Color(170, 255, 0, 75), true, true, true, true)

            draw.SimpleText(MaxEXP, "dadadada", w * 0.5 + lvlWide / 2 + 5, h / 1.032, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

        end
    end)

end

