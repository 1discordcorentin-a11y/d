-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/runtime/sh_member_marker_codec.lua
local M={UserInfo="pp_squad_markers_wire"}
local floor,abs,frexp,ldexp=math.floor,math.abs,math.frexp,math.ldexp
local byte,char,sub=string.byte,string.char,string.sub
local fractionBits=8388608
local maxUInt=4294967295
local prefix,positionDelta,positionDeltaTime,positionDeltaSparse="\1","\2","\3","\4"
local digits={}
for i=0,99 do digits[i]=string.format("%02d",i) end

local function writeUInt(n)
    local out=""
    while n>=128 do
        out=out..char(n%128+128)
        n=floor(n/128)
    end
    return out..char(n)
end

local function readUInt(s,pos)
    local n,m=0,1
    for i=pos,pos+4 do
        local b=byte(s,i)
        if not b then return end
        n=n+(b%128)*m
        if b<128 then
            if n<=maxUInt then return n,i+1 end
            return
        end
        m=m*128
    end
end

local function writeFloat(n)
    local sign=n<0 and 128 or 0
    local m,e=frexp(abs(n))
    local bits
    if n==0 then bits=0
    elseif e < -125 then bits=ldexp(abs(n),149)
    else bits=(e+125)*fractionBits+ldexp(m,24) end
    return char(bits%256,floor(bits/256)%256,floor(bits/65536)%256,floor(bits/16777216)+sign)
end

local function readFloat(s,pos)
    local a,b,c,d=byte(s,pos,pos+3)
    if not d then return end
    local bits=a+256*b+65536*c+16777216*(d%128)
    local exponent=floor(bits/fractionBits)
    if exponent==255 then return end
    local fraction=bits%fractionBits
    local n=exponent==0 and ldexp(fraction,-149) or ldexp(fraction+fractionBits,exponent-150)
    return d>=128 and -n or n,pos+4
end

local function encodeSteam(id)
    local parts={char(#id)}
    for i=1,#id,2 do parts[#parts+1]=char(tonumber(sub(id,i,i+1))) end
    return table.concat(parts)
end

local function decodeSteam(s,pos)
    local length=byte(s,pos)
    if not length or length<1 or length>20 then return end
    local parts={}
    for i=1,length,2 do
        pos=pos+1
        local b=byte(s,pos)
        if not b or b>99 then return end
        if i==length then
            if b>9 then return end
            parts[#parts+1]=sub(digits[b],2)
        else
            parts[#parts+1]=digits[b]
        end
    end
    return table.concat(parts),pos+1
end

function M.Encode(value)
    local rows=value.members
    local epoch=rows[1] and rows[1][1] or 0
    local at=string.format("%.17g",value.at)
    local parts={prefix,char(value.shared and 1 or 0,#rows,#at),at,writeUInt(epoch)}
    for _,row in ipairs(rows) do
        if row[1]~=epoch then return end
        local vector=Vector(row[6],row[7],row[8])
        if abs(vector.x)==math.huge or abs(vector.y)==math.huge or abs(vector.z)==math.huge then return end
        parts[#parts+1]=writeUInt(row[2])..encodeSteam(row[3])..writeUInt(row[4])..writeUInt(row[5])
            ..writeFloat(vector.x)..writeFloat(vector.y)..writeFloat(vector.z)
    end
    return table.concat(parts)
end

function M.SameRoster(previous,current)
    if not previous or #previous~=#current then return false end
    for i,row in ipairs(current) do
        local known=previous[i]
        for field=1,5 do if known[field]~=row[field] then return false end end
    end
    return true
end

local doubleFractionBits,wordBits=4503599627370496,4294967296

local function writeWord(word)
    return char(word%256,floor(word/256)%256,floor(word/65536)%256,floor(word/16777216))
end

function M.EncodePositionTime(at)
    if type(at)~="number" or not (abs(at)<math.huge) then return end
    local m,e=frexp(abs(at))
    local fraction,exponent
    if at==0 then fraction,exponent=0,0
    elseif e < -1021 then fraction,exponent=ldexp(abs(at),1074),0
    else fraction,exponent=ldexp(m,53)-doubleFractionBits,e+1022 end
    local sign=at<0 and 2147483648 or 0
    return writeWord(fraction%wordBits)..writeWord(floor(fraction/wordBits)+exponent*1048576+sign)
end

local function decodePositionTime(s,pos)
    local a,b,c,d,e,f,g,h=byte(s,pos,pos+7)
    if not h then return end
    local exponent=floor(g/16)+(h%128)*16
    if exponent==2047 then return end
    local fraction=a+256*b+65536*c+16777216*d+wordBits*(e+256*f+65536*(g%16))
    local n=exponent==0 and ldexp(fraction,-1074) or ldexp(fraction+doubleFractionBits,exponent-1075)
    return h>=128 and -n or n,pos+8
end

local positionWeights={1,2,4,8,16,32,64,128}

local function positionMask(rows,previous)
    if not previous or #rows~=#previous or #rows==0 then return end
    local masks,indices={},{}
    for first=1,#rows,8 do
        local mask=0
        for i=first,math.min(first+7,#rows) do
            local row,old=rows[i],previous[i]
            if old[6]~=row[6] or old[7]~=row[7] or old[8]~=row[8] then
                indices[#indices+1]=i
                mask=mask+positionWeights[i-first+1]
            end
        end
        masks[#masks+1]=char(mask)
    end
    if #masks+12*#indices<12*#rows then return table.concat(masks),indices end
end

function M.EncodePositions(value,encodedRows,binaryTime,previous)
    local rows=value.members
    if #rows>128 then return end
    local mask,indices
    if binaryTime then mask,indices=positionMask(rows,previous) end
    local parts
    if mask then
        parts={positionDeltaSparse,char(#rows),binaryTime,mask}
    elseif binaryTime then
        parts={positionDeltaTime,char(#rows),binaryTime}
    else
        local at=string.format("%.17g",value.at)
        parts={positionDelta,char(#rows,#at),at}
    end
    for i=1,indices and #indices or #rows do
        local row=rows[indices and indices[i] or i]
        local encoded=encodedRows and encodedRows[row]
        if not encoded then
            local vector=Vector(row[6],row[7],row[8])
            if not (abs(vector.x)<math.huge and abs(vector.y)<math.huge and abs(vector.z)<math.huge) then return end
            encoded=writeFloat(vector.x)..writeFloat(vector.y)..writeFloat(vector.z)
            if encodedRows then encodedRows[row]=encoded end
        end
        parts[#parts+1]=encoded
    end
    return table.concat(parts)
end

local function decodePositions(s,binaryTime)
    local count=byte(s,2)
    if not count or count>128 then return end
    local at,pos
    if binaryTime then
        if #s~=10+12*count then return end
        at,pos=decodePositionTime(s,3)
    else
        local length=byte(s,3)
        if not length or length<1 or length>24 or #s~=3+length+12*count then return end
        at,pos=tonumber(sub(s,4,3+length)),4+length
    end
    if not at or at~=at or abs(at)==math.huge then return end
    local rows={}
    for i=1,count do
        local x,y,z
        x,pos=readFloat(s,pos)
        if not pos then return end
        y,pos=readFloat(s,pos)
        if not pos then return end
        z,pos=readFloat(s,pos)
        if not pos then return end
        rows[i]={x,y,z}
    end
    return {positions=rows,at=at}
end

local function decodeSparsePositions(s)
    local count=byte(s,2)
    if not count or count<1 or count>128 then return end
    local at=decodePositionTime(s,3)
    local maskBytes=math.ceil(count/8)
    if not at or #s<10+maskBytes then return end
    local rows,pos={},11+maskBytes
    for block=1,maskBytes do
        local mask=byte(s,10+block)
        local length=math.min(8,count-(block-1)*8)
        if mask>=2^length then return end
        for slot=1,length do
            if floor(mask/positionWeights[slot])%2==1 then
                local x,y,z
                x,pos=readFloat(s,pos)
                if not pos then return end
                y,pos=readFloat(s,pos)
                if not pos then return end
                z,pos=readFloat(s,pos)
                if not pos then return end
                rows[(block-1)*8+slot]={x,y,z}
            end
        end
    end
    if pos~=#s+1 then return end
    return {positions=rows,count=count,at=at}
end

function M.MergePositions(base,patch)
    local points=patch.positions
    if not base or #base~=(patch.count or #points) then return end
    local rows={}
    for i,anchor in ipairs(base) do
        local coords=points[i]
        if coords then
            rows[i]={anchor[1],anchor[2],anchor[3],anchor[4],anchor[5],coords[1],coords[2],coords[3]}
        else
            rows[i]=anchor
        end
    end
    return {version=1,at=patch.at,members=rows,shared=false}
end

function M.IsEncoded(s)
    local format=sub(s,1,1)
    return format==prefix or format==positionDelta or format==positionDeltaTime or format==positionDeltaSparse
end

function M.Decode(s)
    local format=sub(s,1,1)
    if format==positionDelta or format==positionDeltaTime then return decodePositions(s,format==positionDeltaTime) end
    if format==positionDeltaSparse then return decodeSparsePositions(s) end
    if format~=prefix then return end
    local shared,count,length=byte(s,2,4)
    if not length or shared>1 or count>128 or length<1 or length>24 then return end
    local at=tonumber(sub(s,5,4+length))
    if not at or at~=at or abs(at)==math.huge then return end
    local epoch,pos=readUInt(s,5+length)
    if not pos or (count>0 and epoch==0) then return end
    local rows={}
    for i=1,count do
        local id,steam,selection,character,x,y,z
        id,pos=readUInt(s,pos)
        if not pos then return end
        steam,pos=decodeSteam(s,pos)
        if not pos then return end
        selection,pos=readUInt(s,pos)
        if not pos or selection==0 then return end
        character,pos=readUInt(s,pos)
        if not pos or character==0 then return end
        x,pos=readFloat(s,pos)
        if not pos then return end
        y,pos=readFloat(s,pos)
        if not pos then return end
        z,pos=readFloat(s,pos)
        if not pos then return end
        rows[i]={epoch,id,steam,selection,character,x,y,z}
    end
    if pos~=#s+1 then return end
    return {version=1,at=at,members=rows,shared=shared==1}
end

return M

