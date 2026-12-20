-- oink.industries
-- lua source: addons/pulse_pedshop/lua/autorun/sh_pedshop.lua
--[[
    PED SHOP - Boutique de skins (PNJ + menu E)
    Emplacement : garrysmod/addons/pedshop/lua/autorun/sh_pedshop.lua
    (ou garrysmod/lua/autorun/sh_pedshop.lua)
]]

PedShop = PedShop or {}

---------------------------------------------------------------------
-- CONFIG
---------------------------------------------------------------------
PedShop.Pos       = Vector(-2175.617920, 10515.742188, 125.121872)
PedShop.Ang       = Angle(0, 88.140503, 0)
PedShop.NPCModel  = "models/player/suits/group3/male_08_shirt_tie.mdl"
PedShop.NPCName   = "Boutique de Vêtements"
PedShop.UseDist   = 400 -- distance max pour acheter

-- Compatibilite Advanced Character Creator :
-- delais (en secondes) auquel le skin achete est reapplique apres un spawn
PedShop.ReapplyDelays  = { 0.5, 1.5, 3, 6 }
-- intervalle (en secondes) de la verification permanente (0 = desactive)
PedShop.EnforceInterval = 1

-- Commandes de chat (admin) qui changent le modele d'un joueur : le modele
-- choisi passe PAR-DESSUS le skin du pedshop (jusqu'au prochain respawn,
-- changement de metier, ou re-equipement d'un skin chez le vendeur).
PedShop.OverrideCommands = { "!setmodel", "/setmodel", "!setmodele", "/setmodele" }

-- Categories (onglets du menu) : { id, label }
PedShop.Cats = {
    { "owned",    "Mes Vêtements" },
    { "femmes",   "Femmes" },
    { "hommes",   "Hommes" },
    { "citoyenf", "Citoyennes" },
    { "citoyenh", "Citoyens" },
    { "costume1", "Costumes 1" },
    { "costume2", "Costumes 2" },
    { "costume3", "Costumes 3" },
}

-- Prix par categorie (modifie-les ici)
PedShop.Prices = {
    femmes   = 50,
    hommes   = 50,
    citoyenf = 100,
    citoyenh = 100,
    costume1 = 450,
    costume2 = 450,
    costume3 = 450,
    illegal  = 450,
}

PedShop.Peds = {}

local function Add(cat, name, model)
    PedShop.Peds[#PedShop.Peds + 1] = { cat = cat, name = name, model = model, price = PedShop.Prices[cat] }
end

-- Femmes / Hommes (citizens Half-Life 2 de base)
for i = 1, 6 do
    Add("femmes", "Femme " .. i, string.format("models/player/group01/female_%02d.mdl", i))
end
for i = 1, 9 do
    Add("hommes", "Homme " .. i, string.format("models/player/group01/male_%02d.mdl", i))
end

-- Citoyens (models/humans/modern) : 100$ la tenue
-- (les doublons sont ignores automatiquement)
local CITIZENS = {
    "models/humans/modern/female_01.mdl",
    "models/humans/modern/female_02.mdl",
    "models/humans/modern/female_03.mdl",
    "models/humans/modern/female_04.mdl",
    "models/humans/modern/female_06.mdl",
    "models/humans/modern/female_07.mdl",
    "models/humans/modern/male_01_01.mdl",
    "models/humans/modern/male_01_02.mdl",
    "models/humans/modern/male_01_03.mdl",
    "models/humans/modern/male_02_01.mdl",
    "models/humans/modern/male_02_02.mdl",
    "models/humans/modern/male_02_03.mdl",
    "models/humans/modern/male_03_01.mdl",
    "models/humans/modern/male_03_01.mdl",
    "models/humans/modern/male_03_03.mdl",
    "models/humans/modern/male_03_04.mdl",
    "models/humans/modern/male_03_05.mdl",
    "models/humans/modern/male_03_06.mdl",
    "models/humans/modern/male_03_07.mdl",
    "models/humans/modern/male_04_01.mdl",
    "models/humans/modern/male_04_02.mdl",
    "models/humans/modern/male_04_03.mdl",
    "models/humans/modern/male_04_04.mdl",
    "models/humans/modern/male_05_01.mdl",
    "models/humans/modern/male_05_02.mdl",
    "models/humans/modern/male_05_03.mdl",
    "models/humans/modern/male_05_04.mdl",
    "models/humans/modern/male_05_05.mdl",
    "models/humans/modern/male_06_01.mdl",
    "models/humans/modern/male_06_02.mdl",
    "models/humans/modern/male_06_03.mdl",
    "models/humans/modern/male_06_04.mdl",
    "models/humans/modern/male_06_05.mdl",
    "models/humans/modern/male_07_01.mdl",
    "models/humans/modern/male_07_02.mdl",
    "models/humans/modern/male_07_03.mdl",
    "models/humans/modern/male_07_04.mdl",
    "models/humans/modern/male_07_05.mdl",
    "models/humans/modern/male_07_06.mdl",
    "models/humans/modern/male_08_01.mdl",
    "models/humans/modern/male_08_02.mdl",
    "models/humans/modern/male_08_03.mdl",
    "models/humans/modern/male_08_04.mdl",
    "models/humans/modern/male_09_01.mdl",
    "models/humans/modern/male_09_02.mdl",
    "models/humans/modern/male_09_03.mdl",
    "models/humans/modern/male_09_04.mdl",
}
do
    local seen = {}
    for _, m in ipairs(CITIZENS) do
        if not seen[m] then
            seen[m] = true
            local f = string.match(m, "female_(%d+)%.mdl$")
            if f then
                Add("citoyenf", "Citoyenne " .. f, m)
            else
                local a, b = string.match(m, "male_(%d+)_(%d+)%.mdl$")
                if a then Add("citoyenh", "Citoyen " .. a .. "-" .. b, m) end
            end
        end
    end
end

-- Costumes : [groupe] = { [numero] = { variantes } }
local ALL = { "open", "open_tie", "shirt", "shirt_tie" }
local LABEL = { open = "Ouvert", open_tie = "Ouvert cravate", shirt = "Chemise", shirt_tie = "Chemise cravate" }
local SUITS = {
    [1] = { [1]=ALL,[2]=ALL,[3]=ALL,[4]=ALL,[5]=ALL,[6]=ALL,[7]=ALL,[8]=ALL,[9]=ALL },
    [2] = { [1]={ "open" },[2]=ALL,[4]=ALL,[5]=ALL,[6]=ALL,[7]=ALL,[8]=ALL,[9]=ALL },
    [3] = { [1]=ALL,[2]=ALL,[3]=ALL,[4]={ "open", "open_tie" },[8]=ALL },
}
for g = 1, 3 do
    local nums = {}
    for n in pairs(SUITS[g]) do nums[#nums + 1] = n end
    table.sort(nums)
    for _, n in ipairs(nums) do
        for _, v in ipairs(SUITS[g][n]) do
            Add("costume" .. g, string.format("%02d %s", n, LABEL[v]),
                string.format("models/player/suits/group%d/male_%02d_%s.mdl", g, n, v))
        end
    end
end



---------------------------------------------------------------------
-- ENTITE PNJ (partagee)
---------------------------------------------------------------------
local ENT = {}
ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "PNJ Boutique de skins"
ENT.Category  = "Ped Shop"
ENT.Spawnable = false

if SERVER then
    function ENT:Initialize()
        self:SetModel(PedShop.NPCModel)
        self:SetSolid(SOLID_BBOX)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetUseType(SIMPLE_USE)
        self:SetCollisionGroup(COLLISION_GROUP_PLAYER)
        local seq = self:LookupSequence("idle_all_01")
        if seq <= 0 then seq = self:LookupSequence("idle") end
        if seq > 0 then self:ResetSequence(seq) end
    end

    function ENT:Use(ply)
        if not IsValid(ply) or not ply:IsPlayer() then return end
        PedShop.OpenFor(ply)
    end
else
    function ENT:Draw()
        self:DrawModel()
        local pos = self:GetPos() + Vector(0, 0, 80)
        local ang = Angle(0, LocalPlayer():EyeAngles().y - 90, 90)
        cam.Start3D2D(pos, ang, 0.12)
            draw.RoundedBox(8, -150, -22, 300, 44, Color(20, 20, 24, 220))
            draw.RoundedBoxEx(8, -150, 16, 300, 6, Color(212, 175, 55), false, false, true, true)
            draw.SimpleText(PedShop.NPCName, "DermaLarge", 0, -2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.End3D2D()
    end
end

scripted_ents.Register(ENT, "ped_shop_npc")

---------------------------------------------------------------------
-- SERVEUR
---------------------------------------------------------------------
if SERVER then
    util.AddNetworkString("PedShop_Open")
    util.AddNetworkString("PedShop_Buy")
    util.AddNetworkString("PedShop_Equip")
    util.AddNetworkString("PedShop_Sync")

    local DIR = "pedshop"
    file.CreateDir(DIR)

    local function path(ply) return DIR .. "/" .. ply:SteamID64() .. ".txt" end

    local function Load(ply)
        local data = { owned = {}, equipped = nil }
        if file.Exists(path(ply), "DATA") then
            local t = util.JSONToTable(file.Read(path(ply), "DATA") or "")
            if istable(t) then data = t; data.owned = data.owned or {} end
        end
        ply.PedShopData = data
    end

    local function Save(ply)
        if not ply.PedShopData then return end
        file.Write(path(ply), util.TableToJSON(ply.PedShopData))
    end

    local function Notify(ply, msg, isError)
        if DarkRP and DarkRP.notify then
            DarkRP.notify(ply, isError and 1 or 0, 4, msg)
        else
            ply:ChatPrint(msg)
        end
    end

    local function GetPed(model)
        for _, p in ipairs(PedShop.Peds) do
            if p.model == model then return p end
        end
    end

    local function Sync(ply)
        local d = ply.PedShopData or { owned = {} }
        net.Start("PedShop_Sync")
            net.WriteTable(d.owned)
            net.WriteString(d.equipped or "")
        net.Send(ply)
    end

    local function NearNPC(ply)
        for _, e in ipairs(ents.FindByClass("ped_shop_npc")) do
            if e:GetPos():DistToSqr(ply:GetPos()) <= PedShop.UseDist ^ 2 then return true end
        end
        return false
    end

    function PedShop.OpenFor(ply)
        if not ply.PedShopData then Load(ply) end
        net.Start("PedShop_Open")
        net.Send(ply)
        Sync(ply)
    end

    -- Applique le skin achete PAR-DESSUS le modele de Advanced Character Creator.
    -- Si le joueur n'a rien equipe, on ne touche a rien : ACC garde la main.
    local function Apply(ply)
        if not IsValid(ply) or not ply:Alive() then return end
        -- un !setmodel vient d'etre fait : on laisse la main
        if ply.PedShopHold and CurTime() < ply.PedShopHold then return end
        if ply.PedShopForced then
            if string.lower(ply:GetModel()) == ply.PedShopForced then return end
            ply.PedShopForced = nil -- le modele a ete change par autre chose : on reprend
        end
        local d = ply.PedShopData
        local m = d and d.equipped
        if m and m ~= "" and d.owned[m] and GetPed(m) then
            if ply:GetModel() ~= m then
                ply:SetModel(m)
            end
        end
    end

    -- ACC applique son modele de facon asynchrone (chargement du personnage,
    -- changement de personnage, fin de creation...). On reapplique donc
    -- plusieurs fois apres chaque evenement, puis on surveille en continu.
    local function ApplyDelayed(ply)
        ply.PedShopForced = nil
        ply.PedShopHold = nil
        for _, t in ipairs(PedShop.ReapplyDelays) do
            timer.Simple(t, function() if IsValid(ply) then Apply(ply) end end)
        end
    end

    -- Achat
    net.Receive("PedShop_Buy", function(_, ply)
        local model = net.ReadString()
        local ped = GetPed(model)
        if not ped or not NearNPC(ply) then return end
        if not ply.PedShopData then Load(ply) end
        if ply.PedShopData.owned[model] then
            Notify(ply, "Tu possedes deja ce skin.", true) return
        end

        if ply.canAfford then
            if not ply:canAfford(ped.price) then
                Notify(ply, "Tu n'as pas assez d'argent.", true) return
            end
            ply:addMoney(-ped.price)
        else
            Notify(ply, "Systeme d'argent introuvable.", true) return
        end

        ply.PedShopData.owned[model] = true
        Save(ply)
        Notify(ply, "Achat reussi : " .. ped.name .. " (-" .. ped.price .. "$)")
        Sync(ply)
    end)

    -- Equiper
    net.Receive("PedShop_Equip", function(_, ply)
        local model = net.ReadString()
        if not ply.PedShopData then Load(ply) end
        if not GetPed(model) or not ply.PedShopData.owned[model] then return end
        ply.PedShopData.equipped = model
        Save(ply)
        ply.PedShopForced = nil
        ply.PedShopHold = nil
        ply.LastPlayermodel = nil -- bodygroupr : ne pas remettre l'ancien ped au respawn
        ply:SetModel(model)
        Notify(ply, "Skin equipe !")
        Sync(ply)
    end)

    hook.Add("PlayerInitialSpawn", "PedShop_Load", Load)
    hook.Add("PlayerDisconnected", "PedShop_Save", Save)
    hook.Add("PlayerSpawn", "PedShop_Reapply", ApplyDelayed)
    hook.Add("OnPlayerChangedTeam", "PedShop_Reapply2", ApplyDelayed)

    -- Compatibilite !setmodel (admin) : le modele choisi est PRIORITAIRE sur le
    -- skin du pedshop. On detecte la commande, on suspend l'enforce le temps que
    -- la commande s'execute, puis on memorise le nouveau modele comme "force".
    local function ParseArgs(str)
        local args = {}
        local i = 1
        while i <= #str do
            local c = str:sub(i, i)
            if c == '"' then
                local e = str:find('"', i + 1, true) or (#str + 1)
                args[#args + 1] = str:sub(i + 1, e - 1)
                i = e + 1
            elseif c:match("%s") then
                i = i + 1
            else
                local e = str:find("%s", i) or (#str + 1)
                args[#args + 1] = str:sub(i, e - 1)
                i = e
            end
        end
        return args
    end

    local function FindTargets(speaker, arg)
        local out = {}
        if not arg or arg == "" or arg:find("/", 1, true) or arg:find(".mdl", 1, true) then
            out[1] = speaker
            return out
        end
        local a = string.lower(arg)
        if a == "^" or a == "@me" then out[1] = speaker return out end
        if a == "*" or a == "@all" then return player.GetAll() end
        for _, p in ipairs(player.GetAll()) do
            if string.find(string.lower(p:Nick()), a, 1, true) or p:SteamID() == arg then
                out[#out + 1] = p
            end
        end
        if #out == 0 then out[1] = speaker end
        return out
    end

    hook.Add("PlayerSay", "PedShop_SetModelOverride", function(speaker, text)
        local cmd = string.lower(string.match(text, "^(%S+)") or "")
        local ok = false
        for _, c in ipairs(PedShop.OverrideCommands) do
            if cmd == c then ok = true break end
        end
        if not ok then return end

        local args = ParseArgs(string.sub(text, #cmd + 1))
        for _, t in ipairs(FindTargets(speaker, args[1])) do
            if IsValid(t) then
                local before = string.lower(t:GetModel())
                t.PedShopHold = CurTime() + 3 -- suspend l'enforce pendant l'execution
                timer.Simple(0.5, function()
                    if not IsValid(t) then return end
                    local now = string.lower(t:GetModel())
                    t.PedShopHold = nil
                    if now ~= before then
                        t.PedShopForced = now
                    end
                end)
            end
        end
    end)

    -- Verification permanente : si ACC (ou autre chose) remet le modele de base,
    -- on remet le skin achete.
    if (PedShop.EnforceInterval or 0) > 0 then
        timer.Create("PedShop_Enforce", PedShop.EnforceInterval, 0, function()
            for _, ply in ipairs(player.GetAll()) do
                Apply(ply)
            end
        end)
    end

    -- Compatibilite bodygroupr (armoire) :
    -- si le joueur change de ped via bodygroupr, ce choix est PRIORITAIRE sur le
    -- skin du pedshop : on retire le skin equipe (il reste possede, il suffit de
    -- le re-equiper au PNJ pour le remettre par-dessus).
    local function HookBodygroupr()
        local orig = net.Receivers and net.Receivers["bodyman_model_change"]
        if not orig then return end -- bodygroupr non installe
        net.Receive("bodyman_model_change", function(len, ply)
            local before = string.lower(ply:GetModel())
            orig(len, ply)
            if not IsValid(ply) then return end
            if string.lower(ply:GetModel()) == before then return end -- rien n'a change

            if not ply.PedShopData then Load(ply) end
            local d = ply.PedShopData
            if d.equipped and d.equipped ~= "" then
                d.equipped = nil
                Save(ply)
                Sync(ply)
                Notify(ply, "Ped change via l'armoire : ton skin du pedshop est retire (re-equipe-le chez le vendeur pour le remettre).")
            end
        end)
    end
    -- apres le chargement de tous les addons (bodygroupr compris)
    hook.Add("InitPostEntity", "PedShop_HookBodygroupr", function()
        timer.Simple(1, HookBodygroupr)
    end)
    -- si le fichier est recharge en cours de partie (lua_refresh / refresh)
    if GAMEMODE then timer.Simple(1, HookBodygroupr) end

    -- Spawn du PNJ
    local function SpawnNPC()
        for _, e in ipairs(ents.FindByClass("ped_shop_npc")) do e:Remove() end
        local npc = ents.Create("ped_shop_npc")
        npc:SetPos(PedShop.Pos)
        npc:SetAngles(PedShop.Ang)
        npc:Spawn()
        npc:DropToFloor()
    end
    hook.Add("InitPostEntity", "PedShop_Spawn", SpawnNPC)
    hook.Add("PostCleanupMap", "PedShop_Respawn", SpawnNPC)
end

---------------------------------------------------------------------
-- CLIENT : MENU
---------------------------------------------------------------------
if CLIENT then
    local owned, equipped = {}, ""
    local menu
    local currentCat = "femmes"

    surface.CreateFont("PedShop_Title", { font = "Roboto", size = 28, weight = 800 })
    surface.CreateFont("PedShop_Name",  { font = "Roboto", size = 20, weight = 700 })
    surface.CreateFont("PedShop_Small", { font = "Roboto", size = 16, weight = 500 })

    local C_BG   = Color(18, 18, 22)
    local C_CARD = Color(30, 30, 36)
    local C_GOLD = Color(212, 175, 55)
    local C_GREEN = Color(60, 170, 90)
    local C_GREY = Color(70, 70, 78)

    local function Money(n)
        return string.Comma(n) .. " $"
    end

    ---------------------------------------------------------------
    -- APERCU EN GROS : clic sur un ped
    --   clic gauche + glisser : tourner
    --   molette               : zoomer / dezoomer
    --   clic droit + glisser  : monter / descendre la camera
    ---------------------------------------------------------------
    local preview

    local function OpenPreview(ped)
        if IsValid(preview) then preview:Remove() end

        local sw, sh = ScrW(), ScrH()

        -- fond sombre plein ecran
        preview = vgui.Create("DPanel")
        preview:SetSize(sw, sh)
        preview:SetPos(0, 0)
        preview:MakePopup()
        preview:SetKeyboardInputEnabled(true)
        preview.Paint = function(s, w, h)
            surface.SetDrawColor(0, 0, 0, 200)
            surface.DrawRect(0, 0, w, h)
        end
        preview.OnMousePressed = function(s) s:Remove() end -- clic en dehors = fermer
        preview.OnKeyCodePressed = function(s, key)
            if key == KEY_ESCAPE then s:Remove() end
        end

        local pw, ph = math.min(sw * 0.7, 900), math.min(sh * 0.9, 820)
        local box = vgui.Create("DPanel", preview)
        box:SetSize(pw, ph)
        box:Center()
        box.Paint = function(s, w, h)
            draw.RoundedBox(12, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(12, 0, 0, w, 70, C_CARD, true, true, false, false)
            draw.RoundedBox(0, 0, 68, w, 3, C_GOLD)
            draw.SimpleText(ped.name:upper(), "PedShop_Title", 24, 35, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.RoundedBox(10, 20, 85, w - 40, h - 85 - 120 - 10, C_CARD) -- fond du modele
        end

        local close = vgui.Create("DButton", box)
        close:SetSize(40, 40)
        close:SetPos(pw - 55, 15)
        close:SetText("")
        close.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and Color(190, 55, 55) or C_GREY)
            draw.SimpleText("X", "PedShop_Name", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        close.DoClick = function() preview:Remove() end

        -- bas de la fenetre : aide + bouton acheter/equiper
        local footerH = 120
        local mp = vgui.Create("DModelPanel", box)
        mp:SetPos(20, 85)
        mp:SetSize(pw - 40, ph - 85 - footerH - 10)
        mp:SetModel(ped.model)
        mp:SetFOV(30)
        mp:SetCursor("sizeall")

        local YAW_DEFAULT, DIST_DEFAULT, Z_DEFAULT = 0, 200, 36
        local yaw, dist, lookZ = YAW_DEFAULT, DIST_DEFAULT, Z_DEFAULT
        local autoRotate = true
        local dragBtn, lastX, lastY

        function mp:LayoutEntity(e)
            if autoRotate and not dragBtn then yaw = (yaw + FrameTime() * 25) % 360 end
            e:SetAngles(Angle(0, yaw, 0))
            self:SetCamPos(Vector(dist, 0, lookZ))
            self:SetLookAt(Vector(0, 0, lookZ))
        end

        function mp:OnMousePressed(code)
            if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end
            dragBtn = code
            lastX, lastY = gui.MouseX(), gui.MouseY()
            self:MouseCapture(true)
        end

        function mp:OnMouseReleased(code)
            if code == dragBtn then
                dragBtn = nil
                self:MouseCapture(false)
            end
        end

        function mp:OnCursorMoved()
            if not dragBtn then return end
            local x, y = gui.MouseX(), gui.MouseY()
            local dx, dy = x - lastX, y - lastY
            lastX, lastY = x, y
            if dragBtn == MOUSE_LEFT then
                yaw = (yaw - dx * 0.6) % 360
            else
                lookZ = math.Clamp(lookZ + dy * 0.2, 6, 72)
            end
        end

        function mp:OnMouseWheeled(delta)
            dist = math.Clamp(dist - delta * 14, 40, 280)
            return true
        end

        -- DModelPanel est un bouton : on neutralise son clic
        mp.DoClick = function() end

        local fy = ph - footerH
        local hint = vgui.Create("DPanel", box)
        hint:SetPos(20, fy)
        hint:SetSize(pw - 40, 36)
        hint.Paint = function(s, w, h)
            draw.SimpleText("Clic gauche + glisser : tourner   |   Molette : zoomer   |   Clic droit + glisser : monter / descendre",
                "PedShop_Small", w / 2, h / 2, Color(180, 180, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        -- petits boutons : recentrer / rotation auto
        local function SmallBtn(x, text, fn, isActive)
            local b = vgui.Create("DButton", box)
            b:SetPos(x, fy + 40)
            b:SetSize(130, 40)
            b:SetText("")
            b.Paint = function(s, w, h)
                local on = isActive and isActive()
                local c = on and C_GOLD or (s:IsHovered() and Color(90, 90, 98) or C_GREY)
                draw.RoundedBox(8, 0, 0, w, h, c)
                draw.SimpleText(text, "PedShop_Small", w / 2, h / 2, on and Color(20, 20, 20) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            b.DoClick = function() surface.PlaySound("buttons/button15.wav") fn() end
        end
        SmallBtn(20, "Recentrer", function()
            yaw, dist, lookZ = YAW_DEFAULT, DIST_DEFAULT, Z_DEFAULT
        end)
        SmallBtn(160, "Rotation auto", function() autoRotate = not autoRotate end, function() return autoRotate end)

        -- bouton acheter / equiper (etat lu en direct : se met a jour apres achat)
        local act = vgui.Create("DButton", box)
        act:SetSize(260, 52)
        act:SetPos(pw - 280, fy + 36)
        act:SetText("")
        act.Paint = function(s, w, h)
            local isOwned = owned[ped.model]
            local isEq = equipped == ped.model
            local label, col
            if isEq then label, col = "Equipe", C_GREY
            elseif isOwned then label, col = "Equiper", C_GOLD
            else label, col = "Acheter - " .. Money(ped.price), C_GREEN end
            if s:IsHovered() and not isEq then col = Color(col.r + 25, col.g + 25, col.b + 25) end
            draw.RoundedBox(8, 0, 0, w, h, col)
            draw.SimpleText(label, "PedShop_Name", w / 2, h / 2, isOwned and not isEq and Color(20, 20, 20) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        act.DoClick = function()
            if equipped == ped.model then return end
            surface.PlaySound("buttons/button14.wav")
            net.Start(owned[ped.model] and "PedShop_Equip" or "PedShop_Buy")
                net.WriteString(ped.model)
            net.SendToServer()
        end
    end

    local Build
    function Build()
        if IsValid(menu) then menu:Remove() end

        local sw, sh = ScrW(), ScrH()
        menu = vgui.Create("DFrame")
        menu:SetSize(math.min(sw * 0.8, 1100), math.min(sh * 0.8, 700))
        menu:Center()
        menu:SetTitle("")
        menu:ShowCloseButton(false)
        menu:MakePopup()
        menu:SetDraggable(false)
        menu.Paint = function(s, w, h)
            draw.RoundedBox(12, 0, 0, w, h, C_BG)
            draw.RoundedBoxEx(12, 0, 0, w, 70, C_CARD, true, true, false, false)
            draw.RoundedBox(0, 0, 68, w, 3, C_GOLD)
            draw.SimpleText(PedShop.NPCName:upper(), "PedShop_Title", 24, 35, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            local money = LocalPlayer().getDarkRPVar and LocalPlayer():getDarkRPVar("money") or 0
            draw.SimpleText(Money(money), "PedShop_Name", w - 80, 35, C_GOLD, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        local close = vgui.Create("DButton", menu)
        close:SetSize(40, 40)
        close:SetPos(menu:GetWide() - 55, 15)
        close:SetText("")
        close.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, s:IsHovered() and Color(190, 55, 55) or C_GREY)
            draw.SimpleText("X", "PedShop_Name", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        close.DoClick = function()
            if IsValid(preview) then preview:Remove() end
            menu:Remove()
        end

        -- Onglets
        local tx, ty = 20, 84
        local maxX = menu:GetWide() - 20
        for _, c in ipairs(PedShop.Cats) do
            local tab = vgui.Create("DButton", menu)
            surface.SetFont("PedShop_Name")
            local tw = surface.GetTextSize(c[2]) + 32
            if tx + tw > maxX then tx = 20 ty = ty + 48 end -- retour a la ligne
            tab:SetPos(tx, ty)
            tab:SetSize(tw, 40)
            tab:SetText("")
            tx = tx + tw + 8
            tab.Paint = function(s, w, h)
                local active = currentCat == c[1]
                draw.RoundedBox(8, 0, 0, w, h, active and C_GOLD or (s:IsHovered() and Color(45, 45, 52) or C_CARD))
                draw.SimpleText(c[2], "PedShop_Name", w / 2, h / 2, active and Color(20, 20, 20) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            tab.DoClick = function()
                surface.PlaySound("buttons/button15.wav")
                currentCat = c[1]
                Build()
            end
        end

        local scrollY = ty + 56
        local scroll = vgui.Create("DScrollPanel", menu)
        scroll:SetPos(20, scrollY)
        scroll:SetSize(menu:GetWide() - 40, menu:GetTall() - scrollY - 20)
        local bar = scroll:GetVBar()
        bar:SetWide(8)
        bar.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, C_CARD) end
        bar.btnGrip.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, C_GOLD) end
        bar.btnUp.Paint = function() end
        bar.btnDown.Paint = function() end

        local layout = vgui.Create("DIconLayout", scroll)
        layout:SetSize(scroll:GetWide() - 12, 0)
        layout:SetSpaceX(14)
        layout:SetSpaceY(14)

        local cardW, cardH = 230, 330

        local count = 0
        for _, ped in ipairs(PedShop.Peds) do
          if ped.cat == currentCat or (currentCat == "owned" and owned[ped.model]) then
            count = count + 1
            local card = layout:Add("DPanel")
            card:SetSize(cardW, cardH)
            local isOwned = owned[ped.model]
            local isEq = equipped == ped.model

            card.Paint = function(s, w, h)
                draw.RoundedBox(10, 0, 0, w, h, C_CARD)
                if isEq then
                    draw.RoundedBox(10, 0, 0, w, 4, C_GREEN)
                elseif isOwned then
                    draw.RoundedBox(10, 0, 0, w, 4, C_GOLD)
                end
                draw.SimpleText(ped.name, #ped.name > 14 and "PedShop_Small" or "PedShop_Name", w / 2, 222, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                if isOwned then
                    draw.SimpleText(isEq and "EQUIPE" or "POSSEDE", "PedShop_Small", w / 2, 246, isEq and C_GREEN or C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                else
                    draw.SimpleText(Money(ped.price), "PedShop_Small", w / 2, 246, C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end

            local mdl = vgui.Create("DModelPanel", card)
            mdl:SetPos(10, 10)
            mdl:SetSize(cardW - 20, 200)
            mdl:SetModel(ped.model)
            mdl:SetFOV(32)
            mdl:SetCamPos(Vector(190, 0, 38))
            mdl:SetLookAt(Vector(0, 0, 36))
            function mdl:LayoutEntity(e) e:SetAngles(Angle(0, RealTime() * 30 % 360, 0)) end
            mdl:SetCursor("hand")
            mdl.DoClick = function()
                surface.PlaySound("buttons/button15.wav")
                OpenPreview(ped)
            end
            mdl.PaintOver = function(s, w, h)
                if s:IsHovered() then
                    draw.RoundedBox(6, w / 2 - 70, h - 28, 140, 22, Color(0, 0, 0, 190))
                    draw.SimpleText("Clic : voir en grand", "PedShop_Small", w / 2, h - 17, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end

            local btn = vgui.Create("DButton", card)
            btn:SetPos(15, cardH - 60)
            btn:SetSize(cardW - 30, 42)
            btn:SetText("")
            local label, col
            if isEq then label, col = "Equipe", C_GREY
            elseif isOwned then label, col = "Equiper", C_GOLD
            else label, col = "Acheter", C_GREEN end
            btn.Paint = function(s, w, h)
                local c = col
                if s:IsHovered() and not isEq then c = Color(c.r + 25, c.g + 25, c.b + 25) end
                draw.RoundedBox(8, 0, 0, w, h, c)
                draw.SimpleText(label, "PedShop_Name", w / 2, h / 2, isOwned and not isEq and Color(20, 20, 20) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
            btn.DoClick = function()
                if isEq then return end
                surface.PlaySound("buttons/button14.wav")
                net.Start(isOwned and "PedShop_Equip" or "PedShop_Buy")
                    net.WriteString(ped.model)
                net.SendToServer()
            end
          end
        end

        if currentCat == "owned" and count == 0 then
            local empty = vgui.Create("DLabel", menu)
            empty:SetFont("PedShop_Name")
            empty:SetText("Tu n'as encore achete aucun skin.")
            empty:SetTextColor(Color(180, 180, 190))
            empty:SizeToContents()
            empty:SetPos(30, scrollY + 20)
        end

        if IsValid(preview) then preview:MoveToFront() end
    end

    net.Receive("PedShop_Open", function() Build() end)

    net.Receive("PedShop_Sync", function()
        owned = net.ReadTable()
        equipped = net.ReadString()
        if IsValid(menu) then Build() end
    end)
end
