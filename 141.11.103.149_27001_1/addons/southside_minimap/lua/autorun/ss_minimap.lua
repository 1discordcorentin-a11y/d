-- oink.industries
-- lua source: addons/southside_minimap/lua/autorun/ss_minimap.lua
-- SouthSide Minimap 14.0 | V11 renderer, protected opening, shared manual surfaces.
if SERVER then AddCSLuaFile() end
local P = 'SSMap14_'
local names = {'Banque','Hôpital','Gouvernement','Commissariat','Concessionnaire','Bijouterie','Caserne','Garage','Station-service'}
local icons = {'bank','hospital','government','police','car','jewelry','fire','garage','fuel'}
local aliases={banque=1,hopital=2,['hôpital']=2,gouvernement=3,commissariat=4,police=4,concessionnaire=5,bijouterie=6,caserne=7,garage=8,['station-service']=9}
local function poiID(v) return tonumber(v or '') or aliases[string.lower(v or '')] end
local function supported()
    local m=game.GetMap()
    return m=='rp_southside_day' or m=='rp_southside'
end
if SERVER then
    if not supported() then return end
    local path='ssmap_'..game.GetMap()..'.json'
    local state=util.JSONToTable(file.Read(path,'DATA') or '') or {}
    state.pois=state.pois or {}
    state.hidden=state.hidden or {}
    local suggestions={}
    for _,v in ipairs(icons) do resource.AddSingleFile('materials/ss_minimap/'..v..'.png') end
    resource.AddSingleFile('materials/ss_minimap/header.png')
    util.AddNetworkString(P..'pois'); util.AddNetworkString(P..'request'); util.AddNetworkString(P..'edit')
    local function get(t,i) return t[tostring(i)] or t[i] end
    local function put(t,i,v) t[i]=nil; t[tostring(i)]=v end
    -- V9 metadata is kept in the same JSON as V8 locations.
    state.meta=state.meta or {}; state.nodes=state.nodes or {}; state.edges=state.edges or {}; state.surfaces=type(state.surfaces)=='table' and state.surfaces or {}
    util.AddNetworkString(P..'surfaces')
    local function validID(i) return i and i==math.floor(i) and i>=1 and i<=64 and (names[i] or get(state.meta,i)) end
    local function meta(i) return get(state.meta,i) or {} end
    local function job(p) return string.lower(team.GetName(p:Team()) or '') end
    local function permitted(p,m)
        if not m.jobs or m.jobs=='' then return true end
        for token in string.gmatch(m.jobs,'[^;]+') do if string.lower(string.Trim(token))==job(p) then return true end end
        return false
    end
    local function persist() file.Write(path,util.TableToJSON(state,true)) end
    local function sendSurfaces(p)
        net.Start(P..'surfaces'); net.WriteTable(state.surfaces)
        if IsValid(p) then net.Send(p) else net.Broadcast() end
    end
    local function sendOne(p)
        local result={}
        for i=1,64 do
            if validID(i) then
                local m=meta(i); local allowed=permitted(p,m)
                local v=get(state.pois,i) or (not get(state.hidden,i) and suggestions[i])
                if (allowed and v) or p:IsSuperAdmin() then
                    local row={name=m.name or names[i],icon=m.icon or i,jobs=p:IsSuperAdmin() and (m.jobs or '') or nil,color=m.color,restricted=not allowed,missing=not v}
                    if v then row.x=v.x; row.y=v.y; row.auto=v.auto end
                    result[tostring(i)]=row
                end
            end
        end
        net.Start(P..'pois'); net.WriteTable(result); net.Send(p); sendSurfaces(p)
    end
    local function send(ply)
        if IsValid(ply) then sendOne(ply) else for _,p in ipairs(player.GetAll()) do sendOne(p) end end
    end
    hook.Add('OnPlayerChangedTeam',P..'roles',function(p) timer.Simple(0.1,function() if IsValid(p) then send(p) end end) end)
    hook.Add('PlayerInitialSpawn',P..'initial',function(p) timer.Simple(3,function() if IsValid(p) then send(p) end end) end)
    local function save(i,x,y)
        put(state.pois,i,{x=x,y=y}); put(state.hidden,i,nil)
        file.Write(path,util.TableToJSON(state,true)); send()
    end
    -- Named map entities are optional. Never claim these suggestions are verified.
    local patterns={{'bank'},{'hospital'},{'cityhall','city_hall','government','mayor','town_hall','townhall','city_hall'},{'police_station','policestation','police','precinct','nypd','commissariat'},{'car_dealer','cardealer','dealership'},{'jewelry','jewellery'},{'fire_station','firestation','fire_dept'},{'repair_garage','repairgarage','mechanic'},{'gas_station','gasstation','fuel_station'}}
    local function discover()
        local groups={}
        for i=1,#names do groups[i]={} end
        for _,e in ipairs(ents.GetAll()) do
            if IsValid(e) and e:CreatedByMap() and not e:IsWorld() then
                local name=string.lower(e:GetName() or '')
                if e.getDoorData then
                    local ok,title=pcall(e.getDoorData,e,'title')
                    if ok and isstring(title) then name=name..' '..string.lower(title) end
                end
                local tokens=' '..name:gsub('[^%a%d]+',' ')..' '
                if tokens:find(' pd ',1,true) then name=name..' police_station' end
                local pos=e:WorldSpaceCenter()
                if math.abs(pos.x)<32768 and math.abs(pos.y)<32768 and pos:LengthSqr()>1 then
                    for i,words in ipairs(patterns) do
                        for _,word in ipairs(words) do
                            if string.find(name,word,1,true) then
                                groups[i][#groups[i]+1]=pos; break
                            end
                        end
                    end
                end
            end
        end
        suggestions={}
        for i,g in ipairs(groups) do
            if #g>0 then
                local x,y=0,0
                for _,v in ipairs(g) do x=x+v.x; y=y+v.y end
                x=x/#g; y=y/#g
                local coherent=true
                for _,v in ipairs(g) do if (v.x-x)^2+(v.y-y)^2>900^2 then coherent=false; break end end
                if coherent then suggestions[i]={x=x,y=y,auto=true} end
            end
        end
        send()
    end
    hook.Add('InitPostEntity',P..'discover',function() timer.Simple(2,discover); timer.Simple(12,discover) end)
    net.Receive(P..'request',function(_,ply)
        if (ply.SSMap7Next or 0)>CurTime() then return end
        ply.SSMap7Next=CurTime()+1; send(ply)
    end)
    local function remove(i)
        put(state.pois,i,nil); put(state.hidden,i,true)
        file.Write(path,util.TableToJSON(state,true)); send()
    end
    net.Receive(P..'edit',function(_,ply)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        if (ply.SSMap7EditNext or 0)>CurTime() then return end
        ply.SSMap7EditNext=CurTime()+0.20
        local i=net.ReadUInt(8); local deleting=net.ReadBool()
        if not validID(i) then return end
        if deleting then remove(i); return end
        local x,y=net.ReadFloat(),net.ReadFloat()
        if x~=x or y~=y or math.abs(x)>32768 or math.abs(y)>32768 then return end
        save(i,x,y)
        ply:ChatPrint('Minimap : '..(meta(i).name or names[i] or 'Lieu')..' enregistré.')
    end)
    concommand.Add('ssmap_lieu',function(ply,_,args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local i=poiID(args[1])
        if not validID(i) then ply:ChatPrint('Utilise ssmap_config pour voir la liste et placer les lieux.'); return end
        local p=ply:GetPos(); save(i,p.x,p.y)
        ply:ChatPrint('Minimap : '..(meta(i).name or names[i] or 'Lieu')..' enregistré.')
    end)
    concommand.Add('ssmap_supprimer_lieu',function(ply,_,args)
        if not IsValid(ply) or not ply:IsSuperAdmin() then return end
        local i=poiID(args[1])
        if validID(i) then remove(i) end
    end)
    util.AddNetworkString(P..'admin'); util.AddNetworkString(P..'route'); util.AddNetworkString(P..'route_result'); util.AddNetworkString(P..'streetreq'); util.AddNetworkString(P..'street')
    net.Receive(P..'admin',function(_,p)
        if not IsValid(p) or not p:IsSuperAdmin() or (p.SS9AdminNext or 0)>CurTime() then return end
        p.SS9AdminNext=CurTime()+0.35
        local op=net.ReadUInt(2); local id=net.ReadUInt(8)
        if op==2 then
            if not validID(id) then return end
            if id>9 then put(state.meta,id,nil); put(state.pois,id,nil); put(state.hidden,id,nil); persist(); send() else remove(id) end
            return
        end
        if id==0 then for i=10,64 do if not validID(i) then id=i; break end end end
        if id==0 or id>64 or op>1 or (op~=0 and not validID(id)) then return end
        local name=string.Trim(net.ReadString()); local icon=net.ReadUInt(4); local jobs=string.Trim(net.ReadString())
        local r,g,b=net.ReadUInt(8),net.ReadUInt(8),net.ReadUInt(8)
        if #name==0 or #name>64 or #jobs>240 or not icons[icon] then return end
        if id>9 and not validID(id) and op~=0 then return end
        put(state.meta,id,{name=name,icon=icon,jobs=jobs,color={r=r,g=g,b=b}})
        if op==0 then local v=p:GetPos(); save(id,v.x,v.y) else persist(); send() end
        p:ChatPrint('Minimap : '..name..' enregistré.')
    end)
    -- Road graph: record intersections in the real map; no fictitious street names.
    local lastRoad={}
    local function admin(p) return IsValid(p) and p:IsSuperAdmin() end
    -- Shared surface corrections (server saved, superadmin only).
    local corners={}
    local function sample(p)
        local tr=p:GetEyeTrace()
        if not tr.Hit or tr.HitSky or tr.StartSolid or tr.HitPos:DistToSqr(p:GetPos())>4096^2 then
            p:ChatPrint('Minimap : vise un coin de la surface à moins de 4096 unités.'); return nil
        end
        local v=tr.HitPos
        if math.abs(v.x)>32768 or math.abs(v.y)>32768 or math.abs(v.z)>32768 then return nil end
        return v
    end
    concommand.Add('ssmap_surface_debut',function(p,_,args)
        if not admin(p) then return end
        local kind=args[1] or 'quai'
        if kind~='quai' and kind~='toit' then p:ChatPrint('Utilisation : ssmap_surface_debut quai ou toit'); return end
        local v=sample(p); if not v then return end
        corners[p]={v=v,kind=kind}; p:ChatPrint('Minimap : premier coin enregistré. Vise le coin opposé puis ssmap_surface_fin.')
    end)
    concommand.Add('ssmap_surface_fin',function(p)
        if not admin(p) then return end
        local a=corners[p]; if not a then p:ChatPrint('Minimap : commence avec ssmap_surface_debut quai ou toit.'); return end
        local b=sample(p); if not b then return end
        local w,h=math.abs(b.x-a.v.x),math.abs(b.y-a.v.y)
        if w<16 or h<16 or w>8192 or h>8192 or math.abs(b.z-a.v.z)>256 then p:ChatPrint('Minimap : sélectionne deux coins opposés de la même surface.'); return end
        if #state.surfaces>=128 then p:ChatPrint('Minimap : limite de 128 surfaces.'); return end
        local row={x1=math.min(a.v.x,b.x),y1=math.min(a.v.y,b.y),x2=math.max(a.v.x,b.x),y2=math.max(a.v.y,b.y),z=(a.v.z+b.z)/2,kind=a.kind}
        state.surfaces[#state.surfaces+1]=row; corners[p]=nil; persist(); sendSurfaces()
        p:ChatPrint('Minimap : surface n°'..#state.surfaces..' ajoutée pour tous.')
    end)
    concommand.Add('ssmap_surface_annuler',function(p) if admin(p) then corners[p]=nil end end)
    concommand.Add('ssmap_surface_liste',function(p)
        if not admin(p) then return end
        for i,v in ipairs(state.surfaces) do p:PrintMessage(HUD_PRINTCONSOLE,string.format('%d : %s (%.0f, %.0f) - (%.0f, %.0f)',i,v.kind,v.x1,v.y1,v.x2,v.y2)) end
    end)
    concommand.Add('ssmap_surface_supprimer',function(p,_,args)
        if not admin(p) then return end
        local i=tonumber(args[1] or ''); if not i or i~=math.floor(i) or not state.surfaces[i] then return end
        table.remove(state.surfaces,i); persist(); sendSurfaces(); p:ChatPrint('Minimap : surface supprimée.')
    end)
    hook.Add('PlayerDisconnected',P..'surfaceleave',function(p) corners[p]=nil end)
    concommand.Add('ssmap_route_new' ,function(p) if admin(p) then lastRoad[p]=nil; p:ChatPrint('Minimap : nouveau tronçon.') end end)
    hook.Add('PlayerDisconnected',P..'roadleave',function(p) lastRoad[p]=nil end)
    concommand.Add('ssmap_route_point',function(p,_,args)
        if not admin(p) then return end
        local v=p:GetPos(); local id,dist=nil,96^2
        for i,n in ipairs(state.nodes) do local d=(n.x-v.x)^2+(n.y-v.y)^2+(n.z-v.z)^2; if d<dist then id,dist=i,d end end
        if not id then if #state.nodes>=1200 then p:ChatPrint('Limite de 1200 points atteinte.'); return end; id=#state.nodes+1; state.nodes[id]={x=v.x,y=v.y,z=v.z} end
        local prev=lastRoad[p]; local name=string.Trim(table.concat(args,' ')):sub(1,80)
        if prev and prev~=id and state.nodes[prev] then
            local found=false
            for _,e in ipairs(state.edges) do if (e.a==prev and e.b==id) or (e.a==id and e.b==prev) then if name~='' then e.name=name end; found=true; break end end
            if not found and #state.edges<2400 then state.edges[#state.edges+1]={a=prev,b=id,name=name} end
        end
        lastRoad[p]=id; persist(); p:ChatPrint('Minimap : point routier '..id..' enregistré.')
    end)
    concommand.Add('ssmap_route_clear',function(p,_,args)
        if not admin(p) or args[1]~='CONFIRMER' then return end
        state.nodes={}; state.edges={}; lastRoad={}; persist(); p:ChatPrint('Réseau routier effacé.')
    end)
    local function segmentDistance(p,a,b)
        local dx,dy=b.x-a.x,b.y-a.y; local len=dx*dx+dy*dy
        local t=len>0 and math.Clamp(((p.x-a.x)*dx+(p.y-a.y)*dy)/len,0,1) or 0
        return (p.x-a.x-dx*t)^2+(p.y-a.y-dy*t)^2+(p.z-a.z-(b.z-a.z)*t)^2
    end
    net.Receive(P..'streetreq',function(_,p)
        if (p.SS9StreetNext or 0)>CurTime() then return end; p.SS9StreetNext=CurTime()+1.5
        local pos=p:GetPos(); local best,dist='',650^2
        for _,e in ipairs(state.edges) do local a,b=state.nodes[e.a],state.nodes[e.b]; if a and b and e.name and e.name~='' then local d=segmentDistance(pos,a,b); if d<dist then best,dist=e.name,d end end end
        net.Start(P..'street'); net.WriteString(best); net.Send(p)
    end)
    -- Bounded A* with binary heap; works with the manual graph or native nav areas.
    local function search(start,goal,position,neighbors)
        local heap={}; local cost={[start]=0}; local parent={}; local closed={}
        local function push(n,f)
            local i=#heap+1; heap[i]={n=n,f=f}
            while i>1 do local p=math.floor(i/2); if heap[p].f<=heap[i].f then break end; heap[p],heap[i]=heap[i],heap[p]; i=p end
        end
        local function pop()
            local n=heap[1].n; local tail=table.remove(heap)
            if #heap>0 then heap[1]=tail; local i=1; while i*2<=#heap do local j=i*2; if j<#heap and heap[j+1].f<heap[j].f then j=j+1 end; if heap[i].f<=heap[j].f then break end; heap[i],heap[j]=heap[j],heap[i]; i=j end end
            return n
        end
        local target=position(goal); push(start,0); local limit=SysTime()+0.025; local iterations=0
        while #heap>0 and iterations<6000 and SysTime()<limit do
            local cur=pop(); iterations=iterations+1
            if not closed[cur] then
                if cur==goal then local out={}; while cur do out[#out+1]=position(cur); cur=parent[cur]; if #out>1000 then return nil end end; local rev={}; for i=#out,1,-1 do rev[#rev+1]=out[i] end; return rev end
                closed[cur]=true; local here=position(cur)
                for _,n in ipairs(neighbors(cur)) do if not closed[n] then local there=position(n); local g=cost[cur]+here:Distance(there); if not cost[n] or g<cost[n] then cost[n]=g; parent[n]=cur; push(n,g+there:Distance(target)) end end end
            end
        end
    end
    local function roadPath(from,to)
        if #state.edges==0 then return nil end
        local start,goal; local d1,d2=1100^2,1100^2; local adj={}
        for _,e in ipairs(state.edges) do if state.nodes[e.a] and state.nodes[e.b] then adj[e.a]=adj[e.a] or {}; adj[e.b]=adj[e.b] or {}; table.insert(adj[e.a],e.b); table.insert(adj[e.b],e.a) end end
        local function vec(i) local n=state.nodes[i]; return Vector(n.x,n.y,n.z) end
        for i in pairs(adj) do local v=vec(i); local a=(v.x-from.x)^2+(v.y-from.y)^2+(v.z-from.z)^2; local b=(v.x-to.x)^2+(v.y-to.y)^2; if a<d1 then start,d1=i,a end; if b<d2 then goal,d2=i,b end end
        if not start or not goal then return nil end
        return search(start,goal,vec,function(i) return adj[i] or {} end)
    end
    local function navPath(from,to)
        if not navmesh or navmesh.GetNavAreaCount()==0 then return nil end
        local a=navmesh.GetNearestNavArea(from,false,1000,false,true)
        -- Try the local floor first, then an overhead lookup if needed.
        local b=navmesh.GetNearestNavArea(Vector(to.x,to.y,from.z+96),false,1000,false,true)
        if not IsValid(b) then b=navmesh.GetNearestNavArea(Vector(to.x,to.y,16384),false,1800,false,false) end
        if not IsValid(a) or not IsValid(b) then return nil end
        if (b:GetCenter().x-to.x)^2+(b:GetCenter().y-to.y)^2>1100^2 then return nil end
        return search(a:GetID(),b:GetID(),function(i) return navmesh.GetNavAreaByID(i):GetCenter() end,function(i)
            local out={}; for _,n in ipairs(navmesh.GetNavAreaByID(i):GetAdjacentAreas()) do if IsValid(n) and not n:IsBlocked() then out[#out+1]=n:GetID() end end; return out
        end)
    end
    local globalNext=0
    net.Receive(P..'route',function(_,p)
        if (p.SS9RouteNext or 0)>CurTime() or globalNext>SysTime() then return end
        p.SS9RouteNext=CurTime()+3; globalNext=SysTime()+0.04
        local serial=net.ReadUInt(16); local x,y=net.ReadFloat(),net.ReadFloat()
        if x~=x or y~=y or math.abs(x)>32768 or math.abs(y)>32768 then return end
        local from,to=p:GetPos(),Vector(x,y,p:GetPos().z)
        local ok,points=pcall(roadPath,from,to); local mode=1
        if not ok or not points then mode=2; ok,points=pcall(navPath,from,to) end
        if not ok or not points then points={}; mode=0 end
        net.Start(P..'route_result'); net.WriteUInt(serial,16); net.WriteUInt(mode,2); net.WriteUInt(#points,10)
        for _,v in ipairs(points) do net.WriteFloat(v.x); net.WriteFloat(v.y) end
        net.Send(p)
    end)
    return
end

local white=Color(244,248,252); local muted=Color(166,182,197); local blue=Color(36,161,255)
local background=Color(12,21,32); local mapBg=Color(18,24,31)
local pinMats={}
for i,v in ipairs(icons) do pinMats[i]=Material('ss_minimap/'..v..'.png','smooth') end
local header=Material('ss_minimap/header.png','smooth')
local pois={}
local opened=false; local held=false; local chatting=false
local editing=false; local selected=1; local clickHeld=false; local rightHeld=false; local layout
local stage='idle'; local err; local raw; local faces={}; local index=1; local paintIndex=1
local minx,miny,maxx,maxy; local wx0,wy0,worldW,worldH
local RT_SIZE=4096; local rt,rtMat
local manualSurfaces={}; local surfaceRevision=''; local surfaceDirty=false
local hintOffset=CreateClientConVar('ssmap_hint_offset','60',true,false,'Hauteur du rappel (pixels a 1080p)',45,400)
local pendingOpen=false; local lastPaintError
net.Receive(P..'surfaces',function()
    local incoming=net.ReadTable() or {}; local cleaned={}
    for i,v in ipairs(incoming) do
        if i>128 then break end
        if type(v)=='table' and (v.kind=='quai' or v.kind=='toit') then
            local x1,y1,x2,y2,z=tonumber(v.x1),tonumber(v.y1),tonumber(v.x2),tonumber(v.y2),tonumber(v.z)
            if x1 and y1 and x2 and y2 and z and math.abs(x1)<=32768 and math.abs(y1)<=32768 and math.abs(x2)<=32768 and math.abs(y2)<=32768 and math.abs(z)<=32768 and x2>x1 and y2>y1 then
                cleaned[#cleaned+1]={x1=x1,y1=y1,x2=x2,y2=y2,z=z,kind=v.kind}
            end
        end
    end
    local fingerprint=#cleaned==0 and '' or (util.TableToJSON(cleaned) or '')
    if fingerprint~=surfaceRevision then manualSurfaces=cleaned; surfaceRevision=fingerprint; surfaceDirty=true end
end)
local detail=CreateClientConVar('ssmap_detail','1',true,false,'Textures de la ville : 1 = detail, 0 = plan simple')
local opacity=CreateClientConVar('ssmap_opacity','0.95',true,false,'Opacite du plan',0.35,1)
local size=CreateClientConVar('ssmap_v7_size','0.76',true,false,'Taille de la carte V7',0.45,0.90)
local scenery=CreateClientConVar('ssmap_scenery','1',true,false,'Decors statiques du BSP : 1 = actives')
local interactive=false; local destination; local route={}; local routeMode=-1; local serial=0; local nextRoute=0; local nextStreet=0; local street=''; local streetAt=0
local fade=0; local smoothX,smoothY; local adminFrame; local refreshAdmin
local zoom=1; local viewU,viewV=0,0; local wheelPanel; local dragX,dragY; local lastWheel=0
local ARRIVAL=160
local colorR=CreateClientConVar('ssmap_color_r','36',true,false,'GPS rouge',0,255)
local colorG=CreateClientConVar('ssmap_color_g','161',true,false,'GPS vert',0,255)
local colorB=CreateClientConVar('ssmap_color_b','255',true,false,'GPS bleu',0,255)
local distances=CreateClientConVar('ssmap_distances','1',true,false,'Distances sur le plan',0,1)
local function accent(a) return Color(colorR:GetInt(),colorG:GetInt(),colorB:GetInt(),a or 255) end
local function visible(pos) return pos and not pos.missing and tonumber(pos.x) and tonumber(pos.y) and (editing or not pos.restricted) end
local function distanceText(p,x,y)
    local d=math.sqrt((p.x-x)^2+(p.y-y)^2)*0.0254
    return d>=1000 and string.format('%.1f km',d/1000) or string.format('%d m',math.floor(d+0.5))
end
local function requestRoute()
    if not destination then return end
    net.Start(P..'route'); net.WriteUInt(serial,16); net.WriteFloat(destination.x); net.WriteFloat(destination.y); net.SendToServer(); nextRoute=RealTime()+4
end
local function setDestination(x,y,name,id)
    serial=(serial+1)%65536; destination=x and {x=x,y=y,name=name or 'Destination',id=id} or nil; route={}; routeMode=-1; nextRoute=0
    if destination and IsValid(LocalPlayer()) then
        local z=LocalPlayer():GetPos().z
        -- Approximate street level for the HUD marker, not a navigation collision test.
        local tr=util.TraceLine({start=Vector(x,y,z+160),endpos=Vector(x,y,z-1200),mask=MASK_SOLID_BRUSHONLY})
        destination.z=(tr.Hit and not tr.StartSolid and tr.HitPos.z or z)+64
    end
end
net.Receive(P..'route_result',function()
    local s=net.ReadUInt(16); local mode=net.ReadUInt(2); local n=net.ReadUInt(10); local points={}
    for i=1,n do points[i]={x=net.ReadFloat(),y=net.ReadFloat()} end
    if s==serial and destination then route=points; routeMode=mode end
end)
net.Receive(P..'street',function() street=net.ReadString(); streetAt=RealTime() end)
local function releaseInteraction()
    if IsValid(wheelPanel) then wheelPanel:Remove() end; wheelPanel=nil; dragX=nil; dragY=nil
    if interactive then interactive=false; gui.EnableScreenClicker(false) end
end
concommand.Add('ssmap_gps_clear',function() setDestination() end)
concommand.Add('ssmap_gps',function(_,_,args)
    local id=poiID(args[1]); local wanted=string.lower(table.concat(args,' ')); local hit
    if id then hit=pois[tostring(id)] or pois[id] else for k,v in pairs(pois) do if string.lower(v.name or '')==wanted then id=tonumber(k); hit=v; break end end end
    if visible(hit) and not hit.restricted then setDestination(hit.x,hit.y,hit.name or names[id],id); chat.AddText(accent(),'GPS : ',white,destination.name) else chat.AddText(white,'Minimap : lieu indisponible.') end
end)
local function adminSend(op,id,name,icon,jobs,col)
    net.Start(P..'admin'); net.WriteUInt(op,2); net.WriteUInt(id or 0,8)
    if op~=2 then net.WriteString(name); net.WriteUInt(icon,4); net.WriteString(jobs); net.WriteUInt(col.r,8); net.WriteUInt(col.g,8); net.WriteUInt(col.b,8) end
    net.SendToServer()
end
net.Receive(P..'pois',function()
    pois=net.ReadTable() or {}
    if destination and destination.id then
        local v=pois[tostring(destination.id)] or pois[destination.id]
        if not v or v.missing or v.restricted then setDestination()
        elseif v.x~=destination.x or v.y~=destination.y then setDestination(v.x,v.y,v.name,destination.id) end
    end
    if refreshAdmin then refreshAdmin() end
end)
local propsThread
local propsFile
local propCount=0
local matCache={}
local function getDetail(mat,name)
    if not mat or mat:IsError() or name:find('water',1,true) then return nil end
    if matCache[name]~=nil then return matCache[name] or nil end
    local ok,result=pcall(function()
        local tex=mat:GetTexture('$basetexture')
        if not tex or tex:IsError() then return nil end
        local t=tex:GetName()
        if not t or t=='' or t:sub(1,1)=='_' then return nil end
        local m=CreateMaterial('ssmap7_detail_'..util.CRC(t),'UnlitGeneric',{['$basetexture']=t,['$vertexcolor']='1',['$vertexalpha']='1',['$translucent']='1'})
        return {mat=m,w=math.Clamp(mat:Width(),128,1024),h=math.Clamp(mat:Height(),128,1024)}
    end)
    matCache[name]=ok and result or false
    return matCache[name] or nil
end
local palette={road={92,99,106},water={39,77,99},grass={83,111,76},ground={147,146,136},roof={155,156,151},rail={116,98,80},brick={147,110,91},metal={127,143,150},sand={163,150,119}}
local function shade(name,water,z)
    name=string.lower(name or '')
    local c=palette.roof
    if water or name:find('water',1,true) then c=palette.water
    elseif name:find('road',1,true) or name:find('asphalt',1,true) or name:find('street',1,true) or name:find('highway',1,true) or name:find('pavement_road',1,true) then c=palette.road
    elseif name:find('grass',1,true) or name:find('dirt',1,true) or name:find('soil',1,true) then c=palette.grass
    elseif name:find('sand',1,true) or name:find('gravel',1,true) then c=palette.sand
    elseif name:find('brick',1,true) then c=palette.brick
    elseif name:find('metal',1,true) then c=palette.metal
    elseif name:find('sidewalk',1,true) or name:find('pavement',1,true) or name:find('concrete',1,true) or name:find('floor',1,true) or name:find('curb',1,true) or name:find('ground',1,true) then c=palette.ground
    elseif name:find('rail',1,true) then c=palette.rail end
    local t=math.Clamp(z/4000,-0.15,0.22)
    if c==palette.water then t=0 end
    return Color(math.Clamp(c[1]*(1+t),0,255),math.Clamp(c[2]*(1+t),0,255),math.Clamp(c[3]*(1+t),0,255)),c==palette.roof or c==palette.brick or c==palette.metal
end
local function collect(s)
    if s:IsSky() or s:IsNoDraw() then return end
    local v=s:GetVertices()
    if not v or #v<3 then return end
    local mat=s:GetMaterial(); local name=mat and mat:GetName() or ''
    name=string.lower(name)
    if name:sub(1,6)=='tools/' or name:find('skybox/',1,true) then return end
    local area,z=0,0
    for k=1,#v do
        local a,b=v[k],v[k%#v+1]
        area=area+a.x*b.y-b.x*a.y; z=z+a.z
    end
    if math.abs(area)<8 then return end
    z=z/#v
    local xy={}
    for k=1,#v do
        local a=v[k]
        xy[k]={x=a.x,y=a.y}
        minx=math.min(minx,a.x); miny=math.min(miny,a.y)
        maxx=math.max(maxx,a.x); maxy=math.max(maxy,a.y)
    end
    -- surface.DrawPoly requires clockwise winding in screen coordinates.
    -- World +Y is mapped upward, so reverse positive world XY winding.
    if area>0 then
        local n=#xy; for i=1,math.floor(n/2) do xy[i],xy[n+1-i]=xy[n+1-i],xy[i] end
    end
    local color,roof=shade(name,s:IsWater(),z)
    local texture=detail:GetBool() and not s:IsWater() and getDetail(mat,name) or nil
    faces[#faces+1]={v=xy,z=z,c=color,roof=roof,texture=texture,area=math.abs(area)*0.5}
end
-- Extra cartographic detail from the actual BSP static-prop positions.
-- Unsupported/compressed variants fall back to brush geometry without blocking the map.
local function closeProps()
    if propsFile then propsFile:Close(); propsFile=nil end
end
local function readScenery()
    propCount=0
    if not scenery:GetBool() then return end
    local f=file.Open('maps/'..game.GetMap()..'.bsp','rb','GAME')
    if not f then return end
    propsFile=f
    local total=f:Size()
    local function valid(off,len) return off>=0 and len>=0 and off+len<=total end
    if f:Read(4)~='VBSP' then return end
    f:Seek(8+35*16)
    local off,len=f:ReadLong(),f:ReadLong()
    if not valid(off,len) or len<4 then return end
    f:Seek(off)
    local n=f:ReadLong()
    if n<1 or n>256 or 4+n*16>len then return end
    local po,pl,ver
    for i=1,n do
        local id=f:Read(4); local flags=f:ReadUShort(); local version=f:ReadUShort()
        local o,l=f:ReadLong(),f:ReadLong()
        if (id=='prps' or id=='sprp') and flags==0 and version>=4 and version<=13 and valid(o,l) then po,pl,ver=o,l,version end
    end
    if not po or pl<12 or pl>48*1024*1024 then return end
    local limit=po+pl
    f:Seek(po)
    local count=f:ReadLong()
    if count<1 or count>16384 or po+4+count*128+8>limit then return end
    local models={}
    for i=1,count do
        models[i]=(f:Read(128):match('^[^%z]*') or ''):lower()
        if i%128==0 then coroutine.yield() end
    end
    local leaves=f:ReadLong()
    local leafBytes=ver>=12 and 4 or 2
    if leaves<0 or f:Tell()+leaves*leafBytes+4>limit then return end
    f:Seek(f:Tell()+leaves*leafBytes)
    local num=f:ReadLong(); local start=f:Tell()
    if num<1 or num>100000 then return end
    local stride=(limit-start)/num
    if stride~=math.floor(stride) or stride<56 or stride>128 then return end
    local bounds={}
    local function geometry(model)
        if bounds[model]~=nil then return bounds[model] or nil end
        bounds[model]=false
        if not model or model=='' or not util.GetModelBounds then return nil end
        local tree=model:find('tree',1,true) or model:find('foliage',1,true) or model:find('bush',1,true) or model:find('shrub',1,true) or model:find('hedge',1,true)
        local interesting=tree or model:find('container',1,true) or model:find('dumpster',1,true) or model:find('boat',1,true) or model:find('vehicle',1,true) or model:find('truck',1,true) or model:find('train',1,true) or model:find('bench',1,true) or model:find('awning',1,true) or model:find('streetlight',1,true) or model:find('car',1,true) or model:find('vent',1,true) or model:find('aircondition',1,true) or model:find('fence',1,true)
        if not interesting then return nil end
        local ok,lo,hi=pcall(util.GetModelBounds,model)
        if not ok or not lo or not hi then return nil end
        local w,h=hi.x-lo.x,hi.y-lo.y
        if w<10 or h<10 or math.max(w,h)>2400 or hi.z-lo.z>3000 then return nil end
        bounds[model]={lo=lo,hi=hi,tree=tree and true or false}
        return bounds[model]
    end
    for i=1,num do
        f:Seek(start+(i-1)*stride)
        local x,y,z=f:ReadFloat(),f:ReadFloat(),f:ReadFloat()
        local pitch,yaw,roll=f:ReadFloat(),f:ReadFloat(),f:ReadFloat()
        local model=models[f:ReadUShort()+1]
        if model and x==x and y==y and z==z and yaw==yaw and math.abs(yaw)<100000 and math.abs(z)<32768 and x>=minx and x<=maxx and y>=miny and y<=maxy then
            local b=geometry(model)
            if b then
                local a=math.rad(yaw); local c,si=math.cos(a),math.sin(a)
                local v={}; local lo,hi=b.lo,b.hi
                local function point(u,vv) return {x=x+u*c-vv*si,y=y+u*si+vv*c} end
                if b.tree then
                    local rx,ry=(hi.x-lo.x)*0.46,(hi.y-lo.y)*0.46
                    local cx,cy=(hi.x+lo.x)/2,(hi.y+lo.y)/2
                    for j=0,15 do local t=-j*math.pi/8; v[#v+1]=point(cx+math.cos(t)*rx,cy+math.sin(t)*ry) end
                else
                    v={point(lo.x,lo.y),point(lo.x,hi.y),point(hi.x,hi.y),point(hi.x,lo.y)}
                end
                faces[#faces+1]={v=v,z=z+hi.z,c=b.tree and Color(65,99,61) or Color(123,134,137),prop=true,tree=b.tree,area=(hi.x-lo.x)*(hi.y-lo.y)}
                propCount=propCount+1
            end
        end
        if i%64==0 then coroutine.yield() end
    end
end
local function fail(message)
    err=message; stage='error'; raw=nil; faces={}; closeProps(); propsThread=nil
    print('[SouthSide Minimap V7] '..message)
end
local function begin()
    if stage~='idle' then return end
    local ok,result=pcall(function() return game.GetWorld():GetBrushSurfaces() end)
    if not ok or not result or #result==0 then fail('Géométrie de la carte indisponible.'); return end
    raw=result; minx=math.huge; miny=math.huge; maxx=-math.huge; maxy=-math.huge
    index=1; faces={}; stage='scan'
end
local function openMap()
    if not supported() or not IsValid(LocalPlayer()) then return end
    opened=true; zoom=1; viewU,viewV=0,0
    if stage=='error' then stage='idle' end
    begin()
    interactive=true; gui.EnableScreenClicker(true); clickHeld=true; rightHeld=true
    local ok,why=pcall(function() net.Start(P..'request'); net.SendToServer() end)
    if not ok then print('[SouthSide V14] Synchronisation indisponible : '..tostring(why)) end
end
local function closeMap()
    opened=false; pendingOpen=false; layout=nil
    releaseInteraction()
    if editing then editing=false; gui.EnableScreenClicker(false) end
end
-- Toggle on the rising edge of M, never on release.
concommand.Add('ssmap',function()
    if opened or pendingOpen then closeMap() elseif gui.IsConsoleVisible() then pendingOpen=true; print('[SouthSide V14] Ferme la console pour afficher la carte.') else openMap() end
end)
concommand.Add('ssmap_open',function()
    if opened then return end
    if gui.IsConsoleVisible() then pendingOpen=true; print('[SouthSide V14] Ferme la console pour afficher la carte.') else openMap() end
end)
concommand.Add('ssmap_status',function()
    print('[SouthSide V14] map='..game.GetMap()..' supported='..tostring(supported())..' stage='..stage..' opened='..tostring(opened)..' pending='..tostring(pendingOpen)..' cursor='..tostring(vgui.CursorVisible())..' error='..tostring(err or lastPaintError or 'aucune'))
end)
hook.Add('OnPauseMenuShow',P..'escclose',function()
    if opened then
        closeMap()
        return false
    end
end)
concommand.Add('ssmap_config',function()
    if not supported() or not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin() then return end
    if editing then closeMap(); return end
    openMap(); releaseInteraction(); editing=true; gui.EnableScreenClicker(true)
    clickHeld=true; rightHeld=true
end)
concommand.Add('ssmap_admin',function()
    if not supported() or not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin() then return end
    closeMap(); if IsValid(adminFrame) then adminFrame:Remove() end
    local f=vgui.Create('DFrame'); adminFrame=f; f:SetSize(math.min(730,ScrW()-30),math.min(590,ScrH()-30)); f:Center(); f:SetTitle('SouthSide — Administration des lieux'); f:MakePopup()
    local list=vgui.Create('DListView',f); list:Dock(TOP); list:SetTall(155); list:SetMultiSelect(false); list:AddColumn('ID'):SetFixedWidth(40); list:AddColumn('Lieu'); list:AddColumn('Métiers'); list:AddColumn('Position'):SetFixedWidth(85)
    local form=vgui.Create('DScrollPanel',f); form:Dock(FILL)
    local function label(s) local l=vgui.Create('DLabel',form); l:Dock(TOP); l:SetText(s); l:SetTall(22); l:SetTextColor(Color(235,240,245)); return l end
    local id=0; local icon=1
    label('Nom du lieu'); local name=vgui.Create('DTextEntry',form); name:Dock(TOP); name:SetTall(25)
    label('Pictogramme'); local combo=vgui.Create('DComboBox',form); combo:Dock(TOP); combo:SetTall(26)
    for i,n in ipairs(names) do combo:AddChoice(n,i) end
    combo:ChooseOptionID(1); combo.OnSelect=function(_,_,_,v) icon=v end
    label('Métiers autorisés (noms exacts, séparés par ; — vide = public)'); local jobs=vgui.Create('DTextEntry',form); jobs:Dock(TOP); jobs:SetTall(25)
    label('Couleur du repère (blanc = icône originale)'); local mix=vgui.Create('DColorMixer',form); mix:Dock(TOP); mix:SetTall(120); mix:SetAlphaBar(false); mix:SetPalette(true); mix:SetWangs(true); mix:SetColor(white)
    local status=label('Nouveau lieu : place-toi à son emplacement avant d’enregistrer.')
    local function button(txt,fn) local b=vgui.Create('DButton',form); b:Dock(TOP); b:DockMargin(0,3,0,0); b:SetTall(27); b:SetText(txt); b.DoClick=fn end
    local function reset() id=0; icon=1; combo:ChooseOptionID(1); name:SetText(''); jobs:SetText(''); mix:SetColor(white); status:SetText('Nouveau lieu : position actuelle du joueur.') end
    button('Nouveau lieu',reset)
    button('Enregistrer ici (créer ou déplacer)',function() adminSend(0,id,name:GetValue(),icon,jobs:GetValue(),mix:GetColor()) end)
    button('Modifier sans déplacer',function() if id~=0 then adminSend(1,id,name:GetValue(),icon,jobs:GetValue(),mix:GetColor()) end end)
    button('Supprimer le repère sélectionné',function() if id~=0 then Derma_Query('Supprimer ce repère pour tous les joueurs ?','Confirmation','Supprimer',function() adminSend(2,id); reset() end,'Annuler') end end)
    button('Fermer et ouvrir le placement sur la carte (9 lieux de base)',function() f:Close(); RunConsoleCommand('ssmap_config') end)
    list.OnRowSelected=function(_,_,line)
        id=tonumber(line:GetColumnText(1)) or 0; local v=pois[tostring(id)] or pois[id]; if not v then return end
        name:SetText(v.name or names[id] or ''); jobs:SetText(v.jobs or ''); icon=v.icon or 1; combo:ChooseOptionID(icon)
        local c=v.color or {}; mix:SetColor(Color(c.r or 255,c.g or 255,c.b or 255)); status:SetText('Modification du lieu n°'..id)
    end
    refreshAdmin=function()
        if not IsValid(list) then return end
        list:Clear(); for i=1,64 do local v=pois[tostring(i)] or pois[i]; if v then list:AddLine(i,v.name or names[i] or 'Lieu',v.jobs~='' and (v.jobs or 'Public') or 'Public',v.missing and 'Non placé' or (v.auto and 'À vérifier' or 'OK')) end end
    end
    refreshAdmin(); net.Start(P..'request'); net.SendToServer()
    f.OnRemove=function() refreshAdmin=nil end
end)
local function sendEdit(i,x,y,deleting)
    net.Start(P..'edit'); net.WriteUInt(i,8); net.WriteBool(deleting or false)
    if not deleting then net.WriteFloat(x); net.WriteFloat(y) end
    net.SendToServer()
end
local function inside(x,y,r)
    return r and x>=r.x and y>=r.y and x<=r.x+r.w and y<=r.y+r.h
end
local function insideMap(x,y,m)
    if not inside(x,y,m) then return false end
    local r=m.radius or 0
    local cx=math.Clamp(x,m.x+r,m.x+m.w-r); local cy=math.Clamp(y,m.y+r,m.y+m.h-r)
    return (x-cx)^2+(y-cy)^2<=r*r+0.01
end
local function screenWorld(m,x,y)
    return wx0+(m.u0+(x-m.x)/m.w*m.span)*worldW, wy0+worldH-(m.v0+(y-m.y)/m.h*m.span)*worldH
end
local function projectMap(m,x,y)
    return m.x+((x-wx0)/worldW-m.u0)/m.span*m.w,m.y+((wy0+worldH-y)/worldH-m.v0)/m.span*m.h
end
local function changeZoom(delta)
    if not opened or editing or not interactive or stage~='ready' or not layout then return end
    local m=layout.map; local x,y=gui.MousePos()
    if not insideMap(x,y,m) then return end
    local u,v=(x-m.x)/m.w,(y-m.y)/m.h
    local oldSpan=1/zoom; local nextZoom=math.Clamp(zoom*1.25^delta,1,5)
    if nextZoom==zoom then return end
    local span=1/nextZoom
    viewU=math.Clamp(viewU+u*(oldSpan-span),0,1-span)
    viewV=math.Clamp(viewV+v*(oldSpan-span),0,1-span)
    zoom=nextZoom
end
local function updateWheelPanel()
    if not opened or editing or not interactive or stage~='ready' or not layout then return end
    local m=layout.map
    if not IsValid(wheelPanel) then
        wheelPanel=vgui.Create('DPanel'); wheelPanel:SetKeyboardInputEnabled(false); wheelPanel:SetMouseInputEnabled(true)
        wheelPanel.Paint=function() end
        wheelPanel.OnMouseWheeled=function(_,delta)
            if RealTime()-lastWheel>0.025 then changeZoom(delta); lastWheel=RealTime() end
            return true
        end
    end
    wheelPanel:SetPos(math.floor(m.x),math.floor(m.y)); wheelPanel:SetSize(math.ceil(m.w),math.ceil(m.h))
end
hook.Add('StartChat',P..'chat',function() chatting=true end)
hook.Add('FinishChat',P..'chat',function() chatting=false end)
-- Separate callbacks to stay below the GMod Lua 5.1 limit of 60 upvalues.
local function updateKeys()
    local down=input.IsKeyDown(KEY_M)
    local pressed=down and not held
    held=down
    local blocked=chatting or gui.IsGameUIVisible() or gui.IsConsoleVisible()
    local focused=IsValid(vgui.GetKeyboardFocus())
    if pendingOpen and not blocked and IsValid(LocalPlayer()) then pendingOpen=false; openMap(); return false end
    if opened and input.IsKeyDown(KEY_ESCAPE) and not gui.IsConsoleVisible() then
        gui.HideGameUI(); closeMap(); return false
    end
    if opened then
        if blocked or not IsValid(LocalPlayer()) then closeMap()
        elseif pressed then closeMap() end
    elseif pressed and not blocked and not focused and not vgui.CursorVisible() then
        openMap()
    end
    return true
end
local function updateArrivalAndAdmin()
    local lp=LocalPlayer()
    if destination and IsValid(lp) and lp:Alive() then
        local p=lp:GetPos()
        if (p.x-destination.x)^2+(p.y-destination.y)^2<=ARRIVAL^2 then
            setDestination(); chat.AddText(accent(),'GPS : ',white,'Destination atteinte.')
        end
    end
    if editing and (not IsValid(lp) or not lp:IsSuperAdmin()) then closeMap() end
    if editing and layout and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() then
        local mx,my=gui.MousePos(); local l=input.IsMouseDown(MOUSE_LEFT); local r=input.IsMouseDown(MOUSE_RIGHT)
        if l and not clickHeld then
            if inside(mx,my,layout.close) then closeMap()
            else
                for i,rect in ipairs(layout.rows) do if inside(mx,my,rect) then selected=i; break end end
                if stage=='ready' and insideMap(mx,my,layout.map) then
                    local x,y=screenWorld(layout.map,mx,my)
                    sendEdit(selected,x,y,false)
                end
            end
        end
        if r and not rightHeld and layout then
            for i,rect in ipairs(layout.rows) do if inside(mx,my,rect) then sendEdit(i,0,0,true); break end end
        end
        clickHeld=l; rightHeld=r
    end
end
local function updateNavigation()
    if opened and not editing then
        -- Mouse is available by default. Hold Alt for free camera movement.
        local want=not (input.IsKeyDown(KEY_LALT) or input.IsKeyDown(KEY_RALT))
        if want and not interactive and not vgui.CursorVisible() then
            interactive=true; gui.EnableScreenClicker(true); clickHeld=true; rightHeld=true
        elseif not want then releaseInteraction() end
        if interactive then
            updateWheelPanel()
            local mx,my=gui.MousePos(); local l=input.IsMouseDown(MOUSE_LEFT); local r=input.IsMouseDown(MOUSE_RIGHT)
            local middle=input.IsMouseDown(MOUSE_MIDDLE)
            if layout and stage=='ready' then
                local m=layout.map
                if middle and (dragX or insideMap(mx,my,m)) then
                    if dragX then
                        local span=1/zoom
                        viewU=math.Clamp(viewU-(mx-dragX)/m.w*span,0,1-span)
                        viewV=math.Clamp(viewV-(my-dragY)/m.h*span,0,1-span)
                    end
                    dragX,dragY=mx,my
                else dragX,dragY=nil,nil end
                if insideMap(mx,my,m) and not middle then
                    if l and not clickHeld then
                        local x,y=screenWorld(m,mx,my)
                        local best,bestId,dist=nil,nil,26^2
                        for k,v in pairs(pois) do if visible(v) then
                            local sx,sy=projectMap(m,v.x,v.y)
                            local d=(mx-sx)^2+(my-sy+12)^2
                            if insideMap(sx,sy,m) and d<dist then best,bestId,dist=v,tonumber(k),d end
                        end end
                        if best then setDestination(best.x,best.y,best.name,bestId) else setDestination(x,y,'Destination personnelle') end
                    end
                    if r and not rightHeld then setDestination() end
                end
            end
            clickHeld=l; rightHeld=r
        end
        if RealTime()>=nextStreet then nextStreet=RealTime()+2; pcall(function() net.Start(P..'streetreq'); net.SendToServer() end) end
        if destination and RealTime()>=nextRoute then nextRoute=RealTime()+4; pcall(requestRoute) end
    end
    if IsValid(adminFrame) and (not IsValid(LocalPlayer()) or not LocalPlayer():IsSuperAdmin()) then adminFrame:Remove() end
end
local function updateGeometry()
    if surfaceDirty and stage=='ready' and opened then stage='idle'; faces={}; raw=nil; begin() end
    if stage=='scan' then
        local deadline=SysTime()+0.003
        local ok,msg=pcall(function()
            while index<=#raw and SysTime()<deadline do collect(raw[index]); index=index+1 end
            if index>#raw then
                raw=nil
                if #faces==0 then fail('Aucune surface exploitable.'); return end
                propsThread=coroutine.create(readScenery); stage='scenery'
            end
        end)
        if not ok then fail(tostring(msg)) end
    elseif stage=='scenery' then
        local deadline=SysTime()+0.003
        while propsThread and SysTime()<deadline do
            local ok,msg=coroutine.resume(propsThread)
            if not ok or coroutine.status(propsThread)=='dead' then
                closeProps(); propsThread=nil
                if not ok then print('[SouthSide Minimap] Décors BSP optionnels : '..tostring(msg)) end
                local success,why=pcall(function()
                    local margin=math.max(256,math.max(maxx-minx,maxy-miny)*0.025)
                    worldW=maxx-minx+margin*2; worldH=maxy-miny+margin*2
                    if worldW<=0 or worldH<=0 or math.max(worldW,worldH)>100000 then fail('Dimensions de carte invalides.'); return end
                    wx0=minx-margin; wy0=miny-margin
                    table.sort(faces,function(a,b) return a.z<b.z end)
                    -- Explicit corrections are optional overlays in the existing renderer.
                    for _,kind in ipairs({'quai','toit'}) do
                        for _,v in ipairs(manualSurfaces) do
                            if v.kind==kind then
                                faces[#faces+1]={v={{x=v.x1,y=v.y1},{x=v.x1,y=v.y2},{x=v.x2,y=v.y2},{x=v.x2,y=v.y1}},z=v.z,c=kind=='toit' and Color(166,173,174) or Color(136,137,131),roof=kind=='toit',area=(v.x2-v.x1)*(v.y2-v.y1)}
                            end
                        end
                    end
                    surfaceDirty=false
                    RT_SIZE=math.min(4096,render.MaxTextureWidth(),render.MaxTextureHeight())
                    RT_SIZE=RT_SIZE>=4096 and 4096 or (RT_SIZE>=2048 and 2048 or 1024)
                    rt=GetRenderTarget('ssmap7_geom_'..RT_SIZE..'_'..game.GetMap(),RT_SIZE,RT_SIZE,false)
                    RT_SIZE=rt:Width()
                    rtMat=CreateMaterial('ssmap7_geom_mat_'..RT_SIZE..'_'..game.GetMap(),'UnlitGeneric',{['$basetexture']=rt:GetName(),['$vertexcolor']='1',['$vertexalpha']='1',['$translucent']='1'})
                    paintIndex=1; stage='paint'
                end)
                if not success then fail(tostring(why)) end
            end
        end
    end
end
hook.Add('Think',P..'think',function()
    if not supported() then return end
    if not updateKeys() then return end
    updateArrivalAndAdmin()
    updateNavigation()
    updateGeometry()
end)
hook.Add('PlayerBindPress',P..'interaction',function(_,bind,pressed)
    if not opened or (not interactive and not editing) then return end
    bind=string.lower(bind)
    if bind=='invnext' or bind=='invprev' then
        if pressed and not editing and RealTime()-lastWheel>0.025 then changeZoom(bind=='invprev' and 1 or -1); lastWheel=RealTime() end
        return true
    end
    if bind:find('+attack',1,true) then return true end
end)
-- Rasterize static world polygons once, in batches, outside HUD drawing.
hook.Add('PostRender',P..'paint',function()
    if stage~='paint' then return end
    render.PushRenderTarget(rt)
    if paintIndex==1 then render.Clear(mapBg.r,mapBg.g,mapBg.b,255,true,true) end
    cam.Start2D(); local oldClip=DisableClipping(true); draw.NoTexture()
    render.OverrideAlphaWriteEnable(true,false)
    render.PushFilterMin(TEXFILTER.ANISOTROPIC); render.PushFilterMag(TEXFILTER.LINEAR)
    local deadline=SysTime()+0.004
    local ok,msg=pcall(function()
        while paintIndex<=#faces and SysTime()<deadline do
            local f=faces[paintIndex]; local verts={}
            for i,v in ipairs(f.v) do
                verts[i]={x=(v.x-wx0)/worldW*RT_SIZE,y=(wy0+worldH-v.y)/worldH*RT_SIZE,
                    u=f.texture and v.x/f.texture.w or 0,v=f.texture and -v.y/f.texture.h or 0}
            end
            if f.prop or (f.roof and f.area>70000) then
                local shadow={}; local d=f.prop and 3 or math.Clamp(math.sqrt(f.area)/worldW*RT_SIZE*0.035,1,7)
                for i,v in ipairs(verts) do shadow[i]={x=v.x+d,y=v.y+d} end
                draw.NoTexture(); surface.SetDrawColor(15,23,26,f.prop and 110 or 64); surface.DrawPoly(shadow)
            end
            draw.NoTexture(); surface.SetDrawColor(f.c); surface.DrawPoly(verts)
            if f.tree then
                local cx,cy=0,0
                for _,v in ipairs(verts) do cx=cx+v.x; cy=cy+v.y end
                cx,cy=cx/#verts,cy/#verts
                local crown={}
                for i,v in ipairs(verts) do crown[i]={x=cx+(v.x-cx)*0.73-1,y=cy+(v.y-cy)*0.73-1} end
                surface.SetDrawColor(104,139,83,205); surface.DrawPoly(crown)
            end
            if f.texture then
                surface.SetMaterial(f.texture.mat); surface.SetDrawColor(255,255,255,165); surface.DrawPoly(verts)
            end
            if f.roof and f.area>24000 then
                draw.NoTexture(); surface.SetDrawColor(35,42,45,95)
                for i,a in ipairs(verts) do local b=verts[i%#verts+1]; surface.DrawLine(a.x,a.y,b.x,b.y) end
            end
            paintIndex=paintIndex+1
        end
    end)
    render.PopFilterMag(); render.PopFilterMin(); render.OverrideAlphaWriteEnable(false,true); DisableClipping(oldClip); cam.End2D(); render.PopRenderTarget()
    if not ok then fail(tostring(msg)); return end
    if paintIndex>#faces then stage='ready'; faces={}; print('[SouthSide Minimap] Carte V7 générée. Décors statiques : '..propCount) end
end)
local function px(n) return math.max(1,math.floor(n*math.Clamp(ScrH()/1080,0.65,1.3)+0.5)) end
local fontH=0
local function fonts()
    if fontH==ScrH() then return end
    fontH=ScrH()
    surface.CreateFont('SSMap7Title',{font='Roboto',size=px(24),weight=900,antialias=true,extended=true})
    surface.CreateFont('SSMap7Text',{font='Roboto',size=px(16),weight=650,antialias=true,extended=true})
    surface.CreateFont('SSMap7Small',{font='Roboto',size=px(13),weight=520,antialias=true,extended=true})
end
-- GPS marker: white ring, blue dot, directional cone, and smooth heading.
local function circle(x,y,r,col)
    local v={}
    for i=0,39 do local a=i*math.pi/20; v[#v+1]={x=x+math.cos(a)*r,y=y+math.sin(a)*r} end
    draw.NoTexture(); surface.SetDrawColor(col); surface.DrawPoly(v)
end
local smoothYaw
local function arrow(x,y,yaw)
    smoothYaw=smoothYaw or yaw
    smoothYaw=smoothYaw+math.AngleDifference(yaw,smoothYaw)*math.min(1,FrameTime()*18)
    local a=math.rad(-smoothYaw); local r=px(26)
    local cone={{x=x,y=y}}
    for i=0,14 do local t=a-math.rad(32)+math.rad(64)*i/14; cone[#cone+1]={x=x+math.cos(t)*r,y=y+math.sin(t)*r} end
    draw.NoTexture(); surface.SetDrawColor(accent(95)); surface.DrawPoly(cone)
    circle(x,y,px(10),Color(5,14,24,185)); circle(x,y,px(8),white); circle(x,y,px(5.5),accent())
    local tx,ty=x+math.cos(a)*px(17),y+math.sin(a)*px(17)
    circle(tx,ty,px(2.5),white)
end
concommand.Add('ssmap_rebuild',function()
    if stage=='scan' or stage=='scenery' or stage=='paint' then return end
    stage='idle'; faces={}; raw=nil; matCache={}; begin()
end)
local function destinationPin(x,y)
    local r=px(10); local col=Color(255,191,65)
    draw.NoTexture(); surface.SetDrawColor(Color(12,18,26,245))
    surface.DrawPoly({{x=x-r,y=y-r},{x=x+r,y=y-r},{x=x,y=y+px(3)}})
    circle(x,y-r,r+px(2),Color(10,17,25,240)); circle(x,y-r,r,white); circle(x,y-r,r-px(2),col)
    circle(x,y-r,px(3),Color(20,27,34))
end
local function drawWorldDestination(ply)
    if not destination or not ply:Alive() then return end
    local pos=Vector(destination.x,destination.y,destination.z or ply:GetPos().z+64)
    local point=pos:ToScreen(); local margin=px(45)
    local x,y=math.Clamp(point.x,margin,ScrW()-margin),math.Clamp(point.y,margin,ScrH()-margin)
    if not point.visible or (pos-EyePos()):Dot(EyeAngles():Forward())<=0 then
        local rel=math.AngleDifference((pos-EyePos()):Angle().y,EyeAngles().y)
        x=rel>0 and margin or ScrW()-margin; y=ScrH()*0.5
    end
    destinationPin(x,y)
    local text=destination.name..' · '..distanceText(ply:GetPos(),destination.x,destination.y)
    surface.SetFont('SSMap7Small'); local tw=surface.GetTextSize(text)+px(16)
    local tx=math.Clamp(x-tw/2,px(4),ScrW()-tw-px(4))
    draw.RoundedBox(px(7),tx,y+px(8),tw,px(21),Color(8,15,24,210))
    draw.SimpleText(text,'SSMap7Small',tx+tw/2,y+px(18),white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end
local function paintMap()
    if not supported() or gui.IsGameUIVisible() or gui.IsConsoleVisible() then return end
    local ply=LocalPlayer(); if not IsValid(ply) then return end
    fonts()
    fade=math.Approach(fade,opened and 1 or 0,FrameTime()*9)
    if not opened then
        drawWorldDestination(ply)
        local hint='Appuyer sur M pour ouvrir la map'
        surface.SetFont('SSMap7Text'); local tw=surface.GetTextSize(hint)
        local hx,hy=px(20),math.max(px(8),ScrH()-px(hintOffset:GetInt()))
        draw.RoundedBox(px(9),hx,hy,tw+px(20),px(26),Color(8,15,23,105))
        draw.SimpleText(hint,'SSMap7Text',hx+px(10),hy+px(13),white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        if fade<=0 then return end
    end
    surface.SetAlphaMultiplier(fade)
    local sw,sh=ScrW(),ScrH(); local f=math.Clamp(size:GetFloat(),0.45,0.90)
    local pad=px(12); local top=editing and px(48) or 0; local foot=editing and px(32) or 0
    local maxW=sw*(editing and 0.90 or math.min(0.94,f+0.12))
    local maxH=sh*(editing and 0.88 or f)
    local side=editing and math.min(px(255),math.floor(maxW*0.30)) or 0
    local gap=editing and px(12) or 0
    local extra=editing and pad*2 or 0
    local avail=maxW-side-gap-extra; local mh=maxH-top-foot-extra
    local ratio=stage=='ready' and worldW/worldH or 1
    local mapW=math.min(avail,mh*ratio); local mapH=mapW/ratio
    if mapW<40 or mapH<40 then return end
    local w=mapW+side+gap+extra; local h=mapH+top+foot+extra
    local x,y=math.floor((sw-w)/2),math.floor((sh-h)/2)
    local mx,my=x+(editing and pad or 0),y+top+(editing and pad or 0)
    avail,mh=mapW,mapH
    local mw=mapW+side+gap
    local m={x=mx,y=my,w=mapW,h=mapH}
    local close
    if editing then
        draw.RoundedBox(px(26),x,y,w,h,Color(10,20,33,160))
        draw.SimpleText('SOUTHSIDE — CONFIGURATION','SSMap7Title',mx,y+pad,white)
        close={x=x+w-pad-px(38),y=y+pad,w=px(38),h=px(28)}
        draw.RoundedBox(px(10),close.x,close.y,close.w,close.h,Color(31,47,64,170))
        draw.SimpleText('X','SSMap7Text',close.x+close.w/2,close.y+close.h/2,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    local radius=math.min(px(34),mapW/5,mapH/5)
    m.radius=radius; m.u0=editing and 0 or viewU; m.v0=editing and 0 or viewV; m.span=editing and 1 or 1/zoom
    if stage=='ready' then
        local function project(a,b) return projectMap(m,a,b) end
        -- Draw a rounded textured polygon directly: no stencil dependency or rectangular side panels.
        local verts={}
        local function corner(cx,cy,start)
            for i=0,16 do
                local a=math.rad(start+i*90/16); local vx,vy=cx+math.cos(a)*radius,cy+math.sin(a)*radius
                verts[#verts+1]={x=vx,y=vy,u=m.u0+(vx-m.x)/m.w*m.span,v=m.v0+(vy-m.y)/m.h*m.span}
            end
        end
        corner(m.x+m.w-radius,m.y+radius,-90)
        corner(m.x+m.w-radius,m.y+m.h-radius,0)
        corner(m.x+radius,m.y+m.h-radius,90)
        corner(m.x+radius,m.y+radius,180)
        render.SetScissorRect(mx,my,mx+avail,my+mh,true)
        draw.RoundedBox(radius,m.x,m.y,m.w,m.h,Color(7,13,21,35))
        render.PushFilterMin(TEXFILTER.ANISOTROPIC); render.PushFilterMag(TEXFILTER.LINEAR)
        surface.SetMaterial(rtMat); surface.SetDrawColor(255,255,255,math.floor(math.Clamp(opacity:GetFloat(),0.35,1)*255)); surface.DrawPoly(verts)
        render.PopFilterMag(); render.PopFilterMin()
        local occupied={}
        local p=ply:GetPos()
        -- Route only depicts connected graph edges, never an invented straight-line route.
        if destination and not editing then
            local function segment(ax,ay,bx,by)
                local dx,dy=bx-ax,by-ay; local d=math.sqrt(dx*dx+dy*dy); if d<0.1 then return end
                local function band(width,col)
                    local nx,ny=-dy/d*width/2,dx/d*width/2
                    draw.NoTexture(); surface.SetDrawColor(col); surface.DrawPoly({{x=ax+nx,y=ay+ny},{x=ax-nx,y=ay-ny},{x=bx-nx,y=by-ny},{x=bx+nx,y=by+ny}})
                end
                band(px(7),Color(7,15,24,205)); band(px(4),accent()); circle(bx,by,px(2),accent())
            end
            for i=2,#route do local ax,ay=project(route[i-1].x,route[i-1].y); local bx,by=project(route[i].x,route[i].y); segment(ax,ay,bx,by) end
        end
        local function overlaps(a,b) return a.x<b.x+b.w and b.x<a.x+a.w and a.y<b.y+b.h and b.y<a.y+a.h end
        local function label(name,sx,sy,ih)
            surface.SetFont('SSMap7Small'); local tw=surface.GetTextSize(name)
            local lw,lh=tw+px(12),px(18)
            for _,off in ipairs({{-lw/2,-ih-lh-px(2)},{px(17),-ih/2-lh/2},{-lw-px(17),-ih/2-lh/2},{-lw/2,px(3)}}) do
                local r={x=sx+off[1],y=sy+off[2],w=lw,h=lh}
                local ok=r.x>=mx and r.x+r.w<=mx+avail and r.y>=my and r.y+r.h<=my+mh
                for _,o in ipairs(occupied) do if overlaps(r,o) then ok=false; break end end
                if ok then
                    occupied[#occupied+1]=r
                    draw.RoundedBox(5,r.x,r.y,r.w,r.h,Color(7,15,24,165))
                    draw.SimpleText(name,'SSMap7Small',r.x+r.w/2,r.y+r.h/2,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
                    return
                end
            end
        end
        local order={4,3,1,2,5,6,7,8,9}; for i=10,64 do order[#order+1]=i end
        for _,i in ipairs(order) do
            local pos=pois[tostring(i)] or pois[i]
            if visible(pos) then
                local name=pos.name or names[i] or 'Lieu'
                local sx,sy=project(pos.x,pos.y); local iw,ih=px(i==4 and 27 or 24),px(i==4 and 31 or 28)
                if insideMap(sx,sy,m) then
                    local c=pos.color or {}; surface.SetMaterial(pinMats[pos.icon or i] or pinMats[1]); surface.SetDrawColor(c.r or 255,c.g or 255,c.b or 255,pos.auto and 220 or 255)
                    surface.DrawTexturedRect(sx-iw/2,sy-ih,iw,ih)
                    local text=(pos.auto and '~ ' or '')..name
                    if not editing and distances:GetBool() then text=text..' · '..distanceText(p,pos.x,pos.y) end
                    label(text,sx,sy,ih)
                end
            end
        end
        if not smoothX or (p.x-smoothX)^2+(p.y-smoothY)^2>1500^2 then smoothX,smoothY=p.x,p.y end
        local blend=1-math.exp(-FrameTime()*20); smoothX=Lerp(blend,smoothX,p.x); smoothY=Lerp(blend,smoothY,p.y)
        local sx,sy=project(smoothX,smoothY)
        -- Do not fake the player position if it falls outside the zoomed viewport.
        if insideMap(sx,sy,m) then arrow(sx,sy,ply:EyeAngles().y) end
        if destination and not editing then
            local tx,ty=project(destination.x,destination.y)
            if insideMap(tx,ty,m) then destinationPin(tx,ty) end
        end
        render.SetScissorRect(0,0,0,0,false)
        if not editing then
            local function pill(t,yy)
                surface.SetFont('SSMap7Small'); local tw=surface.GetTextSize(t); local ww=math.min(m.w-px(12),tw+px(20))
                draw.RoundedBox(px(10),m.x+(m.w-ww)/2,yy,ww,px(24),Color(8,15,24,190))
                render.SetScissorRect(m.x+(m.w-ww)/2,yy,m.x+(m.w+ww)/2,yy+px(24),true)
                draw.SimpleText(t,'SSMap7Small',m.x+m.w/2,yy+px(12),white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
                render.SetScissorRect(0,0,0,0,false)
            end
            if street~='' and RealTime()-streetAt<5 then pill(street,m.y+px(10)) end
            if destination then
                local mode=routeMode==1 and 'Route' or (routeMode==2 and 'À pied' or (routeMode==0 and 'Itinéraire indisponible' or 'Calcul…'))
                pill(destination.name..'  ·  '..distanceText(p,destination.x,destination.y)..'  ·  '..mode,m.y+m.h-px(36))
            elseif interactive then pill('Clic : destination  •  Molette : zoom',m.y+m.h-px(36)) end
            if not destination and not interactive then pill('Relâcher Alt : réactiver la souris',m.y+m.h-px(36)) end
        end
    else
        draw.RoundedBox(radius,m.x,m.y,m.w,m.h,Color(7,13,21,105))
        local msg=stage=='error' and 'Plan indisponible : voir la console' or 'Construction du plan de SouthSide…'
        draw.SimpleText(msg,'SSMap7Text',mx+avail/2,my+mh/2,muted,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
    layout={map=m,rows={},close=close}
    if editing then
        local sx=mx+avail+px(12); local sy=my; local rowH=math.min(px(49),math.floor((mh-px(62))/#names))
        draw.RoundedBox(16,sx,sy,side,mh,Color(17,30,44,228))
        draw.SimpleText('PLACER LES LIEUX','SSMap7Text',sx+px(10),sy+px(10),white)
        draw.SimpleText('Sélectionner puis cliquer sur le plan','SSMap7Small',sx+px(10),sy+px(32),muted)
        for i,name in ipairs(names) do
            local r={x=sx+px(6),y=sy+px(55)+(i-1)*rowH,w=side-px(12),h=rowH-px(3)}
            layout.rows[i]=r
            draw.RoundedBox(10,r.x,r.y,r.w,r.h,i==selected and Color(27,81,125,235) or Color(25,41,57,220))
            local is=math.min(px(26),r.h-px(4))
            surface.SetMaterial(pinMats[i]); surface.SetDrawColor(255,255,255); surface.DrawTexturedRect(r.x+px(5),r.y+(r.h-is)/2,is,is)
            draw.SimpleText((pois[tostring(i)] or {}).name or name,'SSMap7Small',r.x+is+px(10),r.y+r.h/2,white,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
            local pos=pois[tostring(i)] or pois[i]; if pos and pos.missing then pos=nil end
            draw.SimpleText(pos and (pos.auto and '~' or 'OK') or '—','SSMap7Small',r.x+r.w-px(5),r.y+r.h/2,pos and (pos.auto and Color(255,190,110) or Color(106,220,172)) or muted,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
        end
    end
    if editing then
        local footer=y+h-pad-foot/2
        draw.SimpleText('M / Échap : fermer  •  Clic droit : retirer un lieu','SSMap7Small',mx,footer,muted,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    end
end
hook.Add('HUDPaint',P..'hud',function()
    local old=surface.GetAlphaMultiplier()
    local ok,err=xpcall(paintMap,debug.traceback)
    surface.SetAlphaMultiplier(old); render.SetScissorRect(0,0,0,0,false)
    if not ok then
        local message=tostring(err)
        if message~=lastPaintError then ErrorNoHalt('[SouthSide V14] '..message..'\n'); lastPaintError=message end
        if opened then
            draw.RoundedBox(12,ScrW()/2-220,ScrH()/2-42,440,84,Color(10,18,28,230))
            draw.SimpleText('Erreur de rendu — ssmap_status dans la console','DermaDefault',ScrW()/2,ScrH()/2-10,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
            draw.SimpleText('M / Échap : fermer','DermaDefault',ScrW()/2,ScrH()/2+12,white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        end
    end
end)

