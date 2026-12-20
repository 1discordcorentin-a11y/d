-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/admacs/admin_wings.lua
-- ============================================================================
-- IRONCLAD FIXED: КРЫЛЬЯ АДМИНИСТРАЦИИ (admin_wings.lua)
--   - Убраны двойные крылья над головой (PointShop больше не рисует дубль!)
--   - Родная анимированная модель сидит точно на спине по стоку
--   - Полная видимость от любого 3-го лица (скрыто от 1-го)
--   - Сохранение выбранного цвета (!крылья / /wings) в PData + антиспам
-- Установка: addons/[ps]pointshop-master/lua/pointshop/items/admacs/admin_wings.lua
-- ============================================================================

if SERVER then
    resource.AddWorkshop("1413893364")

    local function AddDir(dir)
        local files, dirs = file.Find(dir .. "/*", "GAME")
        if files then
            for _, f in ipairs(files) do
                resource.AddFile(dir .. "/" .. f)
            end
        end
        if dirs then
            for _, d in ipairs(dirs) do
                AddDir(dir .. "/" .. d)
            end
        end
    end

    AddDir("models/models/aldwings")
    AddDir("materials/models/wings")
end

ITEM.Name              = "Крылья Администрации"
ITEM.Price             = 0
ITEM.Model             = "models/models/aldwings/wings.mdl"
ITEM.SingleUse         = false
ITEM.AllowedUserGroups = { "superadmin" }
-- Намеренно БЕЗ ITEM.Attachment и ITEM.Bone: PointShop не создаёт дублирующую неподвижную модель!

function ITEM:CanPlayerBuy(ply) return false end
function ITEM:CanPlayerSell(ply) return false end

-- Железобетонная страховка: даже если ClientsideModel была создана, возвращаем nil -> PointShop не рисует дубль!
function ITEM:ModifyClientsideModel(ply, model, pos, ang)
    if IsValid(model) then model:SetNoDraw(true) end
    return nil, pos, ang
end

function ITEM:OnEquip(ply, modifications)
    if not IsValid(ply) then return end
    ply:SetNWBool("HasAdminWings", true)
    if SERVER then
        local r = math.Clamp(tonumber(ply:GetPData("PS_AdminWings_R", 1)) or 1, 0, 1)
        local g = math.Clamp(tonumber(ply:GetPData("PS_AdminWings_G", 1)) or 1, 0, 1)
        local b = math.Clamp(tonumber(ply:GetPData("PS_AdminWings_B", 1)) or 1, 0, 1)
        ply:SetNWVector("AdminWingsColor", Vector(r, g, b))
    end
end

function ITEM:OnHolster(ply)
    if not IsValid(ply) then return end
    ply:SetNWBool("HasAdminWings", false)
end

-- ==========================================
-- ФИЗИКА ПОЛЁТА / ПЛАНИРОВАНИЯ И КОМАНДА ЦВЕТА
-- ==========================================
hook.Add("SetupMove", "PS_AdminWings_SetupMove", function(ply, mv, cmd)
    if IsValid(ply) and ply:GetNWBool("HasAdminWings", false) then
        if mv:KeyDown(IN_JUMP) and not ply:IsOnGround() then
            local vel = mv:GetVelocity()
            local zVel = (vel.z <= -10) and math.abs(vel.z) or 0
            mv:SetVelocity(vel + Vector(0, 0, (ply:GetJumpPower() + zVel) / 20))
        end
    end
end)

hook.Add("Move", "PS_AdminWings_Move", function(ply, mv)
    if IsValid(ply) and ply:GetNWBool("HasAdminWings", false) then
        if mv:KeyDown(IN_SPEED) then
            local vel = mv:GetVelocity()
            local upSpeed = vel:DotProduct(Vector(0, 0, 1))
            if upSpeed <= -10 and not ply:IsOnGround() and ply:WaterLevel() == 0 then
                vel.z = vel.z * 0.95
                mv:SetVelocity(vel)
            end
        end
    end
end)

hook.Add("PlayerSay", "PS_AdminWings_ChatCommand", function(ply, text)
    if not IsValid(ply) then return end
    local lowerText = string.lower(string.Trim(tostring(text or "")))
    if (lowerText == "!крылья" or lowerText == "/wings") and ply:GetNWBool("HasAdminWings", false) then
        if SERVER then
            net.Start("PS_AdminWings_OpenMenu")
            net.Send(ply)
        end
        return ""
    end
end)

if SERVER then
    util.AddNetworkString("PS_AdminWings_OpenMenu")
    util.AddNetworkString("PS_AdminWings_UpdateColor")

    net.Receive("PS_AdminWings_UpdateColor", function(len, ply)
        if not IsValid(ply) or not ply:GetNWBool("HasAdminWings", false) then return end
        local now = CurTime()
        if (ply._psWingsCD or 0) > now then return end
        ply._psWingsCD = now + 0.3

        local col = net.ReadVector()
        if not isvector(col) then return end
        local r = math.Clamp(tonumber(col.x) or 1, 0, 1)
        local g = math.Clamp(tonumber(col.y) or 1, 0, 1)
        local b = math.Clamp(tonumber(col.z) or 1, 0, 1)

        ply:SetNWVector("AdminWingsColor", Vector(r, g, b))
        ply:SetPData("PS_AdminWings_R", r)
        ply:SetPData("PS_AdminWings_G", g)
        ply:SetPData("PS_AdminWings_B", b)
    end)
end

-- ==========================================
-- КЛИЕНТСКАЯ ЧАСТЬ: РОДНЫЕ АНИМИРОВАННЫЕ КРЫЛЬЯ НА СПИНЕ (0 ДУБЛЕЙ!)
-- ==========================================
if CLIENT then
    local ActiveWings = {}
    local VEC_WHITE    = Vector(1, 1, 1)
    local VEC_WING_OFF = Vector(-55, 10, 0)
    local C_BG         = Color(15, 15, 22, 245)
    local C_CYAN       = Color(0, 220, 255, 255)
    local C_BTN        = Color(0, 155, 185, 255)
    local C_BTN_HOV    = Color(0, 215, 245, 255)
    local C_WHITE      = Color(255, 255, 255, 255)

    local cvar_etp = nil
    local cvar_stp = nil

    net.Receive("PS_AdminWings_OpenMenu", function()
        local frame = vgui.Create("DFrame")
        frame:SetSize(300, 400)
        frame:Center()
        frame:SetTitle("")
        frame:MakePopup()
        frame.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, C_BG)
            surface.SetDrawColor(C_CYAN)
            surface.DrawOutlinedRect(0, 0, w, h, 2)
            draw.SimpleText("Настройка крыльев", "Trebuchet24", w * 0.5, 20, C_CYAN, TEXT_ALIGN_CENTER)
        end

        local mixer = vgui.Create("DColorMixer", frame)
        mixer:Dock(FILL)
        mixer:DockMargin(15, 40, 15, 50)
        mixer:SetPalette(true)
        mixer:SetAlphaBar(false)
        mixer:SetWangs(true)

        local curVec = LocalPlayer():GetNWVector("AdminWingsColor", VEC_WHITE)
        mixer:SetColor(Color(curVec.x * 255, curVec.y * 255, curVec.z * 255))

        local btn = vgui.Create("DButton", frame)
        btn:SetText("Применить")
        btn:SetFont("Trebuchet18")
        btn:SetTextColor(C_WHITE)
        btn:Dock(BOTTOM)
        btn:DockMargin(15, 0, 15, 15)
        btn:SetTall(35)
        btn.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, self:IsHovered() and C_BTN_HOV or C_BTN)
        end
        btn.DoClick = function()
            local c = mixer:GetColor()
            net.Start("PS_AdminWings_UpdateColor")
                net.WriteVector(Vector(c.r / 255, c.g / 255, c.b / 255))
            net.SendToServer()
            frame:Close()
        end
    end)

    hook.Add("PostPlayerDraw", "PS_AdminWings_Draw", function(ply)
        if not IsValid(ply) or not ply:Alive() or not ply:GetNWBool("HasAdminWings", false) then
            if IsValid(ActiveWings[ply]) then
                ActiveWings[ply]:Remove()
                ActiveWings[ply] = nil
            end
            return
        end

        if cvar_etp == nil then cvar_etp = GetConVar("thirdperson_etp") or false end
        if cvar_stp == nil then cvar_stp = GetConVar("simple_thirdperson_enabled") or false end

        local lp = LocalPlayer()
        if ply == lp then
            local inThirdPerson = ply:ShouldDrawLocalPlayer()
                or (cvar_etp and cvar_etp:GetBool())
                or (cvar_stp and cvar_stp:GetBool())
                or (GetViewEntity() ~= ply)
            if not inThirdPerson then return end
        end

        local wings = ActiveWings[ply]
        if not IsValid(wings) then
            wings = ClientsideModel("models/models/aldwings/wings.mdl")
            if not IsValid(wings) then return end

            wings:SetNoDraw(true)
            wings:ClearPoseParameters()
            wings:ResetSequenceInfo()
            local idleSeq = wings:LookupSequence("idle")
            if idleSeq > 0 then
                wings:ResetSequence(idleSeq)
                wings:SetCycle(1)
            end
            ActiveWings[ply] = wings
        end

        local spine1Bone = ply:LookupBone("ValveBiped.Bip01_Spine2")
        local spine2Bone = ply:LookupBone("ValveBiped.Bip01_Spine4")

        if spine1Bone and not spine2Bone then spine2Bone = spine1Bone
        elseif not spine1Bone and spine2Bone then spine1Bone = spine2Bone
        elseif not spine1Bone and not spine2Bone then return end

        local bPos1, bAng1 = ply:GetBonePosition(spine1Bone)
        local bPos2, bAng2 = ply:GetBonePosition(spine2Bone)

        local bonePos = Vector(Lerp(0.5, bPos1.x, bPos2.x), Lerp(0.5, bPos1.y, bPos2.y), Lerp(0.5, bPos1.z, bPos2.z))
        local boneAng = LerpAngle(0.5, bAng1, bAng2)

        boneAng:RotateAroundAxis(boneAng:Up(), 90)
        boneAng:RotateAroundAxis(boneAng:Forward(), 90)

        wings:SetAngles(boneAng)
        wings:SetPos(bonePos + boneAng:Forward() * -8)

        local wingSpine = wings:LookupBone("ValveBiped.Bip01_Spine4")
        if wingSpine then
            wings:ManipulateBonePosition(wingSpine, VEC_WING_OFF)
        end

        local seqIdle = wings:LookupSequence("idle")
        local seqFly  = wings:LookupSequence("flying")
        local seq     = seqIdle
        local rate    = 1
        local vel     = ply:GetVelocity()

        if ply:GetMoveType() == MOVETYPE_NOCLIP then
            seq  = seqFly
            rate = math.Clamp(vel:Length() / 600, 0.3, 1.2)
        elseif vel:Length() > 15 and not ply:IsOnGround() then
            seq  = seqFly
            rate = math.Clamp(vel:Length() / 200, 0.3, 3)
        end

        if wings:GetSequence() ~= seq and seq > 0 then
            wings:ResetSequence(seq)
            wings:SetCycle(0)
        end

        wings:FrameAdvance(FrameTime())
        wings:SetPlaybackRate(rate)

        local col = ply:GetNWVector("AdminWingsColor", VEC_WHITE)
        render.SetColorModulation(col.x, col.y, col.z)
        wings:DrawModel()
        render.SetColorModulation(1, 1, 1)
    end)

    hook.Add("EntityRemoved", "PS_AdminWings_Cleanup", function(ent)
        if IsValid(ent) and ent:IsPlayer() and IsValid(ActiveWings[ent]) then
            ActiveWings[ent]:Remove()
            ActiveWings[ent] = nil
        end
    end)
end

