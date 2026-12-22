-- oink.industries
-- lua source: addons/pp_consumables/lua/pp/consumables/modules/cooking/sh_cooking.lua
local K=PPCooking
function K.Recipe(id)
    for _,recipe in ipairs(K.Config.Recipes) do if recipe.id==id then return recipe end end
end
function K.IsPot(ent)
    return IsValid(ent) and (ent:GetClass()=="pp_cooking_pot" or ent:GetClass()=="pp_cooking_snacks")
end
function K.Allowed(ply,ent,recipe)
    if not PPAlcohol or not K.IsPot(ent) or not PPAlcohol.IsReady(ply) or ply:InVehicle()
        or (ply.GetDreamID and ply:GetDreamID()~=0) then return false end
    if ent:GetClass()=="pp_cooking_snacks" then
        return PPAlcohol.IsBartender(ply) and (not recipe or recipe.snack==true)
    end
    return true
end
function K.CanUse(ply,ent,recipe)
    return K.Allowed(ply,ent,recipe) and PPAlcohol.Near(ply,ent)
        and not util.TraceLine({start=ply:GetShootPos(),endpos=ent:WorldSpaceCenter(),filter={ply,ent},mask=MASK_SOLID}).Hit
end
local function register(class,name,food)
    local E={Type="anim",Base="base_anim",PrintName=name,Category="Projet Patate",
        Spawnable=not food,AdminOnly=false,RenderGroup=RENDERGROUP_OPAQUE,DoNotDuplicate=food}
    function E:Initialize()
        if not SERVER then return end
        self:SetModel(food and (self.PPCookingModel or "models/foodnhouseholditems/pretzel.mdl") or K.Config.PotModel)
        self:PhysicsInit(SOLID_VPHYSICS) self:SetMoveType(MOVETYPE_VPHYSICS) self:SetSolid(SOLID_VPHYSICS)
        self:SetUseType(SIMPLE_USE)
        local phys=self:GetPhysicsObject()
        if IsValid(phys) then phys:Wake() if not food then phys:EnableMotion(false) end end
    end
    function E:SpawnFunction(ply,tr)
        if food or not tr.Hit or not PPAlcohol or not PPAlcohol.IsStaff(ply) then return end
        local ent=ents.Create(class)
        if not IsValid(ent) then return end
        ent:SetPos(tr.HitPos+tr.HitNormal*8) ent:SetAngles(Angle(0,ply:EyeAngles().y,0))
        ent:Spawn() ent:Activate()
        if ent.CPPISetOwner then ent:CPPISetOwner(ply) end
        return ent
    end
    function E:Use(ply)
        if not SERVER or not PPAlcohol then return end
        if food then PPAlcohol.UseInteraction(ply) else K.Open(ply,self) end
    end
    function E:OnDuplicated()
        if not SERVER then return end
        self.PPCookingServing=nil self.PPCookingBusy=nil
        self:SetNWFloat("PPCooking.ReadyAt",0)
    end
    function E:Draw()
        self:DrawModel()
        if not food or self:GetNWString("PPCooking.Recipe","")~="calamari" then return end

        if not IsValid(self.PPFoodRing) then
            self.PPFoodRing=ClientsideModel("models/foodnhouseholditems/donut.mdl",RENDERGROUP_OTHER)
            if not IsValid(self.PPFoodRing) then return end
            self.PPFoodRing:SetNoDraw(true) self.PPFoodRing:SetModelScale(.28,0)
        end
        local ring=self.PPFoodRing
        local r,g,b=render.GetColorModulation() render.SetColorModulation(.9,.65,.3)
        for i=1,7 do
            local angle=i*math.pi/3
            local at=i==7 and Vector(0,0,2) or Vector(math.cos(angle)*3,math.sin(angle)*3,1.5)
            ring:SetPos(self:LocalToWorld(at)) ring:SetAngles(self:GetAngles()) ring:DrawModel()
        end
        render.SetColorModulation(r,g,b)
    end
    function E:OnRemove() if CLIENT and IsValid(self.PPFoodRing) then self.PPFoodRing:Remove() end end
    scripted_ents.Register(E,class)
end
register("pp_cooking_snacks","Casserole à snacks Spirits",false)
register("pp_cooking_pot","Casserole de cuisine libre",false)
register("pp_cooking_food","Plat préparé",true)

