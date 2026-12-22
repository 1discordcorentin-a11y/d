-- oink.industries
-- lua source: addons/pp_equipment/lua/pp/equipment/modules/police/search/sh_context.lua
PPFouille=PPFouille or {}
PPFouille.Context=PPFouille.Context or {}
local R=PPFouille.Context
local function core() return PP_Core and PP_Core.Critical end
local function uint(value,max) local C=core() return C and C.UInt(value) and value<=(max or 4294967295) end
local function str(value,max,empty) return isstring(value) and #value<=max and (empty or #value>0) end
local function class(value) return str(value,128) and not value:find('[%c]') end
local function writeText(value,width) net.WriteUInt(#value,width) if #value>0 then net.WriteData(value,#value) end end
function R.Actor(p)
    local C=core()
    if not C or not IsValid(p) or not p:IsPlayer() then return end
    local a=C.Actor(p)
    if C.ValidActor(a) and a.user_id==p:UserID() and a.steam_id==p:SteamID64() then return table.Copy(a) end
end
function R.IsActor(p,a)
    local C=core() local current=R.Actor(p)
    if not current or not C.SameActor(current,a) then return false end
    if SERVER then
        local id=Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(p)
        if (tonumber(id) or p:GetNWInt('PPChar_CharacterID',0))~=a.character_id then return false end
    end
    return true
end
function R.Resolve(a)
    local C=core()
    if not C or not C.ValidActor(a) then return end
    local p=C.FindPlayer(a.user_id,a.steam_id)
    if R.IsActor(p,a) then return p end
end
function R.Same(a,b)
    local C=core()
    return C and a and b and a.lease==b.lease and C.SameActor(a.actor,b.actor) and C.SameActor(a.target,b.target) or false
end
local function valid(ctx)
    local C=core()
    return istable(ctx) and C and C.ValidActor(ctx.actor) and C.ValidActor(ctx.target) and uint(ctx.lease) and ctx.lease>0 and uint(ctx.nonce)
end
local function writeHeader(ctx)
    local C=core()
    net.WriteUInt(1,8) C.WriteActor(ctx.actor) C.WriteActor(ctx.target) net.WriteUInt(ctx.lease,32) net.WriteUInt(ctx.nonce,32)
end
function R.ReadHeader(bits,reply)
    local C=core()
    if not C or not uint(bits,reply and 524000 or 8192) or bits<354 or net.ReadUInt(8)~=1 then return end
    local a=C.ReadActor(bits-72) if not a then return end
    local used=141+#a.steam_id*8
    local target=C.ReadActor(bits-used-64) if not target then return end
    local ctx={actor=a,target=target,lease=net.ReadUInt(32),nonce=net.ReadUInt(32),header_bits=338+(#a.steam_id+#target.steam_id)*8}
    if valid(ctx) and bits>=ctx.header_bits and (reply or ctx.nonce>0) then return ctx end
end
local function reader(bits,used)
    local r={left=bits-used}
    function r:UInt(width)
        if self.bad or self.left<width then self.bad=true return end
        self.left=self.left-width return net.ReadUInt(width)
    end
    function r:Text(width,max,empty)
        local count=self:UInt(width)
        if not count or count>max or self.left<count*8 then self.bad=true return end
        self.left=self.left-count*8 local value=count>0 and net.ReadData(count) or ''
        if not str(value,max,empty) or #value~=count then self.bad=true return end
        return value
    end
    function r:Done() return not self.bad and self.left>=0 and self.left<=7 end
    return r
end
function R.WriteRequest(action,ctx,value)
    if not valid(ctx) or ctx.nonce==0 or action~='Remove' and action~='Close' or action=='Remove' and not class(value) then return false end
    net.Start('PPFouille.'..action) writeHeader(ctx)
    if action=='Remove' then writeText(value,8) end
    return true
end
function R.ReadRequest(action,bits,ctx)
    local r=reader(bits,ctx.header_bits)
    if action=='Close' then return r:Done() and true or nil end
    if action~='Remove' then return end
    local value=r:Text(8,128,false)
    if r:Done() and class(value) then return value end
end
function R.ValidSnapshot(data)
    if not istable(data) or not str(data.name,512,true) or not istable(data.entries) or #data.entries>128 then return false end
    if data.body~=nil and (not uint(data.body,65535) or data.body<1) then return false end
    for key in pairs(data) do if key~='name' and key~='entries' and key~='body' then return false end end
    local seen={}
    for key,row in pairs(data.entries) do
        if not uint(key,128) or key==0 or key>#data.entries or not istable(row) or not class(row.class)
            or not str(row.name,512,true) or not isbool(row.protected) or seen[row.class] then return false end
        for field in pairs(row) do if field~='class' and field~='name' and field~='protected' then return false end end
        seen[row.class]=true
    end
    return true
end
local function boundedJSON(raw)
    local depth,tokens,quoted,escaped=0,0,false,false
    for i=1,#raw do
        local ch=raw:byte(i)
        if quoted then
            if escaped then escaped=false elseif ch==92 then escaped=true elseif ch==34 then quoted=false end
        elseif ch==34 then quoted=true
        elseif ch==123 or ch==91 then depth=depth+1 tokens=tokens+1 if depth>4 then return false end
        elseif ch==125 or ch==93 then depth=depth-1 if depth<0 then return false end
        elseif ch==44 or ch==58 then tokens=tokens+1 end
        if tokens>4096 then return false end
    end
    return not quoted and depth==0
end
function R.WriteOpen(ctx,kind,data)
    if not valid(ctx) then return false end
    if kind=='error' then
        if not str(data,512) then return false end
        net.Start('PPFouille.Open') writeHeader(ctx) net.WriteBool(true) writeText(data,10) return true
    end
    if kind~='snapshot' or not R.ValidSnapshot(data) then return false end
    local ok,raw=pcall(util.TableToJSON,data,false)
    if not ok or not str(raw,524288) then return false end
    local packed,bytes=pcall(util.Compress,raw)
    if not packed or not str(bytes,63000) then return false end
    net.Start('PPFouille.Open') writeHeader(ctx) net.WriteBool(false) net.WriteUInt(#bytes,16) net.WriteData(bytes,#bytes) return true
end
function R.ReadOpen(bits,ctx)
    local r=reader(bits,ctx.header_bits) local kind=r:UInt(1)
    if kind==1 then local message=r:Text(10,512,false) if r:Done() and message then return 'error',message end return end
    if kind~=0 then return end
    local bytes=r:UInt(16)
    if not bytes or bytes<1 or bytes>63000 or r.left<bytes*8 or r.left>bytes*8+7 then return end
    local packed=net.ReadData(bytes) r.left=r.left-bytes*8
    if not str(packed,63000) or #packed~=bytes or not r:Done() then return end
    local ok,raw=pcall(util.Decompress,packed,524288)
    if not ok or not str(raw,524288) or not boundedJSON(raw) then return end
    local parsed,data=pcall(util.JSONToTable,raw,false,true)
    if parsed and R.ValidSnapshot(data) then return 'snapshot',data end
end
function R.WriteClose(ctx)
    if not valid(ctx) then return false end
    net.Start('PPFouille.Close') writeHeader(ctx) return true
end
function R.ReadClose(bits,ctx) return reader(bits,ctx.header_bits):Done() end

