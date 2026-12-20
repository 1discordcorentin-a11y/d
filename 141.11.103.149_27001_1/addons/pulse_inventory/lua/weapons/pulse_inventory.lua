-- oink.industries
-- lua source: addons/pulse_inventory/lua/weapons/pulse_inventory.lua
--[[---------------------------------------------------------------
    PULSE INVENTAIRE  -  SWEP "pulse_inventory"
    Emplacement : garrysmod/addons/pulse_inventory/lua/weapons/pulse_inventory.lua

    Clic gauche  : ramasser l'arme / l'entité visée
    Clic droit   : ouvrir / fermer le sac
    Dans le sac  : glisser-déposer pour déplacer, clic droit sur un objet
                   -> UTILISER (armes) / JETER
    Fermer       : bouton rouge en haut à droite ou touche ECHAP
-----------------------------------------------------------------]]

AddCSLuaFile()

SWEP.PrintName      = "Inventaire"
SWEP.Author         = "PULSE"
SWEP.Instructions   = ""
SWEP.Category       = "Inventaire Pulse"
SWEP.Spawnable      = true
SWEP.AdminOnly      = false

SWEP.Slot           = 1    -- 2e colonne du sélecteur d'armes (0 = 1re colonne)
SWEP.SlotPos        = 20   -- plus grand = placé plus bas, sous les Keys de DarkRP
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = true

SWEP.UseHands       = false
SWEP.ViewModel      = "models/weapons/c_arms_citizen.mdl"
SWEP.WorldModel     = ""
SWEP.HoldType       = "normal"

SWEP.Primary.ClipSize      = -1
SWEP.Primary.DefaultClip   = -1
SWEP.Primary.Automatic     = false
SWEP.Primary.Ammo          = "none"
SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = "none"

------------------------------------------------------------------
-- CONFIG
------------------------------------------------------------------
PulseInv = PulseInv or {}

PulseInv.ServerName  = "Inventaire"          -- "" = utilise le nom du serveur (hostname)
PulseInv.PickupRange = 150         -- distance de ramassage
PulseInv.VIPGroups   = { "vip", "VIP" }   -- usergroups considérés VIP
PulseInv.Slots       = { default = 4, vip = 8, superadmin = 8 }
PulseInv.MaxSlots    = 16          -- ne pas dépasser 16 (limite réseau 5 bits / UI)

-- Classes qu'on ne peut JAMAIS ramasser
PulseInv.Blacklist = {
    ["ch_atm"] = true,
    ["ch_atm_card_scanner"] = true,
    ["aas_bodygroup"] = true,
    ["aas_model"] = true,
    ["aas_npc_shop"]  = true,
    ["awl_computer"]  = true,
    ["ch_bitminer_shelf"]  = true,
    ["ch_bitminer_power_generator"] = true,
    ["ch_bitminer_power_combiner"] = true,
    ["ch_bitminer_power_rtg"] = true,
    ["ch_bitminer_power_solar"] = true,
    ["compact_printer"] = true,
    ["compact_printer_ink"] = true,
    ["ch_garbage_trash"]  = true,
    ["ch_garbage_large_trashbag"] = true,
    ["ch_garbage_trash_bin"] = true,
    ["ch_garbage_trash_dumpster"] = true,
    ["ch_garbage_medium_trashbag"] = true,
    ["terminal_medicmod"] = true,
    ["realistic_police_camera"] = true,
    ["realistic_police_screen"] = true,
    ["realistic_police_policescreen"] = true,
    ["slawer_mayor_board"] = true,
    ["slawer_mayor_computer"] = true,
    ["slawer_mayor_safe"] = true,
    ["slawer_mayor_television"] = true,
    ["cocaine_extractor"] = true,
    ["cocaine_stove"] = true,
    ["cocaine_drying_rack"] = true,
    ["bodyman_closet"] = true,
    ["zmlab_combiner"] = true,
    ["zmlab_filter"] = true,
    ["zmlab_frezzer"] = true,
    ["zmlab_collectcrate"] = true,
    ["zmlab_methylamin"] = true,
    ["zmlab_aluminium"] = true,
    ["zmlab_palette"] = true,
    ["cocaine_box"] = true,
    ["npc_accessory_vendor"] = true,
    ["superette_robbery_register"] = true,
    ["pulse_publicite"] = true,  
}

function PulseInv.GetMaxSlots(ply)
    if ply:IsSuperAdmin() then return PulseInv.Slots.superadmin end
    for _, g in ipairs(PulseInv.VIPGroups) do
        if ply:IsUserGroup(g) then return PulseInv.Slots.vip end
    end
    return PulseInv.Slots.default
end

------------------------------------------------------------------
-- SWEP (partagé)
------------------------------------------------------------------
function SWEP:Initialize()
    self:SetHoldType("normal") -- rien dans les mains
end

function SWEP:Deploy() return true end
function SWEP:Holster() return true end
function SWEP:Reload() end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.4)
    if not SERVER then return end
    PulseInv.TryPickup(self:GetOwner())
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.5)
    if not SERVER then return end
    PulseInv.Sync(self:GetOwner(), true)
end

------------------------------------------------------------------
-- SERVEUR
------------------------------------------------------------------
if SERVER then
    util.AddNetworkString("PulseInv_Sync")
    util.AddNetworkString("PulseInv_Action")

    local function Notify(ply, msg)
        ply:PrintMessage(HUD_PRINTTALK, "[PULSE] " .. msg)
    end

    ------------------------------------------------------------------
    -- SAUVEGARDE (garrysmod/data/pulse_inv/<steamid64>.json)
    ------------------------------------------------------------------
    file.CreateDir("pulse_inv")

    local function SavePath(ply)
        local sid = ply:SteamID64()
        if not sid then return nil end
        return "pulse_inv/" .. sid .. ".json"
    end

    function PulseInv.Load(ply)
        ply.PulseInv = {}
        local path = SavePath(ply)
        if path and file.Exists(path, "DATA") then
            local t = util.JSONToTable(file.Read(path, "DATA") or "")
            if istable(t) then
                for k, v in pairs(t) do
                    local i = tonumber(k)
                    if i and i >= 1 and i <= PulseInv.MaxSlots and istable(v) and v.class and v.kind then
                        ply.PulseInv[i] = v
                    end
                end
            end
        end
        ply.PulseInvLoaded = true
    end

    function PulseInv.Save(ply)
        if not IsValid(ply) or not ply.PulseInvLoaded then return end
        local path = SavePath(ply)
        if not path then return end

        local out = {}
        for i, it in pairs(ply.PulseInv or {}) do out[tostring(i)] = it end
        file.Write(path, util.TableToJSON(out))
    end

    function PulseInv.Get(ply)
        if not ply.PulseInvLoaded then PulseInv.Load(ply) end
        return ply.PulseInv
    end

    -- Chargement à la connexion, sauvegarde à la déconnexion / arrêt du serveur
    hook.Add("PlayerInitialSpawn", "PulseInv_Load", function(ply)
        PulseInv.Load(ply)
    end)

    hook.Add("PlayerDisconnected", "PulseInv_Save", function(ply)
        PulseInv.Save(ply)
    end)

    hook.Add("ShutDown", "PulseInv_SaveAll", function()
        for _, ply in ipairs(player.GetAll()) do PulseInv.Save(ply) end
    end)

    -- Envoie l'inventaire au joueur (open = true -> ouvre/ferme le menu)
    function PulseInv.Sync(ply, open)
        local inv = PulseInv.Get(ply)
        net.Start("PulseInv_Sync")
        net.WriteBool(open or false)
        net.WriteUInt(PulseInv.GetMaxSlots(ply), 5)
        for i = 1, PulseInv.MaxSlots do
            local it = inv[i]
            net.WriteBool(it ~= nil)
            if it then
                net.WriteString(it.class)
                net.WriteString(it.model or "")
                net.WriteString(it.name or it.class)
                net.WriteString(it.kind)
            end
        end
        net.Send(ply)
    end

    -- Hook perso : return false pour interdire le ramassage
    -- hook.Add("PulseInv_CanPickup", "x", function(ply, ent) ... end)
    function PulseInv.CanPickup(ply, ent)
        if not IsValid(ent) or ent:IsPlayer() or ent:IsNPC() or ent:IsVehicle() or ent:IsWorld() then return false end
        if IsValid(ent:GetParent()) then return false end

        local class = ent:GetClass()
        if PulseInv.Blacklist[class] then return false end

        local isWeapon = ent:IsWeapon()

        if isWeapon then
            -- Refuse seulement si l'arme est actuellement tenue par quelqu'un
            local own = ent:GetOwner()
            if IsValid(own) and (own:IsPlayer() or own:IsNPC()) and own.GetWeapon and own:GetWeapon(class) == ent then
                return false, "Cette arme est tenue par quelqu'un."
            end
        elseif class ~= "prop_physics" and not scripted_ents.Get(class) then
            return false, "Cet objet n'est pas ramassable."
        end

        -- Respect des protections de props (FPP, etc.) -- pas pour les armes au sol
        if not isWeapon and class ~= "spawned_weapon" then
            if ent.CPPICanPhysgun and not ent:CPPICanPhysgun(ply) then
                return false, "Cet objet est protégé."
            end
        end

        if hook.Run("PulseInv_CanPickup", ply, ent) == false then
            return false, "Ramassage refusé."
        end
        return true
    end

    local function MakeItem(ent)
        local class = ent:GetClass()
        local it = { class = class, model = ent:GetModel() or "", skin = ent:GetSkin() }

        -- DarkRP : les armes lâchées sont des "spawned_weapon" -> on stocke la vraie arme
        local wclass = (class == "spawned_weapon") and (ent.weaponclass or (ent.GetWeaponClass and ent:GetWeaponClass()))
        if wclass and wclass ~= "" then
            local t = weapons.Get(wclass)
            it.class = wclass
            it.kind  = "weapon"
            it.name  = (t and t.PrintName) or wclass
            if it.model == "" and t then it.model = t.WorldModel or "" end
            it.clip1 = ent.clip1 or -1
            it.clip2 = ent.clip2 or -1
            it.ammo1 = ent.ammoadd or 0     -- munitions de réserve (primaire)
            it.ammo2 = ent.ammoadd2 or 0    -- munitions de réserve (secondaire)
            return it
        end

        if ent:IsWeapon() then
            it.kind = "weapon"
            local t = weapons.Get(class)
            it.name = (t and t.PrintName) or class
            if it.model == "" and t then it.model = t.WorldModel or "" end
            it.clip1 = ent:Clip1()
            it.clip2 = ent:Clip2()
            it.ammo1 = ent.PulseAmmo1 or 0
            it.ammo2 = ent.PulseAmmo2 or 0
        else
            it.kind = "entity"
            if class == "prop_physics" then
                it.name = string.GetFileFromFilename(it.model)
            else
                local t = scripted_ents.Get(class)
                it.name = (t and t.PrintName and t.PrintName ~= "") and t.PrintName or class
            end
        end
        return it
    end

    local function SpawnItem(ply, it)
        local start = ply:GetShootPos()
        local tr = util.TraceHull({
            start  = start,
            endpos = start + ply:GetAimVector() * 70,
            mins   = Vector(-8, -8, -8),
            maxs   = Vector(8, 8, 8),
            filter = ply,
        })

        -- DarkRP : une arme jetée doit devenir un "spawned_weapon" (comme /drop),
        -- sinon elle se ré-équipe toute seule au contact du joueur.
        if it.kind == "weapon" and scripted_ents.Get("spawned_weapon") then
            local t = weapons.Get(it.class)
            local model = it.model
            if not model or model == "" then model = (t and t.WorldModel) or "" end
            if model == "" then model = "models/weapons/w_pistol.mdl" end

            local sw = ents.Create("spawned_weapon")
            if IsValid(sw) then
                sw:SetModel(model)
                sw.weaponclass = it.class
                sw.nodupe = true
                sw.clip1 = it.clip1 or -1
                sw.clip2 = it.clip2 or -1
                sw.ammoadd = it.ammo1 or 0
                sw.ammoadd2 = it.ammo2 or 0
                sw:SetPos(tr.HitPos)
                sw:SetAngles(Angle(0, ply:EyeAngles().y, 0))
                sw:Spawn()
                sw:Activate()
                local ph = sw:GetPhysicsObject()
                if IsValid(ph) then ph:Wake() end
                return sw
            end
        end

        local ent = ents.Create(it.class)
        if not IsValid(ent) then return nil end

        if it.kind == "entity" and it.class == "prop_physics" and it.model ~= "" then
            ent:SetModel(it.model)
        end

        ent:SetPos(tr.HitPos)
        ent:SetAngles(Angle(0, ply:EyeAngles().y, 0))
        ent:Spawn()
        ent:Activate()

        if it.skin then ent:SetSkin(it.skin) end
        if it.kind == "weapon" then
            if it.clip1 and it.clip1 >= 0 then ent:SetClip1(it.clip1) end
            if it.clip2 and it.clip2 >= 0 then ent:SetClip2(it.clip2) end
            ent.PulseAmmo1 = it.ammo1 or 0
            ent.PulseAmmo2 = it.ammo2 or 0
        end

        local phys = ent:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() end
        return ent
    end

    function PulseInv.TryPickup(ply)
        if not IsValid(ply) then return end

        local start = ply:GetShootPos()
        local tr = util.TraceHull({
            start  = start,
            endpos = start + ply:GetAimVector() * PulseInv.PickupRange,
            mins   = Vector(-5, -5, -5),
            maxs   = Vector(5, 5, 5),
            filter = ply,
        })

        local ent = tr.Entity

        -- Les armes au sol sont souvent "non solides" pour les traces :
        -- si la trace n'a rien donné de ramassable, on cherche l'arme/entité
        -- la plus proche de la ligne de visée.
        if not (IsValid(ent) and PulseInv.CanPickup(ply, ent)) then
            local aim = ply:GetAimVector()
            local range = PulseInv.PickupRange
            local best, bestDist
            for _, e in ipairs(ents.FindInSphere(start + aim * (range * 0.5), range * 0.65)) do
                if IsValid(e) and PulseInv.CanPickup(ply, e) then
                    local rel = e:WorldSpaceCenter() - start
                    local proj = rel:Dot(aim)
                    if proj > 0 and proj <= range then
                        local d = (rel - aim * proj):Length()
                        if d < 35 and (not bestDist or d < bestDist) then
                            best, bestDist = e, d
                        end
                    end
                end
            end
            if best then ent = best end
        end

        if not IsValid(ent) then return end

        local ok, reason = PulseInv.CanPickup(ply, ent)
        if not ok then
            Notify(ply, reason or "Tu ne peux pas ramasser ça.")
            return
        end

        local inv = PulseInv.Get(ply)
        local max = PulseInv.GetMaxSlots(ply)
        local free
        for i = 1, max do
            if not inv[i] then free = i break end
        end

        if not free then
            Notify(ply, "Ton sac est plein ! (" .. max .. " emplacements)")
            return
        end

        inv[free] = MakeItem(ent)
        ent:Remove()
        PulseInv.Save(ply)
        ply:EmitSound("items/ammo_pickup.wav", 60)
        PulseInv.Sync(ply, false)
    end

    -- Actions envoyées par le menu : 1 = déplacer, 2 = jeter, 3 = utiliser
    net.Receive("PulseInv_Action", function(_, ply)
        if not IsValid(ply) or not ply:Alive() then return end

        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "pulse_inventory" then return end

        if (ply.PulseInvNext or 0) > CurTime() then return end
        ply.PulseInvNext = CurTime() + 0.1

        local act = net.ReadUInt(2)
        local a   = net.ReadUInt(5)
        local b   = net.ReadUInt(5)

        local inv = PulseInv.Get(ply)
        local max = PulseInv.GetMaxSlots(ply)

        if a < 1 or a > PulseInv.MaxSlots or not inv[a] then
            PulseInv.Sync(ply, false)
            return
        end

        if act == 1 then
            -- Déplacer / échanger
            if b >= 1 and b <= max and a ~= b then
                inv[a], inv[b] = inv[b], inv[a]
            end

        elseif act == 2 then
            -- Jeter
            local ent = SpawnItem(ply, inv[a])
            if IsValid(ent) then
                inv[a] = nil
            else
                Notify(ply, "Impossible de jeter cet objet.")
            end

        elseif act == 3 then
            -- Utiliser (armes uniquement)
            local it = inv[a]
            if it.kind == "weapon" then
                if ply:HasWeapon(it.class) then
                    Notify(ply, "Tu as déjà cette arme sur toi.")
                else
                    local w = ply:Give(it.class, true)
                    if IsValid(w) then
                        if it.clip1 and it.clip1 >= 0 then w:SetClip1(it.clip1) end
                        if it.clip2 and it.clip2 >= 0 then w:SetClip2(it.clip2) end

                        -- munitions de réserve : on les rend exactement comme elles étaient
                        local t1, t2 = w:GetPrimaryAmmoType(), w:GetSecondaryAmmoType()
                        if it.ammo1 and it.ammo1 > 0 and t1 >= 0 then ply:GiveAmmo(it.ammo1, t1, true) end
                        if it.ammo2 and it.ammo2 > 0 and t2 >= 0 then ply:GiveAmmo(it.ammo2, t2, true) end

                        inv[a] = nil
                    else
                        Notify(ply, "Impossible d'équiper cette arme.")
                    end
                end
            end
        end

        PulseInv.Save(ply)
        PulseInv.Sync(ply, false)
    end)
end

------------------------------------------------------------------
-- CLIENT
------------------------------------------------------------------
if CLIENT then
    -- Rien dans les mains
    function SWEP:PreDrawViewModel() return true end
    function SWEP:DrawWorldModel() end
    function SWEP:DrawWorldModelTranslucent() end

    surface.CreateFont("PulseInv_Big",   { font = "Roboto", size = 36, weight = 900 })
    surface.CreateFont("PulseInv_Title", { font = "Roboto", size = 26, weight = 800 })
    surface.CreateFont("PulseInv_Small", { font = "Roboto", size = 15, weight = 600 })

    PulseInv.Data = PulseInv.Data or {}
    PulseInv.Max  = PulseInv.Max or 4

    local ACC = Color(120, 90, 255)

    local function ease(x) return 1 - (1 - x) ^ 3 end

    local function SName()
        if PulseInv.ServerName ~= "" then return PulseInv.ServerName end
        return GetHostName()
    end

    local function DispName(it)
        local n = it.name or it.class
        if string.sub(n, 1, 1) == "#" then n = language.GetPhrase(string.sub(n, 2)) end
        return n
    end

    local function SendAction(act, a, b)
        net.Start("PulseInv_Action")
        net.WriteUInt(act, 2)
        net.WriteUInt(a, 5)
        net.WriteUInt(b or 0, 5)
        net.SendToServer()
    end

    -- Polygone avec gestion du sens
    local function Poly(cx, cy, s, pts, col)
        local t = {}
        for i, p in ipairs(pts) do t[i] = { x = cx + p[1] * s, y = cy + p[2] * s } end
        local area = 0
        for i = 1, #t do
            local a, b = t[i], t[i % #t + 1]
            area = area + (a.x * b.y - b.x * a.y)
        end
        if area < 0 then t = table.Reverse(t) end
        surface.SetDrawColor(col)
        surface.DrawPoly(t)
    end

    -- Petit sac dont le rabat s'ouvre (open = 0 fermé -> 1 ouvert)
    local function DrawBag(cx, cy, s, open)
        draw.NoTexture()
        local oy = cy - s * 0.3
        Poly(cx, oy, s, { { -.30, 0 }, { .30, 0 }, { .42, .62 }, { -.42, .62 } }, Color(110, 80, 235))
        Poly(cx, oy, s, { { -.30, 0 }, { .30, 0 }, { .34, .08 }, { -.34, .08 } }, Color(15, 12, 30))
        local yb = Lerp(open, .20, -.24)
        Poly(cx, oy, s, { { -.34, 0 }, { .34, 0 }, { .30, yb }, { -.30, yb } }, Color(160, 135, 255))
        -- petite sangle
        Poly(cx, oy, s, { { -.36, .30 }, { .36, .30 }, { .38, .36 }, { -.38, .36 } }, Color(75, 55, 175))
    end

    local function BuildCount()
        local c = PulseInv.Max
        for k in pairs(PulseInv.Data) do if k > c then c = k end end
        return c
    end

    local function MakeIcon(parent, it)
        local mat = "entities/" .. it.class .. ".png"
        if file.Exists("materials/" .. mat, "GAME") then
            local img = vgui.Create("DImage", parent)
            img:Dock(FILL)
            img:DockMargin(6, 6, 6, 20)
            img:SetImage(mat)
            img:SetMouseInputEnabled(false)
        elseif it.model ~= "" then
            local ic = vgui.Create("SpawnIcon", parent)
            ic:Dock(FILL)
            ic:DockMargin(4, 4, 4, 18)
            ic:SetModel(it.model, it.skin)
            ic:SetMouseInputEnabled(false)
        else
            local lbl = vgui.Create("DLabel", parent)
            lbl:Dock(FILL)
            lbl:SetText("?")
            lbl:SetFont("PulseInv_Title")
            lbl:SetContentAlignment(5)
            lbl:SetMouseInputEnabled(false)
        end
    end

    function PulseInv.Open()
        if IsValid(PulseInv.Menu) then PulseInv.Menu:Remove() end

        local count  = BuildCount()
        local cols   = 4
        local rows   = math.ceil(count / cols)
        local SZ, GAP, PAD, HEAD = 92, 10, 22, 70
        local W = PAD * 2 + cols * SZ + (cols - 1) * GAP
        local H = HEAD + rows * SZ + (rows - 1) * GAP + 44
        local sname = SName()

        local frame = vgui.Create("DFrame")
        PulseInv.Menu = frame
        frame:SetSize(W, H)
        frame:Center()
        frame:SetTitle("")
        frame:ShowCloseButton(false)
        frame:SetDraggable(false)
        frame:MakePopup()
        frame.Paint = function() end
        frame.Start = SysTime()
        frame.T = 0

        surface.PlaySound("items/ammocrate_open.wav")

        -- Contenu (apparaît après l'ouverture du sac)
        local content = vgui.Create("DPanel", frame)
        frame.Content = content
        content:Dock(FILL)
        content:SetAlpha(0)
        content.Paint = function(s, w, h)
            draw.RoundedBox(14, 0, 0, w, h, Color(18, 18, 26, 248))
            draw.RoundedBoxEx(14, 0, 0, w, HEAD - 8, Color(26, 24, 40, 255), true, true, false, false)
            surface.SetDrawColor(ACC)
            surface.DrawRect(0, HEAD - 8, w, 2)

            draw.SimpleText("PULSE " .. sname, "PulseInv_Title", 78, 14, color_white)

            local used = 0
            for _ in pairs(PulseInv.Data) do used = used + 1 end
            draw.SimpleText(used .. " / " .. PulseInv.Max .. " emplacements", "PulseInv_Small", 78, 44, Color(170, 160, 220))

            draw.SimpleText("",
                "PulseInv_Small", w / 2, h - 12, Color(130, 125, 165), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
        end

        -- Bouton fermer (rouge, en haut à droite)
        local close = vgui.Create("DButton", content)
        close:SetText("")
        close:SetSize(110, 30)
        close:SetPos(W - 110 - 14, 14)
        close.Paint = function(s, w, h)
            local c = s:IsHovered() and Color(235, 60, 60) or Color(185, 35, 35)
            draw.RoundedBox(6, 0, 0, w, h, c)
            draw.SimpleText("FERMER", "PulseInv_Small", w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        close.DoClick = function() frame:CloseBag() end

        function frame:CloseBag()
            if self.Closing then return end
            self.Closing = true
            self:SetMouseInputEnabled(false)
            self:SetKeyboardInputEnabled(false)
            self:AlphaTo(0, 0.15, 0, function(_, pnl) if IsValid(pnl) then pnl:Remove() end end)
        end

        -- (Re)construction des slots
        function frame:Refresh()
            for _, s in ipairs(self.Slots or {}) do
                if IsValid(s) then s:Remove() end
            end
            self.Slots = {}

            for i = 1, count do
                local col = (i - 1) % cols
                local row = math.floor((i - 1) / cols)

                local slot = vgui.Create("DPanel", self.Content)
                slot:SetSize(SZ, SZ)
                slot:SetPos(PAD + col * (SZ + GAP), HEAD + row * (SZ + GAP))
                slot.Index = i

                slot.Paint = function(s, w, h)
                    local locked = i > PulseInv.Max
                    draw.RoundedBox(8, 0, 0, w, h, locked and Color(70, 22, 22, 220) or Color(32, 32, 44, 255))
                    local hovering = (s.DropHover or 0) > CurTime()
                    surface.SetDrawColor(hovering and ACC or (locked and Color(160, 50, 50) or Color(60, 58, 85)))
                    surface.DrawOutlinedRect(0, 0, w, h, hovering and 2 or 1)
                    draw.SimpleText(i, "PulseInv_Small", 6, 3, Color(110, 105, 150))
                end

                slot:Receiver("pulse_item", function(s, panels, dropped)
                    if not dropped then
                        s.DropHover = CurTime() + 0.05
                        return
                    end
                    local p = panels[1]
                    if p and p.SlotIndex and p.SlotIndex ~= s.Index then
                        SendAction(1, p.SlotIndex, s.Index)
                    end
                end)

                local it = PulseInv.Data[i]
                if it then
                    local btn = vgui.Create("DButton", slot)
                    btn:Dock(FILL)
                    btn:SetText("")
                    btn.SlotIndex = i
                    btn:Droppable("pulse_item")
                    btn:SetTooltip(DispName(it) .. (it.kind == "weapon" and "  (arme)" or "  (objet)"))

                    btn.Paint = function(s, w, h)
                        if s:IsHovered() then
                            draw.RoundedBox(8, 0, 0, w, h, Color(255, 255, 255, 14))
                        end
                    end

                    btn.PaintOver = function(s, w, h)
                        local n = DispName(it)
                        if #n > 13 then n = string.sub(n, 1, 12) .. ".." end
                        draw.SimpleText(n, "PulseInv_Small", w / 2, h - 4, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
                    end

                    btn.DoRightClick = function()
                        local m = DermaMenu()
                        if it.kind == "weapon" then
                            m:AddOption("UTILISER", function() SendAction(3, i, 0) end):SetIcon("icon16/gun.png")
                        end
                        m:AddOption("JETER", function() SendAction(2, i, 0) end):SetIcon("icon16/arrow_down.png")
                        m:Open()
                    end

                    MakeIcon(btn, it)
                end

                self.Slots[i] = slot
            end
        end

        frame:Refresh()

        -- Animation d'ouverture du sac + ECHAP + fermeture si arme changée
        frame.Think = function(s)
            local t = math.Clamp((SysTime() - s.Start) / 0.9, 0, 1)
            s.T = t

            if s.Closing then return end

            s.Content:SetAlpha(255 * ease(math.Clamp((t - 0.45) / 0.55, 0, 1)))

            if input.IsKeyDown(KEY_ESCAPE) then
                gui.HideGameUI()
                s:CloseBag()
                return
            end

            local w = LocalPlayer():GetActiveWeapon()
            if not IsValid(w) or w:GetClass() ~= "pulse_inventory" then
                s:CloseBag()
            end
        end

        frame.PaintOver = function(s, w, h)
            local t  = s.T or 0
            local p1 = ease(math.Clamp(t / 0.45, 0, 1))
            local p2 = ease(math.Clamp((t - 0.45) / 0.55, 0, 1))

            local size = Lerp(p2, 170, 44)
            size = size * (1 + 0.04 * math.sin(CurTime() * 6) * (1 - p2))
            local cx = Lerp(p2, w / 2, PAD + 22)
            local cy = Lerp(p2, h / 2 - 20, HEAD / 2 - 4)

            DrawBag(cx, cy, size, p1)

            local a = 255 * p1 * (1 - p2)
            if a > 1 then
                draw.SimpleText("PULSE " .. sname, "PulseInv_Big", w / 2, h / 2 + 70, Color(255, 255, 255, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    net.Receive("PulseInv_Sync", function()
        local open = net.ReadBool()
        PulseInv.Max = net.ReadUInt(5)
        PulseInv.Data = {}

        for i = 1, 16 do
            if net.ReadBool() then
                PulseInv.Data[i] = {
                    class = net.ReadString(),
                    model = net.ReadString(),
                    name  = net.ReadString(),
                    kind  = net.ReadString(),
                }
            end
        end

        if IsValid(PulseInv.Menu) and not PulseInv.Menu.Closing then
            if open then
                PulseInv.Menu:CloseBag()   -- clic droit à nouveau = ferme le sac
            else
                PulseInv.Menu:Refresh()
            end
        elseif open then
            PulseInv.Open()
        end
    end)
end
