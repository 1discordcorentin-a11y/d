-- oink.industries
-- lua source: lua/autorun/gmodrp_join_health.lua
if SERVER then AddCSLuaFile() end
local fields={'Money','Coins','PlayerCraftsInventory','PlayerRecipes','PlayerModels','OwnedApparel','mb_products'}
local function shape(value)
    return {present=value~=nil, count=istable(value) and table.Count(value) or nil}
end

if CLIENT then
    net.Receive('GmodRPJoin.HealthRequest',function()
        local token=net.ReadUInt(32)
        local pl=LocalPlayer()
        if not IsValid(pl) or not pl.GetNetVar then return end
        local state={vars={},inventory=pl.InventoryID~=nil,
            igs=pl.GetIGSVar and pl:GetIGSVar('igs_balance')~=nil or false}
        for _,name in ipairs(fields) do state.vars[name]=shape(pl:GetNetVar(name)) end
        local json=util.TableToJSON(state)
        net.Start('GmodRPJoin.HealthReply')
        net.WriteUInt(token,32)
        net.WriteUInt(#json,12)
        net.WriteData(json,#json)
        net.SendToServer()
    end)
    return
end

util.AddNetworkString('GmodRPJoin.HealthRequest')
util.AddNetworkString('GmodRPJoin.HealthReply')
local enabled=CreateConVar('gmodrp_join_monitor','1',FCVAR_NONE,'Check initial data delivery without changing player data')
local pending=setmetatable({},{__mode='k'})
local sequence=0
local function save(row)
    row.time=os.date('!%Y-%m-%dT%H:%M:%SZ')
    -- GMod DATA permits .json but not .jsonl; each line is one JSON record.
    local path='gmodrp_join_health.json'
    if file.Size(path,'DATA')>2097152 then file.Write(path,'') end
    file.Append(path,util.TableToJSON(row)..'\n')
end
local function probe(pl,age)
    if not enabled:GetBool() or not IsValid(pl) or pl:IsBot() then return end
    sequence=sequence+1
    local token=sequence
    pending[pl]={token=token,age=age}
    net.Start('GmodRPJoin.HealthRequest') net.WriteUInt(token,32) net.Send(pl)
    timer.Simple(15,function()
        if IsValid(pl) and pending[pl] and pending[pl].token==token then
            save({userid=pl:UserID(),age=age,status='no_client_reply',sync=pl.GmodRPJoinSync})
            pending[pl]=nil
        end
    end)
end
hook.Add('PlayerInitialSpawn','GmodRPJoin.Health',function(pl)
    pl.GmodRPJoinEventCount=0
    for _,age in ipairs({20,60,120}) do timer.Simple(age,function()probe(pl,age)end) end
end)
hook.Add('PlayerEntityCreated','GmodRPJoin.Health',function(pl)
    pl.GmodRPJoinEventCount=(pl.GmodRPJoinEventCount or 0)+1
end)
hook.Add('PlayerDisconnected','GmodRPJoin.Health',function(pl)pending[pl]=nil end)
concommand.Add('gmodrp_join_check',function(caller)
    if IsValid(caller) then return end
    for _,pl in ipairs(player.GetHumans()) do probe(pl,0) end
end)
net.Receive('GmodRPJoin.HealthReply',function(bits,pl)
    if bits<44 or bits>32768 then return end
    local token,size=net.ReadUInt(32),net.ReadUInt(12)
    local request=pending[pl]
    if not request or token~=request.token or size*8+44~=bits then return end
    local state=util.JSONToTable(net.ReadData(size))
    if not istable(state) or not istable(state.vars) then return end
    pending[pl]=nil
    local missing,mismatches={},{}
    for _,name in ipairs(fields) do
        local expected=shape(pl:GetNetVar(name))
        local actual=state.vars[name]
        if expected.present then
            if not istable(actual) or actual.present~=true then missing[#missing+1]=name
            elseif expected.count~=nil and expected.count~=actual.count then mismatches[#mismatches+1]=name end
        end
    end
    if pl.Inventory and state.inventory~=true then missing[#missing+1]='ItemStore' end
    if pl.GetIGSVar and pl:GetIGSVar('igs_balance')~=nil and state.igs~=true then missing[#missing+1]='IGS balance' end
    local row={userid=pl:UserID(),age=request.age,events=pl.GmodRPJoinEventCount,
        dataLoaded=pl:GetVar('DataLoaded')==true,missing=missing,countMismatch=mismatches,sync=pl.GmodRPJoinSync}
    local synced=row.sync and row.sync.acked and row.sync.errors==0 and row.sync.timeouts==0
    row.status=(#missing==0 and #mismatches==0 and row.dataLoaded and row.events==1 and synced) and 'ok' or 'check'
    save(row)
    if row.status~='ok' then
        print(string.format('[GmodRPJoinHealth] uid=%d age=%d dataLoaded=%s missing=%s countMismatch=%s',
            pl:UserID(),request.age,tostring(row.dataLoaded),table.concat(missing,','),table.concat(mismatches,',')))
    end
end)

