-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/cooking/cl_menu.lua
local K=PPCooking
if not PP or not PP.UI or not PP.UI.Loaded or not PP.UI.Modern.ServingCatalog then
    include("pp/interface/modules/panels/bootstrap.lua")
end
local U=PP.UI.Modern
function K.Show(pot)
    if IsValid(K.Menu) then K.Menu:Remove() end
    local recipient=NULL
    local recipients={{label="Poser le plat à côté de la casserole",value=NULL}}
    for _,p in ipairs(player.GetAll()) do
        if p~=LocalPlayer() and PPAlcohol.IsReady(p) and PPAlcohol.Near(LocalPlayer(),p) and PPAlcohol.SameRealm(LocalPlayer(),p) then
            recipients[#recipients+1]={label="Servir : "..PPChar.PresentedName(p, LocalPlayer()),value=p}
        end
    end
    local items={}
    for _,recipe in ipairs(K.Config.Recipes) do
        if not K.Allowed(LocalPlayer(),pot,recipe) then continue end
        items[#items+1]={id=recipe.id,name=recipe.name,description=recipe.description,model="models/foodnhouseholditems/"..recipe.model}
    end
    local f
    local function remaining() return math.max(0,pot:GetNWFloat("PPCooking.ReadyAt",0)-CurTime()) end
    f=U.ServingCatalog({
        entity=pot,
        title=pot:GetClass()=="pp_cooking_snacks" and "Cuisine · Snacks Spirits" or "Cuisine · Service libre",
        summary=function() return "Préparer un plat","Choisissez une recette et son destinataire." end,
        recipients=recipients,recipient=function(p) recipient=p end,items=items,
        status=function() local wait=remaining() return wait>0 and ("Cuisson en cours · "..math.ceil(wait).." s") or "Maintenir E 1 seconde pour manger." end,
        ready=function() return remaining()==0 and CurTime()>=(IsValid(f) and f.RequestAt or 0) end,
        submit=function(id)
            net.Start("PPCooking.Prepare") net.WriteEntity(pot) net.WriteString(id)
            net.WriteEntity(IsValid(recipient) and recipient or NULL) net.SendToServer()
            f.RequestAt=CurTime()+.7
        end
    })
    K.Menu=f
    f.Think=function()
        if not K.CanUse(LocalPlayer(),pot) then f:Close() return end
        f:Refresh()
    end
    return f
end
net.Receive("PPCooking.Open",function()
    local pot=net.ReadEntity()
    local critical=PP_Core.Critical
    local actor=critical.ReadActor()
    local revision=net.ReadUInt(32)
    PPAlcohol.QueueStationMenu(pot,actor,revision,function(p,ent)
        return K.IsPot(ent) and K.Allowed(p,ent) and PPAlcohol.Near(p,ent)
    end,K.Show)
end)

