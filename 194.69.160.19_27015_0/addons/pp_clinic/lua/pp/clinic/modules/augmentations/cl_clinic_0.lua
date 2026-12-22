-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/cl_clinic.lua
local A=PP_Augmentations
local U=PP.UI.Modern
local G,S=U.Graphite,U.Scale
local slotNames={"Bras droit","Bras gauche","Jambe droite","Jambe gauche","Puces","Yeux"}
local slotIcons={"arm","arm","leg","leg","chip","eye"}
local featureNames={RunSpeed="Course",JumpPower="Saut",Regen="Régénération PV / seconde, hors combat",
    ArmorRegen="Régénération armure / seconde, hors combat",Nightvision="Vision nocturne",Thermalvision="Vision thermique",
    Echolocation="Écholocalisation",Cloak="Camouflage",Pathfinder="Pathfinder",SquadView="Relais visuel",
    Zoom="Zoom optique",OpticalZoom="Grossissement optique"}
local featureIcons={RunSpeed="leg",JumpPower="leg",Regen="health",ArmorRegen="shield",Nightvision="eye",
    Thermalvision="eye",Echolocation="eye",Cloak="eye",Pathfinder="eye",SquadView="squad",Zoom="eye",OpticalZoom="eye"}
local damageNames={[DMG_BULLET]="Balles",[DMG_BUCKSHOT]="Chevrotine",[DMG_BLAST]="Explosion",[DMG_FALL]="Chute",[DMG_GENERIC]="Autres"}
local thumbFOV,thumbAngles=35,Angle(0,12,76)
local thumbFit={fov=thumbFOV,minimumExtent=2,fitPadding=1.10}
local thumbMeshBounds={
    ["models/geralts_augmentations/props/arm_hydraulic_r.mdl"]={Vector(-2.7,-3.9,3.7),Vector(7.0,4.5,38.3)},
    ["models/geralts_augmentations/props/arm_hydraulic_l.mdl"]={Vector(-6.4,-3.9,3.7),Vector(3.3,4.5,38.3)}
}
local thumbAmbient,thumbKey=Color(156,148,138),Color(255,244,227)
local eyeThumbnails={}
local lastView
local eyeNames={"Bleu","Vert","Orange","Violet","Rouge"}
local ocularIcons=Material("pp_ui/graphite/clinic_eye_icons.png","smooth noclamp")
local actionIcons=Material("pp_ui/graphite/clinic_action_icons.png","smooth noclamp")
local ocularFallback={"eye","eye_zoom","eye","thermal","compass","squad","nvg","search"}
local fadeColumns,fadeRows={0,1},{0,.18,.4,.65,.85,1}
local portraitFadeMaterial
local portraitFit={fov=30,minimumExtent=5,fitPadding=1.09}
local firstZoom=1.05
local portraitSideTangent=math.tan(math.rad(portraitFit.fov*.5))*.92
local portraitRegions={
    {focus=.61,radius=.14,height=.27,bones={"R_UpperArm","R_Forearm","R_Hand"}},
    {focus=.61,radius=.14,height=.27,bones={"L_UpperArm","L_Forearm","L_Hand"}},
    {focus=.29,radius=.12,height=.30,bones={"R_Thigh","R_Calf","R_Foot"}},
    {focus=.29,radius=.12,height=.30,bones={"L_Thigh","L_Calf","L_Foot"}},
    {focus=.67,radius=.16,height=.37,bones={"Spine2"}},
    {focus=.89,radius=.085,height=.18,bones={"Head1"}}
}
local armSides={portraitRegions[1],portraitRegions[2]}
local legSides={portraitRegions[3],portraitRegions[4]}
local portraitSides={armSides,armSides,legSides,legSides,armSides}
local clinicColors = U.Themes.clinic
local gold = clinicColors.amber
local roleSizes={micro={15,570},caption={17,510},body={18,560},medium={22,590},title={44,730},display={44,730}}

local function clinicFont(role)
    local style=roleSizes[role]
    return style and U.Font(style[1],style[2]) or U.Font(role)
end

local function clinicText(value,role,x,y,color,ax,ay)
    draw.SimpleText(value,clinicFont(role),x,y,color or clinicColors.text,ax or TEXT_ALIGN_LEFT,ay or TEXT_ALIGN_TOP)
end

local function clinicLabel(parent,value,role,color)
    local label=U.Label(parent,value,role,color)
    label:SetFont(clinicFont(role))
    return label
end

local function catalogueText(value,size,weight,x,y,color,ax,ay)
    draw.SimpleText(value,U.Font(size,weight),x,y,color,ax or TEXT_ALIGN_LEFT,ay or TEXT_ALIGN_TOP)
end

local function fit(value,size,minimum,weight,width)
    while size>minimum do
        surface.SetFont(U.Font(size,weight))
        if surface.GetTextSize(value)<=width then break end
        size=size-2
    end
    return size
end

local function clinicWrap(value,role,width)
    surface.SetFont(clinicFont(role))
    local lines,line={},""
    for word in value:gmatch("%S+") do
        local candidate=line=="" and word or line.." "..word
        if line~="" and surface.GetTextSize(candidate)>width then
            lines[#lines+1]=line
            line=word
        else
            line=candidate
        end
    end
    lines[#lines+1]=line
    return lines,draw.GetFontHeight(clinicFont(role))+S(3)
end

local function formatPR(amount)
    return string.Comma(amount," ").." PR"
end

local function priceRow(parent,price)
    local row=U.Canvas(parent)
    row:Dock(TOP)
    row:SetTall(S(53))
    row:DockMargin(0,0,0,S(12))
    local lastWidth,size
    row.Paint=function(_,w,h)
        if lastWidth~=w then
            lastWidth=w
            size=fit(price,29,17,700,w-S(51))
        end
        U.Divider(0,h-1,w,93)
        catalogueText("Prix",17,650,0,h*.5,clinicColors.secondary,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        catalogueText(price,size,700,w,h*.5,gold,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
    end
end

local function installed(slot,id)
    local data=A.Client.data
    if slot==6 then return data.eyes==id or (data.eyes==0 and id==5 and A.Config.AutoPathfinder and A.PathfinderAccess(LocalPlayer())) end
    if slot==5 then return data.chips[tostring(id)]==true end
    return data.slots[tostring(slot)] and data.slots[tostring(slot)].id==id
end
function A.PreviewImplant(frame,slot,id)
    if not IsValid(frame) or not IsValid(frame.Preview) then return end
    if slot and id then frame.SelectedSlot=slot frame.SelectedID=id end
    slot,id=frame.SelectedSlot,frame.SelectedID
    local data=A.Effective(A.Client.data,LocalPlayer())
    local allowed=id and A.ImplantAllowed(LocalPlayer(),slot,id)
    if allowed and slot<5 then
        local owned=data.slots[tostring(slot)]
        local value=owned and owned.id==id and table.Copy(owned) or {id=id,hide=0,skin=0,color={r=255,g=255,b=255}}
        if frame.PreviewColor then
            local c=frame.PreviewColor value.color={r=c.r,g=c.g,b=c.b}
        end
        if frame.PreviewCover~=nil then value.hide=frame.PreviewCover end
        data.slots[tostring(slot)]=value
    elseif allowed and slot==6 then data.eyes=id data.eyeVariant=frame.EyeVariant or 1 end
    frame.Preview:SetupAugmentations(data)
end
local function detailRow(parent,label,icon,color,role)
    local row=U.Canvas(parent)
    local inset=icon and 48 or 12
    row:Dock(TOP)
    row:DockMargin(0,0,0,S(5))
    row.PerformLayout=function(p,w)
        p.ClinicLines,p.ClinicLineHeight=clinicWrap(label,role,math.max(S(42),w-S(inset+12)))
        local height=math.max(S(39),#p.ClinicLines*p.ClinicLineHeight+S(13))
        if p:GetTall()~=height then p:SetTall(height) end
    end
    row.Paint=function(p,w,h)
        if not p.ClinicLines then p:PerformLayout(w) end
        surface.SetDrawColor(clinicColors.line.r, clinicColors.line.g, clinicColors.line.b,33)
        surface.DrawRect(S(8),h-1,math.max(0,w-S(16)),1)
        if icon then U.DrawIcon(icon,S(13),h*.5-S(11),S(22),clinicColors.secondary) end
        local y=(h-#p.ClinicLines*p.ClinicLineHeight)*.5
        for _,line in ipairs(p.ClinicLines) do
            clinicText(line,role,S(inset),y,color)
            y=y+p.ClinicLineHeight
        end
    end
    return row
end

local function buildFeatures(parent,def)
    if def.Description then clinicLabel(parent,def.Description,"caption",clinicColors.secondary) end
    for key,value in SortedPairs(def.Parameters or {}) do
        if istable(value) then
            for kind,n in SortedPairs(value) do
                local label="Protection "..(damageNames[kind] or tostring(kind)).." : "..n.." %"
                detailRow(parent,label,"shield",clinicColors.text,"caption")
            end
        else
            local label=(featureNames[key] or key)..(isnumber(value) and " : "..value or "")
            detailRow(parent,label,featureIcons[key] or "chip",clinicColors.text,"caption")
        end
    end
end
local glyphs = U.Themes.glyphs
local function drawAtlas(material,id,fallback,x,y,side,tint)
    local accent = material == ocularIcons and glyphs.optics
        or id == 7 and glyphs.install or id == 8 and glyphs.resell or glyphs.detail
    local u,v=((id-1)%4)*.25,math.floor((id-1)/4)*.5
    if id>=1 and id<=8 and U.PaintGlyph(material,x,y,side,side,tint,accent,u,v,u+.25,v+.5) then return end
    U.DrawIcon(fallback,x,y,side,accent)
end

local function styleTradeAction(button,label,sale)
    local lastWidth,lastHeight,lines,lineH,size,widest
    button.Paint=function(p,w,h)
        local enabled=p:IsEnabled()
        local hover=enabled and p:IsHovered()
        local emphasis=enabled and not sale and (hover and 1 or .82) or hover and .28 or 0
        p.ClinicEmphasis=U.Approach(p.ClinicEmphasis or emphasis,emphasis,24)
        G.Row(0,0,w,h,p.ClinicEmphasis, false, clinicColors)
        local color=p.ClinicEmphasis>.5 and clinicColors.ink or enabled and clinicColors.text or clinicColors.secondary
        local side,gap=math.min(S(32),h*.45),S(13)
        if lastWidth~=w or lastHeight~=h then
            lastWidth,lastHeight=w,h
            local available=math.max(1,w-S(20)-side-gap)
            size=fit(label,22,14,650,available)
            lines,lineH=U.Wrap(label,size,available)
            surface.SetFont(U.Font(size,650))
            widest=0
            for _,line in ipairs(lines) do widest=math.max(widest,surface.GetTextSize(line)) end
        end
        local iconX=(w-widest-side-gap)*.5
        drawAtlas(actionIcons,sale and 8 or 7,sale and "cash" or "download",iconX,(h-side)*.5,side,
            not enabled and clinicColors.secondary or hover and glyphs.selected or glyphs.actionIcon)
        local y=h*.5-(#lines-1)*lineH*.5
        for _,line in ipairs(lines) do
            catalogueText(line,size,650,(w+side+gap)*.5,y,color,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            y=y+lineH
        end
        return true
    end
end

local function eyeThumbnail(path)
    if not isstring(path) then return end
    local stored=eyeThumbnails[path]
    if stored~=nil then return stored end
    local source=Material(path)
    if source:IsError() then return end
    local texture=source:GetTexture("$iris") or source:GetTexture("$basetexture")
    if not texture or texture:IsError() or texture:IsErrorTexture() then return end
    stored=U.CreateLayerMaterial("pp_clinic_iris_"..util.CRC(path),texture)
    eyeThumbnails[path]=stored
    return stored
end

local function addEyeVariants(f,materials)
    clinicLabel(f.Details,"Teinte des yeux","medium",clinicColors.text)
    local row=U.Canvas(f.Details)
    row:Dock(TOP)
    row:DockMargin(0,0,0,S(14))
    row:SetTall(S(68))
    local count=#materials
    local buttons={}
    for variant,materialPath in ipairs(materials) do
        local label=eyeNames[variant] or "Teinte "..variant
        local material=eyeThumbnail(materialPath)
        local retry=0
        local button=U.Button(row,label,function()
            f.EyeVariant=variant
            A.PreviewImplant(f)
        end)
        button:SetTooltip(label)
        button.Paint=function(p,w,h)
            if not material and RealTime()>=retry then
                retry=RealTime()+1
                material=eyeThumbnail(materialPath)
            end
            local selected=f.EyeVariant==variant
            local target = selected and .92 or p:IsHovered() and .46 or 0
            p.EyeFocus = U.ReducedMotion() and target or U.Approach(p.EyeFocus or target, target, 22)
            G.Row(0,0,w,h,p.EyeFocus, false, clinicColors)
            local side=math.max(1,math.min(w-S(10),S(34)))
            if material then
                surface.SetMaterial(material)
                surface.SetDrawColor(255,255,255,255)
                surface.DrawTexturedRect((w-side)*.5,S(6),side,side)
            else
                U.DrawIcon("eye",(w-side)*.5,S(6),side,clinicColors.secondary)
            end
            clinicText(label,"micro",w*.5,h-S(14),selected and clinicColors.amber or clinicColors.text,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            return true
        end
        buttons[variant]=button
    end
    row.PerformLayout=function(_,w,h)
        local gap=S(5)
        local width=math.max(1,math.floor((w-gap*(count-1))/math.max(1,count)))
        for i,button in ipairs(buttons) do
            button:SetPos((i-1)*(width+gap),0)
            button:SetSize(width,h)
        end
    end
end

local function mutationButton(f,button,enabled)
    enabled=enabled==true
    f.ClinicActions[button]=enabled
    button:SetEnabled(A.Client.ready and enabled)
end

local function detailButton(parent,label,icon,callback)
    local button=U.NavButton(parent,label,icon,callback)
    button:SetTall(S(44))
    local measured,lines,lineH
    function button:SetClinicLabel(value)
        if label==value then return end
        label,measured=value,nil
        self:SetText(value)
        self:InvalidateLayout()
    end
    button.PerformLayout=function(p,w)
        if measured==w then return end
        measured=w
        lines,lineH=U.Wrap(label,17,math.max(1,w-S(51)))
        p:SetTall(math.max(S(44),#lines*lineH+S(12)))
    end
    button.Paint=function(p,w,h)
        if measured~=w then p:PerformLayout(w) end
        local enabled=p:IsEnabled()
        G.Row(0,0,w,h,enabled and p:IsHovered() and .19 or 0, false, clinicColors)
        local color=enabled and clinicColors.text or clinicColors.secondary
        U.DrawIcon(icon,S(10),h*.5-S(10),S(20),color)
        local y=(h-#lines*lineH)*.5
        for _,line in ipairs(lines) do
            clinicText(line,"caption",S(38),y,color)
            y=y+lineH
        end
        return true
    end
    return button
end

local function sendWhenReady(f,action,slot,id,options)
    if not IsValid(f) or A.Menu~=f or U.IsWindowClosing(f) or not A.Client.ready
        or A.CharacterID(LocalPlayer())~=f.OpenCharacter then return end
    if slot>0 and (slot~=f.SelectedSlot or id~=f.SelectedID) then return end
    if (action=="buy" or action=="sell" or action=="paint") and not A.ValidLocalClinic(f.Clinic) then return end
    if action=="buy" and installed(slot,id) or (action=="sell" or action=="paint") and not installed(slot,id) then return end
    A.UI.send(action,slot,id,options)
end

local function addColorControl(f,slot,initial)
    local button=U.Button(f.Details,"Couleur de l’implant")
    button:Dock(TOP)
    button:SetTall(S(46))
    button:DockMargin(0,0,0,S(7))
    local drawer=U.Canvas(f.Details)
    drawer:Dock(TOP)
    drawer:DockMargin(0,0,0,S(8))
    drawer:SetVisible(false)
    local picker
    local function setOpen(open)
        f.ColorEditorOpen=open
        if open and not IsValid(picker) then
            picker=U.ColorPicker(drawer,f.PreviewColor or initial)
            picker.ValueChanged=function(_,color)
                f.PreviewColor=color
                local ent=f.Preview.Implants and f.Preview.Implants[slot]
                if IsValid(ent) then ent:SetColor(color) end
            end
            drawer:SetTall(picker:GetTall())
        end
        drawer:SetVisible(open)
        drawer:InvalidateParent()
    end
    button.DoClick=function()
        U.Sound("select")
        setOpen(not f.ColorEditorOpen)
    end
    button.Paint=function(p,w,h)
        G.Row(0,0,w,h,p:IsHovered() and .25 or f.ColorEditorOpen and .12 or 0, false, clinicColors)
        local color=f.PreviewColor or initial
        local side=S(22)
        local x,y=w-S(54),(h-side)*.5
        surface.SetDrawColor(color)
        surface.DrawRect(x,y,side,side)
        surface.SetDrawColor(clinicColors.secondary)
        surface.DrawOutlinedRect(x,y,side,side)
        clinicText("Couleur de l’implant","body",S(12),h*.5,clinicColors.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        clinicText(f.ColorEditorOpen and "−" or "+","medium",w-S(17),h*.5,clinicColors.amber,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        return true
    end
    if f.ColorEditorOpen then setOpen(true) end
end

local function displayState(f)
    local slot,id=f.SelectedSlot,f.SelectedID
    local def=id and A.GetDefinition(slot,id)
    local ply=LocalPlayer()
    local compatible=def and A.ImplantAllowed(ply,slot,id) or false
    local limb=A.Client.data.slots[tostring(slot)]
    local owns=def and installed(slot,id) and true or false
    if limb and limb.id~=id then limb=nil end
    local color=limb and limb.color
    return {slot=slot,id=id,definition=def,compatible=compatible,owned=owns,
        allowed=compatible and (slot~=6 or id~=5 or A.PathfinderAccess(ply)),
        near=A.ValidLocalClinic(f.Clinic),hide=limb and limb.hide,skin=limb and limb.skin,
        r=color and color.r,g=color and color.g,b=color and color.b}
end

local function sameDetails(first,second)
    if not first then return false end
    for key,value in pairs(first) do if key~="hide" and second[key]~=value then return false end end
    for key,value in pairs(second) do if key~="hide" and first[key]~=value then return false end end
    return true
end

local function coverLabel(slot,hide)
    local covers={"Prothèse entière",slot<3 and "Avant-bras et main" or "Mollet et pied",
        slot<3 and "Main seule" or "Pied seul","Prothèse masquée"}
    return "Visibilité · "..covers[(hide or 0)+1]
end

local function confirmInstallation(f, slot, id, def, options)
	local data, character = A.Client.data, f.OpenCharacter
	local choices, required = A.ReplacementChoices(data, LocalPlayer(), slot)
	local function confirm(oldID)
		if not IsValid(f) or A.Menu ~= f or character ~= A.CharacterID(LocalPlayer()) then return end
		local cost = def.Money or 0
		local title, text = "Installer l’implant", def.Name .. " · " .. formatPR(cost)
		if oldID then
			local old = A.GetDefinition(slot, oldID)
			if not old then return end
			options.replace = oldID
			options.saleAmount = A.SaleValue(old, data, slot, oldID)
			cost = cost - options.saleAmount
			title = "Remplacer l’implant"
			text = "En installant « " .. def.Name .. " », vous revendrez « " .. old.Name
				.. " » pour " .. formatPR(options.saleAmount) .. ".\n"
				.. (cost >= 0 and "Reste à payer " or "Vous recevrez ") .. formatPR(math.abs(cost)) .. "."
		end
		A.UI.modal(title, text, function()
			if not IsValid(f) or A.Menu ~= f then return end
			U.ChoosePayment(cost, function(bonusOnly)
				options.bonusOnly = bonusOnly
				sendWhenReady(f, "buy", slot, id, options)
			end)
		end)
	end
	if #choices == 0 then return confirm() end
	if required and #choices == 1 then return confirm(choices[1]) end

	local menu = U.Menu(f)
	if not required then menu:AddOption("Ajouter sans revendre", function() confirm() end) end
	for _, oldID in ipairs(choices) do
		local old = A.GetDefinition(slot, oldID)
		menu:AddOption("Remplacer " .. old.Name, function() confirm(oldID) end)
	end
	menu:Open()
end

local function buildDetails(f,projection)
    f.Details:Clear()
    f.ClinicActions={}
    f.ClinicVisibility=nil
    local actions=f.View.actions
    actions:Clear()
    local slot,id,def=projection.slot,projection.id,projection.definition
    actions:SetVisible(def~=nil)
    actions:InvalidateParent()
    if not def then clinicLabel(f.Details,"Choisissez un implant pour l’essayer sur le mannequin.","caption",clinicColors.secondary) return end
    local owned,compatible,allowed=projection.owned,projection.compatible,projection.allowed
    local category=clinicLabel(f.Details,slotNames[slot],"caption",clinicColors.amber)
    category:SetFont(U.Font(17,650))
    local title=clinicLabel(f.Details,def.Name,"title",clinicColors.text)
    local titleLayout,titleWidth=title.PerformLayout
    title.PerformLayout=function(p,w,h)
        if titleWidth~=w then
            titleWidth=w
            p:SetFont(U.Font(fit(def.Name,44,20,730,w),730))
        end
        if titleLayout then titleLayout(p,w,h) end
    end
    priceRow(f.Details,formatPR(def.Money or 0))
    local status=not compatible and "Incompatible K9 · En réserve" or owned and "Installé"
        or not allowed and "Spécialisation requise"
    if status then clinicLabel(f.Details,status,"caption",compatible and clinicColors.secondary or clinicColors.danger) end
    buildFeatures(f.Details,def)
    local refund = owned and A.SaleValue(def, A.Client.data, slot, id) or 0
    local actionLabel=owned and ("Revendre · "..formatPR(refund)) or "Installer"
    local purchase=U.Button(actions,actionLabel,function()
        if not A.Client.ready then return end
        local options={variant=f.EyeVariant or 1,color=f.PreviewColor or color_white}
        if not owned then return confirmInstallation(f, slot, id, def, options) end
        local full
        options.saleAmount, full = A.SaleValue(def, A.Client.data, slot, id)
        local text = def.Name .. " sera retiré. Vous recevrez " .. formatPR(options.saleAmount)
            .. (full and ", soit 100 % du prix payé." or ", soit 50 % du prix.")
        A.UI.modal("Revendre l’implant", text, function() sendWhenReady(f, "sell", slot, id, options) end)
    end)
    purchase:Dock(FILL)
    styleTradeAction(purchase,actionLabel,owned)
    if owned then
        local nextCheck = RealTime() + 1
        purchase.Think = function(button)
            if RealTime() < nextCheck then return end
            nextCheck = RealTime() + 1
            local amount = A.SaleValue(def, A.Client.data, slot, id)
            if amount == refund then return end
            refund = amount
            styleTradeAction(button, "Revendre · " .. formatPR(refund), true)
        end
    end
    mutationButton(f,purchase,projection.near and (owned or allowed and not def.NotForSale)
        and not (slot==6 and id==5 and owned))
    if not projection.near then clinicLabel(f.Details,"Rendez-vous auprès d’un praticien pour acheter, revendre ou peindre un implant.","caption",clinicColors.secondary) end
    if compatible and owned and slot==5 and def.Parameters and def.Parameters.Cloak then
        local cloak=detailButton(f.Details,"Activer / désactiver le camouflage","eye",function() sendWhenReady(f,"cloak",0,0) end)
        mutationButton(f,cloak,true)
    end
    if istable(def.EyeMaterial) then addEyeVariants(f,def.EyeMaterial) end
    if compatible and slot<5 then
        local limb=A.Client.data.slots[tostring(slot)]
        local col=f.PreviewColor or (limb and limb.id==id and Color(limb.color.r,limb.color.g,limb.color.b)) or color_white
        addColorControl(f,slot,col)
        if limb and id==limb.id then
            local paint=detailButton(f.Details,"Appliquer la couleur · "..formatPR(A.Config.PaintPrice),"check",function()
                if not A.Client.ready then return end
                local color=f.PreviewColor or col
                A.UI.modal("Couleur de l’implant","Enregistrer cette couleur pour "..formatPR(A.Config.PaintPrice).." ?",
                    function() sendWhenReady(f,"paint",slot,id,{color=color,skin=limb.skin}) end)
            end)
            mutationButton(f,paint,A.ValidLocalClinic(f.Clinic))
            local visibility=detailButton(f.Details,coverLabel(slot,limb.hide),"eye",function()
                local current=f.ClinicDetail
                if current.slot~=slot or current.id~=id then return end
                sendWhenReady(f,"hide",slot,id,{hide=((current.hide or 0)+1)%4})
            end)
            f.ClinicVisibility=visibility
            mutationButton(f,visibility,true)
        end
    end
end
local function refreshSummary(f,ply)
    local money=Aden_DC and Aden_DC:GetMoney(ply) or 0
    local count=A.Count(A.Client.data,ply)
    local active=A.Count(A.Effective(A.Client.data,ply),ply)
    local cyber=A.HasCyberPsychosis(ply)
    local risk=PP.CyberPsychosis and PP.CyberPsychosis.Chance(active)*100 or math.Clamp((active-2)*10,0,100)
    f.ClinicBalance=formatPR(money)
    f.ClinicRecap=active..(cyber and " implants actifs · Risque de psychose : "..math.Round(risk).."% par tentative"
        or "/"..A.GetImplantLimit(ply).." implants actifs")..(count>active and " · Excédent en réserve" or "")
end

local function rotatedThumbBounds(ent)
    local bounds=thumbMeshBounds[ent:GetModel():lower()]
    local low,high
    if bounds then
        low,high=bounds[1],bounds[2]
    else
        low,high=ent:GetModelBounds()
    end
    local mins=Vector(low.x,low.y,low.z)
    mins:Rotate(thumbAngles)
    local maxs=Vector(mins.x,mins.y,mins.z)
    for x=0,1 do for y=0,1 do for z=0,1 do
        local point=Vector(x==0 and low.x or high.x,y==0 and low.y or high.y,z==0 and low.z or high.z)
        point:Rotate(thumbAngles)
        mins.x,mins.y,mins.z=math.min(mins.x,point.x),math.min(mins.y,point.y),math.min(mins.z,point.z)
        maxs.x,maxs.y,maxs.z=math.max(maxs.x,point.x),math.max(maxs.y,point.y),math.max(maxs.z,point.z)
    end end end
    return mins,maxs
end

local function loadThumbnailEntity(panel,path)
    if not isstring(path) or path=="" or not (file.Exists(path,"GAME") or util.IsValidModel(path)) then return end
    panel:SetModel(path)
    local ent=panel:GetEntity()
    if not IsValid(ent) then return end
    local expected=string.lower(path)
    if string.lower(ent:GetModel() or "")~=expected then
        ent:SetModel(path)
        local loaded=string.lower(ent:GetModel() or "")
        if loaded=="" or loaded=="models/error.mdl" then return end
        ent:SetModelName(path)
    end
    if string.lower(ent:GetModel() or "")==expected then return ent end
end

local function propThumbnail(parent,def)
    if not isstring(def.Prop) and not isstring(def.Model) then return end
    local panel=U.Create("DModelPanel",parent)
    panel:SetMouseInputEnabled(false)
    panel:SetKeyboardInputEnabled(false)
    panel:SetFOV(thumbFOV)
    panel:SetAmbientLight(thumbAmbient)
    panel:SetDirectionalLight(BOX_TOP,thumbKey)
    panel:SetDirectionalLight(BOX_FRONT,thumbKey)
    local ent=loadThumbnailEntity(panel,def.Prop) or loadThumbnailEntity(panel,def.Model)
    if not ent then panel:Remove() return end
    ent:SetAngles(thumbAngles)
    panel.LayoutEntity=function() end
    local low,high=rotatedThumbBounds(ent)
    panel.OnSizeChanged=function(p,w,h)
        if w<2 or h<2 then return end
        local center,distance=U.ModelFit(low,high,0,w,h,thumbFit)
        p:SetLookAt(center)
        p:SetCamPos(center+Vector(distance,0,0))
    end
    panel:OnSizeChanged(panel:GetWide(),panel:GetTall())
    return panel
end

local function chooseImplant(f,slot,id)
    f.SelectedID,f.PreviewColor,f.PreviewCover=id,nil,nil
    f.ColorEditorOpen=false
    f.EyeVariant=slot==6 and id and installed(slot,id) and A.Client.data.eyeVariant or 1
end

local function addImplantCard(f,slot,id,def)
    local card=U.Button(f.View.list,def.Name,function()
        if not A.Client.ready or f.SelectedSlot~=slot or f.SelectedID==id then return end
        f.ClinicPreferred[slot]=id
        chooseImplant(f,slot,id)
        f.View.details:GetVBar():SetScroll(0)
        A.RebuildMenu()
    end)
    card:Dock(TOP)
    card:DockMargin(0,0,S(5),S(10))
    card:SetTall(math.max(S(78),math.floor(f:GetTall()*.115)))
    card:SetZPos(id)
    local model=propThumbnail(card,def)
    local retry=0
    local icon=def.Icon
    local material=slot~=6 and type(icon)=="IMaterial" and not icon:IsError() and icon
    card.PerformLayout=function(_,w,h)
        if IsValid(model) then model:SetPos(S(6),0) model:SetSize(math.max(1,w-S(12)),math.floor(h*.72)) end
    end
    card.Paint=function(p,w,h)
        local selected=f.SelectedID==id
        p.ClinicEmphasis=U.Approach(p.ClinicEmphasis or 0,selected and .82 or p:IsHovered() and .28 or 0,24)
        G.Row(0,0,w,h,p.ClinicEmphasis, false, clinicColors)
        if not IsValid(model) and (def.Prop or def.Model) and RealTime()>=retry then
            retry=RealTime()+1
            model=propThumbnail(p,def)
            if IsValid(model) then p:PerformLayout(w,h) end
        end
        if IsValid(model) then return true end
        local side=math.max(1,math.min(w-S(10),h*.72))
        local y=(h*.72-side)*.5
        local tint=p.ClinicEmphasis>.5 and glyphs.selected or glyphs.category
        if slot==6 then
            drawAtlas(ocularIcons,id,ocularFallback[id] or "eye",(w-side)*.5,y,side,tint)
        elseif material then
            if not U.PaintGlyph(material,(w-side)*.5,y,side,side,tint,glyphs.detail) then
                surface.SetMaterial(material)
                surface.SetDrawColor(tint)
                surface.DrawTexturedRect((w-side)*.5,y,side,side)
            end
        else U.DrawIcon(isstring(icon) and icon or slotIcons[slot],(w-side)*.5,y,side,tint) end
        return true
    end
    local lastWidth,lastStatus,size,name
    card.PaintOver=function(p,w,h)
        local status=p.ClinicStatus or ""
        local inset=S(13)
        if lastWidth~=w or lastStatus~=status then
            lastWidth,lastStatus=w,status
            surface.SetFont(U.Font(15,570))
            local available=math.max(1,w-surface.GetTextSize(status)-inset*3)
            size=fit(def.Name,19,13,650,available)
            local theme=U.HUDTheme
            if theme and theme.FitText then
                name=theme.FitText(def.Name,U.Font(size,650),available)
            else
                local parts=U.Wrap(def.Name,size,math.max(1,available-S(9)))
                name=#parts>1 and parts[1].."…" or def.Name
            end
        end
        local bright=(p.ClinicEmphasis or 0)>.5
        catalogueText(name,size,650,inset,h-S(8),bright and clinicColors.ink or clinicColors.text,TEXT_ALIGN_LEFT,TEXT_ALIGN_BOTTOM)
        catalogueText(status,15,570,w-inset,h-S(8),bright and clinicColors.ink or p.ClinicOwned and clinicColors.secondary or gold,
            TEXT_ALIGN_RIGHT,TEXT_ALIGN_BOTTOM)
    end
    return card
end

local function clinicScroll(parent)
    local scroll=U.Scroll(parent)
    scroll:Dock(FILL)
    scroll:SetZPos(10)
    scroll:GetVBar():SetWide(S(10))
    scroll:GetCanvas():DockPadding(0,0,S(7),0)
    return scroll
end

local function place(panel,x,y,w,h)
    panel:SetPos(x,y)
    panel:SetSize(math.max(1,w),math.max(1,h))
end

local function addCategory(f,container,slot,label,selectSlot)
    local button=U.Button(container,label,selectSlot)
    button:Dock(TOP)
    button:DockMargin(0,0,S(5),S(10))
    button.ClinicCategory=true
    button:SetTall(math.max(S(42),math.floor(f:GetTall()*.065)))
    local lastWidth,size
    button.Paint=function(p,w,h)
        local selected=f.SelectedSlot==slot
        p.ClinicEmphasis=U.Approach(p.ClinicEmphasis or 0,selected and 1 or p:IsHovered() and .28 or 0,24)
        G.Row(0,0,w,h,p.ClinicEmphasis, false, clinicColors)
        local bright=p.ClinicEmphasis>.5
        local color=bright and clinicColors.ink or clinicColors.text
        local side=math.min(S(32),h*.45)
        local x=S(29)+side
        drawAtlas(actionIcons,slot,slotIcons[slot],S(15),(h-side)*.5,side,bright and glyphs.selected or glyphs.category)
        if lastWidth~=w then
            lastWidth=w
            size=fit(label,22,14,590,w-x-S(22))
        end
        catalogueText(label,size,590,x,h*.5,color,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        if selected then catalogueText("›",28,550,w-S(12),h*.5,color,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER) end
        return true
    end
    return button
end

local function releasePortraitFade(panel)
    if not panel.ClinicFade then return end
    panel.ClinicFade.mesh:Destroy()
    panel.ClinicFade=nil
end

local function drawPortraitFade(panel,w,h)
    local texture=render.GetScreenEffectTexture(1)
    portraitFadeMaterial=portraitFadeMaterial or U.CreateLayerMaterial("pp_clinic_portrait_fade",texture)
    local x,y=panel:LocalToScreen(0,0)
    local slot=panel.ClinicFocus
    local depth=math.min(S((slot==3 or slot==4) and 125 or 215),h)
    y=y+h-depth
    local sw,sh=texture:Width(),texture:Height()
    local key=table.concat({x,y,w,depth,sw,sh},":")
    if panel.ClinicFadeKey~=key then
        releasePortraitFade(panel)
        panel.ClinicFadeKey=key
        panel.ClinicFade=U.CreateGridLayer(portraitFadeMaterial,fadeColumns,fadeRows,function(u,t)
            local px,py=x+u*w,y+t*depth
            return {pos=Vector(px,py,0),u=px/sw,v=py/sh,color=Color(255,255,255,t*t*(3-2*t)*255)}
        end)
    end
    cam.Start2D()
    render.SetMaterial(panel.ClinicFade.material)
    panel.ClinicFade.mesh:Draw()
    cam.End2D()
end

local function anchorPortrait(panel,region)
    local ent=panel:GetEntity()
    local origin,angles=ent:GetPos(),ent:GetAngles()
    local sum,points=Vector(0,0,0),{}
    ent:SetupBones()
    for _,name in ipairs(region.bones) do
        local index=ent:LookupBone("ValveBiped.Bip01_"..name)
        local matrix=index and ent:GetBoneMatrix(index)
        local position=matrix and matrix:GetTranslation()
        if not position and index then position=ent:GetBonePosition(index) end
        if position and position:DistToSqr(origin)>.1 then
            local point=WorldToLocal(position,angle_zero,origin,angles)
            points[#points+1]=point
            sum=sum+point
        end
    end
    panel.ClinicPose[region]=points
    return #points>0 and sum*(1/#points) or false
end

local function portraitAnchor(panel,region)
    if panel.ClinicAnchors[region]==nil then panel.ClinicAnchors[region]=anchorPortrait(panel,region) end
    return panel.ClinicAnchors[region]
end

local function portraitLateral(panel,sides,height,center)
    local yaw=math.rad(panel.ViewYaw)
    local cosine,sine=math.cos(yaw),math.sin(yaw)
    local low,high,near=math.huge,-math.huge,-math.huge
    for _,region in ipairs(sides) do
        if not portraitAnchor(panel,region) then return end
        for _,point in ipairs(panel.ClinicPose[region]) do
            local lateral=point.x*sine+point.y*cosine
            low,high=math.min(low,lateral),math.max(high,lateral)
            near=math.max(near,point.x*cosine-point.y*sine)
        end
    end
    local space=height*.065
    local origin=center.x*cosine-center.y*sine
    local depth=math.max(0,near-origin)+space
    local distance=firstZoom*(depth+((high-low)*.5+space)/portraitSideTangent)
    return (low+high)*.5,distance
end

local function bindPortrait(panel,canine)
    function panel:FocusSlot(slot)
        local focus=canine and 0 or slot
        if self.ClinicFocus==focus then return end
        self.ClinicFocus=focus
        self.ClinicAnchorRetries=3
        if self.PP_BaseCenter then
            self.ClinicMotion={from=SysTime(),target=self:GetLookAt(),eye=self:GetCamPos()}
        end
        self:FrameModel(true)
    end
    function panel:FrameModel(reset)
        local bounds=self.ClinicBounds
        if not bounds or self:GetWide()<2 or self:GetTall()<2 then return end
        local mins,maxs=bounds[1],bounds[2]
        local height=math.max(maxs.z-mins.z,8)
        local region,sides=portraitRegions[self.ClinicFocus],portraitSides[self.ClinicFocus]
        local bodyCenter=(mins+maxs)*.5
        local lateral,lateralDistance
        if region then
            local anchor=portraitAnchor(self,region)
            local center=Vector(bodyCenter.x,bodyCenter.y,anchor and anchor.z or mins.z+height*region.focus)
            if anchor and not sides then center=anchor end
            local radius=height*region.radius
            local extent=Vector(radius,radius,height*region.height)
            if sides then lateral,lateralDistance=portraitLateral(self,sides,height,center) end
            if sides and not lateral then
                mins,maxs=Vector(mins.x,mins.y,center.z-extent.z),Vector(maxs.x,maxs.y,center.z+extent.z)
            else
                mins,maxs=center-extent,center+extent
            end
        end
        local width,tall=self:GetWide(),self:GetTall()
        self.PP_BaseCenter,self.PP_BaseDistance,self.PP_BaseSize=U.ModelFit(mins,maxs,self.ViewYaw,width,tall,portraitFit)
        self.PP_BaseDistance=math.max(12,self.PP_BaseDistance)
        if lateral then
            self.PP_BaseCenter.y=lateral
            self.PP_BaseDistance=math.max(self.PP_BaseDistance,lateralDistance)
        end
        self.PP_FitViewport=width..":"..tall..":"..self.ViewYaw
        self:SetFOV(portraitFit.fov)
        if reset then self.PP_Zoom,self.PP_PanY,self.PP_PanZ=1,0,0 end
        self:UpdateCamera()
    end
    function panel:UpdateCamera()
        if not self.PP_BaseCenter then return end
        local center=self.PP_BaseCenter+Vector(0,self.PP_PanY or 0,self.PP_PanZ or 0)
        local distance=self.PP_BaseDistance/math.Clamp(self.PP_Zoom or 1,.55,2.5)
        local eye=center+Vector(distance,0,self.ClinicLift)
        local motion=self.ClinicMotion
        if motion then
            local fraction=math.Clamp((SysTime()-motion.from)/.22,0,1)
            if fraction<1 then
                local eased=1-(1-fraction)^3
                center=LerpVector(eased,motion.target,center)
                eye=LerpVector(eased,motion.eye,eye)
            else
                self.ClinicMotion=nil
            end
        end
        self:SetLookAt(center)
        self:SetCamPos(eye)
    end
    panel.OnSizeChanged=function(p) p:FrameModel(false) end
    local layoutEntity=panel.LayoutEntity
    panel.LayoutEntity=function(p,ent)
        layoutEntity(p,ent)
        local region=portraitRegions[p.ClinicFocus]
        if not region or (p.ClinicAnchorRetries or 0)<=0 then return end
        p.ClinicAnchorRetries=p.ClinicAnchorRetries-1
        local changed=false
        if p.ClinicAnchors[region]==false then
            p.ClinicAnchors[region]=anchorPortrait(p,region)
            changed=p.ClinicAnchors[region]~=false
        end
        for _,side in ipairs(portraitSides[p.ClinicFocus] or {}) do
            if side~=region and p.ClinicAnchors[side]==false then
                p.ClinicAnchors[side]=anchorPortrait(p,side)
                changed=changed or p.ClinicAnchors[side]~=false
            end
        end
        if not changed then return end
        p.ClinicMotion={from=SysTime(),target=p:GetLookAt(),eye=p:GetCamPos()}
        p:FrameModel(false)
    end
    local paint=panel.Paint
    panel.Paint=function(p,w,h)
        if w<2 or h<2 or not IsValid(p:GetEntity()) then return end
        if p.ClinicMotion then p:UpdateCamera() end
        render.UpdateScreenEffectTexture(1)
        paint(p,w,h)
        drawPortraitFade(p,w,h)
    end
end

local function buildClinicView()
    local frame=G.Frame("Boutique d’implants",1120,830,{fullscreen=true})
    frame:DockPadding(0,0,0,0)
    G.WatchWorldMenu(frame)
    local categories=clinicScroll(frame)
    categories:Dock(NODOCK)
    categories:SetZPos(1)
    local column=U.Canvas(frame)
    local search=U.Entry(column)
    search:SetFont(clinicFont("body"))
    search:Dock(TOP)
    search:DockMargin(0,0,S(3),S(11))
    search.PaintOver=function(p,_,h)
        if p:GetValue()=="" and not p:HasFocus() then
            clinicText("Rechercher un implant…","caption",S(12),h*.5,clinicColors.secondary,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        end
    end
    local list=clinicScroll(column)
    local right=U.Canvas(frame)
    right:DockPadding(S(16),S(18),S(16),S(12))
    right.Paint=function(_,w,h)
        G.Row(0,0,w,h,0, false, clinicColors)
    end
    local actions=U.Canvas(frame)
    actions:SetVisible(false)
    local details=U.Scroll(right)
    details:Dock(FILL)
    local preview,holder=U.ModelPreview(frame,{
        yaw=0,
        preDraw=function(ent) if frame.Preview.Visual then frame.Preview.Visual:PreDrawModel(ent) end end,
        postDraw=function(ent) if frame.Preview.Visual then frame.Preview.Visual:PostDrawModel(ent) end end,
        cleanup=function(p)
            releasePortraitFade(p)
            if p.Visual then p.Visual:ClearImplants() end
        end,
    })
    preview.PPHelp:Remove()
    preview.PPHelp=nil
    holder:SetZPos(0)
    frame.Preview=preview
    local back=U.Button(frame,"Retour",function() frame:Close() end)
    back:SetTooltip("Retour · Échap")
    G.MenuBack(back)
    back:SetZPos(4)
    frame.PPCloseButton:SetVisible(false)
    frame.PerformLayout=function(p,w,h)
        local header,bottom,backX,backY,backW,backH=G.MenuLayout(w,h)
        local span=math.min(w,h*2)
        local x=math.floor((w-span)*.5+span*.033)
        local edge=math.floor(w-(w-span)*.5-span*.025)
        local top=header+S(157)
        local compact=w<S(1000)
        local narrow=w/h<1.53
        local gap=math.floor(span*(compact and .014 or .019))
        local rail=math.floor(span*(narrow and .158 or compact and .165 or .176))
        local catalogue=math.floor(span*(narrow and .175 or compact and .165 or .197))
        local detailWidth=math.floor(span*(narrow and .292 or .257))
        local listX=x+rail+gap
        local centerX=listX+catalogue+gap
        local rightX=edge-detailWidth
        local actionHeight=math.max(S(48),math.floor(h*.065))
        local actionY=math.min(math.floor(h*.78),bottom-actionHeight-S(12))
        local rightTop=math.max(header+S(20),math.floor(h*.126))
        local height=actionY-top-S(14)
        p.ClinicLayout={x=x,header=header,bottom=bottom,top=top,listX=listX,leftWidth=rail+gap+catalogue}
        place(categories,x,top,rail,height)
        place(column,listX,top,catalogue,height)
        place(holder,centerX,header,rightX-centerX-gap,bottom-header)
        place(right,rightX,rightTop,detailWidth,actionY-rightTop-S(14))
        place(actions,rightX,actionY,detailWidth,actionHeight)
        place(back,backX,backY,backW,backH)
        local categoryHeight=math.max(S(42),math.floor(h*.065))
        for _,button in ipairs(categories:GetCanvas():GetChildren()) do
            if button.ClinicCategory then button:SetTall(categoryHeight) end
        end
        if p.View then
            local rowHeight=math.max(S(78),math.floor(h*.115))
            for _,card in pairs(p.View.cards) do
                if IsValid(card) then card:SetTall(rowHeight) end
            end
        end
    end
    frame.Paint=function(p,w,h)
        local layout=p.ClinicLayout
        if not layout then return end
        G.Backdrop(w,h,.65, clinicColors)
        G.MenuHeader(w,layout.header,"BOUTIQUE D’IMPLANTS",layout.x,p.ClinicBalance, clinicColors)
        G.MenuFooter(w,h,layout.bottom, clinicColors)
        clinicText("Boutique d’implants","display",layout.x,layout.header+S(21),clinicColors.text)
        local recap=A.Client.ready and p.ClinicRecap or "Synchronisation des implants…"
        if p.ClinicRecapText~=recap or p.ClinicRecapWidth~=layout.leftWidth then
            p.ClinicRecapText,p.ClinicRecapWidth=recap,layout.leftWidth
            p.ClinicRecapLines,p.ClinicRecapLineHeight=clinicWrap(recap,"caption",layout.leftWidth)
        end
        for index,line in ipairs(p.ClinicRecapLines) do
            clinicText(line,"caption",layout.x,layout.header+S(78)+(index-1)*p.ClinicRecapLineHeight,clinicColors.secondary)
        end
        clinicText("Emplacements","medium",layout.x,layout.top-S(36),clinicColors.amber)
        clinicText("Implants","medium",layout.listX,layout.top-S(36),clinicColors.amber)
    end
    frame:InvalidateLayout(true)
    G.StylePanel(frame)
    return {frame=frame,categories=categories,search=search,list=list:GetCanvas(),listScroll=list,
        details=details,detailCard=right,actions=actions,preview=preview,previewHolder=holder,back=back,cards={}}
end

local function refreshCatalogue(f)
    local view=f.View
    local slot=f.SelectedSlot
    if view.CatalogueSlot~=slot then
        view.list:Clear()
        view.CatalogueSlot=slot
        view.cards={}
        view.empty=U.Empty(view.list,"")
        view.empty:SetZPos(100)
    end
    local lower=PP_UTF8Lower or string.lower
    local query=lower(string.Trim(view.search:GetValue()))
    local shown={}
    local first,equipped
    for id,def in ipairs(A.Items[slot] or {}) do
        if not A.Client.ready then break end
        local owned=installed(slot,id)
        local compatible=A.ImplantAllowed(LocalPlayer(),slot,id)
        local matches=query=="" or string.find(lower(def.Name),query,1,true)
        if matches and (compatible and not def.NotForSale or owned) then
            local card=view.cards[id]
            if not IsValid(card) then card=addImplantCard(f,slot,id,def) view.cards[id]=card end
            card.ClinicOwned=owned
            card.ClinicStatus=not compatible and "En réserve" or owned and "Installé" or formatPR(def.Money or 0)
            shown[id]=true
            first=first or id
            if owned and not equipped then equipped=id end
        end
    end
    for id,card in pairs(view.cards) do card:SetVisible(shown[id]==true) end
    view.empty:SetVisible(first==nil)
    if not first then
        view.empty:SetText(A.Client.ready and "Aucun implant correspondant." or "Synchronisation du dossier personnage…")
    end
    local preferred=f.ClinicPreferred[slot]
    local selection=preferred and shown[preferred] and preferred or shown[f.SelectedID] and f.SelectedID or equipped or first
    if selection~=f.SelectedID then chooseImplant(f,slot,selection) end
    view.listScroll:InvalidateLayout(true)
end

function A.RebuildMenu()
    local f=A.Menu
    if not IsValid(f) or not f.View or U.IsWindowClosing(f) then return end
    if not A.Client.ready and f.ClinicData then
        for button in pairs(f.ClinicActions) do button:SetEnabled(false) end
        return
    end
    refreshCatalogue(f)
    if not A.Client.ready then
        if not f.DetailsWaiting then
            f.DetailsWaiting=clinicLabel(f.Details,"Synchronisation du dossier personnage…","caption",clinicColors.secondary)
            A.PreviewImplant(f)
        end
        return
    end
    local previous=f.ClinicDetail
    local current=displayState(f)
    local changed=not sameDetails(previous,current)
    f.ClinicDetail=current
    if changed then
        local details=f.View.details
        local bar=details:GetVBar()
        local scroll=previous and previous.slot==current.slot and previous.id==current.id and bar:GetScroll() or 0
        buildDetails(f,current)
        details:InvalidateLayout(true)
        bar:SetScroll(scroll)
    elseif previous.hide~=current.hide and IsValid(f.ClinicVisibility) then
        f.ClinicVisibility:SetClinicLabel(coverLabel(current.slot,current.hide))
    end
    if changed or f.ClinicData~=A.Client.data then
        f.ClinicData=A.Client.data
        A.PreviewImplant(f)
    end
    for button,enabled in pairs(f.ClinicActions) do button:SetEnabled(enabled) end
end

function A.OpenMenu(clinic)
    local ply=LocalPlayer()
    if not A.CanOperate(ply) or clinic~=nil and not A.ValidLocalClinic(clinic) then return end
    local character=A.CharacterID(ply)
    if IsValid(A.Menu) then
        if A.Menu.Clinic==clinic and A.Menu.OpenCharacter==character and A.Menu.ClinicCanine==A.IsK9(ply)
            and not U.IsWindowClosing(A.Menu) then return A.Menu end
        A.Menu:Remove()
    end
    local view=buildClinicView()
    local f=view.frame A.Menu=f
    local preview=view.preview
    local canine=A.IsK9(ply)
    f.View=view
    f.Details=view.details:GetCanvas()
    f.Clinic,f.SelectedSlot,f.OpenCharacter=clinic,canine and 6 or 1,character
    f.ClinicCanine,f.ClinicPreferred,f.ClinicScroll=canine,{},{}
    if lastView and lastView.clinic==clinic and lastView.character==character and lastView.canine==canine then
        f.SelectedSlot=lastView.slot
        f.ClinicPreferred,f.ClinicScroll=lastView.preferred,lastView.scroll
        view.search:SetValue(lastView.query)
    end
    A.BindClinicPreview(preview)
    bindPortrait(preview,canine)
    preview:FocusSlot(f.SelectedSlot)
    local model=ply:GetModel()
    local key=string.lower(model or "")
    local stateMajor=key:match("^models/player/scifi_male_%d%d%.mdl$") or key:match("^models/player/scifi_female_%d%d%.mdl$")
    preview.ViewYaw=canine and -37 or stateMajor and 106 or 16
    preview:SetModel(model)
    local ent=preview:GetEntity()
    if IsValid(ent) then
        if string.lower(ent:GetModel() or "")~=key then
            ent:SetModel(model)
            ent:SetModelName(model)
        end
        ent:SetSkin(ply:GetSkin())
        local scale=ply:GetModelScale()
        local mins,maxs=ent:GetModelRenderBounds()
        if maxs.z-mins.z<=1 then mins,maxs=ent:GetModelBounds() end
        if maxs.z-mins.z<=1 then mins,maxs=ent:GetRenderBounds() end
        preview.ClinicBounds={mins*scale,maxs*scale}
        preview.ClinicAnchors={}
        preview.ClinicPose={}
        preview.ClinicLift=math.max(maxs.z-mins.z,8)*scale*.045
        ent:SetModelScale(scale,0)
        for _,group in ipairs(ply:GetBodyGroups()) do ent:SetBodygroup(group.id,ply:GetBodygroup(group.id)) end
        if PPChar and PPChar.OutfitAppearance then
            PPChar.OutfitAppearance.Preview(ent,PPChar.GetPlayerCharacterInfo(ply))
        end
        local seq=ent:LookupSequence("idle_all_01")
        if seq and seq<0 then seq=ent:SelectWeightedSequence(ACT_HL2MP_IDLE) end
        if seq and seq>=0 then ent:ResetSequence(seq) end
        preview:FrameModel(true)
    end
    for slot,name in ipairs(slotNames) do
        local label=canine and (slot==5 and "Peau" or slot<5 and name.." · Retrait uniquement") or name
        addCategory(f,view.categories:GetCanvas(),slot,label,function()
            if not A.Client.ready or f.SelectedSlot==slot then return end
            f.ClinicScroll[f.SelectedSlot]=view.listScroll:GetVBar():GetScroll()
            f.SelectedSlot,f.SelectedID,f.PreviewColor,f.PreviewCover,f.EyeVariant=slot,nil,nil,nil,1
            preview:FocusSlot(slot)
            view.details:GetVBar():SetScroll(0)
            A.RebuildMenu()
            view.listScroll:GetVBar():SetScroll(f.ClinicScroll[slot] or 0)
        end)
    end
    view.search.OnChange=function()
        view.listScroll:GetVBar():SetScroll(0)
        A.RebuildMenu()
    end
    f.OnKeyCodePressed=function(_,key) if key==KEY_ESCAPE then U.HandleEscape() end end
    f.OnKeyCodeReleased=function(_,key) if key==KEY_TAB then f:Close() end end
    local function remember()
        if not IsValid(view.listScroll) or not IsValid(view.search) then return end
        f.ClinicScroll[f.SelectedSlot]=view.listScroll:GetVBar():GetScroll()
        lastView={clinic=clinic,character=character,canine=canine,slot=f.SelectedSlot,
            preferred=f.ClinicPreferred,scroll=f.ClinicScroll,query=view.search:GetValue()}
    end
    local canClose=f.PPCanClose
    f.PPCanClose=function(p)
        if canClose and canClose(p)==false then return false end
        remember()
        return true
    end
    local removed=f.OnRemove
    f.OnRemove=function(p)
        if A.Menu==f then
            remember()
            A.Menu=nil
        end
        if removed then removed(p) end
    end
    local w,h=ScrW(),ScrH()
    local lastThink=f.Think
    local nextSummary=RealTime()+.25
    f.Think=function(p)
        if not A.CanOperate(LocalPlayer()) or A.CharacterID(LocalPlayer())~=f.OpenCharacter
            or (clinic~=nil and not A.ValidLocalClinic(clinic)) then f:Remove() return end
        if A.IsK9(LocalPlayer())~=canine then f:Remove() A.OpenMenu(clinic) return end
        if ScrW()~=w or ScrH()~=h then
            w,h=ScrW(),ScrH()
            p:SetSize(w,h)
            p:InvalidateLayout(true)
        end
        if lastThink then lastThink(p) end
        local now=RealTime()
        if now>=nextSummary and A.Client.ready then
            nextSummary=now+.25
            refreshSummary(f,LocalPlayer())
        end
    end
    if A.Client.ready then refreshSummary(f,ply) end
    A.RequestState() A.RebuildMenu()
    view.listScroll:GetVBar():SetScroll(f.ClinicScroll[f.SelectedSlot] or 0)
    return f
end
net.Receive("PP_Aug_Open",function()
    local clinic=net.ReadEntity()
    A.ClinicClockOffset = net.ReadUInt(32) - os.time()
    if IsValid(clinic) then A.OpenMenu(clinic) end
end)

