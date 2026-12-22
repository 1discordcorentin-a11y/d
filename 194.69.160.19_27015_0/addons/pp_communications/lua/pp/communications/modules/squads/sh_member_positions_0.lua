-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/squads/sh_member_positions.lua
local S,C,D=SquadSystem,PP_Core.Critical,PP_Core.Demand
local M={TTL=3,Limit=128}
S.MemberMarkers=M
local codecPath="pp/communications/modules/squads/runtime/sh_member_marker_codec.lua"
if SERVER then AddCSLuaFile(codecPath) end
local Codec=include(codecPath)
local deltaUserInfo="pp_squad_markers_delta"
local deltaTimeUserInfo="pp_squad_markers_delta_time"
local deltaSparseUserInfo="pp_squad_markers_delta_sparse"
local function finite(v)
    return type(v)=="number" and v==v and v>-math.huge and v<math.huge
end
local function actor(ply,recipient)
    local a=IsValid(ply) and C.Actor(ply)
    if not C.ValidActor(a) or a.character_id<=0 then return end
    if SERVER then
        local ready
        if PPChar and isfunction(PPChar.IsPublicCharacterStateReady) then
            ready=PPChar.IsPublicCharacterStateReady(ply,a)
        end
        if ready==nil then
            if not isfunction(C.Describe) then return end
            local identity=C.Describe(1,ply,recipient or ply)
            local gameplay=C.Describe(2,ply,recipient or ply)
            ready=identity.status=="ready" and gameplay.status=="ready"
        end
        if not ready then return end
    elseif not isfunction(C.IsReady) or not C.IsReady(1,a) or not C.IsReady(2,a) then return end
    return a
end
local function owner(ply)
    local a=actor(ply)
    if not a then return end
    return {key=C.ActorKey(a),characterID=a.character_id,resolver=owner}
end
local function hidden(ply)
    local sensors=PPSensors
    if sensors and sensors.SquadMarkerHidden then return sensors.SquadMarkerHidden(ply) end
    local resolve=sensors and sensors.IdentityHidden
    if resolve and resolve==sensors.DefaultIdentityHidden then return resolve(ply,CLIENT,true)==true end
    return ply:GetNWBool("PP_CoreStaffNoClipActive",false) or (sensors and sensors.IdentityHidden(ply,CLIENT))==true
end
if SERVER then
    local publication
    local function authorizedRecipient(ply, identity)
        return IsValid(ply) and ply:IsPlayer() and ply:Alive() and (identity and identity.resolver==owner or actor(ply)~=nil)
            and not PPChar.ReadPlayerState(ply,"PPChar_NoActiveCharacter",true)
            and S.PP and S.PP:GetPlayerForce(ply)~="EM"
    end
    local function eligibleMember(member)
        return IsValid(member) and member:Alive() and not hidden(member)
            and not PPChar.ReadPlayerState(member,"PPChar_NoActiveCharacter",true)
    end
    local function markerPosition(member)
        local pos=member:GetPos()
        if finite(pos.x) and finite(pos.y) and finite(pos.z) then return pos end
    end
	-- Les membres, identités et positions sont déjà communs à cette publication.
	-- Attendre que le premier destinataire ait lui aussi été observé par un pair.
	local MIN_SHARED_MEMBERS = 12
	local function groupRows(current, entry, candidates, ply)
		if not entry.members then
			if not entry.first then
				entry.first = ply
				current.equalRows = current.equalRows or {}
				return
			end
			if not current.memberRows[entry.first] then return end
			local members, seen = {}, {}
			for index, member in ipairs(candidates) do
				local row = current.memberRows[member]
				local key = current.actorKeys[current.actors[member]]
				if not row or not key or seen[key] then
					entry.separate = true
					return
				end
				members[index], seen[key] = row, member
			end
			entry.members, entry.seen = members, seen
		end
		if #entry.members ~= #candidates then return end
		local own = current.memberRows[ply]
		local rows = {}
		for index, row in ipairs(entry.members) do
			if current.memberRows[candidates[index]] ~= row then return end
			if row ~= own then rows[#rows + 1] = row end
		end

		return rows, entry.seen
	end

    local function capture(ply, scopeOnly, includeViewer, identity)
        if not authorizedRecipient(ply, identity) then return end
        local current=not scopeOnly and publication or nil
        local candidates=current and current.candidates and current.candidates(ply)
            or S.PP:GetSubSquadMembers(ply)
        if #candidates>M.Limit+1 then return end
		local entry = not includeViewer and current and current.shared and current.shared[candidates]
		if entry and not entry.separate and #candidates >= MIN_SHARED_MEMBERS then
			local rows, seen = groupRows(current, entry, candidates, ply)
			if rows then return rows, seen end
		end
        local eligibility=current and current.eligibility
        local positions=current and current.positions
        local actors=current and current.actors
        local actorKeys=current and current.actorKeys
        local memberRows=current and current.memberRows
        local rows,seen=not scopeOnly and {} or nil,{}
        for _,member in ipairs(candidates) do
            if member~=ply or includeViewer then
                local allowed=eligibility and eligibility[member]
                if allowed==nil then
                    allowed=eligibleMember(member)
                    if eligibility then eligibility[member]=allowed end
                end
                local a
                if allowed then
                    a=actors and actors[member]
                    if a==nil then
                        a=actor(member,ply) or false
                        if actors then actors[member]=a end
                    end
                end
                local key
                if a then
                    key=actorKeys and actorKeys[a]
                    if not key then
                        key=C.ActorKey(a)
                        if actorKeys then actorKeys[a]=key end
                    end
                end
                if key and not seen[key] then
                    local pos=positions and positions[member]
                    if pos==nil then
                        pos=markerPosition(member) or false
                        if positions then positions[member]=pos end
                    end
                    if pos then
                        seen[key]=true
                        if rows then
                            local row=memberRows and memberRows[member]
                            if not row then
                                row={a.epoch,a.user_id,a.steam_id,a.selection,a.character_id,pos.x,pos.y,pos.z+30}
                                if memberRows then memberRows[member]=row end
                            end
                            rows[#rows+1]=row
                        end
                    end
                end
            end
        end
        return scopeOnly and true or rows,seen
    end
    local function scopeSignature(seen, viewer)
        local keys={}
		for key, subject in pairs(seen) do
			if subject ~= viewer then keys[#keys + 1] = key end
		end
        table.sort(keys)
        return table.concat(keys,"|")
    end
    local function captureForSnapshot(ply, identity)
        if not publication then return capture(ply,nil,nil,identity) end
        local cached=publication.captures[ply]
        if cached==nil then
            local rows,seen=capture(ply,nil,nil,identity)
            cached=rows and {rows=rows,seen=seen} or false
            publication.captures[ply]=cached
        end
        if cached then return cached.rows,cached.seen end
    end
    function M.Capture(ply)
        local rows,seen=captureForSnapshot(ply)
        if rows then return rows,scopeSignature(seen, ply) end
    end
    local function sameRows(left, right)
        if not left or #left ~= #right then return false end
		local equal = publication and publication.equalRows
		for index, row in ipairs(right) do
			local previous = left[index]
			if not equal or equal[row] ~= previous then
				for field = 1, 8 do
					if previous[field] ~= row[field] then return false end
				end
				if equal then equal[row] = previous end
			end
		end
        return true
    end
    local function indexScope(rows)
        local indexed={}
        for _,row in ipairs(rows) do
            local id=row[2]
            if indexed[id] then return end
            indexed[id]=row
        end
        return indexed
    end
    local function sharedSnapshot(ply,rows,now,identity)
        local current=publication
        if not current or not current.shared then return end
        local group=current.candidates(ply)
        local entry=group and current.shared[group]
        if not entry or #rows>=M.Limit then return end
        local value=entry.value
        if value==nil then
            local members=capture(ply,false,true,identity)
            value=members and #members<=M.Limit and indexScope(members)
                and {version=1,at=now,members=members,shared=true} or false
            entry.value=value
        end
        local own=current.memberRows[ply]
        if not value or not own or #value.members~=#rows+1 then return end
        local index=1
        for _,row in ipairs(value.members) do
            if row~=own then
                if row~=rows[index] then return end
                index=index+1
            end
        end
        return value
    end
    local nativeSend = net.Send
    local nativeSendInfo = debug.getinfo(nativeSend,"S")
    local canonicalActor = C.Actor
    local canonicalPublicState = PPChar.IsPublicCharacterStateReady
    local canonicalDescribe, canonicalActorKey = C.Describe, C.ActorKey
    local canonicalSensors = PPSensors
    local canonicalHidden = canonicalSensors and canonicalSensors.Hidden
    local canonicalFacts = canonicalSensors and canonicalSensors.IdentityHiddenFacts
    local canonicalIdentity = canonicalSensors and canonicalSensors.IdentityHidden
    local canonicalStaff = PPStaffSafety and PPStaffSafety.DefaultIsHidden
    local function canShareCandidates()
        local sensors = PPSensors
        local staff = PPStaffSafety
        return nativeSendInfo.what == "C" and net.Send == nativeSend and C.Actor == canonicalActor
            and C.Describe == canonicalDescribe and C.ActorKey == canonicalActorKey
            and canonicalPublicState and PPChar.IsPublicCharacterStateReady == canonicalPublicState
            and sensors and sensors == canonicalSensors and sensors.IdentityHidden == canonicalIdentity
            and canonicalIdentity == sensors.DefaultIdentityHidden and sensors.Hidden == canonicalHidden
            and sensors.IdentityHiddenFacts == canonicalFacts and (not staff or staff.IsHidden == canonicalStaff)
    end

    local function currentCandidates(ply,batch)
        local policy = S.PP
        if not batch or not canShareCandidates() then
            if batch then batch.candidates = nil end
            return policy:GetSubSquadMembers(ply)
        end
        local index = batch.candidates
        if index and index.policy == policy and index.epoch == C.Epoch and index.count == player.GetCount()
            and index.check(policy) and index.builder == policy.BuildSubSquadCandidateIndex then return index.select(ply) end
        local build = policy.BuildSubSquadCandidateIndex
        if isfunction(build) then
            local select,check = build(policy,player.GetAll())
            if select and check then
                batch.candidates = {policy=policy,epoch=C.Epoch,count=player.GetCount(),builder=build,
                    select=select,check=check}
                return select(ply)
            end
        end
        batch.candidates = nil
        return policy:GetSubSquadMembers(ply)
    end

    local stream, originalBuild, originalAuthorize
    local nativeHeader, nativePrepare = D.WriteHeader, D.PrepareBytes
    -- Une seule exécution synchrone de l'outbox peut traiter plusieurs
    -- destinataires de la même escouade. Partager les faits publics du sujet
    -- pendant ce parcours uniquement. Le contrôle de session, les droits du
    -- destinataire et la comparaison de sa liste restent individuels.
    local function subjectChecks(batch)
        local index = batch and batch.candidates
        if not index or D.Metrics.capture or not nativeHeader or D.WriteHeader ~= nativeHeader
            or D.PrepareBytes ~= nativePrepare or stream.options.actor ~= owner
            or stream.options.build ~= originalBuild or stream.options.authorize ~= originalAuthorize
            or not C.HasSubjectOnlyDescriptor or not C.HasSubjectOnlyDescriptor(1)
            or not C.HasSubjectOnlyDescriptor(2) then
            if index then index.subjects = nil end
            return
        end
        local cache = index.subjects
        if not cache then cache = {} index.subjects = cache end
        return cache
    end

    local function visibleActor(member, ply, cache)
        local a = cache and cache[member]
        if a ~= nil then return a end
        a = eligibleMember(member) and actor(member, ply) or false
        if a and not markerPosition(member) then a = false end
        -- En noclip la visibilité peut dépendre d'une politique de permissions.
        if cache and IsValid(member) and member:GetMoveType() ~= MOVETYPE_NOCLIP then
            cache[member] = a
        end
        return a
    end

    -- Cette base n'existe que si la liste de chaque destinataire a déjà
    -- été comparée ligne par ligne à celle du groupe à la publication.
    -- Refaire la comparaison sur les acteurs présents pendant l'envoi.
    -- Dès qu'un cas particulier apparaît, utiliser le contrôle individuel.
    local function sameGroup(group, candidates, ply, cache)
        if cache[group] == candidates then return true end
        local rows = group.members
        if #rows ~= #candidates then return false end
        for i, member in ipairs(candidates) do
            local a = visibleActor(member, ply, cache)
            if not a or cache[member] ~= a then return false end
            local row = rows[i]
            if row[1]~=a.epoch or row[2]~=a.user_id or row[3]~=a.steam_id
                or row[4]~=a.selection or row[5]~=a.character_id then return false end
        end
        cache[group] = candidates
        return true
    end

    local function matchesScope(ply,expected,remaining,identity,batch,group)
        if not authorizedRecipient(ply,identity) then return false end
        local candidates=currentCandidates(ply,batch)
        if #candidates>M.Limit+1 then return false end
        local reuse=batch and not batch.markerSeenBusy and batch
        local cache = subjectChecks(reuse)
        if group and cache and sameGroup(group,candidates,ply,cache) then return true end
        local seen=reuse and reuse.markerSeen or {}
        local stamp=1
        if reuse then
            stamp=(reuse.markerSeenStamp or 0)+1
            reuse.markerSeen,reuse.markerSeenStamp,reuse.markerSeenBusy=seen,stamp,true
        end
        for _,member in ipairs(candidates) do
            if member~=ply then
                local a=visibleActor(member,ply,cache)
                if a then
                    local id=a.user_id
                    local row=expected[id]
                    if row and row[1]==a.epoch and row[3]==a.steam_id
                        and row[4]==a.selection and row[5]==a.character_id then
                        if seen[id]~=stamp then
                            seen[id]=stamp
                            remaining=remaining-1
                        end
                    else
                        remaining=-1
                        break
                    end
                end
            end
        end
        if reuse then reuse.markerSeenBusy=nil end
        return remaining==0
    end
    local function wireValue(value,ply)
        if not isfunction(ply.GetInfoNum) or ply:GetInfoNum(Codec.UserInfo,0)~=1 then return value end
        if publication and value.shared then
            local wire=publication.compact[value]
            if not wire then
                wire={markerBinary=value,shared=true}
                publication.compact[value]=wire
            end
            return wire
        end
        return {markerBinary=value}
    end

    local function deltaTime(ply,at)
        if ply:GetInfoNum(deltaTimeUserInfo,0)~=1 then return end
        if not publication then return Codec.EncodePositionTime(at) end
        local times=publication.encodedTimes
        local encoded=times[at]
        if encoded==nil then
            encoded=Codec.EncodePositionTime(at) or false
            times[at]=encoded
        end
        return encoded or nil
    end

    local encodePositions, prepareBytes = Codec.EncodePositions, D.PrepareBytes
    local function prepare(value)
        if value.markerPositions then
            local raw=Codec.EncodePositions(value.markerPositions,value.encodedRows,value.binaryTime,value.previousRows)
            if raw then return D.PrepareBytes(raw) end
            return
        end
        local snapshot=value.markerBinary
        if not snapshot then return D.PreparePayload(value) end
        local raw=Codec.Encode(snapshot)
        if raw then return D.PrepareBytes(raw,snapshot.shared and 192 or nil) end
        return D.PreparePayload(snapshot)
    end

    -- Quand les révisions d'origine diffèrent, inclure toute position ayant
    -- changé pour au moins un lecteur. Aucune base déjà envoyée n'est modifiée.
    -- Demand prépare le bloc après Publish, une fois tous les lecteurs connus.
    local function commonPatch(group, previous, binaryTime)
        if not previous then return end
        local patches = publication.patches
        local refs = patches[group]
        if not refs then refs = {} patches[group] = refs end
        if refs[previous] ~= nil then return refs[previous] end
        if not Codec.SameRoster(previous.members, group.members) then
            refs[previous] = false
            return
        end
        local patch = refs.patch
        if not patch then
            patch = {markerPositions=group, binaryTime=binaryTime, previousRows=previous.members,
                encodedRows=publication.encodedRows, shared=true}
            refs.patch = patch
        else
            local combined = {}
            for i, current in ipairs(group.members) do
                local old = previous.members[i]
                local changed = old[6]~=current[6] or old[7]~=current[7] or old[8]~=current[8]
                combined[i] = changed and old or patch.previousRows[i]
            end
            patch.previousRows = combined
        end
        refs[previous] = patch
        return patch
    end

    stream=D.BindServer("squad_markers","PP.SquadMarkers.DemandV1","PP.SquadMarkers.StateV1",{
        sources={"markers"},actor=owner,deferEncoding=true,shareEncoding=true,shareValidation=true,combineBudget=true,prepare=prepare,
        authorize=function(ply,_,identity)
            -- A peer joining, dying or becoming hidden changes the snapshot,
            -- not this viewer's right to keep the marker subscription open.
            return authorizedRecipient(ply,identity)
        end,
        build=function(ply,session,_,identity)
            if session.forceSnapshot then session.markerRefreshPending = true end
            local rows,seen=captureForSnapshot(ply,identity)
            if not rows then return end
            local now = CurTime()
            -- Compare only with a fully sent snapshot; recover/open always force a refresh.
            if not session.markerRefreshPending and session.markerSentAt and now >= session.markerSentAt
                and (#rows == 0 or now - session.markerSentAt < 1)
                and sameRows(session.markerRows, rows) then return end
            local indexed=indexScope(rows)
            local scope=not indexed and scopeSignature(seen, ply)
            local baseRevision, binaryTime, sparse
            if indexed and not session.markerRefreshPending and session.sentRevision
                and isfunction(ply.GetInfoNum) and ply:GetInfoNum(Codec.UserInfo,0)==1
                and ply:GetInfoNum(deltaUserInfo,0)==1 and Codec.SameRoster(session.markerRows,rows) then
                baseRevision=session.sentRevision
                binaryTime=deltaTime(ply,now)
                if binaryTime then sparse=ply:GetInfoNum(deltaSparseUserInfo,0) end
            end

            -- Niveau 2 : conserver la ligne du destinataire dans la base de
            -- transport seulement. Deux membres du groupe peuvent ainsi
            -- partager les mêmes octets, même après compression. Les en-têtes
            -- et les révisions d'abonnement restent propres à chacun.
            local group, previousGroup, groupDelta
            if sparse==2 and publication and publication.shared and #rows+1>=MIN_SHARED_MEMBERS
                and stream.options.deferEncoding and stream.options.prepare == prepare then
                group=sharedSnapshot(ply,rows,now,identity)
                if group then
                    previousGroup=session.markerGroup
                    groupDelta = commonPatch(group, previousGroup, binaryTime)
                    -- Passage d'une base individuelle à une base de groupe.
                    if not groupDelta then baseRevision=nil end
                end
            end
            local previousRows=(sparse==1 or sparse==2) and session.markerRows
            local function commit()
                session.markerRows, session.markerSentAt = rows, CurTime()
                session.markerRefreshPending = nil
                session.markerGroup = group
            end
            -- Validate THIS queued roster again before every chunk is sent.
            -- An obsolete snapshot is dropped; the next publication replaces
            -- it without clearing every other marker on the client's HUD.
            local function stillValid(_,identity,batch)
                if CurTime() - now > M.TTL or baseRevision and
                    (session.sentRevision~=baseRevision or ply:GetInfoNum(deltaUserInfo,0)~=1
                        or ply:GetInfoNum(Codec.UserInfo,0)~=1
                        or binaryTime and ply:GetInfoNum(deltaTimeUserInfo,0)~=1
                        or previousRows and ply:GetInfoNum(deltaSparseUserInfo,0)~=sparse
                        or groupDelta and session.markerGroup~=previousGroup) then return false end
                if indexed then return matchesScope(ply,indexed,#rows,identity,batch,group) end
                local current,currentSeen=capture(ply,true)
                return current~=nil and scopeSignature(currentSeen)==scope
            end
            if groupDelta then return groupDelta,baseRevision,commit,stillValid end
            if baseRevision then
                local delta = {markerPositions={at=now,members=rows},binaryTime=binaryTime,previousRows=previousRows,
                    encodedRows=publication and publication.encodedRows}
                if #rows <= 40 and stream.options.prepare == prepare
                    and Codec.EncodePositions == encodePositions and D.PrepareBytes == prepareBytes then
                    delta = prepare(delta)
                end
                return delta,baseRevision,commit,stillValid
            end
            local value=group or sharedSnapshot(ply,rows,now,identity) or {version=1,at=now,members=rows}
            if value.shared then group=value end
            return wireValue(value,ply),nil,commit,stillValid
        end
    })
    originalBuild, originalAuthorize = stream.options.build, stream.options.authorize
    M.Server=stream
    local function publish() stream:Publish() end
    timer.Create("PP.SquadMarkers.Publish",.3,0,function()
        -- Publish already validates and removes expired consumers. Calling
        -- HasConsumers first repeats every authorization scan for no benefit.
        if not next(stream.sessions) then return end
        local candidates
        if S.PP and isfunction(S.PP.BuildSubSquadCandidateIndex) then
            candidates=S.PP:BuildSubSquadCandidateIndex(player.GetAll())
        end
        -- Reuse authorization/build work only inside this synchronous call.
        -- Outbox StillValid runs later without this cache, so revoked access,
        -- changed characters and newly hidden members are checked again.
        local actors=isfunction(C.HasSubjectOnlyDescriptor) and C.HasSubjectOnlyDescriptor(1)
            and C.HasSubjectOnlyDescriptor(2) and {} or nil
        local shared,memberRows
        if actors and candidates and stream.options.shareEncoding then
            local groups={}
            for ply in pairs(stream.sessions) do
                local group=candidates(ply)
                if group and #group>1 then
                    if groups[group]==nil then groups[group]=false
                    elseif groups[group]==false then
                        groups[group]={}
                        shared,memberRows=groups,memberRows or {}
                    end
                end
            end
        end
        publication={captures={},candidates=candidates,eligibility={},positions={},actors=actors,patches=shared and {} or nil,
            actorKeys=actors and {} or nil,shared=shared,memberRows=memberRows,compact=shared and {} or nil,encodedRows=memberRows and {} or nil,encodedTimes={}}
        local ok,err=xpcall(publish,debug.traceback)
        publication=nil
        if not ok then error(err,0) end
    end)
else
    CreateClientConVar(Codec.UserInfo,"1",false,true)
    CreateClientConVar(deltaUserInfo,"1",false,true)
    CreateClientConVar(deltaTimeUserInfo,"1",false,true)
    CreateClientConVar(deltaSparseUserInfo,"2",false,true)
    local rows, users = {}, {}
    local lastRoster
    local function interpolated(entry,now)
        return LerpVector(math.Clamp((now-entry.time)/entry.interval,0,1),entry.from,entry.pos)
    end
    local function clear()
        rows = {}
        table.Empty(users)
        lastRoster=nil
        M.UpdatedAt,M.ServerTime=nil,nil
    end
    local client
    client=D.BindClient("squad_markers","PP.SquadMarkers.DemandV1","PP.SquadMarkers.StateV1",{
        sources={"markers"},actor=function() return owner(LocalPlayer()) end,
        decode=function(payload)
            if Codec.IsEncoded(payload) then return Codec.Decode(payload) end
            return util.JSONToTable(payload,false,true)
        end,
        apply=function(value,header)
            local previous,base=rows,lastRoster
            if type(value)=="table" and value.positions then
                if not header or header.kind~=1 or not base or base.revision~=header.baseRevision
                    or base.session~=header.session or base.epoch~=header.epoch then
                    return false
                end
                local count=value.count or #value.positions
                local useGroup=base.group and count==#base.members+1
                value=Codec.MergePositions(useGroup and base.group or base.members,value)
                if not value then return false end
                if useGroup then value.shared=true end
            end
            if type(value)~="table" or value.version~=1 or not finite(value.at) or CurTime()-value.at>M.TTL or value.at-CurTime()>1
                or type(value.members)~="table" or #value.members>M.Limit then return false end
            if M.ServerTime and value.at < M.ServerTime and base and header
                and base.epoch == header.epoch and base.session == header.session then return false end
            local accepted,roster,present,now={},{},{},RealTime()
            local viewer=value.shared==true and C.Actor(LocalPlayer())
            if value.shared==true and not C.ValidActor(viewer) then return false end
            local own=viewer and C.ActorKey(viewer)
            local ownSeen
            for _,row in ipairs(value.members) do
                if type(row)~="table" or #row~=8 then return false end
                local a={epoch=row[1],user_id=row[2],steam_id=row[3],selection=row[4],character_id=row[5]}
                if not C.ValidActor(a) or a.character_id<=0 or not finite(row[6]) or not finite(row[7]) or not finite(row[8]) then return false end
                local key=C.ActorKey(a)
                if key==own then
                    if ownSeen then return false end
                    ownSeen=true
                else
                    if accepted[key] or present[a.user_id] then return false end
                    local pos=Vector(row[6],row[7],row[8])
                    local entry={actor=a,pos=pos,from=pos,time=now,interval=.3}
                    local old=previous[key]
                    if old and (old.pos.x-pos.x)^2+(old.pos.y-pos.y)^2+(old.pos.z-pos.z)^2<1024^2 then
                        entry.from=interpolated(old,now)
                        entry.interval=math.Clamp(now-old.time,.1,.6)
                    end
                    accepted[key]=entry
                    present[a.user_id]=true
                    roster[#roster+1]=row
                end
            end
            -- Ne remplacer les marqueurs qu'après validation de toutes les
            -- lignes. Une liste vide confirmée prend effet immédiatement.
            rows, users, lastRoster = accepted, present, nil
            if header then
                lastRoster={revision=header.revision,session=header.session,epoch=header.epoch,
                    members=roster,group=ownSeen and value.members or nil}
            end
            M.UpdatedAt,M.ServerTime=now,value.at
        end,
        reset=clear,failed=clear
    })
    M.Client=client
    local function available(now)
        if not M.UpdatedAt or now-M.UpdatedAt>M.TTL or CurTime()-M.ServerTime>M.TTL then return false end
        if client:Ready() then return true end
        -- Un delta manquant n'étend pas la durée de vie de la dernière
        -- position. La sélection, le masquage et le groupe restent vérifiés.
        if not client.repair or client.failed then return false end
        local identity = owner(LocalPlayer())
        return identity and identity.key == client.actorKey or false
    end
    local function position(ply,now)
        if not IsValid(ply) or hidden(ply) then return end
        local a=actor(ply)
        local entry=a and rows[C.ActorKey(a)]
        if not entry or not C.SameActor(entry.actor,a) then return end
        if not ply:IsDormant() then
            local pos=ply:GetPos()
            return Vector(pos.x,pos.y,pos.z+30)
        end
        return interpolated(entry,now)
    end
    function M.Position(ply,now)
        now=now or RealTime()
        if available(now) then return position(ply,now) end
    end
    local defaultPosition=M.Position
    function M.HUDReader()
        if M.Position~=defaultPosition then return M.Position end
        local now=RealTime()
        if available(now) and next(users) then return position, now, users end
    end
    hook.Add("Think","PP.SquadMarkers.Needed",function()
        local ply=LocalPlayer()
		local needed=S:NametagsEnabled() and IsValid(ply) and ply:Alive() and ply.GetSquad and ply:GetSquad()
			and actor(ply) ~= nil and S.PP and S.PP:GetPlayerForce(ply) ~= "EM"
            and not PPChar.ReadPlayerState(ply,"PPChar_NoActiveCharacter",true)
        client:SetNeeded("markers",needed and true or false)
    end)
    hook.Add("PP_Critical_ActorChanged","PP.SquadMarkers.Actor",function(ply)
        if ply==LocalPlayer() then client:Reset("actor") end
    end)
end
return true

