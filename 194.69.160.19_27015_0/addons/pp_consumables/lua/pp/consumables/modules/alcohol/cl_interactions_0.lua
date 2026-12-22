-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/alcohol/cl_interactions.lua
local A,C=PPAlcohol,PPAlcohol.Config
if not PP or not PP.UI or not PP.UI.Loaded or not PP.UI.Modern.PaymentMenu then
    include("pp/interface/modules/panels/bootstrap.lua")
end
local U=PP.UI
function A.ShowTerminal(ent,revision)
    if IsValid(A.TerminalMenu) then A.TerminalMenu:Remove() end
    local gi=A.IsGIStation(ent)
    local locked=gi and ent:GetNWInt("PPAlcohol.Price",0)>0
    local f
    f=U.Modern.PaymentMenu({
        entity=ent,valid=function() return IsValid(ent) and ent:GetNWInt("PPAlcohol.Revision",0)==revision end,
        title=gi and "Paiement · Groupe d’intérêt" or "Paiement · Spirits",
        locked=locked,amount=math.max(1,ent:GetNWInt("PPAlcohol.Price",1)),
        state=function(value)
            local amount=A.PaymentAmount(tonumber(value))
            return {valid=locked or amount~=nil,label=amount and (amount.." PR") or "Montant entier positif requis.",
                detail=amount and ("Votre part · "..math.floor(amount*C.TerminalShare).." PR") or ""}
        end,
        submit=function(value)
            if locked then
                net.Start("PPAlcohol.TerminalCancel") net.WriteEntity(ent) net.WriteUInt(revision,31)
                net.SendToServer() f:Close() return
            end
            local amount=A.PaymentAmount(tonumber(value)) if not amount then return end
            net.Start("PPAlcohol.TerminalSet") net.WriteEntity(ent) net.WriteUInt(amount,31)
            net.WriteUInt(revision,31) net.SendToServer() f:Close()
        end
    })
    A.TerminalMenu=f
    f.Think=function()
        if not A.IsTerminal(ent) or not A.IsReady(LocalPlayer()) or not A.CanManageStation(LocalPlayer(),ent)
            or ent:GetNWInt("PPAlcohol.Revision",0)~=revision
            or not A.InteractionVisible(LocalPlayer(),ent) then f:Close() end
    end
end
local waitTimer="PPAlcohol.TerminalSnapshot"
net.Receive("PPAlcohol.TerminalOpen",function()
    local ent,revision=net.ReadEntity(),net.ReadUInt(31)
    timer.Remove(waitTimer)
    if not A.IsTerminal(ent) then return end
    local function present()
        local p=LocalPlayer()
        if not IsValid(ent) or not A.IsReady(p) or not A.InteractionVisible(p,ent) then
            timer.Remove(waitTimer)
            return
        end
        if ent:GetNWInt("PPAlcohol.Revision",0)~=revision then return end
        timer.Remove(waitTimer)
        if A.CanManageStation(p,ent) then A.ShowTerminal(ent,revision) end
    end
    if ent:GetNWInt("PPAlcohol.Revision",0)==revision then present()
    else timer.Create(waitTimer,.05,30,present) end
end)
function A.DrawInteraction()
    local p=LocalPlayer()
    if not IsValid(p) or gui.IsGameUIVisible() or vgui.CursorVisible() then return end
    local trace = p:GetEyeTrace()
    local hovered = trace.Entity
    if IsValid(hovered) and (A.IsBar(hovered) or PPCooking and PPCooking.IsPot(hovered))
        and A.InteractionVisible(p,hovered,trace.HitPos) then
        if not A.IsReady(p) or (PP and PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(p)) then return end
        local bar = A.IsBar(hovered)
        local allowed = bar and A.CanManageStation(p,hovered) or not bar and PPCooking.Allowed(p,hovered)
        if allowed then
            local use = string.upper(input.LookupBinding("+use") or "E")
            local wait = hovered:GetNWFloat("PPCooking.ReadyAt",0) - CurTime()
            U.Modern.ServicePrompt(hovered, {
                title=bar and "Bar à cocktails" or "Cuisine",
                detail=not bar and wait>0 and ("Cuisson en cours · "..math.ceil(wait).." s") or "",
                hint=use..(bar and "  ·  Composer un cocktail" or "  ·  Choisir une recette"),
                icon=bar and "glass" or "food"
            })
        end
        return
    end
    local ent=A.InteractionTarget(p)
    if not IsValid(ent) or not A.CanInteract(p,ent) or not A.Near(p,ent) then return end
    if not A.IsReady(p) or (PP and PP.HUD and PP.HUD.IsGameplayHUDVisible and not PP.HUD.IsGameplayHUDVisible(p)) then return end
    local title,detail,hint
    local key=string.upper(input.LookupBinding("+use") or "E")
    if ent:GetClass()=="pp_alcohol_drink" then
        title=ent:GetNWString("PPAlcohol.Name","Boisson")
        detail=ent:GetNWString("PPAlcohol.Composition","Composition en cours de chargement…")
        hint="Maintenir "..key.." pendant 1 seconde • BOIRE"
    elseif A.IsTerminal(ent) then
        local price=ent:GetNWInt("PPAlcohol.Price",0)
        local gi=A.IsGIStation(ent)
        title=(gi and "TPE GI • " or "TPE SPIRITS • ")..(price>0 and (price.." PR") or "AUCUN ACHAT EN ATTENTE")
        detail=price>0 and ("Service : "..ent:GetNWString("PPAlcohol.SellerName","Vendeur")) or (gi and "En attente du montant défini par un GI." or "En attente du montant défini par un Spirits.")
        local revision=ent:GetNWInt("PPAlcohol.Revision",0)
        if price>0 and revision>0 and ent:GetNWInt("PPAlcohol.PayingRevision",0)==revision then
            hint="PAIEMENT EN COURS…"
        elseif not A.CanPayTerminal(p,ent) then hint="TERMINAL RÉSERVÉ AU GROUPE D'INTÉRÊT"
        elseif A.CanManageStation(p,ent) and (price==0 or ent:GetNWEntity("PPAlcohol.Seller")==p) then
            hint=key..(gi and price>0 and " : annuler ma transaction" or " : définir le montant")
        else hint=price>0 and ("Maintenir "..key.." pendant 1 seconde • PAYER") or "" end
        if not gi and A.IsBartender(p) then detail=detail.." • "..string.upper(input.LookupBinding("+reload") or "R").." + "..key.." : modifier le montant" end
    elseif ent:GetClass()=="pp_cooking_food" then
        title=ent:GetNWString("PPCooking.Name","Plat préparé")
        detail=ent:GetNWString("PPCooking.Description","")
        hint="Maintenir "..key.." pendant 1 seconde • MANGER"
    else return end
    local progress
    if p:GetNW2Entity("PPAlcohol.HoldEntity")==ent and p:KeyDown(IN_USE) then
        progress=math.Clamp((CurTime()-p:GetNW2Float("PPAlcohol.HoldStart",CurTime()))/C.HoldSeconds,0,1)
    end
    U.Modern.ServicePrompt(ent,{title=title,detail=detail,hint=hint,progress=progress,
        icon=A.IsTerminal(ent) and "payment" or ent:GetClass()=="pp_cooking_food" and "food" or "glass"})
end
hook.Remove("HUDPaint","PPAlcohol.Interaction")
hook.Add("PostDrawTranslucentRenderables","PPAlcohol.Interaction",function(depth,sky,sky3d)
    if depth or sky or sky3d or render.GetRenderTarget() then return end
    A.DrawInteraction()
end)

