-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_lighting_screens.lua
local UI=PP.UI
local G=UI.Modern.Graphite
UI.World.Lighting={}
local L=UI.World.Lighting
local layouts,count={},0
local decor = UI.Themes.decoration
local BAR_BACKGROUND, BAR_ACTION, BAR_EDGE = decor.plate, decor.action, decor.border

function L.TextLayout(text,w,h)
    text=tostring(text or "")
    local key=text..":"..w..":"..h..":"..UI.Font("worldSmall")
    if layouts[key] then return layouts[key] end
    local lines=UI.Wrap(text,"worldSmall",math.max(1,w))
    local lineH=draw.GetFontHeight(UI.Font("worldSmall"))+2
    local layout={lines=lines,lineH=lineH,scale=math.min(1,h/math.max(1,#lines*lineH))}
    count=count+1 if count>160 then layouts={} count=1 end
    layouts[key]=layout
    return layout
end

function L.Text(text,x,y,w,h,color,center)
    w,h=math.max(1,w),math.max(1,h)
    local layout=L.TextLayout(text,w,h)
    local transform=Matrix()
    transform:Translate(Vector(center and x+w/2 or x,y+(h-#layout.lines*layout.lineH*layout.scale)/2,0))
    transform:Scale(Vector(layout.scale,layout.scale,1))
    cam.PushModelMatrix(transform,true)
    local ok,err=xpcall(function()
        for i,line in ipairs(layout.lines) do
            UI.Text(line,"worldSmall",0,(i-1)*layout.lineH,color or "text",center and TEXT_ALIGN_CENTER or TEXT_ALIGN_LEFT)
        end
    end,debug.traceback)
    cam.PopModelMatrix()
    if not ok then error(err,0) end
    return layout
end

function L.Project(pos,angles,scale,paint)
    cam.Start3D2D(pos,angles,scale)
    local ok,err=xpcall(paint,debug.traceback)
    cam.End3D2D()
    if not ok then error(err,0) end
end

local function background(x,y,w,h)
    draw.RoundedBox(4,x,y,w,h,UI.Color("background",240))
end

function L.Action(x,y,w,h,label,hover,icon)
    draw.RoundedBox(4,x,y,w,h,UI.Color(hover and "hover" or "surface",250))
    if icon then
        local size=math.min(w,h)*.52
        UI.DrawIcon(icon,x+(w-size)/2,y+(h-size)/2,size,UI.Color(hover and "text" or "secondary"))
    else
        local pad=math.min(6,w*.15,h*.15)
        L.Text(label,x+pad,y+pad,w-pad*2,h-pad*2,hover and "text" or "secondary",true)
    end
end

function L.Controller(pos,angles,data)
    L.Project(pos,angles,.1,function()
        background(-80,-60,160,120)
        if data.busy then
            UI.Ring(0,-12,19,2,1,UI.Color("line",65))
            UI.Ring(0,-12,19,2,.2+.65*((math.sin(CurTime()*3)+1)/2),UI.Color("text"))
            L.Text("Initialisation",-70,18,140,28,"secondary",true)
        elseif data.playing then
            UI.DrawIcon("audio",-10,-47,20)
            L.Text(data.playingLabel,-70,-22,140,24,"text",true)
            L.Text(data.loading and "Connexion audio…" or data.radio,-70,4,140,34,"secondary",true)
            UI.Bar(-66,47,132,2,data.progress,"text")
        else
            UI.DrawIcon("power",-14,-35,28,UI.Color("muted"))
            L.Text("En veille",-70,8,140,30,"secondary",true)
        end
    end)
end

local function metric(label,value,y,width,tint)
    L.Text(label,-width/2,y,width*.52-6,32,"secondary")
    L.Text(value,width*.02,y,width*.48,32,tint or "text",true)
end

function L.Accounts(pos,angles,data)
    L.Project(pos,angles,.1,function()
        background(-130,-60,260,200)
        if data.progress then UI.Bar(-120,-54,240,2,data.progress,"text") end
        metric(data.popularityLabel,data.popularity,-48,240,data.popularity>=1 and "text" or "amber")
        if not data.public then
            metric(data.incomeLabel,data.income,-8,240)
            metric(data.moneyLabel,data.money,32,240)
            if data.canPayout then L.Action(-120,75,240,50,data.payoutLabel,data.hover) end
        end
    end)
end

local function barPlate(x,y,w,h)
    surface.SetDrawColor(BAR_BACKGROUND)
    surface.DrawRect(x,y,w,h)
    surface.SetDrawColor(BAR_EDGE)
    surface.DrawOutlinedRect(x,y,w,h)
    surface.SetDrawColor(G.Amber)
    surface.DrawRect(x+1,y+1,w-2,3)
end

local function barAction(x,y,w,h,label,hover,icon)
    surface.SetDrawColor(hover and G.Amber or BAR_ACTION)
    surface.DrawRect(x,y,w,h)
    surface.SetDrawColor(hover and G.Amber or BAR_EDGE)
    surface.DrawOutlinedRect(x,y,w,h)
    local ink=hover and G.Ink or G.Text
    if icon then
        local size=math.min(w,h)*.52
        UI.DrawIcon(icon,x+(w-size)/2,y+(h-size)/2,size,ink)
    else
        local pad=math.min(6,w*.15,h*.15)
        L.Text(label,x+pad,y+pad,w-pad*2,h-pad*2,ink,true)
    end
end

function L.Counter(pos,angles,data)
    L.Project(pos,angles,.1,function()
        barPlate(-115,5,230,140)
        L.Text(data.moneyLabel,-100,15,200,22,G.Amber)
        L.Text(data.money,-100,40,200,28,G.Text)
        if data.canPayout then barAction(-90,75,180,50,data.payoutLabel,data.hover) end
    end)
end

function L.ClearPreview(owner)
    if IsValid(owner.PPLightingPreview) then owner.PPLightingPreview:Remove() end
    owner.PPLightingPreview=nil owner.PPLightingPreviewModel=nil

    if owner.DermaData then
        if IsValid(owner.DermaData.MainFrame) then owner.DermaData.MainFrame:Remove() end
        if IsValid(owner.DermaData.SpawnIcon) then owner.DermaData.SpawnIcon:Remove() end
        owner.DermaData=nil
    end
end

function L.MixerRecipe(owner,pos,angles,data)
    local recipe=data.recipe
    if not recipe or not isstring(recipe.model) or recipe.model=="" then
        L.ClearPreview(owner)
    elseif not IsValid(owner.PPLightingPreview) or owner.PPLightingPreviewModel~=recipe.model then
        L.ClearPreview(owner)
        local preview=UI.Create("SpawnIcon")
        preview:SetSize(72,72) preview:SetPos(-36,-100)
        preview:SetModel(recipe.model) preview:SetPaintedManually(true)
        preview:SetMouseInputEnabled(false) preview:SetKeyboardInputEnabled(false)
        preview:SetTooltip(nil)
        preview.Paint=function() end
        preview.PaintOver=function() end
        owner.PPLightingPreview=preview owner.PPLightingPreviewModel=recipe.model
    end
    L.Project(pos,angles,.1,function()
        barPlate(-110,-110,220,220)
        if IsValid(owner.PPLightingPreview) then owner.PPLightingPreview:PaintManual() end
        L.Text(recipe and recipe.name or "Recette indisponible",-100,-25,200,40,G.Text,true)
        L.Text(recipe and (data.alcoholLabel.." : "..recipe.a_amount.."x") or "",-100,18,200,28,G.Muted,true)
        barAction(-100,55,200,40,data.openLabel,false)
    end)
end

function L.MixerIngredient(pos,angles,scale,size,label,hover)
    L.Project(pos,angles,scale,function()
        if size>0 then barAction(-size,-size,size*2,size*2,label,hover) end
    end)
end

function L.MixerShake(pos,angles,label)
    L.Project(pos,angles,.05,function()
        UI.DrawIcon("refresh",-17,-60,34,G.Amber)
        L.Text(label,-100,-14,200,45,G.Text,true)
    end)
end

function L.MixerStatus(pos,angles,data)
    L.Project(pos,angles,.1,function()
        barPlate(-100,-35,200,70)
        L.Text(data.alcoholLabel,-90,-29,112,22,G.Amber)
        L.Text(data.alcohol,-90,-3,112,30,G.Text)
        barAction(32,-27,60,60,nil,data.hover,data.send and "send" or "glass")
    end)
end

