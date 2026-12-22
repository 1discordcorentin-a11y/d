-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/panels/cl_shield_settings.lua
local UI=PP.UI
local S=UI.Scale

function UI.ShieldColorWindow(options)
    local f=UI.Graphite.Frame(options.title or "Couleur du champ",480,410)
    local submitted=false
    local actions=UI.ActionStrip(f,{
        {label="Annuler",icon="close",run=function() f:Close() end},
        {label="Appliquer",icon="check",run=function()
            if submitted or not IsValid(f) then return end
            submitted=true
            if options.apply then options.apply(f.PPColor:GetColor()) end
            f:Close()
        end}
    })
    actions:Dock(BOTTOM)
    local body=UI.Scroll(f) body:Dock(FILL)
    f.PPColor=UI.ColorPicker(body,options.color)
    f.PPButtons=actions.PPButtons
    UI.CloseOutside(f)
    return f
end

function UI.ShieldSettings(options)
    local f=UI.Graphite.Frame("Boucliers",650,740)
    local tabs,targets={},options.targets or {}
    for i,target in ipairs(targets) do tabs[#tabs+1]={id=i,label=target.label} end
    tabs[#tabs+1]={id="effects",label="Effets"}
    local pages=UI.Tabs(f,tabs)
    f.PPTabs=pages f.PPForms={} f.PPCustomButtons={}
    local select=pages.Select
    pages.Select=function(p,id)
        select(p,id)
        if isnumber(id) and targets[id] and options.selected then options.selected(id) end
    end
    if targets[options.active or 1] then pages:Select(options.active or 1) end
    for i,target in ipairs(targets) do
        local body=UI.Scroll(pages.PPPages[i]) body:Dock(FILL)
        local form=UI.Tools.Form(nil,target.description,target.fields,nil,body)
        f.PPForms[i]=form
        local custom=UI.NavButton(body,"Couleur personnalisée","shield_colors",function()
            if IsValid(f.PPColorWindow) then f.PPColorWindow:Remove() end

            f.PPColorWindow=UI.ShieldColorWindow({
                title=target.label.." · couleur",color=target.color(),
                apply=target.apply
            })
        end)
        f.PPCustomButtons[i]=custom
    end
    local effects=UI.Scroll(pages.PPPages.effects) effects:Dock(FILL)
    for _,section in ipairs(options.sections or {}) do
        local form=UI.Tools.Form(section.title,section.description,section.fields,section.hints,effects)
        f.PPForms[section.id]=form
    end
    f.OnRemove=function() if IsValid(f.PPColorWindow) then f.PPColorWindow:Remove() end end
    return f
end

function UI.HUD.ShieldSettingsRect()
    return S(30),math.min(ScrH()-S(80),ScrH()*.34),S(222),S(46)
end
function UI.HUD.ShieldSettingsShortcut(hovered)
    local x,y,w,h=UI.HUD.ShieldSettingsRect()
    UI.Surface(x,y,w,h,hovered and "hover" or "background")
    UI.DrawIcon("shield_generator",x+S(13),y+S(12),S(22),UI.Color(hovered and "text" or "secondary"))
    UI.Text("Boucliers","body",x+S(48),y+h/2,"text",TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    UI.DrawIcon("shield_colors",x+w-S(29),y+S(15),S(16),UI.Color("muted"))
end

function UI.World.ReactorSignal(pos,angles,scale,data)
    local alpha=math.Clamp(tonumber(data.alpha) or 255,0,255)
    if alpha<1 then return end
    local p=UI.Themes.shield
    local tint=data.meltdown and p.danger or p.accent
    cam.Start3D2D(pos,angles,scale)
    local ok,err=xpcall(function()
        draw.RoundedBox(16,-193,-74,386,148,UI.Color(p.background,alpha*.93))
        draw.RoundedBox(11,-182,-62,364,124,UI.Color(p.raised,alpha*.55))
        UI.DrawIcon(data.meltdown and "alert" or "shield_generator",-161,-20,40,UI.Color(tint,alpha))
        UI.Text(data.meltdown and "État du réacteur" or "Refroidissement","worldSmall",-100,-46,UI.Color(p.secondary,alpha))
        local value = data.meltdown and "Surchauffe critique" or math.ceil(math.max(0,data.left or 0)).." s"
        UI.Text(value,data.meltdown and "worldCaption" or "worldTitle",-100,-15,UI.Color(tint,alpha))
        local fraction = data.meltdown and 1 or 1-math.Clamp((data.left or 0)/math.max(.1,data.total or 1),0,1)
        draw.RoundedBox(3,-153,43,306,5,UI.Color(p.line,alpha*.32))
        if fraction>0 then draw.RoundedBox(3,-153,43,306*fraction,5,UI.Color(tint,alpha)) end
    end,debug.traceback)
    cam.End3D2D()
    if not ok then error(err,0) end
end

