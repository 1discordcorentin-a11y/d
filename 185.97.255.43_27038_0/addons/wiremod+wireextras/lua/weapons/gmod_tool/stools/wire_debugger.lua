-- oink.industries
-- lua source: addons/wiremod+wireextras/lua/weapons/gmod_tool/stools/wire_debugger.lua
TOOL.Category		= "Tools"
TOOL.Name			= "Debugger"
TOOL.Command		= nil
TOOL.ConfigName		= ""
TOOL.Tab			= "Wire"

if ( CLIENT ) then
	language.Add( "Tool.wire_debugger.name", "Debugging Tool" )
	language.Add( "Tool.wire_debugger.desc", "Shows selected components info on the HUD." )
	language.Add( "Tool.wire_debugger.left", "Add component to HUD" )
	language.Add( "Tool.wire_debugger.right", "Remove component from HUD" )
	language.Add( "Tool.wire_debugger.reload", "Clear HUD" )
	language.Add( "Tool_wire_debugger_showports", "Show overlay of ports in HUD" )
	language.Add( "Tool_wire_debugger_orientvertical", "Orient the Inputs/Outputs Vertically" )
	TOOL.Information = { "left", "right", "reload" }
end

if SERVER then
	util.AddNetworkString("WireDbgCount")
	util.AddNetworkString("WireDbg")
end

TOOL.ClientConVar[ "showports" ] = "1"
TOOL.ClientConVar[ "orientvertical" ] = "1"

local MAX_DEBUG_ENTITIES = 35
local MAX_PORT_STRING_LEN = 512
local MAX_DBGINFO_LEN = 4096

local Components = {}
local UpdateLineCount
local dbg_line_cache

local function IsWire(entity) --try to find out if the entity is wire
	if (WireLib.HasPorts(entity)) then return true end
	--if entity.IsWire == true then return true end --this shold always be true if the ent is wire compatible, but only is if the base of the entity is "base_wire_entity" THIS NEEDS TO BE FIXED <-- CHALLENGE ACCEPTED! -Grocel
	--if entity.Inputs or entity.Outputs then return true end --this is how the wire STool gun does it
	return false
end

local function stopDebuggingEntity(ply, ent)
	local cmps = Components[ply]
	if not cmps then return false end

	local removed = false
	for k, cmp in ipairs(cmps) do
		if (cmp == ent) then
			table.remove(cmps, k)
			if SERVER and dbg_line_cache then
				dbg_line_cache[ply] = nil
			end
			removed = true
			break
		end
	end

	if not next(cmps) then
		if SERVER then
			UpdateLineCount(ply, 0)
			if dbg_line_cache then
				dbg_line_cache[ply] = nil
			end
		end
		Components[ply] = nil
	end

	return removed
end

properties.Add("wire_debugger_start", {
	MenuLabel = "Debug",
	MenuIcon  = "icon16/bug.png",
	Order = 500,

	Filter = function(self, ent, ply)
		if not IsValid(ent) or not IsValid(ply) then return false end
		if not IsWire(ent) then return false end
		if not gamemode.Call("CanProperty", ply, "wire_debugger_start", ent) then return false end
		if Components[ply] then
			if #Components[ply] >= MAX_DEBUG_ENTITIES then return false end
			for _, cmp in ipairs(Components[ply]) do
				if (cmp == ent) then return false end
			end
		end
		return true
	end,

	Action = function(self, ent)
		self:MsgStart()
			net.WriteEntity(ent)
		self:MsgEnd()
		local ply = LocalPlayer()
		Components[ply] = Components[ply] or {}
		for _, cmp in ipairs(Components[ply]) do
			if (cmp == ent) then return end
		end
		if #Components[ply] < MAX_DEBUG_ENTITIES then
			table.insert(Components[ply], ent)
		end
	end,

	Receive = function(self, len, ply)
		local ent = net.ReadEntity()
		if not self:Filter(ent, ply) then return end
		if ent:GetPos():DistToSqr(ply:GetShootPos()) > 1048576 then return end -- Защита от спама через всю карту (1024 юнита)

		Components[ply] = Components[ply] or {}
		table.insert(Components[ply], ent)
	end,
})

properties.Add("wire_debugger_stop", {
	MenuLabel = "Stop Debugging",
	MenuIcon  = "icon16/bug.png",
	Order = 500,

	Filter = function(self, ent, ply)
		if not IsValid(ent) or not IsValid(ply) then return false end
		if not IsWire(ent) then return false end
		if Components[ply] then
			for _, cmp in ipairs(Components[ply]) do
				if (cmp == ent) then return true end
			end
		end
		return false
	end,

	Action = function(self, ent)
		self:MsgStart()
			net.WriteEntity(ent)
		self:MsgEnd()
		local ply = LocalPlayer()
		stopDebuggingEntity(ply, ent)
	end,

	Receive = function(self, len, ply)
		local ent = net.ReadEntity()
		if not self:Filter(ent, ply) then return end

		stopDebuggingEntity(ply, ent)
	end,
})

function TOOL:LeftClick(trace)
	local ent = trace.Entity
	if not IsValid(ent) then return false end
	if not IsWire(ent) then return false end

	local ply = self:GetOwner()
	if not IsValid(ply) then return false end

	Components[ply] = Components[ply] or {}

	for _, cmp in ipairs(Components[ply]) do
		if (cmp == ent) then return false end
	end

	if #Components[ply] >= MAX_DEBUG_ENTITIES then
		return false
	end

	table.insert(Components[ply], ent)

	return true
end

if SERVER then
	local dbg_linecount_cache = {}
	function UpdateLineCount(ply, count)
		if not IsValid(ply) then
			dbg_linecount_cache[ply] = nil
			return
		end
		if dbg_linecount_cache[ply] ~= count then
			dbg_linecount_cache[ply] = count
			net.Start("WireDbgCount")
				net.WriteUInt(count, 16)
			net.Send(ply)
		end
	end

	hook.Add("PlayerDisconnected", "Wire_Debugger_PlayerDisconnected", function(ply)
		Components[ply] = nil
		dbg_linecount_cache[ply] = nil
		if dbg_line_cache then
			dbg_line_cache[ply] = nil
		end
	end)
end

function TOOL:RightClick(trace)
	local ent = trace.Entity
	if not IsValid(ent) then return false end
	if not IsWire(ent) then return false end

	local ply = self:GetOwner()
	if not IsValid(ply) or not Components[ply] then return false end

	return stopDebuggingEntity(ply, ent)
end

if CLIENT then
	local boxColor = Color(109, 146, 129, 192)

	function TOOL:DrawHUD()
		if self:GetClientNumber("showports") == 0 then return end
		local ply = LocalPlayer()
		if not IsValid(ply) then return end

		local ent = ply:GetEyeTraceNoCursor().Entity
		if not IsValid(ent) then return end

		local inputs, outputs = WireLib.GetPorts(ent)

		if inputs and #inputs ~= 0 then
			surface.SetFont("Trebuchet24")
			local boxh, boxw = 0, 0
			for _, port in ipairs(inputs) do
				local name, tp = unpack(port)
				local text = tp == "NORMAL" and name or string.format("%s [%s]", name, tp)
				port.text = text
				port.y = boxh
				local textw, texth = surface.GetTextSize(text)
				if textw > boxw then boxw = textw end
				boxh = boxh + texth
			end

			local boxx, boxy = ScrW() / 2 - boxw - 32, ScrH() / 2 - boxh / 2
			draw.RoundedBox(8,
				boxx - 8, boxy - 8,
				boxw + 16, boxh + 16,
				boxColor
			)

			for _, port in ipairs(inputs) do
				surface.SetTextPos(boxx, boxy + port.y)
				if port[4] then
					surface.SetTextColor(255, 0, 0)
				else
					surface.SetTextColor(255, 255, 255)
				end
				surface.DrawText(port.text)
				port.text = nil
				port.y = nil
			end
		end

		if outputs and #outputs ~= 0 then
			surface.SetFont("Trebuchet24")
			local boxh, boxw = 0, 0
			for _, port in ipairs(outputs) do
				local name, tp = unpack(port)
				local text = tp == "NORMAL" and name or string.format("%s [%s]", name, tp)
				port.text = text
				port.y = boxh
				local textw, texth = surface.GetTextSize(text)
				if textw > boxw then boxw = textw end
				boxh = boxh + texth
			end

			local boxx, boxy = ScrW() / 2 + 32, ScrH() / 2 - boxh / 2
			draw.RoundedBox(8,
				boxx - 8, boxy - 8,
				boxw + 16, boxh + 16,
				boxColor
			)

			for _, port in ipairs(outputs) do
				surface.SetTextPos(boxx, boxy + port.y)
				surface.SetTextColor(255, 255, 255)
				surface.DrawText(port.text)
				port.text = nil
				port.y = nil
			end
		end
	end
end

function TOOL:Reload(trace)
	local ply = self:GetOwner()
	if not IsValid(ply) then return false end

	Components[ply] = nil
	if (CLIENT) then return true end

	UpdateLineCount(ply, 0)
	dbg_line_cache[ply] = nil
	return true
end


if (SERVER) then
	WireToolHelpers.SetupSingleplayerClickHacks(TOOL)

	dbg_line_cache = {}

	local formatPort = WireLib.Debugger.formatPort

	-- Очистка удаленных энтити сразу при их удалении, чтобы не копить мусор в таблицах
	hook.Add("EntityRemoved", "Wire_Debugger_EntityRemoved", function(ent)
		if not next(Components) then return end
		for ply, cmps in pairs(Components) do
			for i = #cmps, 1, -1 do
				if cmps[i] == ent then
					table.remove(cmps, i)
					if dbg_line_cache[ply] then
						dbg_line_cache[ply] = nil
					end
				end
			end
		end
	end)

	local function safeFormatPort(portType, portValue, orientVertical)
		local formatter = formatPort[portType]
		if not formatter then return nil end

		local val = portValue
		if val == nil then
			val = WireLib.GetDefaultForType(portType)
		end

		local ok, res = pcall(formatter, val, orientVertical)
		if not ok or type(res) ~= "string" then
			return "ERR"
		end

		if #res > MAX_PORT_STRING_LEN then
			res = string.sub(res, 1, MAX_PORT_STRING_LEN) .. "..."
		end

		return res
	end

	local function updateForPlayer(ply, cmps)
		if not (IsValid(ply) and ply:IsPlayer()) then -- if player has left, clear the hud
			Components[ply] = nil
			dbg_line_cache[ply] = nil
			return
		end

		local OrientVertical = ply:GetInfoNum("wire_debugger_orientvertical", 0) ~= 0

		table.Compact(cmps, function(cmp) return IsValid(cmp) and IsWire(cmp) end)

		local count = #cmps
		UpdateLineCount(ply, count)

		if count == 0 then
			Components[ply] = nil
			dbg_line_cache[ply] = nil
			return
		end

		local plyCache = dbg_line_cache[ply]
		if not plyCache then
			plyCache = {}
			dbg_line_cache[ply] = plyCache
		end

		-- Очищаем устаревшие индексы кэша, если количество элементов уменьшилось
		for k in pairs(plyCache) do
			if isnumber(k) and k > count then
				plyCache[k] = nil
			end
		end

		local orientChanged = (plyCache._orient ~= OrientVertical)
		plyCache._orient = OrientVertical

		for l, cmp in ipairs(cmps) do
			local parts = {}
			local n = 0

			local dbgName = cmp.WireDebugName
			if not dbgName or dbgName == "No Name" then
				dbgName = cmp:GetClass()
			end

			n = n + 1; parts[n] = dbgName
			n = n + 1; parts[n] = " ("
			n = n + 1; parts[n] = tostring(cmp:EntIndex())
			n = n + 1; parts[n] = ") - "

			local hasInputs = cmp.Inputs and not table.IsEmpty(cmp.Inputs)
			local hasOutputs = cmp.Outputs and not table.IsEmpty(cmp.Outputs)

			if hasInputs then
				if OrientVertical then
					n = n + 1; parts[n] = "\nIN: \n"
				else
					n = n + 1; parts[n] = "IN: "
				end

				for k, Input in pairs_sortvalues(cmp.Inputs, WireLib.PortComparator) do
					local formatted = safeFormatPort(Input.Type, Input.Value, OrientVertical)
					if formatted then
						n = n + 1; parts[n] = tostring(k)
						n = n + 1; parts[n] = ":"
						n = n + 1; parts[n] = formatted
						n = n + 1; parts[n] = OrientVertical and "\n" or "  "
					end
				end
			end

			if hasOutputs then
				if hasInputs then
					n = n + 1; parts[n] = "\n "
				elseif not cmp.Inputs and OrientVertical then
					n = n + 1; parts[n] = "\n"
				end

				if OrientVertical then
					n = n + 1; parts[n] = "OUT: \n"
				else
					n = n + 1; parts[n] = "OUT: "
				end

				for k, Output in pairs_sortvalues(cmp.Outputs, WireLib.PortComparator) do
					local formatted = safeFormatPort(Output.Type, Output.Value, OrientVertical)
					if formatted then
						n = n + 1; parts[n] = tostring(k)
						n = n + 1; parts[n] = ":"
						n = n + 1; parts[n] = formatted
						n = n + 1; parts[n] = OrientVertical and "\n" or " "
					end
				end
			end

			if (not cmp.Inputs) and (not cmp.Outputs) then
				n = n + 1; parts[n] = "No info"
			end

			local dbginfo = table.concat(parts)
			if #dbginfo > MAX_DBGINFO_LEN then
				dbginfo = string.sub(dbginfo, 1, MAX_DBGINFO_LEN) .. "..."
			end

			if orientChanged or (plyCache[l] ~= dbginfo) then
				net.Start("WireDbg")
					net.WriteBit(OrientVertical)
					net.WriteUInt(l, 16)
					net.WriteString(dbginfo)
				net.Send(ply)

				plyCache[l] = dbginfo
			end
		end
	end

	local function Wire_DebuggerThink()
		if not next(Components) then return end
		for ply, cmps in pairs(Components) do
			updateForPlayer(ply, cmps)
		end
	end

	timer.Create("Wire_DebuggerThink", game.SinglePlayer() and 0.05 or 0.1, 0, Wire_DebuggerThink)
	-- hook.Add("Think", "Wire_DebuggerThink", Wire_DebuggerThink)

end


if (CLIENT) then

	local dbg_lines = {}
	local dgb_orient_vert = false
	local BoxWidth = 300
	local LastBoxUpdate = 0
	local CachedEntries = {}
	local CachedLineCount = 0
	local IsHudDirty = true

	local ColorWhite = Color(255, 255, 255)
	local ColorGreen = Color(130, 255, 158)
	local ColorBg = Color(50, 50, 50, 128)

	local function RebuildHudEntries()
		surface.SetFont("Default")

		local Line_Count = 0
		local ColorType = 0
		local Entries = {}

		-- Собираем и сортируем ключи, чтобы порядок строк не сбивался даже при потере/перестановке пакетов
		local keys = {}
		for k in pairs(dbg_lines) do
			if isnumber(k) then
				table.insert(keys, k)
			end
		end
		table.sort(keys)

		for _, key in ipairs(keys) do
			local Line = dbg_lines[key]
			if Line then
				local CurEntry = {}
				CurEntry.Lines = {}

				local ExplodeLines = string.Explode("\n", Line)

				for Index, ExplodeLine in ipairs(ExplodeLines) do --break it into multiple lines for 1 entry
					local trimmed = string.Trim(ExplodeLine)
					if trimmed ~= "" then
						local XPos = 0
						if (Index > 1) then
							if dgb_orient_vert then --if the string is not the first and it is vertical, line it up accordingly
								if (trimmed == "OUT:" or trimmed == "IN:") then
									XPos = 17
								else
									XPos = 42
								end
							else --if the string is not the first and it is not vertical, line it up with the IN on the first line
								local firstLine = CurEntry.Lines[1]
								if (firstLine and firstLine.LineText) then
									local startPos = string.find(firstLine.LineText, "IN:", 1, true)
									if startPos then
										XPos = surface.GetTextSize(string.Left(firstLine.LineText, startPos - 1))
									end
								end
							end
						end

						local TrimLine = {
							LineText = trimmed,
							OffsetPos = { XPos, Line_Count * 14 } --move the next text down some for each line
						}
						table.insert(CurEntry.Lines, TrimLine)
						Line_Count = Line_Count + 1
					end
				end

				--set the color
				if (ColorType == 0) then
					CurEntry.TextColor = ColorWhite
				else
					CurEntry.TextColor = ColorGreen
				end

				--put it in the table
				table.insert(Entries, CurEntry)

				--switch the color
				ColorType = 1 - ColorType
			end
		end

		CachedEntries = Entries
		CachedLineCount = Line_Count
		IsHudDirty = false
	end

	local function DebuggerDrawHUD()
		if not next(dbg_lines) then return end

		local ply = LocalPlayer()
		if not (IsValid(ply) and ply:IsPlayer()) then return end

		surface.SetFont("Default")

		if IsHudDirty then
			RebuildHudEntries()
		end

		if CachedLineCount == 0 then return end

		--determine the box width every second
		if (LastBoxUpdate < CurTime()) then
			local LongestWidth = 0
			for _, Entry in ipairs(CachedEntries) do
				for _, Line in ipairs(Entry.Lines) do
					local TextWidth = surface.GetTextSize(Line.LineText) + Line.OffsetPos[1]
					if (TextWidth > LongestWidth) then
						LongestWidth = TextWidth
					end
				end
			end
			BoxWidth = LongestWidth + 16
			LastBoxUpdate = CurTime() + 1
		end

		--move the box down if the active weapon is the tool gun
		local MoveBox = 0
		local wep = ply:GetActiveWeapon()
		if IsValid(wep) and wep:GetClass() == "gmod_tool" then
			MoveBox = 1
		end

		-- TODO: account for larger usage info boxes.
		--draw the box
		draw.RoundedBox(8, 2, 2 + 250 * MoveBox, BoxWidth, CachedLineCount * 14 + 16, ColorBg)

		--step through all of the entries and their text to print them
		local baseOffsetY = 250 * MoveBox + 10
		for _, Entry in ipairs(CachedEntries) do
			for _, Line in ipairs(Entry.Lines) do
				draw.Text({
					text = Line.LineText or "",
					font = "Default",
					pos = { Line.OffsetPos[1] + 10, baseOffsetY + Line.OffsetPos[2] },
					color = Entry.TextColor
				})
			end
		end

	end
	hook.Add("HUDPaint", "DebuggerDrawHUD", DebuggerDrawHUD)

	net.Receive("WireDbgCount", function(netlen)
		local count = net.ReadUInt(16)
		for k in pairs(dbg_lines) do
			if isnumber(k) and k > count then
				dbg_lines[k] = nil
			end
		end
		IsHudDirty = true
		LastBoxUpdate = 0
	end)

	net.Receive("WireDbg", function(netlen)
		dgb_orient_vert = net.ReadBit() ~= 0
		local idx = net.ReadUInt(16)
		dbg_lines[idx] = net.ReadString()
		IsHudDirty = true
	end)

end

function TOOL.BuildCPanel(panel)
	panel:Help("#Tool.wire_debugger.desc")
	panel:CheckBox("#Tool_wire_debugger_showports", "wire_debugger_showports")
	panel:CheckBox("#Tool_wire_debugger_orientvertical", "wire_debugger_orientvertical")
end
