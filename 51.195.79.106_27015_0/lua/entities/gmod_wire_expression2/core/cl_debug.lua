-- oink.industries
-- lua source: lua/entities/gmod_wire_expression2/core/cl_debug.lua
CreateClientConVar( "wire_expression2_print_max", 15, true, true )
CreateClientConVar( "wire_expression2_print_max_length", 1000, true, true )
CreateClientConVar( "wire_expression2_print_delay", 0.3, true, true )
local cvar_warn = CreateClientConVar("wire_expression2_printcolor_warn", 0, true, true, "Shows a warning when someone uses printColorDriver on you")

local e2TagColor = Color(96, 217, 247)

-- Label every line, then restore the color selected by the chip.
local function printTagged(output, parts)
	local msg = {}
	local curColor = color_white
	local first = true
	for _, val in ipairs(parts) do
		if isstring(val) then
			for chunkn, chunk in ipairs(val:Split("\n")) do
				if first or chunkn ~= 1 then
					-- Flush at a line boundary before a newline-heavy message exceeds unpack's stack limit.
					if #msg >= 1024 then
						if output == MsgC then table.insert(msg, "\n") end
						output(unpack(msg))
						msg = {}
					end
					table.insert(msg, color_white)
					table.insert(msg, chunkn ~= 1 and #msg > 1 and "\n[" or "[")
					table.insert(msg, e2TagColor)
					table.insert(msg, "Wire Expression 2")
					table.insert(msg, color_white)
					table.insert(msg, "] ")
					table.insert(msg, curColor)
					first = false
				end
				table.insert(msg, chunk)
			end
		else
			if IsColor(val) then
				curColor = val
			end
			table.insert(msg, val)
		end
	end
	output(unpack(msg))
end

local not_warned = not game.SinglePlayer()

local RED = Color(255, 0, 0)

local printcolor_readers = {
	[1] = function() return tostring(net.ReadDouble()) end,
	[2] = function() return net.ReadString() end,
	[3] = function() return net.ReadColor(false) end,
	[4] = function()
		local e = net.ReadEntity() -- Passing directly will set color as the player's color which isn't desirable I believe
		return e:IsValid() and (e:IsPlayer() and e:GetName() or e:GetClass()) or "NULL" -- Also, MsgC doesn't have this feature, so adds parity
	end
}

net.Receive("wire_expression2_printColor", function()
	local ply = net.ReadPlayer()
	local console = net.ReadBool()

	local msg = {}

	for i = 1, 1024 do
		local reader = printcolor_readers[net.ReadUInt(4)]
		if not reader then break end
		msg[i] = reader()
	end

	if console then
		printTagged(MsgC, msg)
	else
		if not_warned and ply ~= LocalPlayer() then
			not_warned = false
			if cvar_warn:GetBool() then
				chat.AddText(RED, "This seat's Expression 2 chip can print messages in your chat. These are not player messages.")
			end
		end
		printTagged(chat.AddText, msg)
	end
end)

net.Receive("wire_expression2_print", function()
	printTagged(chat.AddText, { net.ReadString() })
end)

CreateClientConVar("wire_expression2_clipboard_allow", 0, true, true, "Allow E2 to set your clipboard text", 0, 1)

net.Receive("wire_expression2_set_clipboard_text", function(len, ply)
	SetClipboardText(net.ReadString())
end)

net.Receive("wire_expression2_caption", function()
	gui.AddCaption(net.ReadData(net.ReadUInt(16)), net.ReadDouble(), net.ReadBool())
end)

