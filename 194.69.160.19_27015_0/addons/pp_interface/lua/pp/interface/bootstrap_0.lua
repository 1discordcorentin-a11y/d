-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/bootstrap.lua
local B=PPDomainInterface or {Loaded={},Loading={},Failed={}}
PPDomainInterface=B
if SERVER and not B.ClientEntriesSent then
    AddCSLuaFile("pp/interface/modules/afk_system/client/cl_status.lua")
    B.ClientEntriesSent=true
end
local paths={
    [69]="pp/interface/modules/scoreboard/entry_shared.lua",
    [277]="pp/interface/modules/afk_system/client/cl_status.lua",
    [504]="pp/interface/modules/arrival/entry_shared.lua",
    [611]="pp/interface/modules/announcements/shared/sh_center_messages.lua",
    [631]="pp/interface/modules/hud/entry_shared.lua",
    [632]="pp/interface/modules/hud/shared/sh_pp_connection_visibility.lua",
    [633]="pp/interface/modules/hud/shared/sh_pp_staff_npc_positions.lua",
    [705]="pp/interface/modules/cinematic/entry_shared.lua",
    [1585]="pp/interface/modules/camera/cl_thirdperson.lua",
    [1660]="pp/interface/modules/panels/entry_shared.lua",
}
function B.Load(id)
    if B.Loaded[id] then return true end
    if B.Loading[id] or B.Failed[id] then error("PP interface entry unavailable: "..tostring(id),0) end
    local path=paths[id]
    if not path then error("PP interface entry unknown: "..tostring(id),0) end
    B.Loading[id]=true
    local ok,result=pcall(include,path)
    B.Loading[id]=nil
    if not ok or result~=true then
        B.Failed[id]=true
        error("PP interface entry incomplete: "..path.." "..tostring(result),0)
    end
    B.Loaded[id]=true
    return true
end
return B

