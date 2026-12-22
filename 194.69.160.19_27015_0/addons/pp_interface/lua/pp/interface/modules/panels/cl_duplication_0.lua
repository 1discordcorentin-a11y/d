-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_duplication.lua
local UI=PP.UI
local S=UI.Scale
function UI.FileCatalog(parent,options)
    options=options or {}
    local root=UI.FormSection(parent)
    local search=UI.Entry(root,options.searchHint or "Rechercher une sauvegarde…")
    search:Dock(TOP) search:DockMargin(0,0,0,S(12))
    local list=UI.Scroll(root) list:Dock(TOP) list:SetTall(options.height or S(310))
    local summary=UI.Label(root,"","micro","secondary") summary:Dock(TOP)
    local files,page,pageSize={},1,math.Clamp(math.floor(tonumber(options.pageSize) or 16),1,32)
    local refresh
    local navigation=UI.ActionStrip(root,{
        {label="Précédent",icon="back",run=function() page=math.max(1,page-1) refresh() end},
        {label="Suivant",icon="next",run=function() page=page+1 refresh() end}
    })
    refresh=function()
        if not IsValid(root) then return end
        list:Clear() root.PPRows={}
        local query=string.lower(string.Trim(search:GetValue()))
        local filtered={}
        for _,entry in ipairs(files) do
            if query=="" or string.find(string.lower((entry.name or entry.id).." "..(entry.detail or "")),query,1,true) then
                filtered[#filtered+1]=entry
            end
        end
        local pages=math.max(1,math.ceil(#filtered/pageSize))
        page=math.Clamp(page,1,pages)
        for index=(page-1)*pageSize+1,math.min(#filtered,page*pageSize) do
            local entry=filtered[index]
            local box
            local actions={{label=options.pickLabel or "Placer",icon="duplicate",kind="primary",run=function(button)
                if not IsValid(root) or not IsValid(box) or (button.PPNextPick or 0)>RealTime() then return end
                button.PPNextPick=RealTime()+.3
                if options.onPick then options.onPick(entry.id) end
            end}}
            if options.onDelete then actions[2]={label="Supprimer",icon="trash",kind="danger",run=function(button)
                if not IsValid(root) or not IsValid(box) or button.PPSubmitted then return end
                if not button.PPConfirmUntil or button.PPConfirmUntil<CurTime() then
                    button.PPConfirmUntil=CurTime()+1 button:SetText("Confirmer ?") return
                end
                button.PPSubmitted=true button:SetEnabled(false)
                options.onDelete(entry.id)
            end} end
            box=UI.CompactRecord(list,function()
                local active=options.selected and options.selected()==entry.id
                return entry.name or entry.id,(active and "Aperçu actif · " or "")..(entry.detail or ""),"",active and "cyan" or "secondary"
            end,actions)
            if box.PPButtons[2] then box.PPButtons[2].Think=function(button)
                if button.PPConfirmUntil and button.PPConfirmUntil<CurTime() and not button.PPSubmitted then
                    button.PPConfirmUntil=nil button:SetText("Supprimer")
                end
            end end
            box.PPData,box.PPCard=entry,box
            local think=box.Think
            box.Think=function(p)
                if think then think(p) end
                local active=options.selected and options.selected()==entry.id or false
                if p.PPSelected~=active then p.PPSelected=active p:InvalidateLayout() end
            end
            root.PPRows[#root.PPRows+1]=box
        end
        if #filtered==0 then UI.Empty(list,query~="" and "Aucun résultat." or options.emptyText or "Aucune sauvegarde.") end
        summary:SetText(string.format("%d fichier%s · Page %d / %d",#filtered,#filtered>1 and "s" or "",page,pages))
        navigation.PPButtons[1]:SetEnabled(page>1)
        navigation.PPButtons[2]:SetEnabled(page<pages)
        root.PPPage,root.PPPages,root.PPCount=page,pages,#filtered
        list:InvalidateLayout(true) root:InvalidateLayout()
    end
    function root:SetFiles(entries) files=entries or {} refresh() end
    search.OnValueChange=function() page=1 refresh() end
    root.PPSearch,root.PPList,root.PPSummary,root.PPNavigation=search,list,summary,navigation
    refresh()
    return root
end

