-- oink.industries
-- lua source: addons/weapontptool/lua/weapons/gmod_tool/stools/tp.lua
TOOL.Category = "Fun"
TOOL.Name = "#Teleport Tool"

if CLIENT then
    language.Add("tool.tp.name", "Teleport Tool")
    language.Add("tool.tp.desc", "Телепорт туда куда смотришь")
    language.Add("tool.tp.0", "ЛКМ — телепортироваться")
end


-- =========================
-- ЛКМ — ТЕЛЕПОРТ
-- =========================
function TOOL:LeftClick(trace)

    if CLIENT then return true end

    local ply = self:GetOwner()
    if not IsValid(ply) then return false end

    -- позиция куда смотрим
    local pos = trace.HitPos + Vector(0, 0, 10)

    ply:SetPos(pos)

    return true
end


-- =========================
-- ПКМ (не используется)
-- =========================
function TOOL:RightClick(trace)
    return false
end


-- =========================
-- R (не используется)
-- =========================
function TOOL:Reload(trace)
    return false
end

