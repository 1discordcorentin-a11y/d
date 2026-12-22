-- oink.industries
-- lua source: addons/pp_integrations/lua/sam/modules/pp_pills.lua
if SAM_LOADED then return end
if not sam or not sam.command or not sam.permissions then return end
if not PP or not PP.Pills then include("pp/integrations/modules/pills/sh_pills.lua") end
local P,command=PP.Pills,sam.command
local labels={use="Utiliser les transformations sur soi",apply="Appliquer une transformation",remove="Retirer une transformation de force"}
for key,permission in pairs(P.Permissions) do
    sam.permissions.add(permission,"Projet Patate","superadmin")
    if sam.permissions.set_name then sam.permissions.set_name(permission,labels[key]) end
end
command.set_category("Projet Patate")
local function occupied(name)
    for key,definition in pairs(command.get_commands()) do
        if key==name or definition.name==name then return true end
        for _,alias in ipairs(definition.aliases or {}) do if alias==name then return true end end
    end
    return false
end
local function choose(name)
    if not occupied(name) then return name end
    local alternative="pp_"..name
    if not occupied(alternative) then return alternative end
end
local function reply(actor,text)
    if IsValid(actor) and actor:IsPlayer() then sam.player.send_message(actor,text)
    elseif actor==nil or actor==NULL then MsgN("[PP Pills] "..text) end
end
P.CommandNames={apply=choose("pill"),remove=choose("unpill")}
if P.CommandNames.apply then
    command.new(P.CommandNames.apply)
        :SetPermission(P.Permissions.apply,"superadmin")
        :AddArg("player",{single_target=true})
        :AddArg("text",{hint="identifiant de la transformation"})
        :Help("Applique une transformation au joueur choisi, y compris si sa transformation actuelle est verrouillée.")
        :OnExecute(function(actor,targets,id)
            if not SERVER then return end
            local target=istable(targets) and targets[1] or targets
            local ok,reason=P.Apply(actor,target,id,true)
            if not ok then reply(actor,reason) return end
            reply(actor,"Transformation appliquée.")
        end)
        :End()
else ErrorNoHalt("[PP Pills] Commandes pill et pp_pill déjà utilisées.\n") end
if P.CommandNames.remove then
    command.new(P.CommandNames.remove)
        :SetPermission(P.Permissions.remove,"superadmin")
        :AddArg("player",{optional=true,single_target=true})
        :Help("Retire de force la transformation du joueur choisi. Sans cible : soi-même.")
        :OnExecute(function(actor,targets)
            if not SERVER then return end
            local target=istable(targets) and targets[1] or targets
            local ok,reason=P.Remove(actor,target,true,function(done,detail)
                reply(actor,done and "Transformation retirée." or detail)
            end)
            if not ok then reply(actor,reason) end
        end)
        :End()
else ErrorNoHalt("[PP Pills] Commandes unpill et pp_unpill déjà utilisées.\n") end

