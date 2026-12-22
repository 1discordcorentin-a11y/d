-- oink.industries
-- lua source: addons/pp_appearance/lua/pp/appearance/modules/wardrobe/client/cl_wardrobe_admin.lua
if not PP or not PP.UI or not PP.UI.Loaded then include("darkrp/gamemode/core/bootstrap.lua").RequirePhase("ui") end
local UI=PP.UI
local P=PPChar.WardrobePolicy
local frame
local function combo(parent)
    local box=UI.Choice(parent)
    box:Dock(TOP) box:DockMargin(0,0,0,UI.Scale(8)) box:SetSortItems(false)
    return box
end
local function label(parent,title)
    return UI.Label(parent,title,"caption","secondary")
end
local function choices(parent,title,catalog)
    local area=UI.Canvas(parent) area:Dock(FILL)
    UI.Section(area,title)
    local scroll=UI.Scroll(area) scroll:Dock(FILL)
    local boxes={}
    for id,name in SortedPairs(catalog) do
        boxes[id]=UI.CheckRow(scroll,name.." ["..id.."]")
    end
    return boxes,area
end
local function checked(boxes)
    local out={} for id,box in pairs(boxes) do if box:GetChecked() then out[#out+1]=id end end return out
end
function P.OpenAdmin(wardrobe)
    if IsValid(frame) then frame:Remove() end
    local shell=UI.Workbench("Règles des tenues",{graphite=true,previewFraction=.32,width=1320,height=900,yaw=25})
    local f=shell.frame frame=f
    f.wardrobe=wardrobe f.rules={}
    local footer=shell.footer
    local save=UI.Button(footer,"Enregistrer la règle",nil,"primary")
    save:Dock(RIGHT) save:SetWide(UI.Scale(205)) save:DockMargin(UI.Scale(18),0,0,0)
    local status=UI.Label(footer,"Sélectionnez un modèle, un bodygroup et sa variante.","caption","secondary")
    status:Dock(FILL) f.status=status
    local controls=UI.Canvas(shell.right) controls:Dock(FILL)
    local preview=shell.preview
    f.setWaiting=function(waiting)
        f.waiting=waiting
        controls:SetEnabled(not waiting) save:SetEnabled(not waiting)
        save:SetText(waiting and "En attente…" or "Enregistrer la règle")
        f.waitingAt=waiting and RealTime() or nil
    end
    local models,branches,specs={},{},{}
    for _,job in ipairs(Aden_DC.JobList or {}) do
        for _,model in ipairs(istable(job.model) and job.model or {job.model}) do models[string.lower(model)]=true end
        if job.branch_id then branches[job.branch_id]=job.branch_name or job.branch_id end
        if job.specialization_id then specs[job.specialization_id]=job.specialization_name or job.specialization_id end
    end
    label(controls,"Modèle · Les variantes masculines et féminines se configurent séparément.")
    local modelBox=combo(controls) local groupBox=combo(controls) local valueBox=combo(controls) local modeBox=combo(controls)
    modeBox:AddChoice("Libre : aucune restriction",0,true) modeBox:AddChoice("Whitelist : autoriser la sélection",1)
    modeBox:AddChoice("Blacklist : exclure la sélection",2)
    modeBox:AddChoice("Restrictions des anciennes tenues conservées",3)
    f.mode=0 modeBox.OnSelect=function(_,_,_,mode) f.mode=mode end
    label(controls,"Une branche OU une spécialisation cochée suffit. Gardez au moins une variante libre. Les presets respectent aussi ces règles.")
    local lists=UI.Canvas(controls) lists:Dock(FILL)
    local branchBoxes,branchPanel=choices(lists,"Branches",branches)
    branchPanel:Dock(LEFT) branchPanel:DockMargin(0,0,UI.Scale(18),0)
    lists.PerformLayout=function(_,w) branchPanel:SetWide(w*.42) end
    local specBoxes=choices(lists,"Spécialisations",specs)
    local function refreshRule()
        local rule=((f.rules or {})[tostring(f.group)] or {})[tostring(f.value)] or {}
        modeBox:ChooseOptionID(rule.mode=="whitelist" and 2 or rule.mode=="blacklist" and 3 or rule.mode=="inherited" and 4 or 1)
        for id,box in pairs(branchBoxes) do box:SetChecked((rule.branches or {})[id]==true) end
        for id,box in pairs(specBoxes) do box:SetChecked((rule.specializations or {})[id]==true) end
    end
    f.refreshRule=refreshRule
    valueBox.OnSelect=function(_,_,_,value)
        f.value=value local ent=preview:GetEntity()
        if IsValid(ent) and f.group then ent:SetBodygroup(f.group,value) end
        refreshRule()
    end
    groupBox.OnSelect=function(_,_,_,id)
        f.group=id valueBox:Clear()
        local ent=preview:GetEntity() if not IsValid(ent) then return end
        for value=0,math.min(31,ent:GetBodygroupCount(id)-1) do valueBox:AddChoice("Variante "..value,value) end
        valueBox:ChooseOptionID(1)
    end
    modelBox.OnSelect=function(_,_,_,model)
        f.model=model f.revision=nil f.rules={} f.group=nil f.value=nil
        preview:SetModel(model) local ent=preview:GetEntity()
        groupBox:Clear() valueBox:Clear()
        if IsValid(ent) then
            PPChar.OutfitAppearance.Preview(ent,PPChar.GetPlayerCharacterInfo(LocalPlayer()))
            preview:FrameModel(true)
            for _,bg in ipairs(ent:GetBodyGroups()) do if bg.num>1 and bg.id<=31 then groupBox:AddChoice(bg.name.." ["..bg.id.."]",bg.id) end end
            groupBox:ChooseOptionID(1)
        end
        status:SetText("Chargement des règles...")

        f.requestAt=RealTime()+.5
    end
    for model in SortedPairs(models) do modelBox:AddChoice(model,model) end
    save.DoClick=function()
        if f.waiting or not f.revision or not f.group or f.value==nil or (f.saveAt or 0)>RealTime() then return end
        if f.mode==3 then status:SetText("Restrictions héritées inchangées. Choisissez Libre, Whitelist ou Blacklist pour les remplacer.") return end
        f.saveAt=RealTime()+1.1
        net.Start("PPChar_WardrobePolicySave") net.WriteEntity(wardrobe) net.WriteString(f.model) net.WriteUInt(f.revision,32)
        net.WriteUInt(f.group,5) net.WriteUInt(f.value,5) net.WriteUInt(f.mode,2)
        for _,values in ipairs({checked(branchBoxes),checked(specBoxes)}) do
            net.WriteUInt(#values,8) for _,id in ipairs(values) do net.WriteString(id) end
        end
        net.SendToServer() status:SetText("Enregistrement...") f.setWaiting(true)
    end
    f.Think=function()
        if not IsValid(wardrobe) or not LocalPlayer():Alive() then f:Close() return end
        if f.requestAt and RealTime()>=f.requestAt then
            f.requestAt=nil
            f.setWaiting(true)
            net.Start("PPChar_WardrobePolicyRequest") net.WriteEntity(wardrobe) net.WriteString(f.model) net.SendToServer()
        end
        if f.waitingAt and RealTime()-f.waitingAt>10 then
            f.waitingAt=RealTime()
            status:SetText("Aucune confirmation reçue. Vérification des règles en cours…")
            net.Start("PPChar_WardrobePolicyRequest") net.WriteEntity(wardrobe) net.WriteString(f.model) net.SendToServer()
        end
    end
    modelBox:ChooseOptionID(1)
end
net.Receive("PPChar_WardrobePolicyData",function()
    local ent,model,revision,rules,message=net.ReadEntity(),net.ReadString(),net.ReadUInt(32),net.ReadTable(),net.ReadString()
    if not IsValid(frame) or frame.wardrobe~=ent or frame.model~=model then return end
    frame.revision=revision frame.rules=P.Normalize(rules) frame.refreshRule() frame.setWaiting(false)
    frame.status:SetText(message~="" and message or "Règles chargées. Modifiez puis enregistrez une variante à la fois.")
end)

