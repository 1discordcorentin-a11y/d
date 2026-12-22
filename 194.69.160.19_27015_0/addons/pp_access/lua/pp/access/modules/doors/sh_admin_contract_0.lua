-- oink.industries
-- lua source: addons/pp_access/lua/pp/access/modules/doors/sh_admin_contract.lua
PPAccess=PPAccess or {}
local R={} PPAccess.AdminContract=R
local function core() return PP_Core and PP_Core.Critical end
local function uint(value,max) local C=core() return C and C.UInt(value) and value<=(max or 4294967295) end
local function str(value,max,empty) return isstring(value) and #value<=max and (empty or #value>0) end
local function writeText(value,width) net.WriteUInt(#value,width) if #value>0 then net.WriteData(value,#value) end end
local function writeHeader(ctx)
    net.WriteUInt(1,8) core().WriteActor(ctx.actor) net.WriteUInt(ctx.lease,32) net.WriteUInt(ctx.nonce,32)
end
local function validContext(ctx)
    local C=core()
    return istable(ctx) and C and C.ValidActor(ctx.actor) and uint(ctx.lease) and ctx.lease>0 and uint(ctx.nonce)
end
function R.Actor(p)
    local C=core()
    if not C or not IsValid(p) or not p:IsPlayer() then return end
    local actor=C.Actor(p)
    if C.ValidActor(actor) and actor.user_id==p:UserID() and actor.steam_id==p:SteamID64() then return table.Copy(actor) end
end
function R.IsActor(p,actor)
    local C=core() local current=R.Actor(p)
    if not current or not C.SameActor(actor,current) then return false end
    if SERVER then
        local id=Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(p)
        if (tonumber(id) or p:GetNWInt('PPChar_CharacterID',0))~=actor.character_id then return false end
    end
    return true
end
function R.ReadHeader(bits,reply)
    local C=core()
    if not C or not uint(bits,reply and 524000 or 131072) or bits<213 or net.ReadUInt(8)~=1 then return end
    local actor=C.ReadActor(bits-72) if not actor then return end
    local ctx={actor=actor,lease=net.ReadUInt(32),nonce=net.ReadUInt(32),header_bits=205+#actor.steam_id*8}
    if not validContext(ctx) or bits<ctx.header_bits or not reply and ctx.nonce==0 then return end
    return ctx
end
local function reader(bits,used)
    local r={left=bits-used}
    function r:UInt(width)
        if self.bad or self.left<width then self.bad=true return end
        self.left=self.left-width return net.ReadUInt(width)
    end
    function r:Text(width,max)
        local count=self:UInt(width)
        if not count or count>max or self.left<count*8 then self.bad=true return end
        self.left=self.left-count*8
        local value=count>0 and net.ReadData(count) or ''
        if not isstring(value) or #value~=count then self.bad=true return end
        return value
    end
    function r:Done() return not self.bad and self.left>=0 and self.left<=7 end
    return r
end
local function array(value,max,validate)
    if not istable(value) or #value>max then return false end
    for key,item in pairs(value) do if not uint(key,max) or key==0 or key>#value or not validate(item) then return false end end
    return true
end
local function validIDs(value)
    local seen={}
    return array(value,64,function(id)
        if not str(id,64) then return false end
        local clean=string.lower(string.Trim(id))
        if clean=='' or seen[clean] then return false end
        seen[clean]=true return true
    end)
end
function R.ValidRule(rule)
    if not istable(rule) or not str(rule.label,96,true) or not str(rule.code,24,true) or not str(rule.minGrade,64,true) or not uint(rule.minRank,100) then return false end
    for _,key in ipairs({'blocked','allowAll','allowEvents','forceDirect','generator'}) do if not isbool(rule[key]) then return false end end
    for _,key in ipairs({'branches','specializations','grades'}) do if not validIDs(rule[key]) then return false end end
    return true
end
function R.WriteRequest(action,ctx,rule)
    if not validContext(ctx) or ctx.nonce==0 or (action~='save' and action~='remove' and action~='close') or action=='save' and not R.ValidRule(rule) then return false end
    net.Start('pp_access_admin_'..action) writeHeader(ctx)
    if action=='save' then
        writeText(rule.label,7) writeText(rule.code,5)
        for _,key in ipairs({'blocked','allowAll','allowEvents','forceDirect','generator'}) do net.WriteBool(rule[key]) end
        for _,key in ipairs({'branches','specializations','grades'}) do net.WriteUInt(#rule[key],7) for _,id in ipairs(rule[key]) do writeText(id,7) end end
        writeText(rule.minGrade,7) net.WriteUInt(rule.minRank,7)
    end
    return true
end
function R.ReadRequest(action,bits,ctx)
    local r=reader(bits,ctx.header_bits)
    if action=='remove' or action=='close' then return r:Done() and {} or nil end
    if action~='save' then return end
    local rule={label=r:Text(7,96),code=r:Text(5,24)}
    for _,key in ipairs({'blocked','allowAll','allowEvents','forceDirect','generator'}) do local value=r:UInt(1) if value~=nil then rule[key]=value==1 end end
    for _,key in ipairs({'branches','specializations','grades'}) do
        local count=r:UInt(7) if not count or count>64 then return end
        rule[key]={} for i=1,count do local id=r:Text(7,64) if not id then return end rule[key][i]=id end
    end
    rule.minGrade=r:Text(7,64) rule.minRank=r:UInt(7)
    if r:Done() and R.ValidRule(rule) then return rule end
end
local function bounded(value)
    local nodes,seen=60000,{}
    local function visit(v,depth)
        nodes=nodes-1 if nodes<0 or depth>8 then return false end
        if isstring(v) then return #v<=4096 end
        if isnumber(v) then return v==v and v~=math.huge and v~=-math.huge end
        if isbool(v) then return true end
        if not istable(v) or seen[v] then return false end
        seen[v]=true
        for key,item in pairs(v) do if not (isstring(key) and #key<=128 or uint(key,65535)) or not visit(item,depth+1) then return false end end
        seen[v]=nil return true
    end
    return visit(value,0)
end
function R.ValidOpen(data)
    if not istable(data) or not bounded(data) or not str(data.id,256) or not str(data.class,128) or not uint(data.linkedCount,65535) or not R.ValidRule(data.rule) or not istable(data.catalogue) then return false end
    for _,key in ipairs({'branches','specializations','grades'}) do
        if not array(data.catalogue[key],4096,function(row) return istable(row) and str(row.id,64) and str(row.name,512,true) end) then return false end
    end
    return true
end
function R.WriteOpen(ctx,data)
    if not validContext(ctx) or ctx.nonce~=0 or not R.ValidOpen(data) then return false end
    local ok,raw=pcall(util.TableToJSON,data,false) if not ok or not str(raw,1048576) then return false end
    local packed,bytes=pcall(util.Compress,raw) if not packed or not str(bytes,63000) then return false end
    net.Start('pp_access_admin_open') writeHeader(ctx) net.WriteUInt(#bytes,16) net.WriteData(bytes,#bytes) return true
end
function R.ReadOpen(bits,ctx)
    if ctx.nonce~=0 then return end
    local r=reader(bits,ctx.header_bits) local count=r:UInt(16)
    if not count or count<1 or count>63000 or r.left<count*8 then return end
    local bytes=net.ReadData(count) r.left=r.left-count*8
    if not r:Done() or not isstring(bytes) or #bytes~=count then return end
    local ok,raw=pcall(util.Decompress,bytes,1048576) if not ok or not str(raw,1048576) then return end
    local parsed,data=pcall(util.JSONToTable,raw)
    if parsed and R.ValidOpen(data) then return data end
end
function R.WriteResult(ctx,applied,terminal,message)
    if not validContext(ctx) or ctx.nonce==0 or not isbool(applied) or not isbool(terminal) or not str(message,512) then return false end
    net.Start('pp_access_admin_result') writeHeader(ctx) net.WriteBool(applied) net.WriteBool(terminal) writeText(message,10) return true
end
function R.ReadResult(bits,ctx)
    if ctx.nonce==0 then return end
    local r=reader(bits,ctx.header_bits) local applied,terminal=r:UInt(1),r:UInt(1) local message=r:Text(10,512)
    if r:Done() and applied~=nil and terminal~=nil and str(message,512) then return applied==1,terminal==1,message end
end

