-- oink.industries
-- lua source: addons/ironclad_omega_v135_emperor/lua/entities/ic_water_oasis/shared.lua
--[[
================================================================================
  NATIVE ENTITY: ic_water_oasis (Водный Оазис / Прорубь) V2.1
  Отрисовка перенесена в PostDrawTranslucentRenderables (0 frustum culling!)
================================================================================
]]

if SERVER then AddCSLuaFile() end

ENT.Type              = "anim"
ENT.Base              = "base_gmodentity"
ENT.PrintName         = "Водный Оазис / Прорубь"
ENT.Author            = "Ironclad Omega"
ENT.Category          = "Ironclad | Дедушка"
ENT.Spawnable         = true
ENT.AdminOnly         = true
ENT.RenderGroup       = CLIENT and RENDERGROUP_TRANSLUCENT or nil
ENT.DisableDuplicator = true

function ENT:SetupDataTables()
    self:NetworkVar("Float", 0, "WaterRadius")
    self:NetworkVar("Float", 1, "WaterHeight")
    self:NetworkVar("Int",   0, "WaterStyle") -- 0 = Зимняя прорубь, 1 = Купель / Оазис
end

if SERVER then
    function ENT:SpawnFunction(ply, tr, className)
        local IW = _G.IroncladWater
        if IW and IW.IsWaterAdmin and not IW.IsWaterAdmin(ply) then
            if IsValid(ply) then ply:ChatPrint("[ВОДА] Создавать водные зоны может только Дедушка / Администратор.") end
            return nil
        end
        if not tr or not tr.Hit then return nil end

        local ent = ents.Create(className)
        if not IsValid(ent) then return nil end
        ent:SetPos(tr.HitPos + Vector(0, 0, 1))
        ent:SetAngles(Angle(0, 0, 0))
        ent:Spawn()
        ent:Activate()
        ent:SetWaterRadius(210)
        ent:SetWaterHeight(12)
        ent:SetWaterStyle(0)

        if IW and IW.SaveMapZones then IW.SaveMapZones() end
        if IsValid(ply) then
            ply:ChatPrint("[ВОДА] Прорубь установлена и сохранена! Настройка и удаление: !вода")
        end
        return ent
    end

    function ENT:Initialize()
        self:SetModel("models/hunter/plates/plate1x1.mdl")
        self:SetNoDraw(true)
        self:DrawShadow(false)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetSolid(SOLID_NONE)
        self:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
        self:AddEFlags(EFL_FORCE_CHECK_TRANSMIT)

        if self:GetWaterRadius() <= 0 then self:SetWaterRadius(210) end
        if self:GetWaterHeight() <= 0 then self:SetWaterHeight(12) end

        timer.Simple(0, function()
            if _G.IroncladWater and _G.IroncladWater.RebuildCache then
                _G.IroncladWater.RebuildCache()
            end
        end)
    end

    function ENT:UpdateTransmitState()
        return TRANSMIT_ALWAYS
    end

    function ENT:OnRemove()
        timer.Simple(0, function()
            if _G.IroncladWater and _G.IroncladWater.RebuildCache then
                _G.IroncladWater.RebuildCache()
            end
        end)
    end
end

if CLIENT then
    function ENT:Initialize()
        timer.Simple(0, function()
            if _G.IroncladWater and _G.IroncladWater.RebuildCache then
                _G.IroncladWater.RebuildCache()
            end
        end)
    end

    function ENT:OnRemove()
        timer.Simple(0, function()
            if _G.IroncladWater and _G.IroncladWater.RebuildCache then
                _G.IroncladWater.RebuildCache()
            end
        end)
    end

    function ENT:Draw() end
    function ENT:DrawTranslucent() end
end

