-- oink.industries
-- lua source: addons/adv/lua/autorun/ad2_admin_view.lua
AddCSLuaFile()

AD2AV = AD2AV or {}

AD2AV.Access = {
	["root"] = true,
	["owner"] = true,
	["superadmin"] = true,
	["admin"] = true,
	["premadmin"] = true,
	["moderator"] = true,
	["dmoderator"] = true,
	["dadmin"] = true,
}

AD2AV.MaxFiles = 4000
AD2AV.Timeout = 120
AD2AV.Command = "ad2_admin"
AD2AV.ChatCommand = "!dupes"

local ROOT = "advdupe2"
local SAVE_ROOT = ROOT .. "/_admin"

function AD2AV.CanUse(ply)
	if not IsValid(ply) or not ply:IsPlayer() then return false end
	if ply:IsSuperAdmin() then return true end
	return AD2AV.Access[string.lower(ply:GetUserGroup() or "")] == true
end

function AD2AV.SafePath(path)
	if not isstring(path) then return false end
	if path == "" or #path > 255 then return false end
	if string.find(path, "..", 1, true) then return false end
	if string.find(path, "\\", 1, true) then return false end
	if string.sub(path, 1, 1) == "/" then return false end
	if string.lower(string.sub(path, -4)) ~= ".txt" then return false end
	return true
end

if SERVER then

	util.AddNetworkString("AD2AV_Open")
	util.AddNetworkString("AD2AV_ReqList")
	util.AddNetworkString("AD2AV_PullList")
	util.AddNetworkString("AD2AV_PushList")
	util.AddNetworkString("AD2AV_List")
	util.AddNetworkString("AD2AV_ReqFile")
	util.AddNetworkString("AD2AV_PullFile")
	util.AddNetworkString("AD2AV_PushFile")
	util.AddNetworkString("AD2AV_File")

	local function Log(admin, target, what)
		MsgN(string.format("[AD2 Admin View] %s (%s) -> %s (%s): %s",
			admin:Nick(), admin:SteamID(), target:Nick(), target:SteamID(), what))
		hook.Run("AD2AV_Log", admin, target, what)
	end

	concommand.Add(AD2AV.Command, function(ply)
		if not AD2AV.CanUse(ply) then return end
		net.Start("AD2AV_Open")
		net.Send(ply)
	end)

	hook.Add("PlayerSay", "AD2AV_Chat", function(ply, text)
		if string.lower(string.Trim(text)) ~= AD2AV.ChatCommand then return end
		if not AD2AV.CanUse(ply) then return end
		net.Start("AD2AV_Open")
		net.Send(ply)
		return ""
	end)

	net.Receive("AD2AV_ReqList", function(_, ply)
		if not AD2AV.CanUse(ply) then return end
		if (ply.AD2AV_NextList or 0) > CurTime() then return end
		ply.AD2AV_NextList = CurTime() + 1

		local target = net.ReadEntity()
		if not IsValid(target) or not target:IsPlayer() then return end

		target.AD2AV_ListFor = ply
		target.AD2AV_ListTime = CurTime()

		net.Start("AD2AV_PullList")
		net.Send(target)

		Log(ply, target, "запросил список дубликатов")
	end)

	net.Receive("AD2AV_PushList", function(_, target)
		local admin = target.AD2AV_ListFor
		local fresh = IsValid(admin) and (CurTime() - (target.AD2AV_ListTime or 0)) <= AD2AV.Timeout
		target.AD2AV_ListFor = nil

		net.ReadStream(target, function(data)
			if not data or not fresh then return end
			if not IsValid(admin) or not AD2AV.CanUse(admin) then return end
			if not IsValid(target) then return end

			net.Start("AD2AV_List")
				net.WriteEntity(target)
				net.WriteStream(data)
			net.Send(admin)
		end)
	end)

	net.Receive("AD2AV_ReqFile", function(_, ply)
		if not AD2AV.CanUse(ply) then return end
		if (ply.AD2AV_NextFile or 0) > CurTime() then return end
		ply.AD2AV_NextFile = CurTime() + 0.5

		local target = net.ReadEntity()
		local path = net.ReadString()
		if not IsValid(target) or not target:IsPlayer() then return end
		if not AD2AV.SafePath(path) then return end

		target.AD2AV_FileFor = ply
		target.AD2AV_FilePath = path
		target.AD2AV_FileTime = CurTime()

		net.Start("AD2AV_PullFile")
			net.WriteString(path)
		net.Send(target)

		Log(ply, target, "скачал дубликат " .. path)
	end)

	net.Receive("AD2AV_PushFile", function(_, target)
		local path = net.ReadString()
		local admin = target.AD2AV_FileFor
		local allowed = IsValid(admin) and target.AD2AV_FilePath == path
			and (CurTime() - (target.AD2AV_FileTime or 0)) <= AD2AV.Timeout

		target.AD2AV_FileFor = nil
		target.AD2AV_FilePath = nil

		net.ReadStream(target, function(data)
			if not data or not allowed then return end
			if not IsValid(admin) or not AD2AV.CanUse(admin) then return end
			if not IsValid(target) then return end

			net.Start("AD2AV_File")
				net.WriteEntity(target)
				net.WriteString(path)
				net.WriteStream(data)
			net.Send(admin)
		end)
	end)

	return
end

local frame, playerList, fileList, statusLabel
local current = { target = nil, files = {}, queue = {}, action = nil, busy = false }

local function Notify(msg, typ)
	if AdvDupe2 and AdvDupe2.Notify then
		AdvDupe2.Notify(msg, typ or NOTIFY_GENERIC, 5)
	else
		chat.AddText(Color(255, 200, 60), "[AD2] ", color_white, msg)
	end
	if IsValid(statusLabel) then statusLabel:SetText(msg) end
end

local function Scan(path, out, depth)
	if depth > 16 or #out >= AD2AV.MaxFiles then return end

	local files, dirs = file.Find(path .. "/*", "DATA")

	for _, name in ipairs(files or {}) do
		if string.lower(string.sub(name, -4)) == ".txt" then
			local full = path .. "/" .. name
			out[#out + 1] = {
				p = string.sub(full, #ROOT + 2),
				s = file.Size(full, "DATA") or 0,
				t = file.Time(full, "DATA") or 0,
			}
			if #out >= AD2AV.MaxFiles then return end
		end
	end

	for _, dir in ipairs(dirs or {}) do
		Scan(path .. "/" .. dir, out, depth + 1)
	end
end

net.Receive("AD2AV_PullList", function()
	local out = {}
	if file.IsDir(ROOT, "DATA") then
		Scan(ROOT, out, 0)
	end

	net.Start("AD2AV_PushList")
		net.WriteStream(util.Compress(util.TableToJSON(out)) or "")
	net.SendToServer()
end)

net.Receive("AD2AV_PullFile", function()
	local path = net.ReadString()
	if not AD2AV.SafePath(path) then return end

	local data = file.Read(ROOT .. "/" .. path, "DATA")
	if not data then return end

	net.Start("AD2AV_PushFile")
		net.WriteString(path)
		net.WriteStream(data)
	net.SendToServer()
end)

local function CleanPart(part)
	return (string.gsub(part, "[<>:\"|%?%*\\]", "_"))
end

local function LocalPathFor(nick, sid64, path)
	local folder = SAVE_ROOT .. "/" .. CleanPart(nick) .. "_" .. sid64
	local parts = string.Explode("/", path)
	local built = folder

	file.CreateDir(SAVE_ROOT)
	file.CreateDir(folder)

	for i = 1, #parts - 1 do
		built = built .. "/" .. CleanPart(parts[i])
		file.CreateDir(built)
	end

	return built .. "/" .. CleanPart(parts[#parts])
end

local function DescribeDupe(data)
	if not AdvDupe2 or not AdvDupe2.Decode then return "" end

	local ok, success, dupe, info = pcall(AdvDupe2.Decode, data)
	if not ok or not success or not istable(dupe) then return "не удалось декодировать" end

	return string.format("автор: %s | %s %s | энтить: %d | констрейнтов: %d",
		(info and info.name) or "?",
		(info and info.date) or "?",
		(info and info.time) or "",
		table.Count(dupe.Entities or {}),
		table.Count(dupe.Constraints or {}))
end

local function SendToToolgun(name, data)
	if not AdvDupe2 or not AdvDupe2.Decode then return end

	local success, dupe, info, moreinfo = AdvDupe2.Decode(data)
	if not success then
		Notify("Дубликат не декодируется: " .. tostring(dupe), NOTIFY_ERROR)
		return
	end

	net.Start("AdvDupe2_ReceiveFile")
		net.WriteString(name)
		net.WriteStream(data)
	net.SendToServer()

	if AdvDupe2.Info and AdvDupe2.LoadGhosts then
		pcall(AdvDupe2.LoadGhosts, dupe, info, moreinfo, name)
	end
end

local function RequestFile(path, action)
	if not IsValid(current.target) then return end

	current.action = action
	current.busy = true
	Notify("Запрос файла: " .. path)

	net.Start("AD2AV_ReqFile")
		net.WriteEntity(current.target)
		net.WriteString(path)
	net.SendToServer()
end

local function NextInQueue()
	current.busy = false
	if #current.queue == 0 then return end

	local path = table.remove(current.queue, 1)
	timer.Simple(0.4, function() RequestFile(path, "save") end)
end

net.Receive("AD2AV_File", function()
	local target = net.ReadEntity()
	local path = net.ReadString()
	local action = current.action

	net.ReadStream(nil, function(data)
		if not data then
			Notify("Файл не получен: " .. path, NOTIFY_ERROR)
			NextInQueue()
			return
		end

		local nick = IsValid(target) and target:Nick() or "unknown"
		local sid = IsValid(target) and target:SteamID64() or "0"
		local saved = LocalPathFor(nick, sid or "0", path)

		file.Write(saved, data)
		Notify("data/" .. saved .. " | " .. DescribeDupe(data))

		if action == "load" then
			local name = string.Explode("/", path)
			name = string.sub(name[#name], 1, -5)
			SendToToolgun(name, data)
		end

		NextInQueue()
	end)
end)

local function FillFiles(filter)
	if not IsValid(fileList) then return end
	fileList:Clear()

	filter = string.lower(filter or "")

	for _, f in ipairs(current.files) do
		if filter == "" or string.find(string.lower(f.p), filter, 1, true) then
			local line = fileList:AddLine(f.p, string.NiceSize(f.s),
				f.t > 0 and os.date("%d.%m.%Y %H:%M", f.t) or "-")
			line.Path = f.p
		end
	end
end

net.Receive("AD2AV_List", function()
	local target = net.ReadEntity()

	net.ReadStream(nil, function(data)
		if not data then
			Notify("Список не получен", NOTIFY_ERROR)
			return
		end

		current.target = target
		current.files = util.JSONToTable(util.Decompress(data) or "") or {}

		FillFiles(IsValid(frame) and IsValid(frame.Search) and frame.Search:GetValue() or "")
		Notify(string.format("Получено файлов: %d у %s", #current.files,
			IsValid(target) and target:Nick() or "?"))
	end)
end)

local function FillPlayers()
	if not IsValid(playerList) then return end
	playerList:Clear()

	for _, ply in ipairs(player.GetAll()) do
		local line = playerList:AddLine(ply:Nick(), ply:GetUserGroup() or "user")
		line.Player = ply
	end
end

function AD2AV.OpenMenu()
	if IsValid(frame) then frame:Remove() end

	frame = vgui.Create("DFrame")
	frame:SetSize(math.min(1000, ScrW() - 80), math.min(640, ScrH() - 80))
	frame:Center()
	frame:SetTitle("Дубликаты игроков - модерация")
	frame:SetSizable(true)
	frame:MakePopup()

	local left = vgui.Create("DPanel", frame)
	left:Dock(LEFT)
	left:SetWide(260)
	left:DockMargin(0, 0, 6, 0)
	left:DockPadding(4, 4, 4, 4)

	local refresh = vgui.Create("DButton", left)
	refresh:Dock(BOTTOM)
	refresh:SetTall(26)
	refresh:SetText("Обновить игроков")
	refresh.DoClick = FillPlayers

	playerList = vgui.Create("DListView", left)
	playerList:Dock(FILL)
	playerList:AddColumn("Игрок")
	playerList:AddColumn("Группа"):SetFixedWidth(80)
	playerList.OnRowSelected = function(_, _, line)
		if not IsValid(line.Player) then return end

		current.target = line.Player
		current.files = {}
		current.queue = {}
		FillFiles("")
		Notify("Запрашиваю список у " .. line.Player:Nick() .. "...")

		net.Start("AD2AV_ReqList")
			net.WriteEntity(line.Player)
		net.SendToServer()
	end

	local right = vgui.Create("DPanel", frame)
	right:Dock(FILL)
	right:DockPadding(4, 4, 4, 4)

	local top = vgui.Create("DPanel", right)
	top:Dock(TOP)
	top:SetTall(26)
	top:DockMargin(0, 0, 0, 4)
	top.Paint = nil

	frame.Search = vgui.Create("DTextEntry", top)
	frame.Search:Dock(FILL)
	frame.Search:SetPlaceholderText("Поиск по имени файла или папке")
	frame.Search.OnChange = function(self) FillFiles(self:GetValue()) end

	local bottom = vgui.Create("DPanel", right)
	bottom:Dock(BOTTOM)
	bottom:SetTall(56)
	bottom:DockMargin(0, 4, 0, 0)
	bottom.Paint = nil

	statusLabel = vgui.Create("DLabel", bottom)
	statusLabel:Dock(BOTTOM)
	statusLabel:SetTall(20)
	statusLabel:SetText("Выбери игрока слева")
	statusLabel:SetTextColor(color_white)

	local buttons = vgui.Create("DPanel", bottom)
	buttons:Dock(FILL)
	buttons.Paint = nil

	local download = vgui.Create("DButton", buttons)
	download:Dock(LEFT)
	download:SetWide(180)
	download:SetText("Скачать выбранный")
	download.DoClick = function()
		local id = fileList:GetSelectedLine()
		if not id then return end
		RequestFile(fileList:GetLine(id).Path, "save")
	end

	local openIn = vgui.Create("DButton", buttons)
	openIn:Dock(LEFT)
	openIn:SetWide(210)
	openIn:DockMargin(6, 0, 0, 0)
	openIn:SetText("Скачать и открыть в тулгане")
	openIn.DoClick = function()
		local id = fileList:GetSelectedLine()
		if not id then return end
		RequestFile(fileList:GetLine(id).Path, "load")
	end

	local all = vgui.Create("DButton", buttons)
	all:Dock(LEFT)
	all:SetWide(160)
	all:DockMargin(6, 0, 0, 0)
	all:SetText("Скачать все файлы")
	all.DoClick = function()
		if not IsValid(current.target) then return end

		current.queue = {}
		for i = 1, fileList:GetLineCount() do
			current.queue[#current.queue + 1] = fileList:GetLine(i).Path
		end

		Notify("В очереди файлов: " .. #current.queue)
		if not current.busy then NextInQueue() end
	end

	fileList = vgui.Create("DListView", right)
	fileList:Dock(FILL)
	fileList:AddColumn("Файл")
	fileList:AddColumn("Размер"):SetFixedWidth(90)
	fileList:AddColumn("Изменён"):SetFixedWidth(130)
	fileList.OnRowSelected = function(_, _, line)
		if IsValid(statusLabel) then statusLabel:SetText(line.Path) end
	end
	fileList.DoDoubleClick = function(_, _, line)
		RequestFile(line.Path, "save")
	end

	FillPlayers()
end

net.Receive("AD2AV_Open", function() AD2AV.OpenMenu() end)

