-- oink.industries
-- lua source: addons/pulse_staff/lua/pulse_staff/cl_esp.lua
if SERVER then return end

-- ============================================================
--  PULSE STAFF  |  ESP : noms des joueurs sur toute la map
--  Actif uniquement en mode admin, disparaît dès qu'on le quitte.
-- ============================================================
local cfg = PulseStaff.Config
local accent = cfg.Accent

local positions = {}   -- [userid] = Vector (envoyé par le serveur, valable hors PVS)
local fontH = 0

local function EnsureFonts()
    if fontH == ScrH() then return end
    fontH = ScrH()
    local sc = math.Clamp(fontH / 1080, 0.6, 1.6)
    surface.CreateFont("PulseESP.Name", { font = "Roboto", size = math.Round(20 * sc), weight = 800, extended = true })
    surface.CreateFont("PulseESP.Info", { font = "Roboto", size = math.Round(15 * sc), weight = 600, extended = true })
end

net.Receive("PulseStaff_ESP", function()
    local t = {}
    for _ = 1, net.ReadUInt(8) do
        local uid = net.ReadUInt(16)
        t[uid] = net.ReadVector()
    end
    positions = t
end)

local function Active()
    local me = LocalPlayer()
    return cfg.ESP and cfg.ESP.Enabled and IsValid(me) and me:GetNWBool("PulseStaffOn", false)
end

hook.Add("HUDPaint", "PulseStaff_ESP", function()
    if not Active() then
        if next(positions) then positions = {} end
        return
    end
    EnsureFonts()

    local me = LocalPlayer()
    local eye = EyePos()
    local ecfg = cfg.ESP
    local maxd = (ecfg.MaxDistance or 0) * 52.49

    for _, pl in ipairs(player.GetAll()) do
        if pl ~= me and IsValid(pl) then
            local base = pl:IsDormant() and positions[pl:UserID()] or pl:GetPos()
            base = base or positions[pl:UserID()] or pl:GetPos()
            local dist = eye:Distance(base)

            if maxd <= 0 or dist <= maxd then
                local sp = (base + Vector(0, 0, 82)):ToScreen()
                if sp.visible then
                    local alive = pl:Alive()
                    local col = team.GetColor(pl:Team()) or color_white
                    local isStaff = pl:GetNWBool("PulseStaffOn", false)
                    local a = alive and 255 or 140

                    draw.SimpleTextOutlined(pl:Nick(), "PulseESP.Name", sp.x, sp.y, Color(col.r, col.g, col.b, a),
                        TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 2, Color(0, 0, 0, a))

                    local parts = {}
                    if isStaff then parts[#parts + 1] = "[STAFF]" end
                    if ecfg.ShowJob then parts[#parts + 1] = PulseStaff.Job(pl) end
                    if ecfg.ShowHealth then parts[#parts + 1] = alive and (pl:Health() .. " PV") or "MORT" end
                    if ecfg.ShowDistance then parts[#parts + 1] = math.floor(dist / 52.49) .. " m" end

                    if #parts > 0 then
                        draw.SimpleTextOutlined(table.concat(parts, "  •  "), "PulseESP.Info", sp.x, sp.y, Color(255, 255, 255, a),
                            TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 1.5, Color(0, 0, 0, a))
                    end
                end
            end
        end
    end
end)

