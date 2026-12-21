-- oink.industries
-- lua source: lua/entities/gmod_wire_egp/lib/egplib/queuesystem.lua
--------------------------------------------------------
-- EGP Queue System
--------------------------------------------------------
local EGP = E2Lib.EGP

EGP.Queue = WireLib.RegisterPlayerTable()

local function getQueue(pl, create)
	local queue = EGP.Queue[pl]
	if not queue and create then
		queue = Queue()
		EGP.Queue[pl] = queue
	end
	return queue
end

function EGP:AddQueueObject(ent, pl, func, object)
	local last = getQueue(pl, true):GetRight()
	if not last or last.Ent ~= ent or last.Action ~= "Object" then
		self:AddQueue(ent, pl, func, "Object", { object })
		return
	end

	local objects = last.Args[1]
	for i, queued in ipairs(objects) do
		if queued.index == object.index and not queued.remove then
			if object.remove then
				objects[i] = object
			elseif queued.ID ~= object.ID then
				if queued.OnRemove then queued:OnRemove() end
				local replacement = table.Copy(EGP.Objects[object.ID])
				replacement:Initialize(object:DataStreamInfo())
				replacement.index = queued.index
				objects[i] = replacement
			else
				queued:EditObject(object:DataStreamInfo())
			end
			return
		end
	end
	table.insert(objects, object)
end

function EGP:AddQueue( Ent, ply, Function, Action, ... )
	local queue = getQueue(ply, true)

	local LastItem = queue:GetRight()
	if (LastItem and LastItem.Ent == Ent and LastItem.Action == Action) then -- Same item, no point in sending it again
		return
	end

	queue:PushRight({ Action = Action, Function = Function, Ent = Ent, Args = {...} })
end

function EGP:InsertQueueObjects( Ent, ply, Function, Objects )
	local FirstItem = getQueue(ply, true):GetLeft()
	if (FirstItem and FirstItem.Ent == Ent and FirstItem.Action == "Object") then
		-- SendObjects takes one list; retry the older batch before the pending one.
		for _, object in ipairs(FirstItem.Args[1]) do table.insert(Objects, object) end
		FirstItem.Args[1] = Objects
	else
		self:InsertQueue( Ent, ply, Function, "Object", Objects )
	end
end

function EGP:InsertQueue( Ent, ply, Function, Action, ... )
	getQueue(ply, true):PushLeft({ Action = Action, Function = Function, Ent = Ent, Args = {...} })
end

function EGP:GetNextItem( ply )
	local queue = getQueue(ply)
	return queue and queue:PopLeft() or false
end

local AlreadyChecking = 0

function EGP:SendQueueItem( ply )
	-- Keep live updates behind asynchronous screen snapshots for this player.
	if self.SnapshotTransfers and self.SnapshotTransfers[ply] then return end

	local NextAction = self:GetNextItem( ply )
	if (NextAction ~= false) then
		local Func = NextAction.Function
		local Ent = NextAction.Ent
		local Args = NextAction.Args
		if (Args and #Args>0) then
			Func( Ent, ply, unpack(Args) )
		else
			Func( Ent, ply )
		end

		if (CurTime() ~= AlreadyChecking) then -- Had to use this hacky way of checking, because the E2 triggered 4 times for some strange reason. If anyone can figure out why, go ahead and tell me.
			AlreadyChecking = CurTime()

			-- Check if the queue has no more items for this screen
			local Items = self:GetQueueItemsForScreen( ply, Ent )
			if (Items and #Items == 0) then
				EGP.RunByEGPQueue = 1
				EGP.RunByEGPQueue_Ent = Ent
				EGP.RunByEGPQueue_ply = ply
				for k,v in ipairs( ents.FindByClass( "gmod_wire_expression2" ) ) do -- Find all E2s
					local context = v.context
					if (context) then
						local owner = context.player
						 -- Check if friends, whether or not the E2 is already executing, and if the E2 wants to be triggered by the queue system regarding the screen in question.
						if (E2Lib.isFriend( ply, owner ) and context.data and context.data.EGP and context.data.EGP.RunOnEGP and context.data.EGP.RunOnEGP[Ent] == true) then
							v:Execute()
						end
					end
				end
				EGP.RunByEGPQueue_ply = nil
				EGP.RunByEGPQueue_Ent = nil
				EGP.RunByEGPQueue = nil
			end
		end
	end
end

timer.Create("EGP_Queue_Process", 1, 0, function()
	local removetab = {}
	for ply in pairs(EGP.Queue) do
		if IsValid(ply) then
			EGP:SendQueueItem(ply)
		else
			removetab[ply] = true
		end
	end
	for ply in pairs(removetab) do EGP.Queue[ply] = nil end
end)

function EGP:GetQueueItemsForScreen( ply, Ent )
	local queue = getQueue(ply)
	if not queue then return {} end
	local ret = {}
	for _,v in queue:Pairs() do
		if (v.Ent == Ent) then
			table.insert( ret, v )
		end
	end
	return ret
end

