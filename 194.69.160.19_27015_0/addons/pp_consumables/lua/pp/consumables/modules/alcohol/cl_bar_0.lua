-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/alcohol/cl_bar.lua
local A,C=PPAlcohol,PPAlcohol.Config
if not PP or not PP.UI or not PP.UI.Loaded or not PP.UI.Modern.MixtureMenu then
    include("pp/interface/modules/panels/bootstrap.lua")
end
local U=PP.UI.Modern

function A.ShowBar(bar)
    if IsValid(A.Menu) then A.Menu:Remove() end
    local recipient=NULL
    local recipients={{label="Déposer au bar",value=NULL}}
    for _,p in ipairs(player.GetAll()) do
        if p~=LocalPlayer() and A.SameRealm(LocalPlayer(),p) and A.Near(LocalPlayer(),p,160) then
            recipients[#recipients+1]={label=PPChar.PresentedName(p, LocalPlayer()),value=p}
        end
    end
    local parts,items={},{}
    for _,key in ipairs(table.GetKeys(C.Ingredients)) do
        local item=C.Ingredients[key]
        items[#items+1]={id=key,name=item.name,detail=item.ml.." ml / "..item.abv.." %",model="models/mark2580/gtav/barstuff/"..item.model}
    end
    table.sort(items,function(a,b) return a.name<b.name end)
    local function total() local n=0 for _,v in pairs(parts) do n=n+v end return n end
    local readyAt=0
    local f
    f=U.MixtureMenu({
        entity=bar,maxName=C.NameLength,limit=C.MaxParts,
        title=A.IsGIStation(bar) and "Bar · Groupe d’intérêt" or "Bar · Spirits",
        name=A.IsGIStation(bar) and "Cocktail maison" or "Cocktail des Spirits",
        hint="1 à "..C.MaxParts.." doses · Choisissez les quantités, puis préparez le verre.",
        recipients=recipients,recipient=function(p) recipient=p end,items=items,
        quantity=function(key) return parts[key] or 0,total()<C.MaxParts end,
        adjust=function(key,delta)
            if delta>0 and total()>=C.MaxParts then return end
            parts[key]=math.max(0,(parts[key] or 0)+delta)
            if parts[key]==0 then parts[key]=nil end
        end,
        state=function(name)
            local recipe,err=A.Recipe(name,parts)
            local wait=math.max(0,math.ceil(readyAt-CurTime()))
            return {
                label=recipe and string.format("%d ml · %.1f %% vol · +%.0f d’indice RP",recipe.volume,recipe.abv,recipe.level) or "Choisissez au moins une dose.",
                detail="Maintenir E 1 s pour boire · Valeurs d’ivresse fictives RP",
                error=not recipe and total()>0 and err or nil,
                ready=recipe~=nil and wait==0,action=wait>0 and ("Préparation · "..wait.." s") or "Mélanger / préparer"
            }
        end,
        submit=function(name)
            local recipe=A.Recipe(name,parts)
            if not recipe or CurTime()<readyAt then return end
            net.Start("PPAlcohol.Prepare") net.WriteEntity(bar) net.WriteString(recipe.name) net.WriteUInt(table.Count(parts),4)
            for key,count in pairs(parts) do net.WriteString(key) net.WriteUInt(count,4) end
            net.WriteEntity(IsValid(recipient) and recipient or NULL)
            net.SendToServer()
            readyAt=CurTime()+C.PreparationSeconds
            f.ReadyAt=readyAt
        end
    })
    A.Menu=f
    f.Think=function()
        if not IsValid(bar) or not A.IsReady(LocalPlayer()) or not A.CanManageStation(LocalPlayer(),bar) or not A.Near(LocalPlayer(),bar) then f:Close() return end
        if not A.InteractionVisible(LocalPlayer(),bar) then f:Close() return end
        f:Refresh()
    end
    return f
end
net.Receive("PPAlcohol.Open",function()
    local bar=net.ReadEntity()
    local critical=PP_Core.Critical
    local actor=critical.ReadActor()
    local revision=net.ReadUInt(32)
    A.QueueStationMenu(bar,actor,revision,function(p,ent)
        return A.IsReady(p) and A.CanManageStation(p,ent) and A.Near(p,ent)
    end,A.ShowBar)
end)

