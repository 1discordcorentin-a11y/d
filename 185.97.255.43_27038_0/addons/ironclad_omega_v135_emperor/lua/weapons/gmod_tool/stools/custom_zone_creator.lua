-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/weapons/gmod_tool/stools/custom_zone_creator.lua
-- ============================================================================
-- IRONCLAD CUSTOM ZONE CREATOR V10.2 - DARK NEON ULTIMATE + RGB + LIVE EDITOR
-- Путь: addons/ironclad_omega_v123/lua/weapons/gmod_tool/stools/custom_zone_creator.lua
-- Единая база SQLite и RAM-кэш с IronZones (F7 -> Зоны и Ивенты) - 0 конфликтов!
-- ЛКМ: Точка 1 -> Точка 2 | ПКМ: Сброс / Удалить зону под прицелом | R: Сфера/Цилиндр
-- ============================================================================

TOOL.Category = "Зоны"
TOOL.Name     = "Создатель Зон Ironclad"

TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

-- ConVars инструмента
TOOL.ClientConVar["zonename"]       = "Приватная Зона"
TOOL.ClientConVar["zonedesc"]       = "Неоновая зона сервера"
TOOL.ClientConVar["ztype"]          = "custom"
TOOL.ClientConVar["shape"]          = "box"
TOOL.ClientConVar["vfx"]            = "neon_pulse"
TOOL.ClientConVar["color_r"]        = "0"
TOOL.ClientConVar["color_g"]        = "220"
TOOL.ClientConVar["color_b"]        = "255"
TOOL.ClientConVar["colorless"]      = "0"
TOOL.ClientConVar["radius"]         = "320"
TOOL.ClientConVar["height"]         = "300"
TOOL.ClientConVar["access"]         = "groups"
TOOL.ClientConVar["groups_list"]    = "superadmin,ga,admin"

-- Владелец (игрок) и срок
TOOL.ClientConVar["owner_sid"]      = ""
TOOL.ClientConVar["owner_nick"]     = ""
TOOL.ClientConVar["time_mode"]      = "forever"
TOOL.ClientConVar["time_val"]       = "7"
TOOL.ClientConVar["allow_monetize"] = "0"

-- Пароль, билет и продажа
TOOL.ClientConVar["entry_password"] = ""
TOOL.ClientConVar["paid_entry"]     = "0"
TOOL.ClientConVar["entry_price"]    = "500"
TOOL.ClientConVar["entry_mins"]     = "30"
TOOL.ClientConVar["for_sale"]       = "0"
TOOL.ClientConVar["sale_price"]     = "50000"
TOOL.ClientConVar["sale_days"]      = "7"

-- Флаги зоны (100% работают на сервере!)
TOOL.ClientConVar["flag_nopvp"]        = "1"
TOOL.ClientConVar["flag_forcepvp"]     = "0"
TOOL.ClientConVar["flag_isolate"]      = "1"
TOOL.ClientConVar["flag_nobuild"]      = "0"
TOOL.ClientConVar["flag_cleanforeign"] = "1"
TOOL.ClientConVar["flag_nonoclip"]     = "0"
TOOL.ClientConVar["flag_notools"]      = "0"
TOOL.ClientConVar["flag_autoheal"]     = "0"
TOOL.ClientConVar["flag_lowgrav"]      = "0"
TOOL.ClientConVar["flag_speedboost"]   = "0"
TOOL.ClientConVar["flag_localchat"]    = "0"
TOOL.ClientConVar["flag_wall"]         = "0"
TOOL.ClientConVar["flag_antilag"]      = "1"
TOOL.ClientConVar["flag_teleport"]     = "1"
TOOL.ClientConVar["flag_showhud"]      = "1"
TOOL.ClientConVar["flag_show3d"]       = "1"

if CLIENT then
    language.Add("tool.custom_zone_creator.name",   "Создатель Зон Ironclad")
    language.Add("tool.custom_zone_creator.desc",   "RGB-палитра, редактирование зон, 100% рабочие флаги NoPvP/NoBuild, ранги и игроки")
    language.Add("tool.custom_zone_creator.left",   "ЛКМ: Точка 1 -> Точка 2 (создать зону)")
    language.Add("tool.custom_zone_creator.right",  "ПКМ: Сброс точки / Удалить зону под прицелом")
    language.Add("tool.custom_zone_creator.reload", "R: Быстрая Сфера / Цилиндр вокруг точки взгляда")
end

local OWNER_SIDS = {
    ["STEAM_0:1:381031819"] = true,
    ["STEAM_0:0:538740715"] = true,
}

local function IsDedushka(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    if OWNER_SIDS[ply:SteamID()] then return true end
    return ply:IsSuperAdmin()
end

-- ============================================================================
-- SERVER: ЕДИНАЯ БАЗА IRONZONES + РЕДАКТИРОВАНИЕ СУЩЕСТВУЮЩИХ ЗОН + RGB
-- ============================================================================
if SERVER then
    util.AddNetworkString("IronZoneTool_PreviewPos")
    util.AddNetworkString("IronZoneTool_ListSync")
    util.AddNetworkString("IronZoneTool_EditData")
    util.AddNetworkString("IronZoneTool_SaveEdit")
    util.AddNetworkString("IronZoneTool_SyncColor")

    -- Прямая мгновенная синхронизация RGB-цвета и режима бесцветной зоны (без задержек ConVar!)
    net.Receive("IronZoneTool_SyncColor", function(_, ply)
        if not IsValid(ply) or not IsDedushka(ply) then return end
        local r = net.ReadUInt(8)
        local g = net.ReadUInt(8)
        local b = net.ReadUInt(8)
        local colorless = net.ReadBool()
        ply._IZTool_Color = { r = r, g = g, b = b, colorless = colorless }
    end)

    local function SendToolList(ply)
        if not IsValid(ply) or not IsDedushka(ply) then return end
        local list = {}
        if _G.IronZones and istable(_G.IronZones.Zones) then
            for id, z in pairs(_G.IronZones.Zones) do
                list[#list + 1] = {
                    id    = id,
                    name  = tostring(z.name or "Зона"),
                    shape = tostring(z.shape or "box"),
                    owner = (z.owner_nick and z.owner_nick ~= "") and tostring(z.owner_nick) or "-",
                }
            end
        end
        table.sort(list, function(a, b) return a.name < b.name end)
        local comp = util.Compress(util.TableToJSON(list) or "[]")
        if not comp then return end
        net.Start("IronZoneTool_ListSync")
            net.WriteUInt(#comp, 32)
            net.WriteData(comp, #comp)
        net.Send(ply)
    end

    local function SyncFirstPos(ply, pos)
        if not IsValid(ply) then return end
        net.Start("IronZoneTool_PreviewPos")
            net.WriteBool(pos ~= nil)
            if pos then net.WriteVector(pos) end
        net.Send(ply)
    end

    local function CalcExpires(mode, val)
        local n = math.max(0, math.floor(tonumber(val) or 0))
        if mode == "hours" and n > 0 then return os.time() + n * 3600
        elseif mode == "days" and n > 0 then return os.time() + n * 86400 end
        return 0
    end

    local function BuildZoneFromTool(tool, ply, minV, maxV, shapeOverride, radOverride)
        local name = string.sub(string.Trim(tostring(tool:GetClientInfo("zonename") or "")), 1, 48)
        if name == "" then name = "Неоновая Зона" end
        local desc   = string.sub(string.Trim(tostring(tool:GetClientInfo("zonedesc") or "")), 1, 140)
        local ztype  = tostring(tool:GetClientInfo("ztype") or "custom")
        local shape  = shapeOverride or tostring(tool:GetClientInfo("shape") or "box")
        local vfx    = tostring(tool:GetClientInfo("vfx") or "neon_pulse")
        local cData = ply._IZTool_Color
        local isColorless = (cData and cData.colorless == true) or (tool:GetClientNumber("colorless", 0) == 1)
        local cr = math.Clamp(math.floor((cData and cData.r) or tool:GetClientNumber("color_r", 0)), 0, 255)
        local cg = math.Clamp(math.floor((cData and cData.g) or tool:GetClientNumber("color_g", 220)), 0, 255)
        local cb = math.Clamp(math.floor((cData and cData.b) or tool:GetClientNumber("color_b", 255)), 0, 255)
        local accent = isColorless and "none" or string.format("rgb:%d,%d,%d", cr, cg, cb)

        local access = tostring(tool:GetClientInfo("access") or "groups")
        local groups = string.Trim(tostring(tool:GetClientInfo("groups_list") or "superadmin,ga,admin"))

        local ownerSid  = string.Trim(tostring(tool:GetClientInfo("owner_sid") or ""))
        local ownerNick = string.Trim(tostring(tool:GetClientInfo("owner_nick") or ""))
        local timeMode  = tostring(tool:GetClientInfo("time_mode") or "forever")
        local timeVal   = tonumber(tool:GetClientInfo("time_val")) or 7
        local expiresAt = (ownerSid ~= "") and CalcExpires(timeMode, timeVal) or 0

        local pass   = string.sub(string.Trim(tostring(tool:GetClientInfo("entry_password") or "")), 1, 32)
        local paid   = (tool:GetClientNumber("paid_entry", 0) == 1)
        local ePrice = math.Clamp(math.floor(tool:GetClientNumber("entry_price", 500)), 0, 10000000)
        local eMins  = math.Clamp(math.floor(tool:GetClientNumber("entry_mins", 30)), 1, 1440)
        local sale   = (tool:GetClientNumber("for_sale", 0) == 1)
        local sPrice = math.Clamp(math.floor(tool:GetClientNumber("sale_price", 50000)), 0, 100000000)
        local sDays  = math.Clamp(math.floor(tool:GetClientNumber("sale_days", 7)), 0, 3650)
        local mon    = (tool:GetClientNumber("allow_monetize", 0) == 1)

        local flags = {
            NoPvP             = (tool:GetClientNumber("flag_nopvp", 1) == 1),
            ForcePvP          = (tool:GetClientNumber("flag_forcepvp", 0) == 1),
            IsolateDamage     = (tool:GetClientNumber("flag_isolate", 1) == 1),
            NoBuild           = (tool:GetClientNumber("flag_nobuild", 0) == 1),
            CleanForeignProps = (tool:GetClientNumber("flag_cleanforeign", 1) == 1),
            NoNoclip          = (tool:GetClientNumber("flag_nonoclip", 0) == 1),
            NoTools           = (tool:GetClientNumber("flag_notools", 0) == 1),
            AutoHeal          = (tool:GetClientNumber("flag_autoheal", 0) == 1),
            LowGravity        = (tool:GetClientNumber("flag_lowgrav", 0) == 1),
            SpeedBoost        = (tool:GetClientNumber("flag_speedboost", 0) == 1),
            LocalChat         = (tool:GetClientNumber("flag_localchat", 0) == 1),
            CollisionWall     = (tool:GetClientNumber("flag_wall", 0) == 1),
            AntiPropLag       = (tool:GetClientNumber("flag_antilag", 1) == 1),
            AllowTeleport     = (tool:GetClientNumber("flag_teleport", 1) == 1),
            ShowHUD           = (tool:GetClientNumber("flag_showhud", 1) == 1),
            ShowBorder3D      = (tool:GetClientNumber("flag_show3d", 1) == 1),
        }

        local perms = {
            AllowMonetize = mon,
            CanPassword   = true,
            CanPaidEntry  = mon,
            CanInvite     = true,
            CanEditStyle  = true,
            CommissionPct = 10,
        }

        local rad = radOverride or math.max(80, math.floor(math.max(maxV.x - minV.x, maxV.y - minV.y) * 0.5))
        local id = "cz_" .. tostring(os.time()) .. "_" .. tostring(math.random(100, 999))

        return {
            id             = id,
            map_name       = string.lower(game.GetMap()),
            name           = name,
            desc           = desc,
            ztype          = ztype,
            accent         = accent,
            access         = (ownerSid ~= "" and access == "groups") and "owner" or access,
            owner_sid      = ownerSid,
            owner_nick     = ownerNick,
            expires_at     = expiresAt,
            for_sale       = sale,
            sale_price     = sPrice,
            sale_days      = sDays,
            min            = minV,
            max            = maxV,
            center         = (minV + maxV) * 0.5,
            shape          = shape,
            radius         = rad,
            vfx            = vfx,
            allowed_groups = groups,
            flags          = flags,
            friends        = {},
            perms          = perms,
            entry_password = pass,
            paid_entry     = paid,
            entry_price    = ePrice,
            entry_mins     = eMins,
            vault_pts      = 0,
            total_earned   = 0,
            visits_count   = 0,
        }
    end

    local function CommitZone(ply, z, isEdit)
        if _G.IronZones and _G.IronZones.SaveZoneExternal then
            _G.IronZones.SaveZoneExternal(z)
            ply:ChatPrint(string.format("[Создатель Зон] %s '%s' (%s | %s)!", isEdit and "Обновлена зона" or "Создана зона", z.name, z.shape, z.vfx))
            SendToolList(ply)
            return true
        else
            ply:ChatPrint("[Создатель Зон] Ошибка: модуль sh_07_ironclad_zones не загружен!")
            return false
        end
    end

    function TOOL:LeftClick(trace)
        local ply = self:GetOwner()
        if not IsValid(ply) or not IsDedushka(ply) then
            if IsValid(ply) then ply:ChatPrint("[Создатель Зон] Доступно только Дедушке!") end
            return false
        end

        if not ply._IZTool_P1 then
            ply._IZTool_P1 = trace.HitPos
            SyncFirstPos(ply, trace.HitPos)
            ply:ChatPrint("[Создатель Зон] Точка 1 поставлена. Наведи на 2-й угол и нажми ЛКМ (ПКМ - сброс).")
            return true
        else
            local p1, p2 = ply._IZTool_P1, trace.HitPos
            local minV = Vector(math.min(p1.x, p2.x), math.min(p1.y, p2.y), math.min(p1.z, p2.z))
            local maxV = Vector(math.max(p1.x, p2.x), math.max(p1.y, p2.y), math.max(p1.z, p2.z))

            local autoH = math.Clamp(self:GetClientNumber("height", 300), 120, 1200)
            if (maxV.z - minV.z) < 60 then maxV.z = minV.z + autoH end
            if (maxV.x - minV.x) < 40 then maxV.x = minV.x + 120 end
            if (maxV.y - minV.y) < 40 then maxV.y = minV.y + 120 end

            local z = BuildZoneFromTool(self, ply, minV, maxV, nil, nil)
            ply._IZTool_P1 = nil
            SyncFirstPos(ply, nil)
            CommitZone(ply, z, false)
            return true
        end
    end

    function TOOL:RightClick(trace)
        local ply = self:GetOwner()
        if not IsValid(ply) or not IsDedushka(ply) then return false end

        if ply._IZTool_P1 then
            ply._IZTool_P1 = nil
            SyncFirstPos(ply, nil)
            ply:ChatPrint("[Создатель Зон] Точка 1 сброшена.")
            return true
        end

        if _G.IronZones and istable(_G.IronZones.Zones) and _G.IronZones.DeleteZoneExternal then
            local hit = trace.HitPos
            for id, z in pairs(_G.IronZones.Zones) do
                if z.min and z.max and hit:WithinAABox(z.min, z.max) then
                    local zname = z.name or id
                    _G.IronZones.DeleteZoneExternal(id)
                    ply:ChatPrint("[Создатель Зон] Удалена зона: " .. zname)
                    SendToolList(ply)
                    return true
                end
            end
        end
        ply:ChatPrint("[Создатель Зон] Под прицелом нет зоны.")
        return false
    end

    function TOOL:Reload(trace)
        local ply = self:GetOwner()
        if not IsValid(ply) or not IsDedushka(ply) then return false end
        if (ply._IZTool_ReloadCD or 0) > CurTime() then return false end
        ply._IZTool_ReloadCD = CurTime() + 0.6

        local rad = math.Clamp(math.floor(self:GetClientNumber("radius", 320)), 80, 1600)
        local h   = math.Clamp(math.floor(self:GetClientNumber("height", 300)), 120, 1200)
        local sh  = tostring(self:GetClientInfo("shape") or "sphere")
        if sh == "box" then sh = "cylinder" end

        local c = trace.HitPos
        local minV, maxV
        if sh == "sphere" then
            minV = Vector(c.x - rad, c.y - rad, c.z - rad * 0.25)
            maxV = Vector(c.x + rad, c.y + rad, c.z + rad)
        else
            minV = Vector(c.x - rad, c.y - rad, c.z - 16)
            maxV = Vector(c.x + rad, c.y + rad, c.z + h)
        end

        ply._IZTool_P1 = nil
        SyncFirstPos(ply, nil)
        local z = BuildZoneFromTool(self, ply, minV, maxV, sh, rad)
        CommitZone(ply, z, false)
        return true
    end

    -- Загрузка данных существующей зоны в редактор тулгана
    local function SendZoneForEdit(ply, z)
        if not IsValid(ply) or not istable(z) then return end
        local payload = {
            id             = z.id,
            name           = z.name or "Зона",
            desc           = z.desc or "",
            shape          = z.shape or "box",
            vfx            = z.vfx or "neon_pulse",
            accent         = z.accent or "rgb:0,220,255",
            access         = z.access or "groups",
            allowed_groups = z.allowed_groups or "",
            owner_sid      = z.owner_sid or "",
            owner_nick     = z.owner_nick or "",
            entry_password = z.entry_password or "",
            paid_entry     = z.paid_entry and true or false,
            entry_price    = tonumber(z.entry_price) or 500,
            entry_mins     = tonumber(z.entry_mins) or 30,
            for_sale       = z.for_sale and true or false,
            sale_price     = tonumber(z.sale_price) or 50000,
            sale_days      = tonumber(z.sale_days) or 7,
            allow_monetize = (z.perms and z.perms.AllowMonetize) and true or false,
            flags          = z.flags or {},
        }
        local comp = util.Compress(util.TableToJSON(payload) or "{}")
        if not comp then return end
        net.Start("IronZoneTool_EditData")
            net.WriteUInt(#comp, 32)
            net.WriteData(comp, #comp)
        net.Send(ply)
    end

    concommand.Add("iztool_refresh_list", function(ply) SendToolList(ply) end)

    concommand.Add("iztool_load_edit", function(ply, _, args)
        if not IsValid(ply) or not IsDedushka(ply) then return end
        local id = args and args[1]
        if id == "_aim" then
            local hit = ply:GetEyeTrace().HitPos
            if _G.IronZones and istable(_G.IronZones.Zones) then
                for _, z in pairs(_G.IronZones.Zones) do
                    if z.min and z.max and hit:WithinAABox(z.min, z.max) then
                        SendZoneForEdit(ply, z)
                        ply:ChatPrint("[Создатель Зон] Загружена для редактирования зона: " .. tostring(z.name))
                        return
                    end
                end
            end
            ply:ChatPrint("[Создатель Зон] Под прицелом нет зоны!")
            return
        end
        if id and _G.IronZones and _G.IronZones.Zones and _G.IronZones.Zones[id] then
            SendZoneForEdit(ply, _G.IronZones.Zones[id])
            ply:ChatPrint("[Создатель Зон] Загружена для редактирования: " .. tostring(_G.IronZones.Zones[id].name))
        end
    end)

    -- Сохранение отредактированной зоны (сохраняет координаты min/max/center/radius/vault!)
    net.Receive("IronZoneTool_SaveEdit", function(_, ply)
        if not IsValid(ply) or not IsDedushka(ply) then return end
        local len = net.ReadUInt(32)
        if not len or len == 0 or len > 32768 then return end
        local d = util.JSONToTable(util.Decompress(net.ReadData(len)) or "{}")
        if not istable(d) or not d.id then return end
        if not (_G.IronZones and _G.IronZones.Zones and _G.IronZones.Zones[d.id]) then
            ply:ChatPrint("[Создатель Зон] Зона не найдена!")
            return
        end

        local z = table.Copy(_G.IronZones.Zones[d.id])
        z.name           = string.sub(string.Trim(tostring(d.name or z.name)), 1, 48)
        z.desc           = string.sub(string.Trim(tostring(d.desc or "")), 1, 140)
        z.shape          = tostring(d.shape or z.shape or "box")
        z.vfx            = tostring(d.vfx or z.vfx or "neon_pulse")
        z.accent         = tostring(d.accent or z.accent or "rgb:0,220,255")
        z.access         = tostring(d.access or z.access or "groups")
        z.allowed_groups = tostring(d.allowed_groups or "")
        z.owner_sid      = tostring(d.owner_sid or "")
        z.owner_nick     = tostring(d.owner_nick or "")
        if d.update_timer and z.owner_sid ~= "" then
            z.expires_at = CalcExpires(tostring(d.time_mode or "forever"), tonumber(d.time_val) or 0)
        elseif z.owner_sid == "" then
            z.expires_at = 0
        end
        z.entry_password = string.sub(string.Trim(tostring(d.entry_password or "")), 1, 32)
        z.paid_entry     = tobool(d.paid_entry)
        z.entry_price    = math.Clamp(math.floor(tonumber(d.entry_price) or 0), 0, 10000000)
        z.entry_mins     = math.Clamp(math.floor(tonumber(d.entry_mins) or 30), 1, 1440)
        z.for_sale       = tobool(d.for_sale)
        z.sale_price     = math.Clamp(math.floor(tonumber(d.sale_price) or 0), 0, 100000000)
        z.sale_days      = math.Clamp(math.floor(tonumber(d.sale_days) or 7), 0, 3650)
        z.perms          = z.perms or {}
        z.perms.AllowMonetize = tobool(d.allow_monetize)
        z.perms.CanPaidEntry  = tobool(d.allow_monetize)
        if istable(d.flags) then
            z.flags = z.flags or {}
            for k, v in pairs(d.flags) do z.flags[k] = tobool(v) end
        end

        CommitZone(ply, z, true)
    end)

    concommand.Add("iztool_delete_zone", function(ply, _, args)
        if not IsValid(ply) or not IsDedushka(ply) then return end
        local id = args and args[1]
        if id and _G.IronZones and _G.IronZones.DeleteZoneExternal then
            _G.IronZones.DeleteZoneExternal(id)
            ply:ChatPrint("[Создатель Зон] Зона удалена.")
            SendToolList(ply)
        end
    end)

    concommand.Add("iztool_tp_zone", function(ply, _, args)
        if not IsValid(ply) or not IsDedushka(ply) then return end
        local id = args and args[1]
        if id and _G.IronZones and _G.IronZones.Zones and _G.IronZones.Zones[id] then
            local z = _G.IronZones.Zones[id]
            local dst = z.center or ((z.min + z.max) * 0.5)
            ply:SetPos(Vector(dst.x, dst.y, z.min.z + 18))
            ply:ChatPrint("[Создатель Зон] Телепорт в зону: " .. tostring(z.name))
        end
    end)
end

-- ============================================================================
-- CLIENT: ТЁМНЫЙ НЕОНОВЫЙ ИНТЕРФЕЙС + RGB ПАЛИТРА + РЕДАКТОР ЗОН + 3D ПРЕВЬЮ
-- ============================================================================
if CLIENT then
    local previewP1 = nil
    local toolZoneCache = {}
    local editingZoneId = nil
    local editingZoneName = ""

    local C_BG       = Color(10, 14, 26, 255)
    local C_SEC_HDR  = Color(18, 26, 48, 255)
    local C_SEC_BG   = Color(13, 19, 34, 255)
    local C_INP_BG   = Color(8, 12, 22, 255)
    local C_CYAN     = Color(0, 220, 255, 255)
    local C_GOLD     = Color(255, 198, 48, 255)
    local C_GREEN    = Color(42, 232, 138, 255)
    local C_RED      = Color(255, 72, 92, 255)
    local C_PURP     = Color(195, 95, 255, 255)
    local C_TXT      = Color(242, 246, 255, 255)
    local C_MUTED    = Color(165, 185, 215, 255)
    local C_DARK     = Color(10, 14, 26, 255)
    local C_BORDER   = Color(48, 70, 115, 220)
    local C_HUD_BG   = Color(10, 15, 28, 238)

    local dynFill    = Color(0, 220, 255, 60)
    local dynWire    = Color(0, 220, 255, 255)

    local PRESET_RGB = {
        cyan    = { 0, 220, 255 },
        gold    = { 255, 198, 48 },
        purple  = { 195, 95, 255 },
        green   = { 42, 232, 138 },
        crimson = { 255, 72, 92 },
    }

    local function ParseAccentToRGB(acc)
        local s = tostring(acc or "")
        local r, g, b = string.match(s, "^rgb:(%d+),(%d+),(%d+)$")
        if r then return tonumber(r), tonumber(g), tonumber(b) end
        local pr = PRESET_RGB[s]
        if pr then return pr[1], pr[2], pr[3] end
        return 0, 220, 255
    end

    net.Receive("IronZoneTool_PreviewPos", function()
        local has = net.ReadBool()
        previewP1 = has and net.ReadVector() or nil
    end)

    net.Receive("IronZoneTool_ListSync", function()
        local len = net.ReadUInt(32)
        if not len or len == 0 then return end
        local json = util.Decompress(net.ReadData(len))
        toolZoneCache = (json and util.JSONToTable(json)) or {}
        hook.Run("IronZoneTool_ListUpdated")
    end)

    net.Receive("IronZoneTool_EditData", function()
        local len = net.ReadUInt(32)
        if not len or len == 0 then return end
        local z = util.JSONToTable(util.Decompress(net.ReadData(len)) or "{}")
        if not istable(z) or not z.id then return end

        editingZoneId = z.id
        editingZoneName = z.name or z.id

        -- Загружаем ВСЕ параметры зоны в ConVar'ы инструмента
        RunConsoleCommand("custom_zone_creator_zonename", tostring(z.name or ""))
        RunConsoleCommand("custom_zone_creator_zonedesc", tostring(z.desc or ""))
        RunConsoleCommand("custom_zone_creator_shape", tostring(z.shape or "box"))
        RunConsoleCommand("custom_zone_creator_vfx", tostring(z.vfx or "neon_pulse"))
        local isNone = (tostring(z.accent or "") == "none" or tostring(z.accent or "") == "invisible")
        RunConsoleCommand("custom_zone_creator_colorless", isNone and "1" or "0")
        local r, g, b = ParseAccentToRGB(z.accent)
        RunConsoleCommand("custom_zone_creator_color_r", tostring(r))
        RunConsoleCommand("custom_zone_creator_color_g", tostring(g))
        RunConsoleCommand("custom_zone_creator_color_b", tostring(b))
        net.Start("IronZoneTool_SyncColor")
            net.WriteUInt(math.Clamp(math.floor(r), 0, 255), 8)
            net.WriteUInt(math.Clamp(math.floor(g), 0, 255), 8)
            net.WriteUInt(math.Clamp(math.floor(b), 0, 255), 8)
            net.WriteBool(isNone)
        net.SendToServer()
        RunConsoleCommand("custom_zone_creator_access", tostring(z.access or "groups"))
        RunConsoleCommand("custom_zone_creator_groups_list", tostring(z.allowed_groups or ""))
        RunConsoleCommand("custom_zone_creator_owner_sid", tostring(z.owner_sid or ""))
        RunConsoleCommand("custom_zone_creator_owner_nick", tostring(z.owner_nick or ""))
        RunConsoleCommand("custom_zone_creator_entry_password", tostring(z.entry_password or ""))
        RunConsoleCommand("custom_zone_creator_paid_entry", z.paid_entry and "1" or "0")
        RunConsoleCommand("custom_zone_creator_entry_price", tostring(z.entry_price or 500))
        RunConsoleCommand("custom_zone_creator_entry_mins", tostring(z.entry_mins or 30))
        RunConsoleCommand("custom_zone_creator_for_sale", z.for_sale and "1" or "0")
        RunConsoleCommand("custom_zone_creator_sale_price", tostring(z.sale_price or 50000))
        RunConsoleCommand("custom_zone_creator_sale_days", tostring(z.sale_days or 7))
        RunConsoleCommand("custom_zone_creator_allow_monetize", z.allow_monetize and "1" or "0")

        local fl = z.flags or {}
        local mapF = {
            flag_nopvp = fl.NoPvP, flag_forcepvp = fl.ForcePvP, flag_isolate = fl.IsolateDamage,
            flag_nobuild = fl.NoBuild, flag_cleanforeign = fl.CleanForeignProps,
            flag_nonoclip = fl.NoNoclip, flag_notools = fl.NoTools, flag_autoheal = fl.AutoHeal,
            flag_lowgrav = fl.LowGravity, flag_speedboost = fl.SpeedBoost, flag_localchat = fl.LocalChat,
            flag_wall = fl.CollisionWall, flag_antilag = fl.AntiPropLag, flag_teleport = fl.AllowTeleport,
            flag_showhud = fl.ShowHUD, flag_show3d = fl.ShowBorder3D,
        }
        for k, v in pairs(mapF) do
            RunConsoleCommand("custom_zone_creator_" .. k, v and "1" or "0")
        end

        hook.Run("IronZoneTool_EditLoaded", z)
    end)

    function TOOL:LeftClick() return true end
    function TOOL:RightClick() return true end
    function TOOL:Reload() return true end

    local function IsHoldingZoneTool()
        local lp = LocalPlayer()
        if not IsValid(lp) then return false end
        local wep = lp:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then return false end
        local cv = GetConVar("gmod_toolmode")
        return cv and cv:GetString() == "custom_zone_creator"
    end

    -- Живой 3D-предпросмотр в выбранном RGB-цвете (0 аллокаций!)
    hook.Add("PostDrawTranslucentRenderables", "IronZoneTool_Live3DPreview", function(_, sky)
        if sky or not IsHoldingZoneTool() then return end
        local tr = LocalPlayer():GetEyeTrace()
        if not tr or not tr.HitPos then return end

        local isColLess = GetConVar("custom_zone_creator_colorless") and GetConVar("custom_zone_creator_colorless"):GetBool() or false
        local cr = GetConVar("custom_zone_creator_color_r") and GetConVar("custom_zone_creator_color_r"):GetInt() or 0
        local cg = GetConVar("custom_zone_creator_color_g") and GetConVar("custom_zone_creator_color_g"):GetInt() or 220
        local cb = GetConVar("custom_zone_creator_color_b") and GetConVar("custom_zone_creator_color_b"):GetInt() or 255
        if isColLess then
            dynFill.r, dynFill.g, dynFill.b, dynFill.a = 220, 235, 255, 18
            dynWire.r, dynWire.g, dynWire.b, dynWire.a = 220, 235, 255, 190
        else
            dynFill.r, dynFill.g, dynFill.b, dynFill.a = cr, cg, cb, 90
            dynWire.r, dynWire.g, dynWire.b, dynWire.a = cr, cg, cb, 255
        end

        local shape = GetConVar("custom_zone_creator_shape") and GetConVar("custom_zone_creator_shape"):GetString() or "box"
        local autoH = GetConVar("custom_zone_creator_height") and GetConVar("custom_zone_creator_height"):GetFloat() or 300

        render.SetColorMaterial()
        if previewP1 then
            local p1, p2 = previewP1, tr.HitPos
            local mn = Vector(math.min(p1.x, p2.x), math.min(p1.y, p2.y), math.min(p1.z, p2.z))
            local mx = Vector(math.max(p1.x, p2.x), math.max(p1.y, p2.y), math.max(p1.z, p2.z))
            if (mx.z - mn.z) < 60 then mx.z = mn.z + autoH end
            local c = (mn + mx) * 0.5
            if shape == "sphere" then
                local rad = math.max(80, math.max(mx.x - mn.x, mx.y - mn.y) * 0.5)
                render.DrawSphere(c, rad, 20, 20, dynFill)
                render.DrawWireframeSphere(c, rad, 16, 16, dynWire, true)
            else
                render.DrawBox(c, angle_zero, mn - c, mx - c, dynFill)
                render.DrawWireframeBox(c, angle_zero, mn - c, mx - c, dynWire, true)
            end
        else
            local rad = GetConVar("custom_zone_creator_radius") and GetConVar("custom_zone_creator_radius"):GetFloat() or 320
            render.DrawWireframeSphere(tr.HitPos, 14, 8, 8, dynWire, true)
            if shape ~= "box" then
                render.DrawWireframeSphere(tr.HitPos, rad, 16, 12, dynFill, true)
            end
        end
    end)

    hook.Add("HUDPaint", "IronZoneTool_LiveHUD", function()
        if not IsHoldingZoneTool() then return end
        local sw, sh = ScrW(), ScrH()
        local bw, bh = 580, 58
        local bx, by = (sw - bw) * 0.5, sh - 110
        draw.RoundedBox(10, bx, by, bw, bh, C_HUD_BG)
        surface.SetDrawColor(dynWire)
        surface.DrawRect(bx, by, bw, 3)

        if previewP1 then
            local tr = LocalPlayer():GetEyeTrace()
            local dx = math.floor(math.abs(tr.HitPos.x - previewP1.x))
            local dy = math.floor(math.abs(tr.HitPos.y - previewP1.y))
            local dz = math.floor(math.abs(tr.HitPos.z - previewP1.z))
            local zh = dz < 60 and (GetConVar("custom_zone_creator_height"):GetInt()) or dz
            draw.SimpleText(string.format("ТОЧКА 1 ЗАДАНА | %d x %d x %d (ЛКМ - создать | ПКМ - сброс)", dx, dy, zh),
                "DermaDefaultBold", sw * 0.5, by + 20, C_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        elseif editingZoneId then
            draw.SimpleText("РЕЖИМ РЕДАКТИРОВАНИЯ ЗОНЫ: " .. editingZoneName .. " (жми СОХРАНИТЬ в Q-меню)",
                "DermaDefaultBold", sw * 0.5, by + 20, C_PURP, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            draw.SimpleText("СОЗДАТЕЛЬ ЗОН IRONCLAD V10.2 | ЛКМ: 2 точки | ПКМ: удалить | R: Сфера/Цилиндр",
                "DermaDefaultBold", sw * 0.5, by + 20, C_CYAN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        local zn = GetConVar("custom_zone_creator_zonename") and GetConVar("custom_zone_creator_zonename"):GetString() or ""
        local ow = GetConVar("custom_zone_creator_owner_nick") and GetConVar("custom_zone_creator_owner_nick"):GetString() or ""
        draw.SimpleText("Зона: " .. zn .. (ow ~= "" and (" | Владелец: " .. ow) or ""),
            "DermaDefault", sw * 0.5, by + 40, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)

    -- ========================================================================
    -- ТЁМНЫЙ НЕОНОВЫЙ UI-КИТ ДЛЯ Q-МЕНЮ (0 БЕЛОЙ ПОМОЙКИ, 0 ОБРЕЗАНИЯ БУКВ!)
    -- ========================================================================
    local function StyleDarkInput(te)
        te:SetTextColor(C_TXT)
        te:SetCursorColor(C_CYAN)
        te:SetHighlightColor(C_CYAN)
        te.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, C_INP_BG)
            surface.SetDrawColor(s:HasFocus() and C_CYAN or C_BORDER)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
            s:DrawTextEntryText(C_TXT, C_CYAN, C_CYAN)
        end
    end

    local function MakeSection(parent, title, expanded, accCol)
        local accent = accCol or C_CYAN
        local cat = vgui.Create("DCollapsibleCategory", parent)
        cat:SetLabel(title)
        cat:SetExpanded(expanded and 1 or 0)
        cat.Header:SetFont("DermaDefaultBold")
        cat.Header:SetTextColor(accent)
        cat.Header:SetTall(28)
        cat.Header.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, C_SEC_HDR)
            surface.SetDrawColor(accent)
            surface.DrawRect(0, h - 2, w, 2)
        end

        local list = vgui.Create("DPanelList", cat)
        list:SetAutoSize(true)
        list:SetSpacing(6)
        list:SetPadding(8)
        list.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, C_SEC_BG)
        end
        cat:SetContents(list)
        parent:AddItem(cat)
        return list
    end

    local function AddLabel(list, text, col)
        local l = vgui.Create("DLabel")
        l:SetText(text)
        l:SetFont("DermaDefaultBold")
        l:SetTextColor(col or C_MUTED)
        l:SetWrap(true)
        l:SetAutoStretchVertical(true)
        list:AddItem(l)
        return l
    end

    local function AddTextBox(list, label, cvar)
        AddLabel(list, label)
        local te = vgui.Create("DTextEntry")
        te:SetTall(28)
        te:SetConVar(cvar)
        StyleDarkInput(te)
        list:AddItem(te)
        return te
    end

    local function AddDropDown(list, label, cvar, choices)
        AddLabel(list, label)
        local cb = vgui.Create("DComboBox")
        cb:SetTall(28)
        cb:SetSortItems(false)
        cb:SetTextColor(C_TXT)
        cb.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, C_INP_BG)
            surface.SetDrawColor(C_BORDER)
            surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        local cur = GetConVar(cvar) and GetConVar(cvar):GetString() or ""
        for i = 1, #choices do
            cb:AddChoice(choices[i][1], choices[i][2], choices[i][2] == cur)
        end
        cb.OnSelect = function(_, _, _, val)
            if val ~= nil then RunConsoleCommand(cvar, tostring(val)) end
        end
        list:AddItem(cb)
        return cb
    end

    local function AddSlider(list, label, cvar, minV, maxV)
        AddLabel(list, label)
        local sl = vgui.Create("DNumSlider")
        sl:SetText("")
        sl:SetMin(minV)
        sl:SetMax(maxV)
        sl:SetDecimals(0)
        sl:SetConVar(cvar)
        sl.Label:SetWide(0)
        sl.TextArea:SetTextColor(C_CYAN)
        sl:SetTall(24)
        list:AddItem(sl)
        return sl
    end

    local function AddCheck(list, label, cvar)
        local cb = vgui.Create("DCheckBoxLabel")
        cb:SetText(label)
        cb:SetFont("DermaDefault")
        cb:SetTextColor(C_TXT)
        cb:SetConVar(cvar)
        cb:SizeToContents()
        list:AddItem(cb)
        return cb
    end

    local function AddNeonBtn(list, label, col, fn)
        local b = vgui.Create("DButton")
        b:SetTall(30)
        b:SetText("")
        b.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and C_TXT or col)
            draw.SimpleText(label, "DermaDefaultBold", w * 0.5, h * 0.5, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
        b.DoClick = fn
        list:AddItem(b)
        return b
    end

    -- ========================================================================
    -- ПОСТРОЕНИЕ ТЁМНОГО НЕОНОВОГО МЕНЮ ТУЛГАНА
    -- ========================================================================
    function TOOL.BuildCPanel(panel)
        panel.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, C_BG)
        end

        -- Шапка-статус режима редактирования
        local editBanner = vgui.Create("DPanel")
        editBanner:SetTall(54)
        editBanner.Paint = function(s, w, h)
            draw.RoundedBox(8, 0, 0, w, h, C_SEC_HDR)
            surface.SetDrawColor(editingZoneId and C_PURP or C_CYAN)
            surface.DrawRect(0, 0, w, 3)
            if editingZoneId then
                draw.SimpleText("РЕДАКТИРУЕТСЯ: " .. editingZoneName, "DermaDefaultBold", w * 0.5, 18, C_PURP, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("Меняй параметры ниже и жми СОХРАНИТЬ!", "DermaDefault", w * 0.5, 38, C_TXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                draw.SimpleText("СОЗДАТЕЛЬ ЗОН IRONCLAD V10.2", "DermaDefaultBold", w * 0.5, 18, C_CYAN, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("ЛКМ: 2 точки | R: Сфера/Цилиндр | ПКМ: удалить", "DermaDefault", w * 0.5, 38, C_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
        panel:AddItem(editBanner)

        local function SendSaveEditedZone()
            if not editingZoneId then
                chat.AddText(C_RED, "[Создатель Зон] ", C_TXT, "Сначала выбери зону в Блоке 6 и нажми «Редактировать»!")
                return
            end
            local isColLess = GetConVar("custom_zone_creator_colorless") and GetConVar("custom_zone_creator_colorless"):GetBool() or false
            local cr = GetConVar("custom_zone_creator_color_r"):GetInt()
            local cg = GetConVar("custom_zone_creator_color_g"):GetInt()
            local cb = GetConVar("custom_zone_creator_color_b"):GetInt()
            local payload = {
                id             = editingZoneId,
                name           = GetConVar("custom_zone_creator_zonename"):GetString(),
                desc           = GetConVar("custom_zone_creator_zonedesc"):GetString(),
                shape          = GetConVar("custom_zone_creator_shape"):GetString(),
                vfx            = GetConVar("custom_zone_creator_vfx"):GetString(),
                accent         = isColLess and "none" or string.format("rgb:%d,%d,%d", cr, cg, cb),
                access         = GetConVar("custom_zone_creator_access"):GetString(),
                allowed_groups = GetConVar("custom_zone_creator_groups_list"):GetString(),
                owner_sid      = GetConVar("custom_zone_creator_owner_sid"):GetString(),
                owner_nick     = GetConVar("custom_zone_creator_owner_nick"):GetString(),
                time_mode      = GetConVar("custom_zone_creator_time_mode"):GetString(),
                time_val       = GetConVar("custom_zone_creator_time_val"):GetInt(),
                update_timer   = true,
                entry_password = GetConVar("custom_zone_creator_entry_password"):GetString(),
                paid_entry     = GetConVar("custom_zone_creator_paid_entry"):GetBool(),
                entry_price    = GetConVar("custom_zone_creator_entry_price"):GetInt(),
                entry_mins     = GetConVar("custom_zone_creator_entry_mins"):GetInt(),
                for_sale       = GetConVar("custom_zone_creator_for_sale"):GetBool(),
                sale_price     = GetConVar("custom_zone_creator_sale_price"):GetInt(),
                sale_days      = GetConVar("custom_zone_creator_sale_days"):GetInt(),
                allow_monetize = GetConVar("custom_zone_creator_allow_monetize"):GetBool(),
                flags = {
                    NoPvP             = GetConVar("custom_zone_creator_flag_nopvp"):GetBool(),
                    ForcePvP          = GetConVar("custom_zone_creator_flag_forcepvp"):GetBool(),
                    IsolateDamage     = GetConVar("custom_zone_creator_flag_isolate"):GetBool(),
                    NoBuild           = GetConVar("custom_zone_creator_flag_nobuild"):GetBool(),
                    CleanForeignProps = GetConVar("custom_zone_creator_flag_cleanforeign"):GetBool(),
                    NoNoclip          = GetConVar("custom_zone_creator_flag_nonoclip"):GetBool(),
                    NoTools           = GetConVar("custom_zone_creator_flag_notools"):GetBool(),
                    AutoHeal          = GetConVar("custom_zone_creator_flag_autoheal"):GetBool(),
                    LowGravity        = GetConVar("custom_zone_creator_flag_lowgrav"):GetBool(),
                    SpeedBoost        = GetConVar("custom_zone_creator_flag_speedboost"):GetBool(),
                    LocalChat         = GetConVar("custom_zone_creator_flag_localchat"):GetBool(),
                    CollisionWall     = GetConVar("custom_zone_creator_flag_wall"):GetBool(),
                    AntiPropLag       = GetConVar("custom_zone_creator_flag_antilag"):GetBool(),
                    AllowTeleport     = GetConVar("custom_zone_creator_flag_teleport"):GetBool(),
                    ShowHUD           = GetConVar("custom_zone_creator_flag_showhud"):GetBool(),
                    ShowBorder3D      = GetConVar("custom_zone_creator_flag_show3d"):GetBool(),
                }
            }
            local comp = util.Compress(util.TableToJSON(payload) or "{}")
            if not comp then return end
            net.Start("IronZoneTool_SaveEdit")
                net.WriteUInt(#comp, 32)
                net.WriteData(comp, #comp)
            net.SendToServer()
        end

        -- БЛОК 1: ОСНОВНОЕ, ФОРМА, ЭФФЕКТ И RGB-ПАЛИТРА
        local sec1 = MakeSection(panel, "1. ОСНОВНОЕ, ЭФФЕКТ И RGB-ЦВЕТ", true, C_CYAN)
        AddTextBox(sec1, "Название зоны:", "custom_zone_creator_zonename")
        AddTextBox(sec1, "3D-подпись / вывеска:", "custom_zone_creator_zonedesc")
        AddDropDown(sec1, "Форма зоны:", "custom_zone_creator_shape", {
            { "Куб / Прямоугольник", "box" },
            { "Цилиндр (Колизей)",   "cylinder" },
            { "Сфера (Купол)",       "sphere" },
        })
        AddDropDown(sec1, "Неоновый 3D-эффект:", "custom_zone_creator_vfx", {
            { "Неон-Пульс",          "neon_pulse" },
            { "Кибер-Сканер",        "cyber_scan" },
            { "Небесный Маяк",       "beacon" },
            { "Киберпанк-RGB",       "rainbow" },
            { "Энергощит",           "energy_shield" },
        })

        local function PushColorToServer(r, g, b, isColLess)
            r = math.Clamp(math.floor(tonumber(r) or 0), 0, 255)
            g = math.Clamp(math.floor(tonumber(g) or 220), 0, 255)
            b = math.Clamp(math.floor(tonumber(b) or 255), 0, 255)
            isColLess = isColLess == true
            RunConsoleCommand("custom_zone_creator_color_r", tostring(r))
            RunConsoleCommand("custom_zone_creator_color_g", tostring(g))
            RunConsoleCommand("custom_zone_creator_color_b", tostring(b))
            RunConsoleCommand("custom_zone_creator_colorless", isColLess and "1" or "0")
            net.Start("IronZoneTool_SyncColor")
                net.WriteUInt(r, 8)
                net.WriteUInt(g, 8)
                net.WriteUInt(b, 8)
                net.WriteBool(isColLess)
            net.SendToServer()
        end

        AddLabel(sec1, "Цвет зоны (снаружи виден цвет, изнутри прозрачно):", C_GOLD)
        local cbColorless = AddCheck(sec1, "Бесцветная зона (невидимые стены)", "custom_zone_creator_colorless")
        cbColorless.OnChange = function(_, val)
            local cr = GetConVar("custom_zone_creator_color_r"):GetInt()
            local cg = GetConVar("custom_zone_creator_color_g"):GetInt()
            local cb = GetConVar("custom_zone_creator_color_b"):GetInt()
            PushColorToServer(cr, cg, cb, val == true)
        end

        local qCols = {
            { "Жёлтый", 255, 220, 0   },
            { "Циан",   0,   220, 255 },
            { "Зелёный",40,  240, 120 },
            { "Красный",255, 55,  75  },
            { "Фиолет", 195, 85,  255 },
            { "Белый",  255, 255, 255 },
        }
        -- БЕЗ SetConVarR/G/B: полностью устраняет баг GMod DColorMixer с откатом цвета на циан!
        local mixer = vgui.Create("DColorMixer")
        mixer:SetTall(165)
        mixer:SetPalette(true)
        mixer:SetAlphaBar(false)
        mixer:SetWangs(true)
        local initR = GetConVar("custom_zone_creator_color_r"):GetInt()
        local initG = GetConVar("custom_zone_creator_color_g"):GetInt()
        local initB = GetConVar("custom_zone_creator_color_b"):GetInt()
        local initCL = GetConVar("custom_zone_creator_colorless"):GetBool()
        mixer:SetColor(Color(initR, initG, initB))
        PushColorToServer(initR, initG, initB, initCL)

        local lastSyncT = 0
        mixer.ValueChanged = function(_, col)
            if not col then return end
            if IsValid(cbColorless) and cbColorless:GetChecked() then
                cbColorless:SetChecked(false)
            end
            local now = RealTime()
            if now - lastSyncT >= 0.08 then
                lastSyncT = now
                PushColorToServer(col.r, col.g, col.b, false)
            else
                RunConsoleCommand("custom_zone_creator_color_r", tostring(math.Clamp(math.floor(col.r), 0, 255)))
                RunConsoleCommand("custom_zone_creator_color_g", tostring(math.Clamp(math.floor(col.g), 0, 255)))
                RunConsoleCommand("custom_zone_creator_color_b", tostring(math.Clamp(math.floor(col.b), 0, 255)))
                RunConsoleCommand("custom_zone_creator_colorless", "0")
            end
        end

        for rowI = 0, 1 do
            local crPnl = vgui.Create("DPanel")
            crPnl:SetTall(24)
            crPnl:SetPaintBackground(false)
            for k = 1, 3 do
                local qc = qCols[rowI * 3 + k]
                local qColObj = Color(qc[2], qc[3], qc[4])
                local qb = vgui.Create("DButton", crPnl)
                qb:Dock(LEFT); qb:SetWide(78); qb:DockMargin(0, 0, 4, 0); qb:SetText("")
                qb.Paint = function(s, w, h)
                    draw.RoundedBox(5, 0, 0, w, h, qColObj)
                    draw.SimpleText(qc[1], "DermaDefaultBold", w * 0.5, h * 0.5, C_DARK, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
                qb.DoClick = function()
                    if IsValid(cbColorless) then cbColorless:SetChecked(false) end
                    mixer:SetColor(qColObj)
                    PushColorToServer(qc[2], qc[3], qc[4], false)
                end
            end
            sec1:AddItem(crPnl)
        end
        sec1:AddItem(mixer)

        AddSlider(sec1, "Радиус (для R-создания):", "custom_zone_creator_radius", 80, 1500)
        AddSlider(sec1, "Авто-высота (если точки на полу):", "custom_zone_creator_height", 120, 1000)

        -- БЛОК 2: ДОСТУП И РАНГИ ULX (ГАЛОЧКИ!)
        local sec2 = MakeSection(panel, "2. ДОСТУП И РАНГИ ULX", false, C_GOLD)
        AddDropDown(sec2, "Кто может заходить:", "custom_zone_creator_access", {
            { "Только выбранные ранги ULX", "groups" },
            { "Все игроки",                 "all" },
            { "Только VIP+",                "vip" },
            { "Только Legendary+",          "legendary" },
            { "Только Администрация",       "admins" },
            { "Только Владелец / Друзья",   "owner" },
        })

        AddLabel(sec2, "Отметь нужные ранги ULX:")
        local rankBox = vgui.Create("DScrollPanel")
        rankBox:SetTall(135)
        rankBox.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, C_INP_BG) end
        sec2:AddItem(rankBox)

        local rankList = {}
        if ulx and istable(ulx.group_names) and #ulx.group_names > 0 then
            for _, g in ipairs(ulx.group_names) do rankList[#rankList + 1] = g end
        else
            rankList = { "superadmin", "ga", "admin", "operator", "vip", "legendary", "pro", "postoyanniy", "user" }
        end

        local rankChecks = {}
        local function SyncRankChecksFromConVar()
            local curStr = GetConVar("custom_zone_creator_groups_list") and GetConVar("custom_zone_creator_groups_list"):GetString() or ""
            local curMap = {}
            for _, g in ipairs(string.Explode(",", curStr)) do
                local t = string.Trim(g)
                if t ~= "" then curMap[t] = true end
            end
            for _, rn in ipairs(rankList) do
                if IsValid(rankChecks[rn]) then
                    rankChecks[rn]:SetChecked(curMap[rn] == true)
                end
            end
        end

        for _, gName in ipairs(rankList) do
            local cb = rankBox:Add("DCheckBoxLabel")
            cb:Dock(TOP); cb:DockMargin(6, 3, 4, 2)
            cb:SetText(gName); cb:SetTextColor(C_TXT)
            cb.OnChange = function()
                local out = {}
                for _, rn in ipairs(rankList) do
                    if IsValid(rankChecks[rn]) and rankChecks[rn]:GetChecked() then out[#out + 1] = rn end
                end
                RunConsoleCommand("custom_zone_creator_groups_list", table.concat(out, ","))
            end
            rankChecks[gName] = cb
        end
        SyncRankChecksFromConVar()

        -- БЛОК 3: ВЛАДЕЛЕЦ (СТАБИЛЬНЫЙ СПИСОК ИГРОКОВ) И СРОК
        local sec3 = MakeSection(panel, "3. ВЛАДЕЛЕЦ (ИГРОК) И СРОК", false, C_GREEN)
        local curOwnerLbl = AddLabel(sec3, "Текущий владелец: Без владельца", C_GREEN)
        local plyCombo = vgui.Create("DComboBox")
        plyCombo:SetTall(28)
        plyCombo:SetSortItems(false)
        plyCombo:SetTextColor(C_TXT)
        plyCombo.Paint = function(s, w, h)
            draw.RoundedBox(6, 0, 0, w, h, C_INP_BG)
            surface.SetDrawColor(C_BORDER); surface.DrawOutlinedRect(0, 0, w, h, 1)
        end
        sec3:AddItem(plyCombo)

        local function FillPlayers()
            if not IsValid(plyCombo) then return end
            plyCombo:Clear()
            local curSid = GetConVar("custom_zone_creator_owner_sid") and GetConVar("custom_zone_creator_owner_sid"):GetString() or ""
            local curNick = GetConVar("custom_zone_creator_owner_nick") and GetConVar("custom_zone_creator_owner_nick"):GetString() or ""
            plyCombo:AddChoice("-- Без владельца (общая) --", { sid = "", nick = "" }, curSid == "")
            local matched = (curSid == "")
            for _, p in ipairs(player.GetAll()) do
                if IsValid(p) then
                    local isSel = (p:SteamID() == curSid)
                    if isSel then matched = true end
                    plyCombo:AddChoice(p:Nick() .. " [" .. (p:GetUserGroup() or "user") .. "]", { sid = p:SteamID(), nick = p:Nick() }, isSel)
                end
            end
            if not matched and curSid ~= "" then
                plyCombo:AddChoice((curNick ~= "" and curNick or curSid) .. " [Оффлайн]", { sid = curSid, nick = curNick }, true)
            end
            curOwnerLbl:SetText("Выбран владелец: " .. (curNick ~= "" and curNick or "Без владельца"))
        end
        plyCombo.OnSelect = function(_, _, _, data)
            if istable(data) then
                RunConsoleCommand("custom_zone_creator_owner_sid", data.sid or "")
                RunConsoleCommand("custom_zone_creator_owner_nick", data.nick or "")
                curOwnerLbl:SetText("Выбран владелец: " .. ((data.nick and data.nick ~= "") and data.nick or "Без владельца"))
            end
        end
        FillPlayers()

        AddNeonBtn(sec3, "ОБНОВИТЬ СПИСОК ИГРОКОВ", C_CYAN, FillPlayers)
        AddDropDown(sec3, "Срок владения:", "custom_zone_creator_time_mode", {
            { "Навсегда", "forever" },
            { "На часы",  "hours" },
            { "На дни",   "days" },
        })
        AddSlider(sec3, "Количество часов / дней:", "custom_zone_creator_time_val", 1, 365)
        AddCheck(sec3, "Бизнес-права владельцу", "custom_zone_creator_allow_monetize")

        -- БЛОК 4: ПАРОЛЬ, ПЛАТНЫЙ ВХОД И ПРОДАЖА
        local sec4 = MakeSection(panel, "4. ПАРОЛЬ, БИЛЕТ И ПРОДАЖА", false, C_PURP)
        AddTextBox(sec4, "Пароль на вход (пусто = нет):", "custom_zone_creator_entry_password")
        AddCheck(sec4, "Платный вход (билет)", "custom_zone_creator_paid_entry")
        AddSlider(sec4, "Цена входа (PTS):", "custom_zone_creator_entry_price", 0, 250000)
        AddSlider(sec4, "Срок билета (минут):", "custom_zone_creator_entry_mins", 5, 360)
        AddCheck(sec4, "Выставить на продажу", "custom_zone_creator_for_sale")
        AddSlider(sec4, "Цена покупки зоны:", "custom_zone_creator_sale_price", 0, 2000000)
        AddSlider(sec4, "Срок аренды (дней, 0=навсегда):", "custom_zone_creator_sale_days", 0, 365)

        -- БЛОК 5: ПРАВИЛА И ФЛАГИ (100% РАБОЧИЕ!)
        local sec5 = MakeSection(panel, "5. ПРАВИЛА И ФЛАГИ ЗОНЫ", true, C_RED)
        AddCheck(sec5, "Запретить PvP (мирная)",   "custom_zone_creator_flag_nopvp")
        AddCheck(sec5, "Принудительный PvP",       "custom_zone_creator_flag_forcepvp")
        AddCheck(sec5, "Изоляция урона",           "custom_zone_creator_flag_isolate")
        AddCheck(sec5, "Запретить стройку",        "custom_zone_creator_flag_nobuild")
        AddCheck(sec5, "Чистить чужие пропы",      "custom_zone_creator_flag_cleanforeign")
        AddCheck(sec5, "Запретить Noclip",         "custom_zone_creator_flag_nonoclip")
        AddCheck(sec5, "Запретить Toolgun",        "custom_zone_creator_flag_notools")
        AddCheck(sec5, "Авто-лечение (Heal)",      "custom_zone_creator_flag_autoheal")
        AddCheck(sec5, "Низкая гравитация",        "custom_zone_creator_flag_lowgrav")
        AddCheck(sec5, "Ускорение бега",           "custom_zone_creator_flag_speedboost")
        AddCheck(sec5, "Локальный чат зоны",       "custom_zone_creator_flag_localchat")
        AddCheck(sec5, "Барьер (стена чужим)",     "custom_zone_creator_flag_wall")
        AddCheck(sec5, "Анти-лаг пропов (FPS)",    "custom_zone_creator_flag_antilag")
        AddCheck(sec5, "Разрешить телепорт",       "custom_zone_creator_flag_teleport")
        AddCheck(sec5, "Неон 3D-границы",          "custom_zone_creator_flag_show3d")

        -- БЛОК 6: УПРАВЛЕНИЕ И РЕДАКТИРОВАНИЕ СУЩЕСТВУЮЩИХ ЗОН
        local sec6 = MakeSection(panel, "6. ЗОНЫ НА КАРТЕ И РЕДАКТОР", true, C_CYAN)
        local zoneList = vgui.Create("DListView")
        zoneList:SetTall(145)
        zoneList:AddColumn("Название")
        zoneList:AddColumn("Владелец")
        zoneList:AddColumn("ID"):SetFixedWidth(0)
        sec6:AddItem(zoneList)

        local function RefreshZones()
            if not IsValid(zoneList) then return end
            zoneList:Clear()
            for _, z in ipairs(toolZoneCache) do
                zoneList:AddLine(z.name, z.owner or "-", z.id)
            end
        end
        hook.Add("IronZoneTool_ListUpdated", "IZTool_CPanelRefresh", RefreshZones)
        hook.Add("IronZoneTool_EditLoaded", "IZTool_OnEditLoaded", function()
            timer.Simple(0.1, function()
                SyncRankChecksFromConVar()
                FillPlayers()
                if IsValid(mixer) then mixer:SetColor(Color(GetConVar("custom_zone_creator_color_r"):GetInt(), GetConVar("custom_zone_creator_color_g"):GetInt(), GetConVar("custom_zone_creator_color_b"):GetInt())) end
            end)
        end)
        RunConsoleCommand("iztool_refresh_list")

        AddNeonBtn(sec6, "РЕДАКТИРОВАТЬ ВЫБРАННУЮ ЗОНУ", C_PURP, function()
            local _, line = zoneList:GetSelectedLine()
            if line then RunConsoleCommand("iztool_load_edit", line:GetValue(3)) end
        end)
        AddNeonBtn(sec6, "ЗАГРУЗИТЬ ЗОНУ ПОД ПРИЦЕЛОМ", C_GOLD, function()
            RunConsoleCommand("iztool_load_edit", "_aim")
        end)
        AddNeonBtn(sec6, "СОХРАНИТЬ ИЗМЕНЕНИЯ В ЗОНУ", C_GREEN, SendSaveEditedZone)
        AddNeonBtn(sec6, "СБРОСИТЬ РЕДАКТОР (НОВАЯ ЗОНА)", C_MUTED, function()
            editingZoneId = nil
            editingZoneName = ""
            chat.AddText(C_CYAN, "[Создатель Зон] ", C_TXT, "Режим создания новой зоны активен.")
        end)
        AddNeonBtn(sec6, "ТЕЛЕПОРТ В ВЫБРАННУЮ ЗОНУ", C_CYAN, function()
            local _, line = zoneList:GetSelectedLine()
            if line then RunConsoleCommand("iztool_tp_zone", line:GetValue(3)) end
        end)
        AddNeonBtn(sec6, "УДАЛИТЬ ВЫБРАННУЮ ЗОНУ", C_RED, function()
            local _, line = zoneList:GetSelectedLine()
            if line then
                if editingZoneId == line:GetValue(3) then editingZoneId = nil; editingZoneName = "" end
                RunConsoleCommand("iztool_delete_zone", line:GetValue(3))
            end
        end)
        AddNeonBtn(sec6, "ОБНОВИТЬ СПИСОК ЗОН", C_CYAN, function() RunConsoleCommand("iztool_refresh_list") end)
    end
end

