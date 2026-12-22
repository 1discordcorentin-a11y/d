-- oink.industries
-- lua source: addons/pp_lvs/lua/pp/lvs/modules/quality/entries/client/cl_pp_lvs_occupants.lua
PPLVSOccupants = PPLVSOccupants or {}
local O = PPLVSOccupants
O.Wrappers = O.Wrappers or setmetatable({}, {__mode="k"})
function O.Sync(model, ply)
    if not IsValid(model) or not IsValid(ply) then return end
    if PP_Augmentations and PP_Augmentations.AttachVehicleLimbs then PP_Augmentations.AttachVehicleLimbs(model,ply) end
    if model.PPOccupant == ply and (model.PPNextAppearance or 0) > CurTime() then return end
    model.PPOccupant, model.PPNextAppearance = ply, CurTime()+.2
    model:SetSkin(ply:GetSkin())
    for _, group in ipairs(ply:GetBodyGroups()) do
        model:SetBodygroup(group.id, ply:GetBodygroup(group.id))
    end
    model:SetColor(ply:GetColor())
    model:SetMaterial(ply:GetMaterial())
    for index=0,#model:GetMaterials()-1 do model:SetSubMaterial(index,ply:GetSubMaterial(index)) end
    model.GetPlayerColor=function() return IsValid(ply) and ply:GetPlayerColor() or Vector(1,1,1) end
end
function O.Patch(def)
    if not istable(def) or not isfunction(def.CreatePlayerModel) or O.Wrappers[def.CreatePlayerModel] then return end
    local original=def.CreatePlayerModel
    local wrapper=function(self,ply,name,...)
        if IsValid(ply) and self._PlayerModels then
            local old=self._PlayerModels[name]
            if IsValid(old) and old:GetModel()~=ply:GetModel() then old:Remove() end
        end
        local model=original(self,ply,name,...)
        O.Sync(model,ply)
        return model
    end
    O.Wrappers[wrapper]=true
    def.CreatePlayerModel=wrapper
end
local function install()
    for class,row in pairs(scripted_ents.GetList()) do
        if class:StartWith("lvs_") or class:StartWith("sw_") then O.Patch(row.t) end
    end
    for _,ent in ipairs(ents.GetAll()) do if ent.LVS then O.Patch(ent:GetTable()) end end
end
hook.Add("OnEntityCreated","PPLVS.OccupantAppearance",function(ent)
    timer.Simple(0,function()
        if IsValid(ent) and ent.LVS then

            local def=ent:GetTable()
            if not def.CreatePlayerModel then def.CreatePlayerModel=ent.CreatePlayerModel end
            O.Patch(def)
        end
    end)
end)
hook.Add("InitPostEntity","PPLVS.OccupantAppearance",install)
hook.Add("OnReloaded","PPLVS.OccupantAppearance",install)
timer.Create("PPLVS.OccupantAppearance",2,0,install)

return true

