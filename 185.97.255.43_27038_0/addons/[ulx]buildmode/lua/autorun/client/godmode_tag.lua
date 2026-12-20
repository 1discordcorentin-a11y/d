-- oink.industries
-- lua source: addons/[ulx]buildmode/lua/autorun/client/godmode_tag.lua
hook.Add("HUDPaint", "GodModePlayerIndicator", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local tr = lp:GetEyeTrace(32768)
    local ent = tr.Entity
    if not IsValid(ent)
    or not ent:IsPlayer()
    or not ent:Alive()
    or not ent:HasGodMode() then
        return
    end
  
    local scrW, scrH = ScrW(), ScrH()
    local cx = scrW * 0.5
    local cy = scrH * 0.575
  
    local width = 100          -- полная ширина градиента (диаметр по горизонтали)
    local height = 20          -- жёсткая высота всей "плашки" (от верхнего края до нижнего) — вот здесь основной crop
  
    local top    = cy - height / 2 + 2
    local bottom = cy + height / 2
  
    local maxAlpha = 140
  
    -- Рисуем только внутри жёстких границ top → bottom
    for i = width / 2, 1, -1.5 do
        local distFromCenterX = i
        local progressX = 1 - (distFromCenterX / (width / 2))
        
        -- Альфа только от горизонтального расстояния (вертикаль игнорируем для crop)
        local alpha = math.floor(maxAlpha * progressX * progressX)  -- квадратичный → резче к центру
        
        -- Рисуем вертикальную полосу только внутри crop-зоны
        draw.RoundedBox(
            0,                              -- 0 = без закругления по углам → жёсткие края
            cx - distFromCenterX,
            top,
            distFromCenterX * 2,
            height,                         -- строго ограниченная высота
            Color(0, 0, 0, alpha)
        )
    end
  
    -- Текст строго по центру
    draw.SimpleText(
        "God|Build",
        "DefaultFixedDropShadow",
        cx,
        cy + 2,
        Color(255, 255, 255, 255),
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER
    )
end)

