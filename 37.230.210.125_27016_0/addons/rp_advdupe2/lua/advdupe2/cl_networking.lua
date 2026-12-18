-- oink.industries
-- lua source: addons/rp_advdupe2/lua/advdupe2/cl_networking.lua
--[[
	Title: Adv. Dupe 2 Networking (Clientside)
	
	Desc: Handles file transfers and all that jazz.
	
	Author: TB
	
	Version: 1.0
]]

include "nullesc.lua"

AdvDupe2.NetFile = ""
local AutoSave = false
local upload
local UPLOAD_TIMER = "AdvDupe2_UploadTimeout"

local function reset_upload_state()
	local current = upload
	upload = nil
	timer.Remove(UPLOAD_TIMER)
	if current and current.progress == AdvDupe2.ProgressBar then
		AdvDupe2.RemoveProgressBar()
	end
end

local function watch_upload()
	-- Считаем время между ответами, а не длительность всей передачи.
	timer.Create(UPLOAD_TIMER, 60, 1, function()
		reset_upload_state()
		RunConsoleCommand("AdvDupe2_CancelUpload")
		AdvDupe2.Notify("Сервер не ответил. Откройте схему ещё раз.", NOTIFY_ERROR)
	end)
end

local function CheckFileNameCl(path)
	if file.Exists(path..".txt", "DATA") then
		for i = 1, AdvDupe2.FileRenameTryLimit do
			if not file.Exists(path.."_"..i..".txt", "DATA") then
				return path.."_"..i
			end
		end
	end
	return path
end

--[[
	Name: AdvDupe2_ReceiveFile
	Desc: Receive file data from the server when downloading to the client
	Params: 
	Returns:
]]
local function AdvDupe2_ReceiveFile(len, ply, len2)
	local status = net.ReadInt(8)
	
	if(status==1)then AdvDupe2.NetFile = "" end
	AdvDupe2.NetFile=AdvDupe2.NetFile..net.ReadString()

	if(status==2)then
		local path = ""
		if(AutoSave)then
			if(LocalPlayer():GetInfo("advdupe2_auto_save_overwrite")~="1")then
				path = CheckFileNameCl(AdvDupe2.AutoSavePath)
			end
		else
			path = CheckFileNameCl(AdvDupe2.SavePath)
		end
		file.Write(path..".txt", AdvDupe2.Null.invesc(AdvDupe2.NetFile))
		
		if(!file.Exists(path..".txt", "DATA"))then
			AdvDupe2.NetFile = ""
			AdvDupe2.Notify("File was not saved!",NOTIFY_ERROR,5)
			return
		end
		
		local errored = false
		if(LocalPlayer():GetInfo("advdupe2_debug_openfile")=="1")then
			if(not file.Exists(path..".txt", "DATA"))then AdvDupe2.Notify("File does not exist", NOTIFY_ERROR) return end
			
			local read = file.Read(path..".txt")
			if not read then AdvDupe2.Notify("File could not be read", NOTIFY_ERROR) return end
			AdvDupe2.Decode(read, function(success,dupe,info,moreinfo) 
									if(success)then
										AdvDupe2.Notify("DEBUG CHECK: File successfully opens. No EOF errors.")
									else
										AdvDupe2.Notify("DEBUG CHECK: File contains EOF errors.", NOTIFY_ERROR)
										errored = true
									end
										end)
		end
		
		local filename = string.Explode("/", path)
		filename = filename[#filename]
		if(AutoSave)then
			if(IsValid(AdvDupe2.FileBrowser.AutoSaveNode))then
				local add = true
				for i=1, #AdvDupe2.FileBrowser.AutoSaveNode.Files do
					if(filename==AdvDupe2.FileBrowser.AutoSaveNode.Files[i].Label:GetText())then
						add=false
						break
					end
				end
				if(add)then
					AdvDupe2.FileBrowser.AutoSaveNode:AddFile(filename)
					AdvDupe2.FileBrowser.Browser.pnlCanvas:Sort(AdvDupe2.FileBrowser.AutoSaveNode)
				end
			end
		else
			AdvDupe2.FileBrowser.Browser.pnlCanvas.ActionNode:AddFile(filename)
			AdvDupe2.FileBrowser.Browser.pnlCanvas:Sort(AdvDupe2.FileBrowser.Browser.pnlCanvas.ActionNode)
		end
		AdvDupe2.NetFile = ""
		if(!errored)then
			AdvDupe2.Notify("File successfully saved!",NOTIFY_GENERIC, 5)
		end
		return
	end

end
net.Receive("AdvDupe2_ReceiveFile", AdvDupe2_ReceiveFile)

local function load_ghosts(dupe, info, moreinfo, name, preview)

	AdvDupe2.RemoveGhosts()
	AdvDupe2.Ghosting = true
	
	if(preview)then
		AdvDupe2.Preview = true
		if(AdvDupe2.HeadEnt)then
			AdvDupe2.PHeadZPos = AdvDupe2.HeadZPos
			AdvDupe2.PHeadPos = AdvDupe2.HeadPos*1
			AdvDupe2.PHeadOffset = AdvDupe2.HeadOffset*1
			AdvDupe2.PHeadAngle = AdvDupe2.HeadAngle*1
			AdvDupe2.GhostToPreview = table.Copy(AdvDupe2.GhostToSpawn)
			AdvDupe2.PHeadEnt = AdvDupe2.HeadEnt
		end
	else
		AdvDupe2.PHeadEnt = nil
		AdvDupe2.PHeadZPos = nil
		AdvDupe2.PHeadPos = nil
		AdvDupe2.PHeadOffset = nil
		AdvDupe2.PHeadAngle = nil
		AdvDupe2.GhostToPreview = nil
		AdvDupe2.Preview=false
	end
	
	AdvDupe2.GhostToSpawn = {}
	local count = 0
	
	local time
	local desc
	local date
	local creator
	
	if(info.ad1)then
		time = moreinfo["Time"] or ""
		desc = info["Description"] or ""
		date = info["Date"] or ""
		creator = info["Creator"] or ""

		AdvDupe2.HeadEnt = tonumber(moreinfo.Head)
		local spx,spy,spz = moreinfo.StartPos:match("^(.-),(.-),(.+)$")
		AdvDupe2.HeadPos = Vector(tonumber(spx) or 0, tonumber(spy) or 0, tonumber(spz) or 0)
		local z = (tonumber(moreinfo.HoldPos:match("^.-,.-,(.+)$")) or 0)*-1
		AdvDupe2.HeadZPos = z
		AdvDupe2.HeadPos.Z = AdvDupe2.HeadPos.Z + z

		local Pos
		local Ang
		for k,v in pairs(dupe["Entities"])do
			
			if(v.SavedParentIdx)then 
				if(not v.BuildDupeInfo)then v.BuildDupeInfo = {} end
				v.BuildDupeInfo.DupeParentID = v.SavedParentIdx
				Pos = v.LocalPos*1
				Ang = v.LocalAngle*1
			else
				Pos = nil
				Ang = nil
			end
			for i,p in pairs(v.PhysicsObjects)do
				p.Pos = Pos or (p.LocalPos*1)
				p.Pos.Z = p.Pos.Z - z
				p.Angle = Ang or (p.LocalAngle*1)
				p.LocalPos = nil
				p.LocalAngle = nil
			end
			v.LocalPos = nil
			v.LocalAngle = nil
			AdvDupe2.GhostToSpawn[count] = {Model=v.Model, PhysicsObjects=v.PhysicsObjects}
			if(AdvDupe2.HeadEnt == k)then
				AdvDupe2.HeadEnt = count
			end
			count = count + 1
		end
		
		AdvDupe2.HeadOffset = AdvDupe2.GhostToSpawn[AdvDupe2.HeadEnt].PhysicsObjects[0].Pos
		AdvDupe2.HeadAngle = AdvDupe2.GhostToSpawn[AdvDupe2.HeadEnt].PhysicsObjects[0].Angle
	
	else
		time = info["time"] or ""
		desc = dupe["Description"]
		date = info["date"] or ""
		creator = info["name"] or ""

		AdvDupe2.HeadEnt = dupe["HeadEnt"].Index
		AdvDupe2.HeadZPos = dupe["HeadEnt"].Z
		AdvDupe2.HeadPos = dupe["HeadEnt"].Pos
		AdvDupe2.HeadOffset = dupe["Entities"][AdvDupe2.HeadEnt].PhysicsObjects[0].Pos
		AdvDupe2.HeadAngle = dupe["Entities"][AdvDupe2.HeadEnt].PhysicsObjects[0].Angle
		
		for k,v in pairs(dupe["Entities"])do
			AdvDupe2.GhostToSpawn[count] = {Model=v.Model, PhysicsObjects=v.PhysicsObjects}
			if(AdvDupe2.HeadEnt == k)then
				AdvDupe2.HeadEnt = count
			end
			count = count + 1
		end
	end
	
	if not isvector(AdvDupe2.HeadPos) or not isnumber(AdvDupe2.HeadZPos) then
		return false, "В схеме повреждены координаты главного объекта."
	end
	-- Остальные модели создаются позже в Tick, уже вне защищённого вызова.
	for _, ghost in pairs(AdvDupe2.GhostToSpawn) do
		if ghost.Model and not isstring(ghost.Model) then
			return false, "В схеме повреждены данные модели."
		end
		local phys = ghost.PhysicsObjects and ghost.PhysicsObjects[0]
		if not phys or not isvector(phys.Pos) or not isangle(phys.Angle) then
			return false, "В схеме повреждены данные физики."
		end
	end

	if(not preview)then
		AdvDupe2.Info.File:SetText("File: "..name)
		AdvDupe2.Info.Creator:SetText("Creator: "..creator)
		AdvDupe2.Info.Date:SetText("Date: "..date)
		AdvDupe2.Info.Time:SetText("Time: "..time)
		AdvDupe2.Info.Size:SetText("Size: "..string.NiceSize(tonumber(info.size) or 0))
		AdvDupe2.Info.Desc:SetText("Desc: "..(desc or ""))
		AdvDupe2.Info.Entities:SetText("Entities: "..table.Count(dupe["Entities"]))
		AdvDupe2.Info.Constraints:SetText("Constraints: "..table.Count(dupe["Constraints"]))
	end
	
	AdvDupe2.StartGhosting()
	return true
end

function AdvDupe2.LoadGhosts(...)
	local ok, loaded, message = pcall(load_ghosts, ...)
	if ok and loaded then return true end

	-- Битый файл мог оставить частично созданный предпросмотр.
	AdvDupe2.HeadEnt = nil
	AdvDupe2.GhostToSpawn = nil
	AdvDupe2.RemoveGhosts()
	AdvDupe2.Notify(message or "Не удалось создать предпросмотр схемы.", NOTIFY_ERROR)
	return false
end

local function prepare_upload(read, name, preview)
	AdvDupe2.Decode(read, function(success, dupe, info, moreinfo)
		if not success then
			AdvDupe2.Notify("Не удалось прочитать схему.", NOTIFY_ERROR)
			return
		end
		if not AdvDupe2.LoadGhosts(dupe, info, moreinfo, name, preview) or preview then return end

		local data = AdvDupe2.Null.esc(read)
		AdvDupe2.InitProgressBar("Opening:")
		upload = {data = data, sent = 0, progress = AdvDupe2.ProgressBar}
		watch_upload()
		RunConsoleCommand("AdvDupe2_InitReceiveFile")
	end)
end

function AdvDupe2.InitializeUpload(ReadPath, ReadArea, preview)
	if upload then
		AdvDupe2.Notify("Дождитесь загрузки текущей схемы.", NOTIFY_ERROR)
		return
	end
	if(ReadArea==0)then
		ReadPath = AdvDupe2.DataFolder.."/"..ReadPath..".txt"
	elseif(ReadArea==1)then
		ReadPath = AdvDupe2.DataFolder.."/-Public-/"..ReadPath..".txt"
	else
		ReadPath = "adv_duplicator/"..ReadPath..".txt"
	end
	
	if(not file.Exists(ReadPath, "DATA"))then AdvDupe2.Notify("File does not exist", NOTIFY_ERROR) return end
	
	local read = file.Read(ReadPath)
	if not read then AdvDupe2.Notify("File could not be read", NOTIFY_ERROR) return end
	local name = string.Explode("/", ReadPath)
	name = name[#name]
	name = string.sub(name, 1, #name-4)
	
	if not pcall(prepare_upload, read, name, preview) then
		reset_upload_state()
		AdvDupe2.Notify("Не удалось открыть схему.", NOTIFY_ERROR)
	end
end

local function SendFileToServer(size)
	local length = #upload.data
	local last = math.min(upload.sent + size, length)
	local done = last == length
	net.Start("AdvDupe2_ReceiveFile")
		net.WriteBit(done)
		net.WriteString(string.sub(upload.data, upload.sent + 1, last))
	net.SendToServer()

	upload.sent = last
	upload.progress.Percent = math.floor(last / length * 100)
	-- Сервер подтверждает и успех, и отказ через UploadRejected. До ответа
	-- не начинаем следующую передачу, иначе старый ответ сбросит новую.
	if done then upload.data = nil end
	watch_upload()
end

usermessage.Hook("AdvDupe2_ReceiveNextStep",function(um)
	if not upload or not upload.data then return end
	local size = um:ReadShort()
	if size <= 0 or not pcall(SendFileToServer, size) then
		reset_upload_state()
		RunConsoleCommand("AdvDupe2_CancelUpload")
		AdvDupe2.Notify("Не удалось отправить файл на сервер.", NOTIFY_ERROR)
	end
end)

usermessage.Hook("AdvDupe2_UploadRejected",function()
	if not upload then return end
	reset_upload_state()
end)

concommand.Add("AdvDupe2_SaveType", function(ply, cmd, args)
	AutoSave = args[1]=="1"
end)

