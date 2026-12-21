-- oink.industries
-- lua source: addons/pac3/lua/pac3/core/shared/entity_mutator.lua


local CLIENT=CLIENT
local SERVER=SERVER

if pac.emut then
 for _,ent in ents.Iterator()do
 if ent.pac_mutations then
 for _,mutator in pairs(ent.pac_mutations)do
 xpcall(pac.emut.RestoreMutations,function()end,mutator.Owner,mutator.ClassName,mutator.Entity)
end
 end
 end
end

local emut={}

pac.emut=emut

emut.registered_mutators={}

do

 emut.active_mutators={}

function emut.AddMutator(mutator)
emut.active_mutators[mutator]=mutator
 end

 function emut.RemoveMutator(mutator)
emut.active_mutators[mutator]=nil
 end

 function emut.RemoveMutatorsOwnedByEntity(ent)
if!ent.pac_mutations then return end

 for class_name,mutator in pairs(ent.pac_mutations)do
 emut.RemoveMutator(mutator)
ent.pac_mutations[class_name]=nil
 end
 end

 function emut.GetAllMutators()
local out={}

for _,mutator in pairs(emut.active_mutators)do
 table.insert(out,mutator)
end

 return out
 end
end

local function on_error(msg)

end

local suppress_send_to_server=false
local override_enabled=false

function emut.MutateEntity(owner,class_name,ent,...)
if!IsValid(owner)then owner=game.GetWorld()end
 assert(emut.registered_mutators[class_name],"invalid mutator ".. class_name)
if!IsValid(ent)then return end

 if hook.Run("PACMutateEntity",owner,ent,class_name,...)==false then
 return
 end










 ent.pac_mutations=ent.pac_mutations||{}

local mutator=ent.pac_mutations[class_name]

if!mutator then
 mutator=setmetatable({Entity=ent,Owner=owner},emut.registered_mutators[class_name])
mutator.original_state={mutator:StoreState()}
ent.pac_mutations[class_name]=mutator
 emut.AddMutator(mutator)
end


 mutator.Owner=owner
 mutator.current_state={...}

if!xpcall(mutator.Mutate,on_error,mutator,...)then
 mutator.current_state=nil
 emut.RestoreMutations(owner,class_name,ent)
return
 end

 if CLIENT&&!emut.registered_mutators[class_name].cvar:GetBool()then
 return false
 end

 if CLIENT&&owner==LocalPlayer()&&!suppress_send_to_server then
 net.Start("pac_entity_mutator")
net.WriteString(class_name)
net.WriteEntity(ent)
net.WriteBool(false)
mutator:WriteArguments(...)
net.SendToServer()
end











 return true
end

function emut.RestoreMutations(owner,class_name,ent)
if!IsValid(owner)then owner=game.GetWorld()end
 assert(emut.registered_mutators[class_name],"invalid mutator ".. class_name)
if!IsValid(ent)then ErrorNoHalt("entity is invalid")return end









 local mutator=ent.pac_mutations&&ent.pac_mutations[class_name]

if mutator then
 xpcall(mutator.Mutate,on_error,mutator,unpack(mutator.original_state))
ent.pac_mutations[class_name]=nil
 emut.RemoveMutator(mutator)
end

 do
 if!emut.registered_mutators[class_name].cvar:GetBool()then
 return false
 end
 end

 if CLIENT&&owner==LocalPlayer()&&!suppress_send_to_server then
 net.Start("pac_entity_mutator")
net.WriteString(class_name)
net.WriteEntity(ent)
net.WriteBool(true)
net.SendToServer()
end










end

function emut.Register(meta)

if Entity(1):IsValid()then
 for _,ent in ents.Iterator()do
 if ent.pac_mutations then
 for class_name,mutator in pairs(ent.pac_mutations)do
 if class_name==meta.ClassName then
 xpcall(emut.RestoreMutations,function()end,mutator.Owner,mutator.ClassName,mutator.Entity)
end
 end
 end
 end
 end

 meta.Mutate=meta.Mutate||function()end
 meta.StoreState=meta.StoreState||function()end

 function meta:Disable()
if self.disabled_state then return end

 local state={xpcall(self.StoreState,on_error,self)}
if state[1]then
 table.remove(state,1)
self.disabled_state=state
 override_enabled=true
 xpcall(emut.MutateEntity,on_error,self.Owner,self.ClassName,self.Entity,unpack(self.original_state))
override_enabled=false
 end
 end

 function meta:Enable()
if!self.disabled_state then return end

 xpcall(emut.MutateEntity,on_error,self.Owner,self.ClassName,self.Entity,unpack(self.disabled_state))

self.disabled_state=nil
 end

 function meta:__tostring()
return "mutator[".. self.ClassName .. "]".. "[".. tostring(self.Owner).. "]".. "[".. tostring(self.Entity).. "]"
end

 meta.__index=meta
 emut.registered_mutators[meta.ClassName]=meta

 do
 local name="pac_modifier_".. meta.ClassName

 local default=1

 if GAMEMODE&&GAMEMODE.FolderName&&!GAMEMODE.FolderName:lower():find("sandbox")then
 default=0
 end

 meta.cvar=CreateConVar(name,default,CLIENT&&{FCVAR_REPLICATED}||{FCVAR_ARCHIVE,FCVAR_REPLICATED})















end

 if meta.Update then
 timer.Create("pac_entity_mutator_".. meta.ClassName,meta.UpdateRate,0,function()

if!meta.cvar:GetBool()then return end

 for _,mutator in ipairs(emut.GetAllMutators())do
 if mutator.ClassName==meta.ClassName then
 if!xpcall(mutator.Update,on_error,mutator,unpack(mutator.current_state))then
 xpcall(emut.RestoreMutations,on_error,mutator.Owner,mutator.ClassName,mutator.Entity)
emut.RemoveMutator(mutator)
end
 end
 end
 end)
end
end
































































function emut.RemoveMutationsForPlayer(ply)
for _,mutator in ipairs(emut.GetAllMutators())do
 if mutator.Owner==ply then
 emut.RestoreMutations(mutator.Owner,mutator.ClassName,mutator.Entity)
end
 end
end

hook.Add("EntityRemoved","pac_entity_mutators_left",function(ent)
if!IsValid(ent)then return end
 if ent:IsPlayer()then
 if Player(ent:UserID())==NULL then
 emut.RemoveMutationsForPlayer(ent)
end
 else
 emut.RemoveMutatorsOwnedByEntity(ent)
end
end)

do
 net.Receive("pac_entity_mutator",function(len)
if!pac.IsEnabled()then return end

 local ply=net.ReadEntity()
if!ply:IsValid()then return end
 local class_name=net.ReadString()
local ent=net.ReadEntity()
if!ent:IsValid()then return end

 suppress_send_to_server=true

 xpcall(function()
if net.ReadBool()then
 emut.RestoreMutations(ply,class_name,ent)
else
 emut.MutateEntity(ply,class_name,ent,emut.registered_mutators[class_name].ReadArguments())
end
 end,on_error)

suppress_send_to_server=false
 end)
end

function emut.LoadMutators()
local files=file.Find("pac3/core/shared/entity_mutators/*.lua","LUA")

for _,name in pairs(files)do
 include("pac3/core/shared/entity_mutators/".. name)
end
end

emut.LoadMutators()
