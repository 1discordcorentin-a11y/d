-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/webws/contests_cl.lua
-- F3 включает курсор штатного HUD. Плашка следует за нижней границей законов.
local col, font, small = rp.col, "info", "HudFontLaws"
local muted = Color(191, 199, 211)
local track = Color(255, 255, 255, 38)
local list, current, details, content = {}, 1
local images = {}
local cup = Material("icon16/award_star_gold_1.png", "smooth")
local function rect(x,y,w,h,c)
    surface.SetDrawColor(c)
    surface.DrawRect(x,y,w,h)
end
local function text(str,f,x,y,c,align)
    draw.SimpleText(str,f,x,y,c or col.White,align or TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
end
local function fit(str,f,w)
    surface.SetFont(f)
    if surface.GetTextSize(str) <= w then return str end
    local low, high = 0, utf8.len(str)
    while low < high do
        local n = math.ceil((low + high) / 2)
        if surface.GetTextSize(utf8.sub(str,1,n) .. "…") <= w then low = n else high = n - 1 end
    end
    return utf8.sub(str,1,low) .. "…"
end
local function duration(n)
    n = math.max(0, math.ceil(n))
    if n >= 86400 then return math.floor(n/86400) .. " д " .. math.floor(n/3600)%24 .. " ч" end
    if n >= 3600 then return math.floor(n/3600) .. " ч " .. math.floor(n/60)%60 .. " мин" end
    if n >= 60 then return math.floor(n/60) .. " мин " .. n%60 .. " с" end
    return n .. " с"
end
local function status(c)
    if c.setup then return "Настройка" end
    if c.done then return "Выполнено" end
    return duration(c.deadline - RealTime())
end
local function bar(x,y,w,ratio)
    rect(x,y,w,5,track)
    rect(x,y,math.floor(w*ratio),5,ratio >= 1 and col.Green or col.SUP)
end
local function image(path)
    if not path or not path:match("^/contests/fast%-%d+%.png%?v=%d+$") then return end
    if images[path] ~= nil then return images[path] end
    local name = "fast_contests/" .. util.CRC(path) .. ".png"
    if file.Exists(name,"DATA") then
        images[path] = Material("../data/" .. name,"smooth")
        return images[path]
    end
    images[path] = false
    http.Fetch("https://fastrp.ru" .. path, function(bytes, size, _, code)
        if code ~= 200 or size > 1048576 or bytes:sub(1,8) ~= "\137PNG\r\n\26\n" then return end
        file.CreateDir("fast_contests")
        file.Write(name,bytes)
        images[path] = Material("../data/" .. name,"smooth")
    end)
end

if IsValid(rp.ContestPanel) then rp.ContestPanel:Remove() end
local badge = vgui.Create("DButton")
rp.ContestPanel = badge
badge:SetText("")
badge:SetVisible(false)
badge:SetZPos(-10)
badge:SetCursor("hand")
local function close()
    if IsValid(details) then details:Remove() end
    details = nil
end
badge.OnRemove = close

local function button(parent, label, x, y, w, click)
    local p = vgui.Create("DButton",parent)
    p:SetPos(x,y)
    p:SetSize(w,28)
    p:SetText("")
    p.Paint = function(self,width,height)
        rect(0,0,width,height,self:IsHovered() and col.SUP or track)
        text(label,small,width/2,height/2,col.White,TEXT_ALIGN_CENTER)
    end
    p.DoClick = click
end

local function render()
    if not IsValid(details) then return end
    local c = list[current]
    if not c then return close() end
    local w,h = details:GetSize()
    local scroll = IsValid(content) and content:GetVBar():GetScroll() or 0
    details:Clear()
    details.Paint = function()
        rect(0,0,w,h,col.Background)
        rect(0,0,w,3,col.SUP)
        text("Конкурс  " .. current .. " / " .. #list,small,16,24,muted)
        text(status(c),small,w-64,24,c.done and col.Green or col.White,TEXT_ALIGN_RIGHT)
    end
    button(details,"×",w-44,10,30,close)
    local function switch(step)
        current = (current-1+step)%#list+1
        content = nil
        render()
    end
    if #list > 1 then
        button(details,"Назад",16,h-42,94,function() switch(-1) end)
        button(details,"Далее",w-110,h-42,94,function() switch(1) end)
    end
    content = vgui.Create("DScrollPanel",details)
    content:SetPos(16,46)
    content:SetSize(w-32,h-(#list > 1 and 100 or 60))
    local width = w-54
    local function row(height, paint)
        local panel = content:Add("DPanel")
        panel:Dock(TOP)
        panel:SetTall(height)
        panel.Paint = paint
    end
    local function paragraph(str,f,color)
        if not str or str == "" then return end
        -- Подпись может состоять из одного длинного слова без пробелов.
        local lines = {}
        for _,line in ipairs(string.Wrap(f,str,width)) do
            surface.SetFont(f)
            while surface.GetTextSize(line) > width do
                local chunk = fit(line,f,width):gsub("…$", "")
                if chunk == "" then break end
                lines[#lines+1] = chunk
                line = line:sub(#chunk+1)
            end
            if line ~= "" then lines[#lines+1] = line end
        end
        surface.SetFont(f)
        local line = select(2,surface.GetTextSize("А")) + 4
        row(#lines*line+6,function()
            for i,v in ipairs(lines) do text(v,f,0,(i-0.5)*line,color) end
        end)
    end
    paragraph(c.meta.title,font)
    paragraph(c.meta.description,small,muted)
    if c.image ~= "" then
        image(c.image)
        row(108,function()
            local mat = images[c.image]
            if not mat or mat:IsError() then return end
            local scale = math.min(width/mat:Width(),100/mat:Height())
            local iw,ih = mat:Width()*scale,mat:Height()*scale
            surface.SetMaterial(mat)
            surface.SetDrawColor(255,255,255)
            surface.DrawTexturedRect((width-iw)/2,(100-ih)/2,iw,ih)
        end)
    end
    paragraph("Награда",font)
    for _,reward in ipairs(c.meta.rewards) do paragraph(reward.title,small,col.OOC) end
    paragraph("Условия",font)
    for i,obj in ipairs(c.meta.objectives) do
        local n = math.min(c.values[i] or 0,obj.target)
        local fmt = obj.kind == "time" and duration or string.Comma
        local progress = fmt(n) .. " / " .. fmt(obj.target)
        paragraph(obj.label,small)
        row(36,function()
            text(progress,small,0,6,muted)
            bar(0,20,width,n/obj.target)
        end)
    end
    content:InvalidateLayout(true)
    content:GetVBar():SetScroll(scroll)
end

badge.DoClick = function()
    if IsValid(details) then return close() end
    details = vgui.Create("DPanel")
    details:SetSize(math.min(420,ScrW()-32), math.min(540,ScrH()-48))
    details:Center()
    details:MoveToFront()
    render()
end
badge.Paint = function(self,w,h)
    local c = list[current]
    if not c then return end
    rect(0,0,w,h,col.Background)
    if self:IsHovered() then rect(0,0,w,2,col.SUP) end
    surface.SetDrawColor(255,255,255)
    surface.SetMaterial(cup)
    surface.DrawTexturedRect(10,8,16,16)
    text(#list > 1 and "Конкурсы · " .. #list or "Конкурс",small,32,16,muted)
    text(status(c),small,w-10,16,c.done and col.Green or col.White,TEXT_ALIGN_RIGHT)
    text(c.title,font,10,40)
    text(c.percent,small,w-10,40,col.White,TEXT_ALIGN_RIGHT)
    bar(10,57,w-20,c.ratio)

end
local function lawsBottom()
    return cvar.GetValue("enable.lawshud") and (rp.ContestLawsBottom or 5)+5 or 5
end
local lawsY
local function layout()
    local w = math.Clamp(math.floor(ScrW()*0.175),264,420)
    local y = lawsBottom()
    lawsY = y
    badge:SetSize(w,72)
    if y+72 > ScrH()*0.45 then badge:SetPos(5,30) else badge:SetPos(ScrW()-w-5,y) end
    for _,c in ipairs(list) do c.title = fit(c.meta.title,font,w-70) end
end
hook.Add("Think","rp.Contest.Hud",function()
    local ply = LocalPlayer()
    local active = #list > 0 and IsValid(ply) and ply:Alive() and not ply:IsBanned() and not ply:IsJailed()
        and not gui.IsGameUIVisible() and GetConVar("cl_drawhud"):GetBool()
    if active and lawsY ~= lawsBottom() then layout() end
    if badge:IsVisible() ~= active then badge:SetVisible(active) end
    if IsValid(details) and (not active or not vgui.CursorVisible()) then close() end
end)
hook.Add("OnScreenSizeChanged","rp.Contest.Layout",function() close() layout() end)
net.Receive("rp.Contest.Sync",function()
    local now = net.ReadUInt(32)
    local raw = util.Decompress(net.ReadData(net.ReadUInt(16)), 1024*1024)
    local entries = raw and util.JSONToTable(raw) or {}
    local id = list[current] and list[current].id
    list, current = {}, 1
    for _,c in ipairs(entries) do
        c.meta = util.JSONToTable(util.Base64Decode(c.meta) or "")
        if c.meta and c.meta.objectives and #c.meta.objectives > 0 then
            c.deadline = RealTime()+math.max(0,c.ends_at-now)
            local sum = 0
            for i,obj in ipairs(c.meta.objectives) do sum = sum + math.min((c.values[i] or 0)/obj.target,1) end
            c.ratio = c.done and 1 or sum/#c.meta.objectives
            c.percent = math.floor(c.ratio*100) .. "%"
            list[#list+1] = c
            if c.id == id then current = #list end
        end
    end
    layout()
    render()
end)

