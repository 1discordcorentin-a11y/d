-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_catalogs.lua
local UI=PP.UI.Modern or PP.UI
local S=UI.Scale
local G=UI.Graphite
local pendingThumbnails=setmetatable({},{__mode="v"})
local decor = UI.Themes.decoration
local tileColor=decor.tile

hook.Add("SpawniconGenerated","PP.UI.PropsRPThumbnail",function(model)
    local key=string.lower(model)
    local pending=pendingThumbnails[key]
    if not pending then return end
    pendingThumbnails[key]=nil
    for icon in pairs(pending) do
        if IsValid(icon) then
            icon.PPPropThumbnailPending=nil
            icon.PPPropThumbnailReadyFrame=FrameNumber()+2
        end
    end
end)

function UI.StylePropIcon(icon,model,deferred)
    if not IsValid(icon) then return end
    UI.Style(icon)
    UI.SetControlCursor(icon,"hand")
    local name=string.StripExtension(string.GetFileFromFilename(model)):gsub("_"," ")
    local key=string.lower(model)
    local thumbnail="materials/spawnicons/"..string.StripExtension(key)
    icon.PPPropThumbnailReadyFrame=FrameNumber()+2
    if deferred then
        icon.PPPropThumbnailPending=true
    elseif not file.Exists(thumbnail.."_128.png","GAME") and not file.Exists(thumbnail..".png","GAME")
        and not file.Exists(thumbnail.."_256.png","GAME") then
        local pending=pendingThumbnails[key] or setmetatable({},{__mode="k"})
        pending[icon]=true
        pendingThumbnails[key],icon.PPPropThumbnailPending=pending,pending
    end
    icon:SetTooltip(model)
    icon:SetWide(S(112))
    icon.PerformLayout=function(p,w,h)
        w=w or p:GetWide()
        local key=w..":"..UI.Font("micro")
        if p.PPPropKey~=key then
            p.PPPropKey=key
            p.PPPropLines,p.PPPropLineH=UI.Wrap(name,"micro",math.max(S(30),w-S(16)))
        end
        local desired=w+#p.PPPropLines*p.PPPropLineH+S(12)
        if p:GetTall()~=desired then p:SetTall(desired) end
        if IsValid(p.Icon) then p.Icon:SetPos(S(5),S(5)) p.Icon:SetSize(w-S(10),w-S(10)) end
    end
    icon.Paint=function(p,w,h)
        local selected=p.IsSelected and p:IsSelected()
        if p:IsHovered() or selected then
            G.Row(0,0,w,h,selected and .89 or .44)
        else
            draw.RoundedBox(S(10),0,0,w,h,tileColor)
        end
    end
    icon.PaintOver=function(p,w,h)
        if not p.PPPropLines then p:PerformLayout(w,h) end
        if p.PPPropThumbnailPending or FrameNumber()<p.PPPropThumbnailReadyFrame then
            local pad,side=S(5),S(28)
            surface.SetDrawColor(tileColor)
            surface.DrawRect(pad,pad,w-pad*2,w-pad*2)
            UI.DrawIcon("props_rp",(w-side)*.5,(w-side)*.5,side,G.Muted)
        end
        for i,line in ipairs(p.PPPropLines) do
            UI.Text(line,"micro",S(8),w+(i-1)*p.PPPropLineH,G.Text)
        end
    end
    icon:InvalidateLayout(true)
    return icon
end

function UI.PropBrowser(options)
    local root=UI.Canvas()
    root:DockPadding(S(16),S(14),S(16),S(12))
    root.Paint=function(_,w,h) G.Dialog(w,h) end
    UI.SetCursorSurface(root,true)
    local header=UI.Canvas(root)
    local headerIcon=UI.IconMaterial("props_rp","pp_ui/icons/props_rp.png","smooth")
    header:Dock(TOP) header:SetTall(S(54)) header:DockMargin(0,0,0,S(14)) header:SetZPos(0)
    header.Paint=function(_,w,h)
        G.Header(w,h)
        local glyphs=UI.Themes.glyphs
        if not UI.PaintGlyph(headerIcon,S(14),(h-S(24))/2,S(24),S(24),glyphs.category,glyphs.props) then
            UI.DrawIcon("equipment",S(14),(h-S(24))/2,S(24),glyphs.props)
        end
        UI.Text("Props RP","title",S(50),h/2,G.Text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
    local top=UI.FormSection(root) top:SetZPos(1)
    top:DockMargin(0,0,0,S(10))
    local searchLabel=UI.Label(top,"Rechercher un modèle","caption","secondary")
    searchLabel:DockMargin(0,0,0,S(5))
    local controls=UI.Canvas(top) controls:Dock(TOP) controls:SetTall(S(42)) controls:DockMargin(0,0,0,S(12))
    local retry=UI.Button(controls,"Actualiser",options.retry,"primary")
    retry:Dock(RIGHT) retry:SetWide(S(124)) retry:DockMargin(S(12),0,0,0)
    local search=UI.Entry(controls) search:Dock(FILL)
    search:SetUpdateOnType(true)
    search.OnValueChange=function(_,value) if options.search then options.search(value) end end
    local personal=UI.Canvas(top) personal:Dock(TOP) personal:SetTall(S(42)) personal:DockMargin(0,0,0,S(12))
    local manage=UI.Button(personal,"Gérer",options.manageCategory)
    local create=UI.Button(personal,"Nouvelle catégorie",options.createCategory)
    local category=UI.Choice(personal,"Tous les props")
    local chevron=UI.IconMaterial("expand","icon16/bullet_arrow_down.png")
    category.Paint=function(p,w,h)
        G.Row(0,0,w,h,p:IsEnabled() and p:IsHovered() and .26 or 0)
        if not chevron or chevron:IsError() then return end
        local size=S(12)
        surface.SetMaterial(chevron)
        surface.SetDrawColor(p:IsEnabled() and G.Text or G.Muted)
        surface.DrawTexturedRect(w-S(24),(h-size)/2,size,size)
    end
    personal.PerformLayout=function(p,w)
        if w<=0 then return end
        local tall,gap=S(42),S(8)
        local manageW=math.min(S(100),math.max(1,(w-gap)/2))
        local createW=math.min(S(188),math.max(1,w-manageW-gap))
        local compact=w<S(520)
        local choiceW=compact and w or w-manageW-createW-gap*2
        local rowY=compact and tall+gap or 0
        category:SetSize(choiceW,tall)
        local createX=compact and 0 or choiceW+gap
        create:SetPos(createX,rowY) create:SetSize(createW,tall)
        manage:SetPos(w-manageW,rowY) manage:SetSize(manageW,tall)
        p:SetTall(rowY+tall)
    end
    local choices,choiceIDs={},{}
    local syncingCategory
    category.OnSelect=function(_,_,_,id)
        if not syncingCategory and options.select then options.select(id) end
    end
    local function updateChoices(entries)
        local same=#entries==#choices and choiceIDs.all~=nil
        if same then
            for i,entry in ipairs(entries) do
                if entry.id~=choices[i].id or entry.name~=choices[i].name then same=false break end
            end
        end
        if same then return end
        choices=entries
        category:Clear()
        choiceIDs={all=category:AddChoice("Tous les props","all"),favorites=category:AddChoice("Favoris","favorites")}
        for _,entry in ipairs(choices) do choiceIDs[entry.id]=category:AddChoice(entry.name,entry.id) end
    end
    local warning=UI.Canvas(top) warning:Dock(TOP) warning:SetTall(S(70)) warning:SetVisible(false)
    local recover=UI.Button(warning,"Réessayer la sauvegarde",options.recover)
    recover:Dock(RIGHT) recover:SetWide(S(238)) recover:DockMargin(S(12),0,0,0)
    local warningText=UI.Label(warning,"","caption","secondary") warningText:Dock(FILL)
    local icons={}
    function root:SetPreferenceControls(entries,current,locked,problem,recoveryLabel)
        updateChoices(entries)
        local selected=choiceIDs[current] or choiceIDs.all
        if category:GetSelectedID()~=selected then
            syncingCategory=true
            category:ChooseOptionID(selected)
            syncingCategory=false
        end
        create:SetEnabled(not locked)
        manage:SetEnabled(choiceIDs[current]~=nil and current~="all" and current~="favorites" and not locked)
        if self.PPPreferencesLocked~=locked then
            self.PPPreferencesLocked=locked
            for _,icon in pairs(icons) do
                if IsValid(icon) and IsValid(icon.PPFavorite) then icon.PPFavorite:SetEnabled(not locked) end
            end
        end
        warning:SetVisible(problem~=nil) warningText:SetText(problem or "")
        recover:SetText(locked and recoveryLabel or "Réessayer la sauvegarde")
        top:InvalidateLayout(true)
    end
    local status=UI.Label(top,"","caption","secondary")
    local footer=UI.FormSection(root) footer:Dock(BOTTOM) footer:SetZPos(2)
    local pagination=UI.Label(footer,"","micro","muted")
    local actions=UI.ActionStrip(footer,{
        {label="Précédent",icon="back",run=function() options.page(-1) end},
        {label="Suivant",icon="next",run=function() options.page(1) end}
    })
    actions.PPButtons[1].Paint=function(p,w,h)
        local enabled=p:IsEnabled()
        local hovered=enabled and p:IsHovered()
        local ink=enabled and G.Text or G.Muted
        G.Row(0,0,w,h,hovered and .34 or 0)
        G.BackArrow(S(12),(h-S(20))/2,S(20),ink)
        UI.Text(p.PPActionLabel,"body",S(44),h/2,ink,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        return true
    end
    local scroll=UI.Scroll(root) scroll:Dock(FILL) scroll:SetZPos(3)
    local empty=UI.Empty(scroll,"Aucun modèle correspondant.") empty:SetVisible(false)
    local layout=UI.Create("DIconLayout",scroll:GetCanvas())
    layout:Dock(TOP) layout:SetSpaceX(S(8)) layout:SetSpaceY(S(8))
    function layout:GetReadOnly() return true end
    function layout:RebuildAll()
        for _,icon in ipairs(self:GetChildren()) do
            if IsValid(icon) and icon:IsVisible() then icon:RebuildSpawnIcon() end
        end
    end
    function root:UpdateFavorite(model)
        local icon=icons[model]
        if not IsValid(icon) then return end
        local favorite=icon.PPFavorite
        if not IsValid(favorite) then return end
        local selected=options.isFavorite(model)
        favorite.PPPropFavorite=selected
        favorite:SetText(selected and "★" or "☆")
        favorite:SetTooltip(selected and "Retirer des favoris" or "Ajouter aux favoris")
    end
    local function addModel(model)
        local icon=UI.StylePropIcon(options.createIcon(layout,model),model)
        if not IsValid(icon) then return end
        local favorite=UI.Button(icon,"",function() options.favorite(model) end)
        icon.PPFavorite=favorite
        icons[model]=icon
        root:UpdateFavorite(model)
        favorite:SetEnabled(options.canEdit())
        favorite.Paint=function(p,w,h)
            local enabled,hovered=p:IsEnabled(),p:IsHovered()
            local ink=enabled and (p.PPPropFavorite or hovered) and G.Amber or G.Muted
            draw.RoundedBox(S(6),0,0,w,h,decor.catalog)
            if enabled and (p.PPPropFavorite or hovered) then
                G.Glass(0,0,w,h,UI.Color(ink,48),ink,p.PPPropFavorite and .8 or .44,ink)
            end
            UI.Text(p:GetText(),"caption",w/2,h/2,ink,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            return true
        end
        local perform=icon.PerformLayout
        icon.PerformLayout=function(p,w,h)
            perform(p,w,h)
            favorite:SetPos(p:GetWide()-S(32),S(8)) favorite:SetSize(S(24),S(24))
        end
        icon:InvalidateLayout(true)
        return icon
    end
    -- Le moteur peut mettre une génération de vignette en file dès SetModel,
    -- même si la carte est hors du défilement. Les réservations ont la taille
    -- définitive et le même ordre. Un SpawnIcon déjà affiché est conservé.
    local waiting={}
    local currentModels,currentFirst,currentLast,cursor
    local top,bottom,scan
    local function materialize(slot)
        local model=slot.PPDeferredModel
        if not model or icons[model]~=slot then return end
        local icon=addModel(model)
        if not IsValid(icon) then return end
        icon.PPOrder=slot.PPOrder
        icon:SetZPos(slot.PPOrder)
        icon:SetPos(slot:GetPos())
        waiting[model]=nil
        slot:SetVisible(false)
        slot:Remove()
        return icon
    end
    local function rebuildSlot(slot)
        local icon=materialize(slot)
        if IsValid(icon) then icon:RebuildSpawnIcon() end
    end
    local function reserve(model,order)
        local slot=UI.StylePropIcon(UI.Create("Panel",layout),model,true)
        slot.PPDeferredModel,slot.PPOrder=model,order
        slot:SetZPos(order)
        slot.RebuildSpawnIcon=rebuildSlot
        slot.OnCursorEntered=materialize
        waiting[model],icons[model]=slot,slot
    end
    local think,place=layout.Think,layout.LayoutIcons_TOP
    function layout:LayoutIcons_TOP()
        place(self)
        scan=currentFirst
    end
    function layout:Think()
        if think then think(self) end
        if not cursor and not next(waiting) then return end
        local offset=-self:GetParent():GetY()-self:GetY()
        local limit=offset+scroll:GetTall()
        if not cursor and not scan and top==offset and bottom==limit then return end
        local parent=self
        while IsValid(parent) do
            if not parent:IsVisible() then return end
            parent=parent:GetParent()
        end
        if top~=offset or bottom~=limit then
            top,bottom,scan=offset,limit,currentFirst
        end
        local deadline=SysTime()+0.001
        local created=0
        -- Priorité aux cartes dont le moteur a déjà placé la ligne à l'écran.
        while scan and scan<=currentLast and created<8 and SysTime()<deadline do
            local slot=waiting[currentModels[scan]]
            if IsValid(slot) then
                local y=slot:GetY()
                if y>=bottom then scan=nil break end
                if y+slot:GetTall()>top then
                    materialize(slot)
                    created=created+1
                end
            end
            scan=scan+1
        end
        if scan and scan>currentLast then scan=nil end
        local added=0
        while cursor and cursor<=currentLast and added<16 and SysTime()<deadline do
            local model=currentModels[cursor]
            if not IsValid(icons[model]) then
                reserve(model,cursor-currentFirst+1)
                added=added+1
            end
            cursor=cursor+1
        end
        if added>0 or created>0 then self:Layout() end
        if cursor and cursor>currentLast then cursor=nil end
    end
    function root:SetModels(models,first,last)
        -- Le catalogue et le filtre ajoutent à la fin. Un nouveau tri ou une
        -- recherche remplace la table et repasse par la comparaison complète.
        if models==currentModels and first==currentFirst and last>=currentLast then
            if last>currentLast then
                cursor=cursor or currentLast+1
                currentLast=last
            end
            return
        end
        currentModels,currentFirst,currentLast=models,first,last
        local visible={}
        local changed=false
        for index=first,last do
            local model=models[index]
            local icon=icons[model]
            if IsValid(icon) then
                local order=index-first+1
                if icon.PPOrder~=order then
                    icon.PPOrder=order
                    icon:SetZPos(order)
                    changed=true
                end
                visible[model]=true
            end
        end
        for model,icon in pairs(icons) do
            if not visible[model] then
                if IsValid(icon) then icon:Remove() changed=true end
                icons[model],waiting[model]=nil,nil
            end
        end
        if changed then layout:Layout() end
        cursor,scan=first,first
    end
    function root:SetCatalogStatus(text,page,pages,total,complete)
        status:SetText(text)
        pagination:SetText("Page "..page.." / "..pages.." · "..total.." modèle(s)")
        actions.PPButtons[1]:SetEnabled(page>1) actions.PPButtons[2]:SetEnabled(page<pages)
        empty:SetVisible(complete and total==0)
    end
    root.PPSearch,root.PPRetry,root.PPStatus=search,retry,status
    root.PPGrid,root.PPPagination,root.PPButtons,root.PPEmpty=layout,pagination,actions.PPButtons,empty
    return UI.Graphite.StylePanel(root)
end

