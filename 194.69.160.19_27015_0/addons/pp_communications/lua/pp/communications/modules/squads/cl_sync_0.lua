-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/cl_sync.lua
local S,C=SquadSystem,PP_Core.Critical
function S.RequestCatalog() return C.Request(16,'missing',{}) end
C.RegisterClient(5,function(f,records)
    if not C.ValidateTyped(5,records) then return false end
    local cache,old={},S.Cache
    for _,r in ipairs(records) do
        cache[r[1]]=setmetatable({id=r[1],name=r[2],public=r[3],ppManaged=r[4],ppBranchID=r[5],members={}},S.SquadObj)
    end
    S.Cache=cache S.CatalogReady=true
    for id,squad in pairs(cache) do if not old[id] then hook.Run('SquadSystem.Client.SquadCreated',squad) end end
    if S.CreateSideboard then S:CreateSideboard() end
    hook.Run('SquadSystem.CatalogUpdated',cache)
    return true
end)

