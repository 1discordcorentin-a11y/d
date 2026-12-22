-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/bootstrap.lua
local B=PPDomainCommunications or {Loaded={},Loading={},Failed={}}
PPDomainCommunications=B
local paths={
    [44]="pp/communications/modules/chat/entry_shared.lua",
    [419]="pp/communications/modules/radio/entry_shared.lua",
    [649]="pp/communications/entries/defcon_shared.lua",
    [696]="pp/communications/modules/intercom/entry_shared.lua",
    [697]="pp/communications/modules/intercom/entry_server.lua",
    [1481]="pp/communications/modules/navigation/entry_shared.lua",
    [1594]="pp/communications/modules/view/entry_shared.lua",
    [1600]="pp/communications/modules/squads/entry_shared.lua",
}
function B.Load(id)
    if B.Loaded[id] then return true end
    if B.Loading[id] or B.Failed[id] then error("PP communications entry unavailable: "..tostring(id),0) end
    local path=paths[id]
    if not path then error("PP communications entry unknown: "..tostring(id),0) end
    B.Loading[id]=true
    local ok,result=pcall(include,path)
    B.Loading[id]=nil
    if not ok or result~=true then
        B.Failed[id]=true
        error("PP communications entry incomplete: "..path.." "..tostring(result),0)
    end
    B.Loaded[id]=true
    return true
end
return B

