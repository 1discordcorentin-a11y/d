-- oink.industries
-- lua source: addons/pp_clinic/lua/pp/clinic/modules/augmentations/cl_sync.lua
local A,C=PP_Augmentations,PP_Core.Critical
A.Client={ready=false,data=A.Normalize({}),runtime={},character=0,revision=0}
local pending
local function rebuild()
    if A.RebuildMenu then A.RebuildMenu() end
end

function A.AcceptSyncRuntime(f,values)
    local runtime=A.RuntimeTable(values)
    if not runtime or not C.SameActor(f.actor,C.OwnActor) then return false end
    local s=A.Client
    if s.character==f.actor.character_id and s.data_revision and s.data_revision>f.base_revision then return false end
    if s.character~=f.actor.character_id or s.data_revision~=f.base_revision then
		local previous = pending and pending.frame
		if not previous or previous.base_revision < f.base_revision
			or (previous.base_revision == f.base_revision and previous.revision < f.revision) then
			pending = {frame = f, values = values}
		end
        if not s.data_revision or s.data_revision<f.base_revision then
            C.Invalidate(3) C.Request(4,'missing',{})
        end
        return false
    end
    if s.runtime_revision and s.runtime_revision>f.revision then return false end
    local wasReady=s.ready
    s.runtime=runtime s.runtime_revision=f.revision s.revision=f.revision s.ready=true
    pending=nil
    if not wasReady then rebuild() end
    return true
end

function A.AcceptSyncData(f,data)
    if not istable(data) or not C.SameActor(f.actor,C.OwnActor) then return false end
    local normalized=A.Normalize(data)
    local previous=A.Client
    local s={actor=C.ActorKey(f.actor),character=f.actor.character_id,data=normalized,data_revision=f.revision,revision=0,ready=false,runtime={}}
	if previous.actor == s.actor and previous.data_revision == f.revision then return true end
    A.Client=s
    rebuild()
	if pending and pending.frame.base_revision == f.revision then
		local frame, values = pending.frame, pending.values
		timer.Simple(0, function() C.Apply(frame, values) end)
	else
		if pending and pending.frame.base_revision < f.revision then pending = nil end
		-- Un ancien état prêt ne décrit jamais le nouveau dossier, même si sa livraison tarde.
		C.Invalidate(4)
	end
    return true
end

function A.RequestState()
    C.Request(12,'missing',{})
end

C.RegisterClient(3,A.AcceptSyncData)
C.RegisterClient(4,A.AcceptSyncRuntime)
hook.Add('PP_Critical_ActorChanged','PP.Augmentations.ClientActor',function(ply,a)
    if ply~=LocalPlayer() then return end
    pending=nil
    A.Client={ready=false,data=A.Normalize({}),runtime={},character=a.character_id,revision=0}
    if IsValid(A.Menu) then A.Menu:Remove() end
end)
hook.Add('ShutDown','PP.Augmentations.ClientRelease',function() pending=nil end)

