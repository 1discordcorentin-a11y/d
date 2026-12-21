-- oink.industries
-- lua source: lua/autorun/client/cl_advdupe.lua
AdvDupeClient = AdvDupeClient or {}
AdvDupeClient.Files = AdvDupeClient.Files or {}
AdvDupeClient.CLcdir = "adv_duplicator/download"

include( "autorun/shared/dupeshare.lua" )
AdvDupeClient.FileTransfer = include("advdupe/file_transfer.lua")

AdvDupeClient.version = 1.741

ray.netb.Receive("AdvDupeList", function(read)
	local payload = read()
	if not payload then return AdvDupeClient.Error("Could not read the file list") end

	local files, folders = {}, {}
	for path in payload:gmatch("[^\n]+") do
		-- Split keeps the final empty component of a directory marker ("name/").
		if not folders[path] then
			table.insert(files, path:Split("/"))
			if path:sub(-1) == "/" then folders[path] = true end
		end
	end

	AdvDupeClient.Files = files
	local tree = AdvDupeClient.FileTree
	if IsValid(tree) then tree:Populate() end
end)

AdvDupeClient.FileTransfer.Receive(function(_, basename, bytes)
	if AdvDupeClient.PercentText == "Downloading" then AdvDupeClient.UpdatePercent(-1) end

	if basename == "" or basename:find('[%c/\\:*?"<>|]') or not bytes or #bytes > dupeshare.MaxFileSize then
		return AdvDupeClient.Error("Invalid dupe download")
	end

	local path, name, folder = dupeshare.FileNoOverWriteCheck(AdvDupeClient.CLcdir, basename:lower())
	local displayPath = "data/" .. folder .. "/" .. name
	if not file.Write(path, bytes) then return AdvDupeClient.Error("Could not write " .. displayPath) end
	AdvDupeClient.Error("Downloaded to " .. displayPath, false, true)
end, function(progress, cancelled)
	if cancelled then
		if AdvDupeClient.PercentText == "Downloading" then AdvDupeClient.UpdatePercent(-1) end
		return
	end
	if AdvDupeClient.PercentText ~= "Downloading" then AdvDupeClient.SetPercentText("Downloading") end
	AdvDupeClient.UpdatePercent(math.floor(progress * 100))
end)

-- Simple error message display
function AdvDupeClient.Error( errormsg, NoSound, NotError )
	if not errormsg then return end
	if (NotError) then
		GAMEMODE:AddNotify( "AdvDupe: "..tostring(errormsg), NOTIFY_GENERIC, 10 );
	else
		GAMEMODE:AddNotify( "AdvDupe-ERROR: "..tostring(errormsg), NOTIFY_ERROR, 10 );
	end
	if not NoSound then
		if (NotError) then
			surface.PlaySound("ambient/water/drip"..math.random(1, 4)..".wav")
		else
			surface.PlaySound( "buttons/button10.wav" )
		end
	end
end

net.Receive("AdvDupeCLInfo", function()
	AdvDupeClient.Error(net.ReadString(), net.ReadBool(), net.ReadBool())
end)

usermessage.Hook("AdvDupeSetPasting", function( um )
	AdvDupeClient.Pasting = um:ReadBool()
end)



-- HUD progress bar based on wired HUD indicators (TheApathic).
AdvDupeClient.Factor = 0
surface.SetFont("Default")
local pwidth, pheight = surface.GetTextSize("NoColliding: 100%")
pheight = pheight + 16
local halfpwidth = pwidth / 2
local halfpheight = pheight / 2
local bw1 = halfpwidth + 6
local bw2 = pwidth + 12
local fh1 = 3
local fh2 = pheight - 6
local bcolor = Color(150, 150, 255, 190)
local fcolor = Color(150, 255, 150, 240)
local txtcolor = Color(0, 0, 0, 255)

hook.Add("HUDPaint", "AdvDupeProgressBar", function()
	if (AdvDupeClient.Done) and (AdvDupeClient.Done > -1) then
		if AdvDupeClient.PercentText == "Ghosting" and not dupeshare.CurrentToolIsDuplicator(LocalPlayer():GetActiveWeapon()) then return end
		local w1 = AdvDupeClient.hudx - math.floor(AdvDupeClient.Factor * halfpwidth) - 4
		local w2 = math.floor(AdvDupeClient.Factor * pwidth) + 8
		draw.RoundedBox(6, (AdvDupeClient.hudx - bw1), AdvDupeClient.hudy, bw2, pheight, bcolor)
		draw.RoundedBox(4, w1, (AdvDupeClient.hudy + fh1), w2, fh2, fcolor)
		local txt
		if ( AdvDupeClient.PercentText == "Copying..." ) then
			txt = AdvDupeClient.PercentText
		else
			txt = AdvDupeClient.PercentText..": "..AdvDupeClient.Done.."%"
		end
		draw.SimpleText(txt, "Default", AdvDupeClient.hudx, (AdvDupeClient.hudy + halfpheight), txtcolor, 1, 1)
	end
end)


function AdvDupeClient.UpdatePercent( Percent )
	AdvDupeClient.Done = Percent
	AdvDupeClient.Factor = AdvDupeClient.Done / 100
end
usermessage.Hook("AdvDupe_Update_Percent", function( um )
	AdvDupeClient.UpdatePercent( um:ReadShort() )
end)

function AdvDupeClient.SetPercentText( PercentText )
	AdvDupeClient.PercentText = PercentText
	AdvDupeClient.Done = 0
	AdvDupeClient.Factor = 0

	AdvDupeClient.hudx = ScrW() / 2
	AdvDupeClient.hudy = ScrH() / 1.8

	surface.SetFont("Default")
	pwidth, pheight = surface.GetTextSize(AdvDupeClient.PercentText..": 100%")
	pheight = pheight + 16
	halfpwidth = pwidth / 2
	halfpheight = pheight / 2
	bw1 = halfpwidth + 6
	bw2 = pwidth + 12
	fh2 = pheight - 6
end
usermessage.Hook("AdvDupe_Start_Percent", function( um )
	AdvDupeClient.SetPercentText( um:ReadString() )
end)

