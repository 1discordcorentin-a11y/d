-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/alcohol/sh_core.lua
local A = PPAlcohol
function A.Info(ply)
    return PPChar and PPChar.GetPlayerCharacterInfo and PPChar.GetPlayerCharacterInfo(ply) or {}
end
function A.IsStaff(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local permissions=PPGM and PPGM.Permissions
    if not permissions or not isfunction(permissions.Has) then return false end
    if CLIENT then
        if ply~=LocalPlayer() or not isfunction(permissions.RequestCapabilities) then return false end
        permissions.RequestCapabilities({A.Config.StaffPermission})
    end
    return permissions.Has(ply,A.Config.StaffPermission)==true
end
function A.IsBartender(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local info = A.Info(ply)
    return not info.is_temp and not info.is_k9 and info.branch_id == "spectre"
        and A.Config.BartenderSpecs[info.specialization_id] == true
end
function A.IsGI(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local info=A.Info(ply)
    return not info.is_temp and not info.is_k9 and info.branch_force=="GI"
end
function A.IsGIStation(ent)
    return IsValid(ent) and (ent:GetClass()=="pp_alcohol_bar_gi" or ent:GetClass()=="pp_alcohol_terminal_gi")
end
function A.IsBar(ent)
    return IsValid(ent) and (ent:GetClass()=="pp_alcohol_bar" or ent:GetClass()=="pp_alcohol_bar_gi" or ent:GetClass()=="zld_bar_mixer")
end
function A.CanManageStation(ply,ent)
    if not A.IsBar(ent) and not A.IsTerminal(ent) then return false end
    if A.IsGIStation(ent) then return A.IsGI(ply) end
    return A.IsBartender(ply)
end
function A.CanPayTerminal(ply,ent)
    return A.IsTerminal(ent) and (not A.IsGIStation(ent) or A.IsGI(ply))
end
function A.CanServeDrink(ply,ent)
    if ent:GetNWBool("PPAlcohol.GI",false) then return A.IsGI(ply) end
    return A.IsBartender(ply)
end
function A.CanTest(info)
    return not info.is_temp and not info.is_k9 and
        (A.Config.TesterSpecs[info.specialization_id] == true or A.Config.TesterBranches[info.branch_id] == true)
end
function A.IsMedic(ply)
    return IsValid(ply) and isfunction(ply.CH_AdvMedic_IsParamedic) and ply:CH_AdvMedic_IsParamedic() == true
end
function A.IsReady(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return false end
    local noCharacter
    if PPChar and PPChar.ReadPlayerState then noCharacter=PPChar.ReadPlayerState(ply,"PPChar_NoActiveCharacter",false)
    else noCharacter=ply:GetNWBool("PPChar_NoActiveCharacter",false) end
    return ply:Alive() and not noCharacter
        and (tonumber(A.Info(ply).id) or 0) > 0 and not ply.MRSCharacterDataLoading
        and not ply.WakeTime and not ply.TranqTime and not ply:GetNWBool("WZM_IsSleeping", false)
        and not ply:GetNW2Bool("CH_AdvMedic_IsUnconscious", false)
        and not (PPReprint and PPReprint.IsPrinting and PPReprint.IsPrinting(ply))
        and (not ply.GetObserverMode or ply:GetObserverMode() == OBS_MODE_NONE)
end
function A.SameRealm(a, b)
    return (a.GetDreamID and a:GetDreamID() or 0) == (b.GetDreamID and b:GetDreamID() or 0)
end
function A.Near(ply, ent, distance)
    if not IsValid(ply) or not IsValid(ent) then return false end
    if A.IsInteractable(ent) and ent.GetModelBounds then
        local mins,maxs=ent:GetModelBounds()
        local scale=ent:GetModelScale()
        mins,maxs=mins*scale,maxs*scale
        local p=ent:WorldToLocal(ply:GetShootPos())
        local closest=Vector(math.Clamp(p.x,mins.x,maxs.x),math.Clamp(p.y,mins.y,maxs.y),math.Clamp(p.z,mins.z,maxs.z))
        return ply:GetShootPos():DistToSqr(ent:LocalToWorld(closest))<=(distance or A.Config.InteractionDistance)^2
    end
    return ply:GetShootPos():DistToSqr(ent:WorldSpaceCenter()) <= (distance or A.Config.InteractionDistance)^2
end
function A.Recipe(name, parts)
    if not isstring(name) or not istable(parts) then return nil, "Recette invalide." end
    name = string.Trim((name:gsub("[%c]", "")))
    local length = utf8.len(name)
    if not length or length < 1 or length > A.Config.NameLength then return nil, "Nom : 1 à " .. A.Config.NameLength .. " caractères." end
    local clean, count, doses, volume, alcohol, only = {}, 0, 0, 0, 0
    for id, amount in pairs(parts) do
        local item = A.Config.Ingredients[id]
        if not item or not isnumber(amount) or amount ~= amount or amount < 1 or amount > A.Config.MaxParts or amount % 1 ~= 0 then
            return nil, "Doses ou ingrédient invalides."
        end
        count, doses = count + 1, doses + amount
        if count > A.Config.MaxIngredients or doses > A.Config.MaxParts then return nil, "Trop de doses dans ce verre." end
        volume, alcohol = volume + amount * item.ml, alcohol + amount * item.ml * item.abv / 100
        clean[id], only = amount, id
    end
    if doses == 0 then return nil, "Choisis au moins un ingrédient." end
    return {name = name, parts = clean, volume = volume, abv = alcohol / volume * 100,
        level = alcohol * A.Config.LevelPerAlcoholML,
        model = count == 1 and ("models/mark2580/gtav/barstuff/" .. A.Config.Ingredients[only].model) or A.Config.CocktailModel}
end
function A.Level(ply) return ply:GetNW2Float("PPAlcohol.Level", 0) end
function A.HasLastDrink(ply)
    return PP and PP.PassiveSkills and PP.PassiveSkills.HasSkill(ply, "last_drink") == true or false
end
function A.AlcoholTolerance(ply) return A.HasLastDrink(ply) and 2 or 1 end
function A.Composition(parts)
    local lines = {}
    for _, id in ipairs(table.GetKeys(A.Config.Ingredients)) do
        local n = parts[id]
        if n then lines[#lines+1] = A.Config.Ingredients[id].name .. " × " .. n end
    end
    table.sort(lines)
    return table.concat(lines, " • ")
end
local interactionClasses = {
    pp_alcohol_terminal="terminal", pp_alcohol_terminal_gi="terminal",
    pp_alcohol_drink="drink", pp_cooking_food="food"
}
local function isTerminal(ent)
    return IsValid(ent) and interactionClasses[ent:GetClass()]=="terminal"
end
A.IsTerminal=isTerminal
function A.IsInteractable(ent)
    if not IsValid(ent) then return false end
    if A.IsTerminal==isTerminal then return interactionClasses[ent:GetClass()]~=nil end
    return A.IsTerminal(ent) or ent:GetClass()=="pp_alcohol_drink" or ent:GetClass()=="pp_cooking_food"
end
function A.CanInteract(ply,ent)
    if not IsValid(ply) or ply:GetNW2Bool("PPAlcohol.ReleaseUse",false) then return false end
    local weapon=ply.GetActiveWeapon and ply:GetActiveWeapon()
    if IsValid(weapon) and (weapon:GetClass()=="weapon_physgun" or weapon:GetClass()=="weapon_physcannon")
        and (ply:KeyDown(IN_ATTACK) or ply:KeyDown(IN_ATTACK2)) then return false end
    if IsValid(ent) and ent.IsPlayerHolding and ent:IsPlayerHolding() then return false end
    return true
end
function A.InteractionVisible(ply,ent,point)
    return A.Near(ply,ent) and not util.TraceLine({
        start=ply:GetShootPos(),endpos=point or ent:WorldSpaceCenter(),mask=MASK_SOLID,
        filter=function(other) return other~=ply and other~=ent and not A.IsInteractable(other) end
    }).Hit
end

function A.InteractionTarget(ply)
    if not A.CanInteract(ply) then return NULL end
    local origin,forward=ply:GetShootPos(),ply:GetAimVector()
    local best,score=NULL,math.huge
    for _,ent in ipairs(ents.FindInSphere(origin,A.Config.InteractionDistance)) do
        if not A.IsInteractable(ent) or not A.CanInteract(ply,ent) then continue end
        local point=ent:WorldSpaceCenter()
        local intersect
        if ent.GetModelBounds then
            local mins,maxs=ent:GetModelBounds()
            local scale=ent:GetModelScale()
            mins,maxs=mins*scale,maxs*scale
            intersect=util.IntersectRayWithOBB(origin,forward*A.Config.InteractionDistance,
                ent:GetPos(),ent:GetAngles(),mins,maxs)
            point=intersect or ent:LocalToWorld((mins+maxs)*0.5)
        end
        local delta=point-origin
        local along=delta:Dot(forward)
        if along<=0 then continue end
        local radius=math.Clamp(ent:BoundingRadius()*0.45,5,12)
        local off=(delta-forward*along):LengthSqr()

        if not intersect and (off>radius*radius or off>along*along*0.014) then continue end
        local weight=off/(along*along)+along*0.0000001
        if weight<score and A.InteractionVisible(ply,ent,point) then best,score=ent,weight end
    end
    if IsValid(best) then return best end
    local trace=ply:GetEyeTrace()
    local direct=trace.Entity
    return A.IsInteractable(direct) and A.CanInteract(ply,direct)
        and A.InteractionVisible(ply,direct,trace.HitPos) and direct or NULL
end
function A.PaymentAmount(value)
    if not isnumber(value) or value ~= value or value < 1 or value % 1 ~= 0
        or value > math.min(A.Config.MaxPayment,2147483647) then return end
    return value
end
function A.Label(value)
    return value >= A.Config.ComaThreshold and "CRITIQUE" or value >= 60 and "IVRESSE FORTE"
        or value >= 25 and "IVRESSE" or value > 0 and "TRACES" or "NÉGATIF"
end

function A.StaggerMovement(ply, mv)
    local level=A.Level(ply)
    if level < 30 or not A.IsReady(ply) or ply:InVehicle() or ply:GetMoveType() ~= MOVETYPE_WALK or (ply.GetDreamID and ply:GetDreamID() ~= 0) then return end
    local amount=(level-30)/70
    mv:SetMaxClientSpeed(mv:GetMaxClientSpeed()*(1-0.25*amount))
    if math.abs(mv:GetForwardSpeed())+math.abs(mv:GetSideSpeed())>10 then
        mv:SetSideSpeed(mv:GetSideSpeed()+math.sin(CurTime()*1.7)*amount*35)
    end
end

if CLIENT then hook.Add("SetupMove", "PPAlcohol.Stagger", A.StaggerMovement) end

