-- oink.industries
-- lua source: lua/entities/gmod_wire_egp/lib/egplib/transmitreceive.lua
--------------------------------------------------------
-- Queue Functions
--------------------------------------------------------
local EGP = E2Lib.EGP
local snapshotChannel = "EGP_Request_Transmit"

local hasObject
EGP.HookPostInit(function()
	hasObject = EGP.HasObject
end)

if (SERVER) then
	util.AddNetworkString( "EGP_Transmit_Data" )

	----------------------------
	-- Umsgs per second check
	----------------------------
	EGP.IntervalCheck = WireLib.RegisterPlayerTable()

	function EGP:CheckInterval( ply )
		if not self.IntervalCheck[ply] then self.IntervalCheck[ply] = { bytes = 0, time = 0 } end

		local maxcount = self.ConVars.MaxPerSec:GetInt()

		local tbl = self.IntervalCheck[ply]
		tbl.bytes = math.max(0, tbl.bytes - (CurTime() - tbl.time) * maxcount)
		tbl.time = CurTime()
		return tbl.bytes < maxcount
	end

	----------------------------
	-- Queue functions
	----------------------------

	util.AddNetworkString( "ClearScreen" )
	local function ClearScreen( Ent, ply )
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (EGP:CheckInterval( ply ) == false) then
			EGP:InsertQueue( Ent, ply, ClearScreen, "ClearScreen" )
			return
		end

		if not EGP.umsg.Start( "EGP_Transmit_Data", ply, Ent ) then return end
			net.WriteEntity( Ent )
			net.WriteString( "ClearScreen" )
		EGP.umsg.End()

		EGP:SendQueueItem( ply )
	end

	util.AddNetworkString( "SaveFrame" )
	local function SaveFrame( Ent, ply, FrameName )
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (EGP:CheckInterval( ply ) == false) then
			EGP:InsertQueue( Ent, ply, SaveFrame, "SaveFrame", FrameName )
			return
		end

		util.AddNetworkString( FrameName )
		if not EGP.umsg.Start( "EGP_Transmit_Data", ply, Ent ) then return end
			net.WriteEntity( Ent )
			net.WriteString( "SaveFrame" )
			net.WriteEntity( ply )
			net.WriteString( FrameName )
		EGP.umsg.End()

		EGP:SendQueueItem( ply )
	end

	util.AddNetworkString( "LoadFrame" )
	local function LoadFrame( Ent, ply, FrameName )
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (EGP:CheckInterval( ply ) == false) then
			EGP:InsertQueue( Ent, ply, LoadFrame, "LoadFrame", FrameName )
			return
		end

		local bool, _ = EGP:LoadFrame( ply, Ent, FrameName )
		if not bool then return end

		if not EGP.umsg.Start( "EGP_Transmit_Data", ply, Ent ) then return end
			net.WriteEntity( Ent )
			net.WriteString( "LoadFrame" )
			net.WriteEntity( ply )
			net.WriteString( FrameName )
		EGP.umsg.End()

		EGP:SendQueueItem( ply )
	end

	-- Extra Add Poly queue item, used by poly objects with a lot of vertices in them
	util.AddNetworkString( "AddVertex" )
	local function AddVertex( Ent, ply, index, vertices )
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (EGP:CheckInterval( ply ) == false) then
			EGP:InsertQueue( Ent, ply, AddVertex, "AddVertex", index, vertices )
			return
		end

		local bool, _, v = hasObject(Ent, index)
		if (bool) then
			if not EGP.umsg.Start("EGP_Transmit_Data", ply, Ent) then return end
				net.WriteEntity( Ent )
				net.WriteString( "AddVertex" )
				net.WriteInt( index, 16 )
				net.WriteUInt( #vertices, 8 )
				for i=1,#vertices do
					local vert = vertices[i]
					net.WriteInt( vert.x, 16 )
					net.WriteInt( vert.y, 16 )
					if (v.HasUV) then
						net.WriteFloat( vert.u or 0 )
						net.WriteFloat( vert.v or 0 )
					end
				end
			EGP.umsg.End()
		end

		EGP:SendQueueItem( ply )
	end

	-- Extra Set Poly queue item, used by poly objects with a lot of vertices in them
	util.AddNetworkString( "SetVertex" )
	function EGP._SetVertex( Ent, ply, index, vertices, skiptoadd )

		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (EGP:CheckInterval( ply ) == false) then
			EGP:InsertQueue( Ent, ply, EGP._SetVertex, "SetVertex", index, vertices, skiptoadd )
			return
		end

		local bool, _, v = hasObject(Ent, index)
		if (bool) then
			-- Unlike the inline Poly payload, this message carries the entire large list.
			if #vertices * (v.HasUV and 12 or 4) > 60000 then
				ply:ChatPrint("[EGP] Error: Polygon data exceeds the 60000 byte limit.")
				EGP:SendQueueItem(ply)
				return
			end
			if not EGP.umsg.Start("EGP_Transmit_Data", ply, Ent) then return end
				net.WriteEntity( Ent )
				net.WriteString( "SetVertex" )
				net.WriteInt( index, 16 )
				net.WriteUInt( #vertices, 16 )
				for i=1,#vertices do
					local vert = vertices[i]
					net.WriteInt( vert.x, 16 )
					net.WriteInt( vert.y, 16 )
					if (v.HasUV) then
						net.WriteFloat( vert.u or 0 )
						net.WriteFloat( vert.v or 0 )
					end
				end
			EGP.umsg.End()
		end

		EGP:SendQueueItem( ply )
	end

	-- Extra Add Text queue item, used by text objects with a lot of text in them
	util.AddNetworkString( "AddText" )
	local function AddText( Ent, ply, index, text )
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if EGP:CheckInterval( ply ) == false then
			EGP:InsertQueue( Ent, ply, AddText, "AddText", index, text )
			return
		end

		if hasObject(Ent, index) then
			if not EGP.umsg.Start("EGP_Transmit_Data", ply, Ent) then return end
				net.WriteEntity( Ent )
				net.WriteString( "AddText" )
				net.WriteInt( index, 16 )
				net.WriteString( text )
			EGP.umsg.End()
		end

		EGP:SendQueueItem( ply )
	end

	-- Extra Set Text queue item, used by text objects with a lot of text in them
	util.AddNetworkString( "SetText" )
	function EGP._SetText( Ent, ply, index, text )
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (EGP:CheckInterval( ply ) == false) then
			EGP:InsertQueue( Ent, ply, EGP._SetText, "SetText", index, text )
			return
		end

		if hasObject(Ent, index) then
			if not EGP.umsg.Start("EGP_Transmit_Data", ply, Ent) then return end
				net.WriteEntity( Ent )
				net.WriteString( "SetText" )
				net.WriteInt( index, 16 )
				net.WriteString( text )
			EGP.umsg.End()
		end

		EGP:SendQueueItem( ply )
	end

	local function SetScale( ent, ply, x, y )
		EGP:SetScale( ent, x, y )
		EGP:SendQueueItem( ply )
	end

	local function MoveTopLeft( ent, ply, bool )
		ent.TopLeft = bool
		EGP:SendQueueItem( ply )
	end

	util.AddNetworkString( "EditFiltering" )
	local function EditFiltering( Ent, ply, filtering )
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (EGP:CheckInterval( ply ) == false) then
			EGP:InsertQueue( Ent, ply, EditFiltering, "EditFiltering", filtering )
			return
		end
		if not EGP.umsg.Start("EGP_Transmit_Data", ply, Ent) then return end
			net.WriteEntity( Ent )
			net.WriteString( "EditFiltering" )
			net.WriteUInt( filtering, 2 )
		EGP.umsg.End()

		EGP:SendQueueItem( ply )
	end

	util.AddNetworkString( "ReceiveObjects" )
	local function SendObjects( Ent, ply, DataToSend )
		if not Ent or not Ent:IsValid() or not ply or not ply:IsValid() or not DataToSend then return end

		-- Check duped
		if (Ent.EGP_Duplicated) then
			EGP:InsertQueueObjects( Ent, ply, SendObjects, DataToSend )
			return
		end

		-- Check interval
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if (EGP:CheckInterval( ply ) == false) then
			EGP:InsertQueueObjects( Ent, ply, SendObjects, DataToSend )
			return
		end

		local order_was_changed = false

		if not EGP.umsg.Start( "EGP_Transmit_Data", ply, Ent ) then return end
			net.WriteEntity( Ent )
			net.WriteString( "ReceiveObjects" )

			net.WriteUInt( #DataToSend, 16 ) -- Send estimated number of objects to be sent
			for k,v in ipairs( DataToSend ) do

				net.WriteInt( v.index, 16 ) -- Send index of object

				if (v.remove == true) then
					net.WriteUInt(0, 8) -- Object is to be removed, send a 0
				else
					net.WriteUInt(v.ID, 8) -- Else send the ID of the object
					if (Ent.Scaling or Ent.TopLeft) then
						local original = v
						v = table.Copy(v) -- Make a copy of the table so it doesn't overwrite the serverside object
						-- Todo: Make transmit only used for server join/leave/"newframes"/etc, not every time it updates
						if original.VerticesUpdate then original.VerticesUpdate = false end
					end

					-- Scale the positions and size
					if (Ent.Scaling) then
						EGP:ScaleObject( Ent, v )
					end

					-- Move the object to draw from the top left
					if (Ent.TopLeft) then
						EGP.MoveTopLeft( Ent, v )
					end

					if v.ChangeOrder then -- We want to change the order of this object, send the index to where we wish to move it
						net.WriteInt( v.ChangeOrder.target, 16 )
						net.WriteInt( v.ChangeOrder.dir, 3 )
						order_was_changed = true
					else
						net.WriteInt( 0, 16 ) -- Don't change order
					end

					v:Transmit( Ent, ply )
				end
			end
		EGP.umsg.End()

		-- Change order now
		if order_was_changed then
			EGP.PerformReorder(Ent)
		end

		EGP:SendQueueItem( ply )
	end

	----------------------------
	-- DoAction
	----------------------------

	function EGP:DoAction( Ent, E2, Action, ... )
		if (Action == "SendObject") then
			local Data = {...}
			local obj = Data[1]
			if not obj or obj._nodraw then return end

			if (E2 and E2.entity and E2.entity:IsValid()) then
				E2.prf = E2.prf + 30
			end

			self:AddQueueObject( Ent, E2.player, SendObjects, obj)
		elseif (Action == "RemoveObject") then
			local Data = {...}
			local obj = Data[1]

			local remove_index
			for i, v in ipairs(Ent.RenderTable) do
				E2.prf = E2.prf + 0.3
				if v.index == obj then
					remove_index = i
				elseif v.parent and v.parent == obj then
					EGP:UnParent(Ent, v)
				end
			end

			if remove_index then
				table.remove(Ent.RenderTable, remove_index)
			end

			self:AddQueueObject( Ent, E2.player, SendObjects, { index = Data[1], remove = true } )
		elseif (Action == "ClearScreen") then
			if (E2 and E2.entity and E2.entity:IsValid()) then
				E2.prf = E2.prf + 20
			end

			local queue = self.Queue[E2.player]
			if queue then
				-- Visit only the original items; survivors return to the tail in order.
				for _ = 1, queue:Size() do
					local item = queue:PopLeft()
					if item.Ent == Ent then
						E2.prf = E2.prf + 0.3
					else
						queue:PushRight(item)
					end
				end
			end

			Ent.RenderTable = {}

			self:AddQueue( Ent, E2.player, ClearScreen, "ClearScreen" )
		elseif (Action == "SaveFrame") then
			local Data = {...}
			if not Data[1] then return end

			if (E2 and E2.entity and E2.entity:IsValid()) then
				E2.prf = E2.prf + 10
			end

			if EGP:SaveFrame( E2.player, Ent, Data[1] ) then
				self:AddQueue( Ent, E2.player, SaveFrame, "SaveFrame", Data[1] )
			end
		elseif (Action == "LoadFrame") then
			local Data = {...}
			if not Data[1] then return end

			if (E2 and E2.entity and E2.entity:IsValid()) then
				E2.prf = E2.prf + 10
			end

			local bool, frame = EGP:LoadFrame( E2.player, Ent, Data[1] )
			if (bool) then
				Ent.RenderTable = frame
			end

			self:AddQueue( Ent, E2.player, LoadFrame, "LoadFrame", Data[1] )
		elseif (Action == "SetScale") then
			local Data = {...}
			self:AddQueue( Ent, E2.player, SetScale, "SetScale", Data[1], Data[2] )
		elseif (Action == "MoveTopLeft") then
			local Data = {...}
			self:AddQueue( Ent, E2.player, MoveTopLeft, "MoveTopLeft", Data[1] )
		elseif (Action == "EditFiltering") then
			local Data = {...}
			self:AddQueue( Ent, E2.player, EditFiltering, "EditFiltering", Data[1] )
		end
	end
else -- SERVER/CLIENT
	function EGP:Receive( netlen )
		local Ent = net.ReadEntity()
		if not self:ValidEGP(Ent) or not Ent.RenderTable then return end

		local Action = net.ReadString()

		if (Action == "ClearScreen") then
			Ent.EGP_PendingSnapshot = nil
			Ent.RenderTable = {}
			Ent:EGP_Update()
		elseif (Action == "SaveFrame") then
			local ply = net.ReadEntity()
			local FrameName = net.ReadString()
			EGP:SaveFrame( ply, Ent, FrameName )
		elseif (Action == "LoadFrame") then
			local ply = net.ReadEntity()
			local FrameName = net.ReadString()
			EGP:LoadFrame( ply, Ent, FrameName )
			Ent:EGP_Update()
		elseif (Action == "SetText") then
			local index = net.ReadInt(16)
			local text = net.ReadString()
			local bool,_,v = hasObject(Ent, index)
			if (bool) then
				if v:Set("text", text) then Ent:EGP_Update() end
			end
		elseif (Action == "AddText") then
			local index = net.ReadInt(16)
			local text = net.ReadString()
			local bool,_,v = hasObject(Ent, index)
			if (bool) then
				if v:Set("text", v.text .. text) then Ent:EGP_Update() end
			end
		elseif (Action == "SetVertex") then
			local index = net.ReadInt(16)
			local bool, _, v = hasObject(Ent, index)
			if (bool) then
				local vertices = {}
				local count = net.ReadUInt(16)

				if (v.HasUV) then
					for i=1,count do
						local x, y, u, _v = net.ReadInt(16), net.ReadInt(16), net.ReadFloat(), net.ReadFloat()
						vertices[i] = { x=x, y=y, u=u, v=_v }
					end
				else
					for i=1,count do
						local x, y = net.ReadInt(16), net.ReadInt(16)
						vertices[i] = { x=x, y=y }
					end
				end

				if v:EditObject({ vertices = vertices }) then Ent:EGP_Update() end
			end
		elseif (Action == "AddVertex") then
			local index = net.ReadInt(16)
			local bool, _, v = hasObject(Ent, index)
			if (bool) then
				local vertices = table.Copy(v.vertices)

				if (v.HasUV) then
					for i=1,net.ReadUInt(8) do
						local x, y, u, _v = net.ReadInt(16), net.ReadInt(16), net.ReadFloat(), net.ReadFloat()
						vertices[#vertices+1] = { x=x, y=y, u=u, v=_v }
					end
				else
					for i=1,net.ReadUInt(8) do
						local x, y = net.ReadInt(16), net.ReadInt(16)
						vertices[#vertices+1] = { x=x, y=y }
					end
				end

				if v:Set("vertices", vertices) then Ent:EGP_Update() end
			end
		elseif (Action == "EditFiltering") then
			if Ent.GPU then -- Only Screens use GPULib
				Ent.GPU.texture_filtering = net.ReadUInt(2) or TEXFILTER.ANISOTROPIC
			end
		elseif (Action == "ReceiveObjects") then
			local order_was_changed = false

			for i=1,net.ReadUInt(16) do
				local index = net.ReadInt(16)
				if (index == 0) then break end -- In case the umsg had to abort early

				local ID = net.ReadUInt(8)

				if (ID == 0) then -- Remove object
					local bool, k, v = hasObject(Ent, index)
					if (bool) then
						if (v.OnRemove) then v:OnRemove() end

						-- Unparent all objects parented to this object
						for k2,v2 in pairs( Ent.RenderTable ) do
							if (v2.parent and v.index and v2.parent == v.index) then
								EGP:UnParent( Ent, v2 )
							end
						end

						table.remove( Ent.RenderTable, k )
					end
				else

					-- Change Order
					local ChangeOrder_To = net.ReadInt(16)
					local ChangeOrder_Dir
					if ChangeOrder_To ~= 0 then
						ChangeOrder_Dir = net.ReadInt(3)
					end

					local current_obj
					local bool, k, v = hasObject(Ent, index)
					if (bool) then -- Object already exists
						if (v.ID ~= ID) then -- Not the same kind of object, create new
							if (v.OnRemove) then v:OnRemove() end
							local Obj = table.Copy(EGP.Objects[ID])
							local data = Obj:Receive()
							Obj:Initialize(data)
							Obj.index = index
							Ent.RenderTable[k] = Obj
							if (Obj.OnCreate) then Obj:OnCreate() end

							current_obj = Obj
						else -- Edit
							v:EditObject(v:Receive())

							-- If parented, reset the parent indexes
							if (v.parent and v.parent ~= 0) then
								EGP:AddParentIndexes( v )
							end

							current_obj = v
						end
						-- For EGP HUD
						v.res = nil
					else -- Object does not exist. Create new
						local Obj = table.Copy(EGP.Objects[ID])
						Obj:Initialize(Obj:Receive())
						Obj.index = index
						if (Obj.OnCreate) then Obj:OnCreate() end
						Ent.RenderTable[#Ent.RenderTable+1] = Obj--table.insert( Ent.RenderTable, Obj )

						current_obj = Obj
					end

					-- Change Order (later)
					if ChangeOrder_To ~= 0 then
						order_was_changed = true
						current_obj.ChangeOrder = {target=ChangeOrder_To,dir=ChangeOrder_Dir}
					end
				end
			end


			-- Change order now
			if order_was_changed then
				EGP.PerformReorder(Ent)
			end

			Ent:EGP_Update()
		end
	end

	EGP.plotNet = false

	local hist = {}
	local count = 0

	local width = 100
	local height = 48
	local period = 0.1

	net.Receive( "EGP_Transmit_Data", function(netlen)
		EGP:Receive( netlen )
		if EGP.plotNet then
			count = count + netlen
		end
	end )

	local time = SysTime() + period

	hook.Add("Think", "EGP_Transmit_Data_Stat", function()
		if not EGP.plotNet then return end

		if SysTime() >= time then
			table.insert(hist, count)
			if #hist > width then
				table.remove(hist, 1)
			end
			count = 0
			time = SysTime() + period
		end
	end)

	hook.Add("HUDPaint", "EGP_Transmit_Data", function()
		if not EGP.plotNet then return end

		local max = 0

		for i, v in ipairs(hist) do
			max = math.max(max, v)
		end

		surface.SetDrawColor(0, 0, 0, 50)
		surface.DrawRect(0, 0, width, height)

		surface.SetDrawColor(0, 255, 0, 250)
		for i = 2, #hist do
			surface.DrawLine(i, max ~= 0 and ((height-1) - (hist[i] / max) * (height-1)) or height - 1, i, height)
		end

		surface.SetTextPos(width, 0)
		surface.SetFont("DermaDefault")
		surface.SetTextColor(color_white)
		surface.DrawText(("Max: %d / period: %d ms"):format(max, period * 1000))
	end)

end

if (SERVER) then
	EGP.DataStream = WireLib.RegisterPlayerTable()
	EGP.SnapshotTransfers = EGP.SnapshotTransfers or WireLib.RegisterPlayerTable()

	concommand.Add("EGP_Request_Reload",function(ply,cmd,args)
		if not IsValid(ply) or not ply:IsPlayer() then return end
		if not EGP.DataStream[ply] then EGP.DataStream[ply] = {} end
		local tbl = EGP.DataStream[ply]
		if not tbl.SingleTime then tbl.SingleTime = 0 end
		if not tbl.AllTime then tbl.AllTime = 0 end
		if (args[1]) then
			if (tbl.SingleTime > CurTime()) then
				ply:ChatPrint("[EGP] This command has anti-spam protection. Try again after 10 seconds.")
			else
				tbl.SingleTime = CurTime() + 10
				ply:ChatPrint("[EGP] Request accepted for single screen. Sending...")
				local ok, msg = EGP:SendDataStream(ply, args[1], false)
				if not ok then ply:ChatPrint("[EGP] " .. msg) end
			end
		else
			if (tbl.AllTime > CurTime()) then
				ply:ChatPrint("[EGP] This command has anti-spam protection. Try again after 30 seconds.")
			else
				tbl.AllTime = CurTime() + 30
				ply:ChatPrint("[EGP] Request accepted for all screens. Sending...")
				local bool, msg = EGP:SendDataStream(ply, nil, false)
				if (bool == false) then
					ply:ChatPrint("[EGP] " .. msg )
				end
			end
		end
	end)

	local function sendSnapshot(pl, ent, lastScreen)
		-- Build the snapshot at send time and recheck the subscription after any delay.
		if not IsValid(pl) or not EGP:ValidEGP(ent) or not EGP.IsSubscribed(ent, pl) or not ent.RenderTable then return end
		local objects = {}
		for i, obj in ipairs(ent.RenderTable) do
			if ent.Scaling or ent.TopLeft then obj = table.Copy(obj) end
			if ent.Scaling then EGP:ScaleObject(ent, obj) end
			if ent.TopLeft then EGP.MoveTopLeft(ent, obj) end
			-- DarkRP vON strips entities. Encode only the entity fields in the EGP snapshot schema.
			local settings = obj:DataStreamInfo()
			local record = { ID = obj.ID, index = obj.index, Settings = settings }
			if isentity(settings.material) then
				if IsValid(settings.material) then record.materialIndex = settings.material:EntIndex() end
				settings.material = nil
			end

			if isentity(settings.parententity) then
				if IsValid(settings.parententity) then record.trackerParentIndex = settings.parententity:EntIndex() end
				settings.parententity = nil
			end

			objects[i] = record
		end

		local screenIndex = ent:EntIndex()
		local data = WireLib.von.serialize({
			screenIndex = screenIndex,
			Objects = objects,
			Filtering = ent.GPU_texture_filtering,
			IsLastScreen = lastScreen
		})
		local session = ray.netb.SendString(pl, snapshotChannel, data, function()
			net.WriteUInt(screenIndex, MAX_EDICT_BITS)
		end)
		local promise = session.promise

		if session:IsValid() then
			local transfers = EGP.SnapshotTransfers
			transfers[pl] = (transfers[pl] or 0) + 1
			promise = promise:Then(function()
				local pending = transfers[pl]
				if pending then transfers[pl] = pending > 1 and pending - 1 or nil end
				session = nil
			end)
			-- Legacy NetB waits for the client to request each remaining block.
			timer.Simple(75, function()
				if session and session:IsValid() and IsValid(pl) then session:Stop() end
			end)
		end

		return promise
	end

	function EGP:SendDataStream(pl, entid, silent)
		if not IsValid(pl) or not pl:IsPlayer() then return false, "Invalid player." end
		if not ray or not ray.netb then return false, "Snapshot transport unavailable." end
		local targets = {}
		if entid then
			local id = tonumber(entid)
			local ent = id and Entity(id)
			if not self:ValidEGP(ent) or not self.IsSubscribed(ent, pl) then return false, "Invalid or unsubscribed screen." end
			targets[1] = ent
		else
			for _, ent in ipairs(ents.FindByClass("gmod_wire_egp*")) do
				if self:ValidEGP(ent) and self.IsSubscribed(ent, pl) then table.insert(targets, ent) end
			end
		end

		if #targets == 0 then return false, "No subscribed screens." end
		local function sendNext(i)
			if not IsValid(pl) then return end
			local last = silent == false and i == #targets and i or nil
			local promise = sendSnapshot(pl, targets[i], last)
			if i == #targets then return end

			local function scheduleNext()
				timer.Simple(1, function() sendNext(i + 1) end)
			end
			if promise then
				promise:Then(scheduleNext)
			else
				scheduleNext()
			end
		end
		sendNext(1)
		return true, #targets
	end
else
	local maxEntityIndex = 2 ^ MAX_EDICT_BITS - 1
	local function snapshotEntity(index)
		if not isnumber(index) or index < 1 or index > maxEntityIndex or index % 1 ~= 0 then return end
		local ent = Entity(index)
		if IsValid(ent) then return ent end
	end

	function EGP:ReceiveDataStream( decoded )
		local Ent = snapshotEntity(decoded.screenIndex)
		local Objects = decoded.Objects

		if (self:ValidEGP( Ent )) and Ent.EGP_Update then
			Ent.RenderTable = {}
			if Ent.GPU then -- Only Screens use GPULib
				Ent.GPU.texture_filtering = decoded.Filtering or TEXFILTER.ANISOTROPIC
			end
			for _,v in ipairs( Objects ) do
				local settings = v.Settings
				if v.materialIndex then
					settings.material = snapshotEntity(v.materialIndex) or false
				elseif isstring(settings.material) then
					settings.material = settings.material ~= "" and Material(settings.material) or false
				end
				if v.trackerParentIndex then settings.parententity = snapshotEntity(v.trackerParentIndex) or NULL end

				local Obj = table.Copy(EGP.Objects[v.ID])
				Obj.EGP = Ent
				Obj:Initialize(settings)
				-- If parented, reset the parent indexes
				if (Obj.parent and Obj.parent ~= 0) then
					self:AddParentIndexes( Obj )
				end
				Obj.index = v.index
				table.insert( Ent.RenderTable, Obj )
			end
			Ent:EGP_Update()
		end

		if decoded.IsLastScreen then
			LocalPlayer():ChatPrint("[EGP] Received EGP object reload. " .. decoded.IsLastScreen .. " screens' objects were reloaded.")
		end
	end

	local function registerSnapshotReceiver()
		ray.netb.Receive(snapshotChannel, function(readData)
			local screenIndex = net.ReadUInt(MAX_EDICT_BITS)
			local ent = snapshotEntity(screenIndex)
			local token = {}
			if ent and EGP:ValidEGP(ent) then ent.EGP_PendingSnapshot = token end

			local data = readData()
			if not IsValid(ent) or ent.EGP_PendingSnapshot ~= token then return end
			ent.EGP_PendingSnapshot = nil
			if not data then return end
			EGP:ReceiveDataStream(WireLib.von.deserialize(data))
		end)
	end

	if ray and ray.netb then
		registerSnapshotReceiver()
	else
		hook.Add("RayInitialized", "EGP_Request_Transmit", registerSnapshotReceiver)
	end
end

