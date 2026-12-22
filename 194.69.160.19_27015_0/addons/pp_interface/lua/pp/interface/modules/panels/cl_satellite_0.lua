-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_satellite.lua
local UI=PP.UI
local H=UI.HUD
local S=UI.Scale

local supportAliases={Black="background",BlackGlass="background",BlackGlassSoft="background",White="text",
    WhiteMuted="secondary",Cyan="accent",CyanDim="muted",Amber="secondary",Red="danger",Green="success"}
function UI.SupportColor(name,fallback)
    local key=supportAliases[name]
    local alpha=name=="BlackGlass" and 160 or name=="BlackGlassSoft" and 118 or nil
    return key and UI.Color(key,alpha) or fallback or UI.Color("white")
end

-- Used when the physical display is unavailable (or the operator is already in a camera).
-- One input surface owns the tablet; routes below it are ordinary, clipped child panels.
function UI.TabletWorkspace()
	local ui = UI.Modern or UI
	local host = vgui.Create("EditablePanel")
	host:SetSize(ScrW(), ScrH())
	host:SetPaintBackgroundEnabled(false)
	host.PPWindowOptions = {animate = false}
	local shell = ui.Canvas(host)
	shell.Paint = function(_, w, h) ui.OperationalPanel(0, 0, w, h, "tablet") end
	shell:DockPadding(S(22), S(16), S(22), S(16))
	local header = ui.Canvas(shell)
	header:Dock(TOP)
	header:SetTall(S(50))
	header:DockMargin(0, 0, 0, S(10))
	local stack = {}
	local back = ui.NavButton(header, "Retour", "back", function() host:PopPage() end)
	back:Dock(RIGHT)
	back:DockMargin(0, 0, 0, 0)
	back:SetWide(S(126))
	local close = ui.NavButton(header, "Fermer", "close", function() host:Remove() end)
	close:Dock(RIGHT)
	close:DockMargin(0, 0, 0, 0)
	close:SetWide(S(126))
	local viewport = ui.Canvas(shell)
	viewport:Dock(FILL)
	host.PPViewport = viewport

	local function showTop()
		local top = stack[#stack]
		back:SetVisible(#stack > 1)
		close:SetVisible(#stack <= 1)
		if not IsValid(top) then return end
		top:SetVisible(true)
		local focus = top.PPPreviousFocus
		if IsValid(focus) then focus:RequestFocus() else top:RequestFocus() end
	end

	header.Paint = function(_, w, h)
		local page = stack[#stack]
		ui.Text("TABLETTE  /  " .. (IsValid(page) and page.PPTitle or ""), "medium", 0, h / 2,
			"secondary", TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	function host:PushPage(title, replace)
		local old = stack[#stack]
		if IsValid(old) then
			local focus = vgui.GetKeyboardFocus()
			old.PPPreviousFocus = IsValid(focus) and focus:HasParent(old) and focus or nil
			old:SetVisible(false)
			if replace then table.remove(stack) old:Remove() end
		end
		local page = vgui.Create("EditablePanel", viewport)
		page:Dock(FILL)
		page:SetPaintBackgroundEnabled(false)
		page.PPTitle = title
		page.Close = function(p)
			if stack[#stack] ~= p then return end
			if not host:PopPage() then host:Remove() end
		end
		stack[#stack + 1] = page
		showTop()

		return page
	end
	function host:PopPage()
		if #stack < 2 then return false end
		local current = table.remove(stack)
		current:SetVisible(false)
		current:Remove()
		showTop()

		return true
	end
	host.PPEscapeNavigate = host.PopPage
	host.PerformLayout = function(_, w, h)
		local pad = S(14)
		local width = math.min(w - pad * 2, math.max(S(1120), math.floor(w * .86)))
		local height = math.min(h - pad * 2, math.max(S(760), math.floor(h * .88)))
		shell:SetSize(width, height)
		shell:SetPos(math.floor((w - width) / 2), math.floor((h - height) / 2))
	end
	host.Think = function(p)
		if p:GetWide() ~= ScrW() or p:GetTall() ~= ScrH() then p:SetSize(ScrW(), ScrH()) end
	end
	ui.Graphite.StylePanel(shell)
	ui.RegisterWindow(host)
	host:MakePopup()

	return host
end

function UI.SupportConnect(options)
    local UI=UI.Modern or UI
    local height=(options.gunship and 550 or 360)+(options.alerts and 88 or 0)+(options.reinforcements and 88 or 0)
    local frame=options.page or UI.Graphite.Frame("Appui aérien",660,height+(options.settings and 88 or 0))
    if not options.page then
        UI.RegisterWindow(frame,function() if options.cancel then options.cancel() end if IsValid(frame) then frame:Close() end end)
    end
    local footer=UI.ActionStrip(frame,{{label="Annuler",icon="close",run=options.cancel}})
    footer:Dock(BOTTOM)
    local body=UI.Scroll(frame) body:Dock(FILL)
    local satellite=UI.ActionRow(body,"Liaison satellite","Observer le terrain et demander un appui.","satellite",options.connect)
    satellite.PPActionKind="primary"
    satellite:SetEnabled(options.connect ~= nil)
    satellite.Description=function()
        if options.connecting and options.connecting() then return "Connexion en cours…" end
        return options.connect and "Observer le terrain et demander un appui." or "Appui indisponible."
    end
    satellite.Think=function(p)
        local enabled = options.connect ~= nil and not (options.connecting and options.connecting())
        if p:IsEnabled() ~= enabled then p:SetEnabled(enabled) end
    end
    frame.PPSatellite=satellite
    if options.alerts then
        frame.PPAlerts=UI.ActionRow(body,"Codes d'alerte","Consulter et modifier le niveau d'alerte autorisé.","alert",options.alerts)
    end
	if options.reinforcements then
		UI.ActionRow(body, "Appeler un renfort héliporté", "Deux soldats et un médecin rejoignent votre position.",
			"plane", options.reinforcements)
	end
    if options.gunship then
        local state={}
        local status=UI.DetailCard(body,function() return "AC-130",state.reason,state.detail,state.available and "secondary" or "muted" end)
        local button=UI.NavButton(body,"Prendre le contrôle","plane",options.gunship)
        button.PPActionKind="primary"
        button.Think=function(p)
            state=options.availability() or {}
            p:SetEnabled(state.available==true) p:SetTooltip(state.reason or "")
        end
        button:Think()
        frame.PPGunship,frame.PPAvailability=button,status
    end
    if options.settings then
        UI.ActionRow(body,"Configuration de la tablette","Modifier les réglages des appuis.","options",options.settings)
    end
    if not options.page then UI.CloseOutside(frame) end
    return frame
end

function UI.SupportCatalog(options)
    local UI=UI.Modern or UI
    local view=UI.CatalogWorkbench("Appui aérien",options.summary,{
        frame=options.page,graphite=true,searchHint="Rechercher un appui…",preview={yaw=140}
    })
    local frame=view.frame
    local current=options.category
    local selected,rows=nil,{}
    local rowsByID={}
    local emptyRow
    local selectedState
    local detail=UI.DetailCard(view.details,function()
        if not selected then return "Aucun appui sélectionné","Choisissez un élément dans le catalogue." end
        local state=selectedState()
        return selected.name,selected.description,
            table.concat({selected.technical or "",state.stock or "",state.status or ""},"\n"),state.color or "secondary"
    end)
    local function deliveryOption(label)
        local check=vgui.Create("DCheckBoxLabel",view.details)
        check:SetText(label)
        check:SetFont(UI.Font("caption"))
        check:SetTextColor(UI.Color("text"))
        check:SetTall(S(26))
        check:Dock(TOP)
        check:SetVisible(false)
        return check
    end
    local immediate=deliveryOption(options.immediateLabel or "")
    local outsideStock=deliveryOption(options.outsideStockLabel or "")
    local function deliveryChoices()
        return {immediate=immediate:IsVisible() and immediate:GetChecked(),
            outsideStock=outsideStock:IsVisible() and outsideStock:GetChecked()}
    end
    selectedState=function()
        return selected and options.state(selected,deliveryChoices()) or {}
    end
    local request=UI.NavButton(view.details,"Demander","send",function()
        if selectedState().available then options.request(selected,deliveryChoices()) end
    end)
    request.Think=function(p)
        local state=selectedState()
        local showImmediate=selected and (selected.delivery==true or selected.immediate==true) or false
        local showOutsideStock=state.canBuyOutsideStock==true
        if immediate:IsVisible()~=showImmediate then immediate:SetVisible(showImmediate) end
        if outsideStock:IsVisible()~=showOutsideStock then
            outsideStock:SetChecked(false)
            outsideStock:SetVisible(showOutsideStock)
            state=selectedState()
        end
        p:SetEnabled(state.available==true)
        local text=state.available and (state.action or "Demander") or "Indisponible"
        if p.PPActionLabel~=text then
            p.PPActionLabel=text
            p:SetText(text)
        end
    end
    local empty=UI.Canvas(view.previewHolder) empty:Dock(FILL)
    local previewImages={}
    local function previewImage(path)
        if not path then return nil end
        if previewImages[path]==nil then
            local material=Material(path,"smooth")
            previewImages[path]=not material:IsError() and material or false
        end
        return previewImages[path] or nil
    end
    empty.Paint=function(_,w,h)
        local material=previewImage(selected and selected.image)
        if material then
            local texture=material:GetTexture("$basetexture")
            local ratio=texture and texture:Width()/math.max(1,texture:Height()) or 1
            local width=math.min(w-S(44),(h-S(44))*ratio)
            local height=width/ratio
            surface.SetMaterial(material) surface.SetDrawColor(255,255,255)
            surface.DrawTexturedRect((w-width)/2,(h-height)/2,width,height)
        else UI.DrawIcon(selected and selected.icon or "equipment",w/2-S(25),h/2-S(25),S(50),UI.Color("secondary")) end
    end
    local lastModel
    local function select(item)
        if not selected or not item or selected.id~=item.id then
            immediate:SetChecked(false)
            outsideStock:SetChecked(false)
        end
        selected=item frame.PPSelected=item
        for _,row in ipairs(rows) do row.Selected=item and row.PPItem.id==item.id or false end
        local model=item and not previewImage(item.image) and item.model or nil
        if model and model~=lastModel then
            view.preview:SetModel(model)
            local ent=view.preview:GetEntity()
            if IsValid(ent) then ent:SetModel(model) ent:SetModelName(model) end
            view.preview:FrameModel()
        end
        lastModel=model
        view.preview:SetVisible(model~=nil) empty:SetVisible(model==nil)
        if IsValid(view.preview.PPHelp) then view.preview.PPHelp:SetVisible(model~=nil) end
        request:Think()
    end
    local function lower(value)
        return (PP_UTF8Lower or string.lower)(tostring(value or ""))
    end
    local function refresh()
        local visible, present = {}, {}
        local query=lower(string.Trim(view.search:GetValue()))
        local first,retained
        for index,item in ipairs(options.items(current) or {}) do
            local row=rowsByID[item.id]
            if IsValid(row) and row.PPItem.icon~=item.icon then row:Remove() row=nil end
            if not IsValid(row) then
                row=UI.ActionRow(view.list,item.name,item.description,item.icon or "equipment",function(p) select(p.PPItem) end)
                rowsByID[item.id]=row
            elseif row.PPItem.name~=item.name or row.PPItem.description~=item.description then
                row.PPActionLabel=item.name
                row.Description=item.description
                row:SetText(item.name)
                row:InvalidateLayout()
            end
            row.PPItem=item
            row.PPActionImage=previewImage(item.image)
            if row:GetZPos()~=index then row:SetZPos(index) end
            local show=query=="" or string.find(lower(item.name.." "..(item.technical or "")),query,1,true)~=nil
            if row:IsVisible()~=show then row:SetVisible(show) end
            present[item.id]=true
            if show then
                visible[#visible+1]=row
                first=first or item
                if selected and selected.id==item.id then retained=item end
            end
        end
        for id,row in pairs(rowsByID) do
            if not present[id] then row:Remove() rowsByID[id]=nil end
        end
        if not first then
            if not IsValid(emptyRow) then emptyRow=UI.Empty(view.list,"Aucun appui correspondant.") end
        elseif IsValid(emptyRow) then
            emptyRow:Remove()
        end
        rows=visible
        select(retained or first)
        frame.PPRows=rows
    end
    local categories, syncing = nil, false
    local function refreshCategories()
        local available = isfunction(options.categories) and options.categories() or options.categories or {}
        local same = categories and #available == #categories
        if same then
            for index, category in ipairs(available) do
                if category.id ~= categories[index].id or category.label ~= categories[index].label then
                    same = false
                    break
                end
            end
        end
        if same then return end
        categories, syncing = available, true
        view.choice:Clear()
        local chosen
        for index, category in ipairs(categories) do
            view.choice:AddChoice(category.label, category.id)
            if current == category.id then chosen = index end
        end
        if #categories > 0 then
            chosen = chosen or 1
            current = categories[chosen].id
            options.selectCategory(current)
            view.choice:ChooseOptionID(chosen)
        else
            view.choice:SetValue("Aucune catégorie disponible")
        end
        view.choice:SetEnabled(#categories > 0)
        syncing = false
    end
    view.choice.OnSelect=function(_,_,_,value)
        if syncing or current==value then return end
        current=value options.selectCategory(value) refresh()
    end
    if options.workspace then
        view.choice.OpenMenu = function()
            local page = options.workspace:PushPage("Catégories")
            local list = UI.Scroll(page)
            list:Dock(FILL)
            for _, category in ipairs(categories or {}) do
                local id = category.id
                local row = UI.ActionRow(list, category.label, current == id and "Catégorie sélectionnée" or "",
                    category.icon or "list", function()
                        for index, available in ipairs(categories or {}) do
                            if available.id == id then view.choice:ChooseOptionID(index) break end
                        end
                        page:Close()
                    end)
                row.Selected = current == id
            end
        end
    else
        local openCategories=view.choice.OpenMenu
        view.choice.OpenMenu=function(choice,...)
            openCategories(choice,...)
            if IsValid(choice.Menu) then frame.PPChildWindow=choice.Menu end
        end
    end
    view.search.OnChange=refresh
    frame.PPRefreshCatalog=function()
        refreshCategories()
        refresh()
    end
    local actions={}
    if options.waypoint then actions[#actions+1]={label="Balise GPS",icon="implant_pathfinder",run=function()
        local child=options.waypoint()
        if not options.page and IsValid(child) then frame.PPChildWindow=child end
    end} end
    if options.alerts then actions[#actions+1]={label="Codes d'alerte",icon="alert",run=options.alerts} end
    if options.settings then
        actions[#actions+1]={label="Configuration",icon="options",run=options.settings}
    end
    actions[#actions+1]={label="Déconnexion",icon="door",kind="danger",run=options.disconnect}
    local footer=UI.ActionStrip(frame,actions) footer:Dock(BOTTOM)
    frame.PPView,frame.PPRequest,frame.PPDetail,frame.PPActions=view,request,detail,footer.PPButtons
    local remove=frame.OnRemove
    frame.OnRemove=function(p)
        if IsValid(p.PPChildWindow) then p.PPChildWindow:Remove() end
        if remove then remove(p) end
    end
    if not options.page then UI.CloseOutside(frame) end
    frame.PPRefreshCatalog()
    return frame
end

local tactical=UI.Modern or UI
local satelliteLabelCache
function H.Satellite(target,marker)
    if PP.HUD and PP.HUD.DrawTacticalReticle then
        local tint=target and tactical.Color("danger") or nil
        PP.HUD.DrawTacticalReticle(tint,tint)
    else
        H.Crosshair(7)
    end
    local label=target and "Cible verrouillée" or marker and ("GPS · "..marker)
    if not label then return end
    local width=math.min(S(360),ScrW()-S(48))
    local font=tactical.Font("caption")
    local entry=satelliteLabelCache
    if not entry or entry.label~=label or entry.width~=width or entry.font~=font then
        local lines,lh=tactical.Wrap(label,"caption",width)
        entry={label=label,width=width,font=font,lines=lines,lh=lh}
        satelliteLabelCache=entry
    end
    local cx,cy=ScrW()/2,ScrH()/2
    for i,line in ipairs(entry.lines) do
        H.Text(line,"caption",cx,cy+S(36)+(i-1)*entry.lh,target and "danger" or "amber",
            TEXT_ALIGN_CENTER,nil,true)
    end
end

function UI.SatelliteFade(player,kind)
    if not IsValid(player) then return end
    local alpha,duration,hold=235,4,.35
    if kind=="disconnect" then alpha,duration,hold=220,3,.25
    elseif kind=="thermal" then alpha,duration,hold=255,4,.4 end
    player:ScreenFade(SCREENFADE.IN,UI.Color("black",alpha),duration,hold)
end
function UI.Vision.Satellite(thermal)
    DrawColorModify({
        ["$pp_colour_addr"]=0,["$pp_colour_addg"]=0,["$pp_colour_addb"]=thermal and 0 or .01,
        ["$pp_colour_brightness"]=thermal and -.36 or -.035,["$pp_colour_contrast"]=thermal and 1.22 or 1.08,
        ["$pp_colour_colour"]=thermal and 0 or .68,["$pp_colour_mulr"]=0,["$pp_colour_mulg"]=0,["$pp_colour_mulb"]=0
    })
    if not thermal then DrawSharpen(.85,.85) end
end
function UI.Vision.SatelliteTargets(drawTargets)
    local blend=render.GetBlend()
    render.ClearStencil() render.SetStencilEnable(true)
    render.SetStencilWriteMask(255) render.SetStencilTestMask(255) render.SetStencilReferenceValue(1)
    render.SetStencilCompareFunction(STENCIL_ALWAYS) render.SetStencilZFailOperation(STENCIL_KEEP)
    render.SetStencilPassOperation(STENCIL_REPLACE) render.SetStencilFailOperation(STENCIL_KEEP)
    local in2D=false
    local ok,err=xpcall(function()
        render.SetBlend(0) drawTargets() render.SetBlend(blend)
        render.SetStencilCompareFunction(STENCIL_EQUAL)
        render.SetStencilZFailOperation(STENCIL_KEEP) render.SetStencilPassOperation(STENCIL_KEEP)
        cam.Start2D() in2D=true
        surface.SetDrawColor(UI.Color("text",195)) surface.DrawRect(0,0,ScrW(),ScrH())
    end,debug.traceback)
    if in2D then cam.End2D() end
    render.SetStencilEnable(false) render.SetBlend(blend)
    if not ok then ErrorNoHalt("[PP.UI Satellite] "..tostring(err).."\n") end
    return ok
end
function UI.Vision.SatelliteHalos(targets)
    if #targets>0 then halo.Add(targets,UI.Color("text"),1,1,1,true,false) end
end

