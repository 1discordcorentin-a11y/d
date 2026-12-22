-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_services.lua
local UI=PP.UI
local S=UI.Scale
local H=UI.HUD

function UI.LicenseWindow(data,onBuy)
    local f=UI.Graphite.Frame("Débloquer un accessoire",620,520)
    local actions=UI.ActionStrip(f,{
        {label="Annuler",icon="close",run=function() f:Close() end},
        {label="Débloquer",icon="check",run=function(button)
            if not IsValid(f) or button.PurchaseSent then return end
            UI.ChoosePayment(data.price, function(bonusOnly)
                if not IsValid(f) or not IsValid(button) or button.PurchaseSent then return end
                button.PurchaseSent=true button:SetEnabled(false)
                onBuy(f, bonusOnly)
            end)
        end}
    })
    actions:Dock(BOTTOM)
    local body=UI.Scroll(f) body:Dock(FILL)
    UI.Label(body,data.name,"medium","text")
    UI.Label(body,"Débloqué pour ce personnage et toutes ses armes compatibles.","caption","secondary")
    local price=UI.DetailCard(body,function()
        local balance=data.balance()
        local wallet=balance and ("Disponible · "..string.Comma(balance," ").." PR") or "Solde en cours de chargement"
        return string.Comma(data.price," ").." PR","Licence permanente",
            wallet,balance and balance>=data.price and "secondary" or "amber"
    end,{walletRow=3})

    f.PPBuy,f.PPCancel,f.PPPrice=actions.PPButtons[2],actions.PPButtons[1],price
    return f
end

function UI.AttachmentBadge(label,restricted,w,h)
    local pad=S(5)
    if w<=pad*2 or h<=pad*2 then return end
    local lines,lh=UI.Wrap(label,"micro",w-pad*2)
    local height=math.min(h-pad,#lines*lh+pad*2)
    UI.Surface(0,0,w,height,"background",232)
    for i,line in ipairs(lines) do
        if pad+i*lh>height+1 then break end
        UI.Text(line,"micro",w/2,pad+(i-1)*lh,restricted and "danger" or "amber",TEXT_ALIGN_CENTER)
    end
    return height
end

function UI.InspectionWindow(name, entries, onRemove)
    local f = UI.Graphite.Frame("Fouille", 660, 720)
    local title = UI.Label(f, name, "medium", "text")
    local foot = UI.Label(f, "Équipements portés · achats permanents conservés", "micro", "muted")
    foot:Dock(BOTTOM)
    local list = UI.Scroll(f)
    list:Dock(FILL)
    f.PPList = list
    local byClass, empty = {}, nil

    local function create(entry)
        local action = {id = entry.class, label = entry.protected and "Protégé" or "Retirer"}
        local row = UI.CatalogCard(list, {
            title = entry.name, icon = entry.protected and "lock" or "equipment",
            status = function()
                return entry.protected and "Équipement protégé" or "Retirable", entry.protected and "muted" or "secondary"
            end,
        }, function()
            action.enabled = not entry.protected and not f.PPWaitingForInventory
            return action
        end, function(id, button)
            if not IsValid(f) or entry.protected or button.PPSubmitted or f.PPWaitingForInventory then return end
            if onRemove(id) == false then return end
            f.PPWaitingForInventory = true
            button.PPSubmitted = true
            button:Think()
        end)
        row:SetTooltip(entry.name)
        row.PPEntry = entry
        return row
    end

    -- Un retrait ne remplace ni la fenêtre, ni la barre de défilement, ni les
    -- lignes inchangées. Un refus réactive la ligne soumise sur place.
    function f:UpdateInspection(playerName, items)
        if title:GetText() ~= playerName then title:SetText(playerName) end
        self.PPWaitingForInventory = nil
        local keep, rows = {}, {}
        for i, entry in ipairs(items) do
            local row = byClass[entry.class]
            if not IsValid(row) or row.PPEntry.name ~= entry.name or row.PPEntry.protected ~= entry.protected then
                row = create(entry)
            elseif row.PPAction.PPSubmitted then
                row.PPAction.PPSubmitted = nil
                row.PPAction:Think()
            end
            row:SetZPos(i)
            keep[entry.class], rows[i] = row, row
        end
        for class, row in pairs(byClass) do
            if IsValid(row) and keep[class] ~= row then row:Remove() end
        end
        byClass, self.PPRows = keep, rows
        if #rows == 0 then
            if not IsValid(empty) then empty = UI.Empty(list, "Aucun équipement porté.") end
        elseif IsValid(empty) then empty:Remove() end
    end
    f:UpdateInspection(name, entries or {})
    return f
end

function UI.CodeLinkWindow(options)
    local f=UI.Graphite.Frame(options.title or "Lier mon compte",560,430)
    local footer=UI.FormSection(f) footer:Dock(BOTTOM)
    UI.DetailCard(footer,function() return "",options.status and options.status() or "Code personnel · ne le partagez pas" end)
    local submit=UI.NavButton(footer,"Valider la liaison","check",function()
        if IsValid(f) then options.submit(f.PPCode:GetValue(),f) end
    end)
    local body=UI.Scroll(f) body:Dock(FILL)
    UI.Label(body,"Saisissez le code reçu du bot par message privé.","body")
    UI.Label(body,"Pour un nouveau code : /lier dans le Discord.","caption","muted")
    local entry=UI.Entry(body,"Code de validation") entry:Dock(TOP)
    entry.OnEnter=function() if IsValid(f) then options.submit(entry:GetValue(),f) end end
    f.PPCode,f.PPSubmit=entry,submit
    return f
end

function UI.SupporterChat(name,action,streak,total,detail)
    if detail then return {UI.Color("amber"),"★ [VIP] ",UI.Color("text"),name,UI.Color("amber"),action,
        UI.Color("secondary")," : ",UI.Color("amber"),detail} end
    return {UI.Color("amber"),"★ [VIP] ",UI.Color("text"),name,UI.Color("amber"),action,UI.Color("secondary")," : ",
        UI.Color("amber"),tostring(streak),UI.Color("secondary")," mois consécutif(s) • ",UI.Color("amber"),tostring(total),
        UI.Color("secondary")," mois au total. Merci pour votre soutien !"}
end
local celebrationLayout
function H.SupporterLayout(data)
    local w=math.min(S(530),ScrW()-S(40))
    local key=table.concat({data.name or "",data.streak or 0,data.total or 0,data.detail or "",data.title or "",w,UI.Font("body"),UI.Font("micro")},"|")
    if celebrationLayout and celebrationLayout.key==key then return celebrationLayout end
    local rows,height={},S(16)
    for _,row in ipairs({
        {data.title or (data.streak==1 and "Nouveau soutien VIP" or "Merci pour votre fidélité"),"caption","amber"},
        {data.name or "","body","text"},
        {data.detail or (data.streak or 0).." mois consécutif(s) · "..(data.total or 0).." mois au total","micro","secondary"},
        {"Merci de faire vivre Projet Patate !","micro","muted"}
    }) do
        row.lines,row.lh=UI.Wrap(row[1],row[2],w-S(78))
        row.y=height height=height+#row.lines*row.lh+S(6) rows[#rows+1]=row
    end
    celebrationLayout={key=key,w=w,h=height+S(12),rows=rows}
    return celebrationLayout
end
function H.SupporterCelebration(data,elapsed,fade)
    fade=math.Clamp(tonumber(fade) or 0,0,1)
    if fade<=0 then return end
    local r=H.SupporterLayout(data)
    local compass=H.GetRect("compass")
    local x=(ScrW()-r.w)/2
    local y=math.min(ScrH()-r.h-S(18),math.max(ScrH()*.16,compass and compass.y+compass.h+S(16) or 0))-(1-fade)*S(10)
    UI.Surface(x,y,r.w,r.h,"background",225*fade)
    UI.DrawIcon("vip_slot",x+S(16),y+S(18),S(24),UI.Color("amber",255*fade))
    for _,row in ipairs(r.rows) do
        for i,line in ipairs(row.lines) do UI.Text(line,row[2],x+S(58),y+row.y+(i-1)*row.lh,UI.Color(row[3],255*fade)) end
    end
    local sweep=(elapsed*.3%1)*(r.w-S(60))
    UI.Surface(x+sweep+S(12),y+r.h-S(2),S(36),S(2),"amber",(90+30*math.sin(elapsed*3))*fade)
    return {x=x,y=y,w=r.w,h=r.h}
end

