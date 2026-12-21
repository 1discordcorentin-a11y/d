-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/shared/entity_mutators/model.lua
local MUTATOR={}

MUTATOR.ClassName="model"
MUTATOR.UpdateRate=0.25

local CL_MODEL_ONLY=CreateConVar("pac_cl_mdls","0",CLIENT&&{FCVAR_REPLICATED}||{FCVAR_ARCHIVE,FCVAR_REPLICATED},"Use CL models instead of serverside models.")

local function fixLP(ent)
if!CL_MODEL_ONLY:GetBool()then return end

 if ent~=LocalPlayer()then return end
 local original=ent:GetPredictable()
ent:SetPredictable(!original)
ent:SetPredictable(original)
end

function MUTATOR:WriteArguments(path)
net.WriteString(tostring(path))
net.WriteString(self.Entity:GetModel()||"")
end

function MUTATOR:ReadArguments()
local path=net.ReadString()
local svmodel=net.ReadString()
return path,svmodel
end

function MUTATOR:Update(val)

if!self.actual_model||!IsValid(self.Entity)then return end

 if self.Entity:GetModel():lower()~=self.actual_model:lower()then
 self.Entity:SetModel(self.actual_model)
fixLP(self.Entity)
end
end

function MUTATOR:StoreState()
return self.Entity:GetModel()
end

























function MUTATOR:Mutate(path,svmodel)
self.Entity.pac_sv_model=svmodel
 path=path||""

if path:find("^http")then













 local ent_str=tostring(self.Entity)
pac.DownloadMDL(path,function(mdl_path)
if!self.Entity:IsValid()then
 pac.Message("cannot set model ",mdl_path," on ",ent_str,': entity became invalid')
return
 end





 if CL_MODEL_ONLY:GetBool()then
 if self.Entity:IsPlayer()then
 do
 self.Entity:SetModel(mdl_path)
fixLP(self.Entity)
end
 else
 self.Entity:SetModel(mdl_path)
end
 else
 self.Entity:SetModel(mdl_path)
end

 self.Entity.pac_modified_model=mdl_path
 self.actual_model=mdl_path

 end,function(err)
pac.Message(err)
end,self.Owner)
else
 if path:EndsWith(".mdl")then
 self.Entity:SetModel(path)
fixLP(self.Entity)
self.Entity.pac_modified_model=nil

 if self.Owner:IsPlayer()&&path:lower()~=self.Entity:GetModel():lower()then
 self.Owner:ChatPrint('[PAC3] ERROR: '.. path .. " is not a valid model on the server.")
else
 self.actual_model=path
 end
 else
 local translated=player_manager.TranslatePlayerModel(path)
self.Entity:SetModel(translated)
fixLP(self.Entity)
self.actual_model=translated
 self.Entity.pac_modified_model=nil
 end
 end
end

 do
 local forceRetries={}
local function forceModel(ent,mdl)
if!mdl then
 mdl=ent:GetModel()
end

 ent:InvalidateBoneCache()
ent:SetModel(mdl)
ent:InvalidateBoneCache()
end

 local function renderRagdoll(rag)
if rag.pac_modified_model then
 rag:SetModel(rag.pac_modified_model)

if forceRetries[rag]then
 rag:InvalidateBoneCache()
end
 end

 rag:DrawModel()
end

 hook.Add("NetworkEntityCreated","Pac_ModelMutatorCL",function(rag)
if!CL_MODEL_ONLY:GetBool()then return end

 local class=rag:GetClass()
if!string.find(class,"HL2MPRagdoll")then return end

 local ply=rag:GetRagdollOwner()
if!IsValid(ply)||!ply:IsPlayer()then return end

 local model=ply.pac_modified_model
 if!model then return end

 rag.pac_modified_model=model
 forceModel(rag,model)
forceRetries[rag]=50

 rag.RenderOverride=renderRagdoll
 end)

local function retryModelFix()
for rag,retry in pairs(forceRetries)do
 if rag:IsValid()&&retry>0 then
 forceRetries[rag]=retry - 1

 forceModel(rag)
elseif forceRetries[rag]then
 forceRetries[rag]=nil
 end
 end
 end
 hook.Add("Think","Pacific_ModelMutator",retryModelFix)

hook.Add("NotifyShouldTransmit","PAC_ModelMutator",function(ply,shouldtransmit)
if!shouldtransmit then return end
 if!CL_MODEL_ONLY:GetBool()then return end
 if!IsValid(ply)then return end
 if!ply:IsPlayer()then return end

 local mdl=ply.pac_modified_model
 if!mdl then return end

 if!shouldtransmit then
 if ply~=LocalPlayer()then
 timer.Remove("pac_fixdormancy_".. ply:SteamID())
end

 return
 end

 if ply==LocalPlayer()then
 forceModel(ply,mdl)
forceRetries[ply]=20
 else
 timer.Create("pac_fixdormancy_".. ply:SteamID(),0.2,1,function()
if!IsValid(ply)then return end

 forceModel(ply,mdl)
forceRetries[ply]=50
 end)
end
 end)
end

pac.emut.Register(MUTATOR)
