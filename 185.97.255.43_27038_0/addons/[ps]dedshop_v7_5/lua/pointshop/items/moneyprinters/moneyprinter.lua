-- oink.industries
-- lua source: addons/[ps]dedshop_v7_5/lua/pointshop/items/moneyprinters/moneyprinter.lua
ITEM.Name = "Манипринтер"
ITEM.Price = 850
ITEM.Model = "models/props_lab/reciever01b.mdl"
ITEM.SingleUse = true
ITEM.Description = "Неоновый Ironclad-принтер (~48-84 PTS/мин, до 5 000 PTS). Только для PvP, максимум 3 шт."

local MAX_PRINTERS = 3

local function IsInBuild(ply)
    if not IsValid(ply) then return true end
    return ply.BuildMode == true or ply:GetNWBool("BuildMode", false) or ply:GetNWBool("build_pvp", false)
end

local function CountPrinters(ply)
    local count = 0
    for _, ent in ipairs(ents.FindByClass("ps_point_printer")) do
        if IsValid(ent) then
            local own = (ent.GetPrinterOwner and ent:GetPrinterOwner()) or (ent.CPPIGetOwner and ent:CPPIGetOwner())
            if own == ply then
                count = count + 1
            end
        end
    end
    return count
end

function ITEM:CanBuy(ply)
    if IsInBuild(ply) then
        return false, "В Build-режиме нельзя покупать манипринтер! Перейдите в PvP (!pvp)."
    end
    if CountPrinters(ply) >= MAX_PRINTERS then
        return false, "Можно иметь максимум " .. MAX_PRINTERS .. " манипринтера одновременно!"
    end
    return true
end

function ITEM:OnBuy(ply)
    if IsInBuild(ply) then
        if _G.IC_PrinterChat then _G.IC_PrinterChat(ply, "В Build-режиме нельзя ставить манипринтер! Перейдите в PvP (!pvp).", 2) end
        ply:PS_GivePoints(self.Price)
        return false
    end

    if CountPrinters(ply) >= MAX_PRINTERS then
        if _G.IC_PrinterChat then _G.IC_PrinterChat(ply, "Достигнут лимит: максимум " .. MAX_PRINTERS .. " манипринтера!", 2) end
        ply:PS_GivePoints(self.Price)
        return false
    end

    local ent = ents.Create("ps_point_printer")
    if not IsValid(ent) then
        ply:PS_GivePoints(self.Price)
        return false
    end

    local tr = util.TraceLine({
        start  = ply:GetShootPos(),
        endpos = ply:GetShootPos() + (ply:GetAimVector() * 64),
        filter = ply,
    })

    ent:SetPos(tr.HitPos + tr.HitNormal * 18)
    ent:SetAngles(Angle(0, ply:EyeAngles().yaw + 180, 0))
    ent:Spawn()
    ent:Activate()

    if ent.SetPrinterOwner then ent:SetPrinterOwner(ply) end
    if ent.SetOwnerNick then ent:SetOwnerNick(ply:Nick()) end
    if ent.CPPISetOwner then ent:CPPISetOwner(ply) end

    if _G.IC_PrinterChat then
        _G.IC_PrinterChat(ply, "Манипринтер установлен! Стойте рядом для майнинга, нажмите [E] чтобы забрать поинты.", 1)
    end
    return true
end

