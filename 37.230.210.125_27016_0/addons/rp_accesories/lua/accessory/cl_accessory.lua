-- oink.industries
-- lua source: addons/rp_accesories/lua/accessory/cl_accessory.lua
local radius = CreateClientConVar("hat_radius", "1500000", true, false)
local enable = CreateClientConVar("hat_enable", "1", true, false)
--cvar.Register'hat_radius':SetDefault(0.37):AddMetadata('State', 'RPMenu'):AddMetadata('Menu', 'Дистанция отображения аксессуаров'):AddMetadata('Type', 'number')
--local maxDistance = math.floor(cvar.GetValue('hat_radius') * 1500000)
--print(maxDistance)

if radius:GetInt() > 1500000 then return end
local maxDistance = radius:GetInt()
local Vector = Vector
local Angle = Angle
local IsValid = IsValid
local pairs = pairs
local Matrix = Matrix
local bit = bit
local player = player
local team = team
local bit_band = bit.band
local player_GetAll = player.GetAll
local team_GetName = team.GetName
local MYSELFVALID = IsValid(LocalPlayer())
local MySelf = LocalPlayer()

hook.Add("InitPostEntity", "SH_ACC.AddedReady", function()
    timer.Simple(1, function()
        SH_ACC:PlayerReady(LocalPlayer())
        MySelf = LocalPlayer()
        MYSELFVALID = true
        net.Start("SH_ACC_READY")
        net.SendToServer()
    end)
end)

function SH_ACC:PlayerReady(ply)
    if not ply.SH_Accessories then
        ply.SH_Accessories = {}
    end

    if not ply.SH_AccessoryInfo then
        ply.SH_AccessoryInfo = {
            inventory = {},
            equipped = {}
        }
    end

    if ply == LocalPlayer() then
        -- Load adjustments to be ready to transmit
        local t = util.JSONToTable(file.Read("sh_accessory_adjustments.txt", "DATA") or "") or {}
        ply.SH_AccessoryAdjust = t
    else
        ply.SH_AccessoryAdjust = ply.SH_AccessoryAdjust or {}
    end
end

local function VectorOffset(pos, offset, ang)
    pos:Set(pos + ang:Forward() * offset.x + ang:Right() * offset.y + ang:Up() * offset.z)

    return pos
end

local function AngleOffset(ang, offset)
    ang:RotateAroundAxis(ang:Up(), offset.y)
    ang:RotateAroundAxis(ang:Right(), offset.p)
    ang:RotateAroundAxis(ang:Forward(), offset.r)

    return ang
end

function SH_ACC:DrawCSModel(cs, target, ply, id)
    local precache = {}
    local cache = {}
    local previewmodel = nil

    local n = team_GetName(ply:Team())

    if ply == MySelf and IsValid(_SH_ACC_BUYMENU) and _SH_ACC_BUYMENU.m_Previewing then
        previewmodel = _SH_ACC_BUYMENU.m_PreviewModel
        local band = bit_band(_SH_ACC_BUYMENU.m_Previewing[2], cs.m_iOccupiedSlots)
        if band > 0 and previewmodel ~= cs then return end
    end
    
    if not IsValid(cs) then
        ply:SH_RemoveAccessory(id)
        return
    end

    if previewmodel ~= cs then
        if cs.m_JobNames and not cs.m_JobNames[n] then return end
        if cs.m_JobNamesExclude and cs.m_JobNamesExclude[n] then return end
    end

    local offset = cs.m_Offset
    if not offset then return end -- que
    local boneid

    if precache[offset.bone] then
        boneid = precache[offset.bone]
    else
        boneid = target:LookupBone(offset.bone)
        precache[offset.bone] = boneid
    end

    local pos, ang

    if boneid then
        if cache[boneid] then
            pos, ang = cache[boneid][1], cache[boneid][2]
        else
            local mat = target:GetBoneMatrix(boneid)
            if not mat then return end
            pos, ang = mat:GetTranslation(), mat:GetAngles()
            -- Apply model specific bone offsets
            local offset2 = self:GetModelOffset(offset.bone, target)

            if offset2 then
                if offset2.pos then
                    pos = VectorOffset(pos, offset2.pos, ang)
                end

                if offset2.ang then
                    ang = AngleOffset(ang, offset2.ang)
                end
            end

            -- update cache
            cache[boneid] = {pos, ang}
        end
    else
        if not self.DisplayWithEmptyBone then return end
        pos = target:GetPos()
        ang = Angle(0, 0, 0)
    end

    local newpos = VectorOffset(pos, offset.pos, ang)
    local newang = AngleOffset(ang, offset.ang)
    -- Apply adjustments if any
    local adjust

    if target.SH_AccessoryAdjust then
        local path = cs:GetModel()

        --Tenemos el ajuste para tal modelo?
        if target.SH_AccessoryAdjust[cs:GetModel()] then
            --Listo, nada de hacerse mala sangre
            adjust = target.SH_AccessoryAdjust[cs:GetModel()]
            --No tenemos? Verifiquemos si el modelo utiliza un indicador _l o _r
        elseif string.EndsWith(path, "_l.mdl") or string.EndsWith(path, "_r.mdl") then
            --Ahora tomamos el otro pie de referencia ya que no tenemos el original
            local totalPath = string.sub(path, 1, #path - 5) .. (string.EndsWith(path, "l.mdl") and "r.mdl" or "l.mdl")

            --Teniamos este pie??
            if target.SH_AccessoryAdjust[totalPath] then
                --Pos entonces lo aplicamos en el cuerpo, listo
                target.SH_AccessoryAdjust[cs:GetModel()] = target.SH_AccessoryAdjust[totalPath]
                adjust = target.SH_AccessoryAdjust[cs:GetModel()]
            end
        end
    end

    if adjust then
        -- cache the offsets if need be
        if (not adjust.p) and (adjust.px or adjust.py or adjust.pz) then
            adjust.p = Vector(adjust.px or 0, adjust.py or 0, adjust.pz or 0)
        end

        if (not adjust.a) and (adjust.ax or adjust.ay or adjust.az) then
            adjust.a = Angle(adjust.ax or 0, adjust.ay or 0, adjust.az or 0)
        end

        if (not adjust.s) and (adjust.sx or adjust.sy or adjust.sz) then
            local mat = Matrix()
            mat:Scale(Vector(adjust.sx or 1, adjust.sy or 1, adjust.sz or 1))
            adjust.s = mat
            cs:EnableMatrix("RenderMultiply", mat)
        end

        -- apply the offests
        if adjust.p then
            newpos = VectorOffset(newpos, adjust.p, newang)
        end

        if adjust.a then
            newang = AngleOffset(newang, adjust.a)
        end

        cs.m_bAppliedAdjustments = true
    else
        if cs.m_bAppliedAdjustments then
            cs.m_bAppliedAdjustments = nil
            cs:DisableMatrix("RenderMultiply")
        end
    end

    cs:SetPos(newpos)
    cs:SetAngles(newang)
    cs:SetRenderOrigin(newpos)
    cs:SetRenderAngles(newang)
    cs:SetupBones()
    cs:DrawModel()

    if cs:GetParent() ~= target then
        cs:SetParent(target)
    end

    return true
end

function SH_ACC:DrawAccessories(target, ply)
    if not self.DrawOnArrested and ply.IsArrested and ply:IsArrested() then return end
    
    if not ply.SH_Accessories then
        SH_ACC:PlayerReady(ply)
    end

    if ply ~= LocalPlayer() and not ply.SH_RequestedAccessories then
        ply.SH_RequestedAccessories = true
        net.Start("SH_ACC_REQUEST")
        net.WriteEntity(ply)
        net.SendToServer()
    end

    for id, cs in pairs(ply.SH_Accessories) do
        if istable(cs) then
            self:DrawCSModel(cs[1], target, ply, id)
            self:DrawCSModel(cs[2], target, ply, id)
        else
            self:DrawCSModel(cs, target, ply, id)
        end
    end
end




hook.Add("PrePlayerDraw", "SH_ACC.PostPlayerDraw", function(ply)
    if not ply:Alive() then return end
	if isSpectating then return end
    if !IsValid(MySelf) then return end 
    if !enable:GetBool() then return end
    -- can't draw hats on both models so draw on shop/editor first
    if (ply == LocalPlayer()) and (IsValid(_SH_ACC_BUYMENU) or IsValid(_SH_ACC_EDITOR)) then return end

    if ply ~= MySelf then
        local mypos = MySelf:GetPos()
        if mypos:DistToSqr(ply:GetPos()) >= maxDistance then return end
    end

    SH_ACC:DrawAccessories(ply, ply)
end)


gameevent.Listen("player_disconnect")

hook.Add("player_disconnect", "SH_ACC.player_disconnect", function(data)
    local sid = data.networkid
    if not SH_ACC.ModelPool then
        SH_ACC.ModelPool = {}
    end
    local pool = (SH_ACC.ModelPool or {})[sid]
    if not pool then return end

    for k, v in pairs(pool) do
        SafeRemoveEntity(v)
    end

    SH_ACC.ModelPool[sid] = nil
end)

net.Receive("SH_ACC_MENU", function()
    
end)

local function retryUpdate(svmdl, inv)
    if not IsValid(LocalPlayer()) then
        timer.Simple(1, function()
            retryUpdate(svmdl, inv)
        end)

        return
    end

    local MySelf = LocalPlayer()

    if not MySelf.SH_AccessoryInfo then
        MySelf.SH_AccessoryInfo = {
            inventory = {},
            equipped = {}
        }
    end

    MySelf.m_sServerModel = svmdl
    MySelf.SH_AccessoryInfo.inventory = inv
end

net.Receive("SH_ACC_MENU_UPDATE", function()
    local inv = {}

    for i = 1, net.ReadUInt(32) do
        inv[net.ReadString()] = true
    end

    local svmdl = net.ReadString()
    retryUpdate(svmdl, inv)
end)

net.Receive("SH_ACC_INV", function()
    local inv = {}

    for i = 1, net.ReadUInt(32) do
        inv[net.ReadString()] = true
    end

    MySelf.SH_AccessoryInfo.inventory = inv
end)

net.Receive("SH_ACC_EQUIP", function()
    local ent = net.ReadEntity()
    local id = net.ReadString()
    local eq = net.ReadBool()
    if not IsValid(ent) or not ent:IsPlayer() then return end
    SH_ACC:PlayerReady(ent)

    if eq then
        ent:SH_AddAccessory(id)
    else
        ent:SH_RemoveAccessory(id)
    end

    ent.SH_AccessoryInfo.equipped[id] = eq and true or nil

    if ent == MySelf and IsValid(_SH_ACC_BUYMENU) then
        _SH_ACC_BUYMENU.m_Contents:RefreshOverview(true)
    end
end)

net.Receive("SH_ACC_EQUIPS", function()
    local ent = net.ReadEntity()
    local eqs = {}

    for i = 1, net.ReadUInt(16) do
        eqs[i] = net.ReadString()
    end

    if not IsValid(ent) or not ent:IsPlayer() then return end
    SH_ACC:PlayerReady(ent)
    ent:SH_RemoveAllAccessories()
    ent.SH_AccessoryInfo.equipped = {}

    MsgN("Viewing panel")
    for _, id in ipairs(eqs) do
        ent:SH_AddAccessory(id)
        ent.SH_AccessoryInfo.equipped[id] = true
    end

    if ent == MySelf and IsValid(_SH_ACC_BUYMENU) then
        _SH_ACC_BUYMENU.m_Contents:RefreshOverview(true)
    end
end)

net.Receive("SH_ACC_ADJUST", function()
    local ent = net.ReadEntity()
    local mdl = net.ReadString()
    if not IsValid(ent) then return end
    SH_ACC:PlayerReady(ent)
    local tosend = net.ReadUInt(8)
    local tbl = {}

    if bit.band(tosend, 1) > 0 then
        local pos = net.ReadVector()
        tbl.px = pos.x
        tbl.py = pos.y
        tbl.pz = pos.z
    end

    if bit.band(tosend, 2) > 0 then
        local ang = net.ReadAngle()
        tbl.ax = ang.x
        tbl.ay = ang.y
        tbl.az = ang.z
    end

    if bit.band(tosend, 4) > 0 then
        local siz = net.ReadVector()
        tbl.sx = siz.x
        tbl.sy = siz.y
        tbl.sz = siz.z
    end

    ent.SH_AccessoryAdjust[mdl] = tbl
end)

net.Receive("SH_ACC_ADJUST_RESET", function()
    local ent = net.ReadEntity()
    local mdl = net.ReadString()
    if not IsValid(ent) or not ent.SH_AccessoryAdjust then return end
    ent.SH_AccessoryAdjust[mdl] = nil
end)

net.Receive("SH_ACC_RESET", function()
    for _, ply in pairs(player.GetAll()) do
        for _, mdl in pairs(SH_ACC.ModelPool[ply:SteamID()] or {}) do
            SafeRemoveEntity(mdl)
        end

        SH_ACC.ModelPool[ply:SteamID()] = {}
        ply.SH_RequestedAccessories = nil
    end
end)
