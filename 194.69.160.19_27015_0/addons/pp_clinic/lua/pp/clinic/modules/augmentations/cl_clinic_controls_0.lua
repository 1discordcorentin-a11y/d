-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/cl_clinic_controls.lua
local A=PP_Augmentations
if not PP.UI or not PP.UI.Loaded then include("pp/interface/modules/panels/bootstrap.lua") end
local UI=PP.UI

local function reuseImplants(driver,entries,materials)
    for slot,old in pairs(driver.Entries) do
        if not entries[slot] or entries[slot].model~=old.model or not IsValid(driver.Models[slot]) then return false end
    end
    for slot in pairs(entries) do if not driver.Entries[slot] then return false end end
    for index,record in pairs(driver.Materials) do if materials[index]~=record.applied then return false end end
    for index in pairs(materials) do if not driver.Materials[index] then return false end end
    for slot,entry in pairs(entries) do
        local model,old=driver.Models[slot],driver.Entries[slot]
        if old.hide~=entry.hide then A.SetLimbCover(model,entry.hide) end
        if old.skin~=entry.skin then model:SetSkin(math.Clamp(entry.skin,0,math.max(0,model:SkinCount()-1))) end
        if old.color.r~=entry.color.r or old.color.g~=entry.color.g or old.color.b~=entry.color.b then model:SetColor(entry.color) end
    end
    driver.Entries=entries
    return true
end

function A.CreatePreviewVisual(ent)
    local driver=UI.ModelAttachments(ent,{
        restore=A.RestoreLimbBones,
        configure=function(model,entry) A.SetLimbCover(model,entry.hide) end,
        hide=function(entity,entries,models)
            local slots={}
            for slot,entry in pairs(entries) do if IsValid(models[slot]) then slots[slot]=entry.hide or 0 end end
            A.HideLimbBones(entity,slots)
        end,
        visible=function(entry) return (entry.hide or 0)<3 end
    })
    local visual={Entity=ent,Implants={},PreviewData={slots={}}}
    function visual:ClearImplants() driver:Clear() self.Implants={} end
    function visual:SetupAugmentations(data)
        data=A.AllowedData(data,self.Entity)
        self.PreviewData=table.Copy(data)
        local entries,materials={},{}
        for slot=1,4 do
            local value=data.slots[tostring(slot)]
            local def=value and A.GetDefinition(slot,value.id)
            if not def or not isstring(def.Model) then continue end
            local col=value.color or color_white
            entries[slot]={model=def.Model,skin=value.skin or 0,hide=value.hide or 0,color=Color(col.r,col.g,col.b)}
        end
        local def=A.Items[6][data.eyes]
        local mat=def and def.EyeMaterial
        if istable(mat) then mat=mat[data.eyeVariant or 1] or mat[1] end
        if IsValid(self.Entity) and isstring(mat) then
            for index,path in ipairs(self.Entity:GetMaterials()) do
                if path:find("/eyeball_",1,true) then materials[index-1]=mat end
            end
        end
        if not reuseImplants(driver,entries,materials) then driver:Set(entries,materials) end
        self.Implants=driver.Models
    end
    function visual:PreDrawModel() driver:PreDraw() end
    function visual:PostDrawModel() driver:PostDraw() end
    return visual
end
function A.BindClinicPreview(panel)
    function panel:SetupAugmentations(data)
        local ent=self:GetEntity() if not IsValid(ent) then return end
        if self.Visual and self.Visual.Entity~=ent then self.Visual:ClearImplants() self.Visual=nil end
        self.Visual=self.Visual or A.CreatePreviewVisual(ent)
        self.Visual:SetupAugmentations(data)
        self.Implants=self.Visual.Implants
    end
end

