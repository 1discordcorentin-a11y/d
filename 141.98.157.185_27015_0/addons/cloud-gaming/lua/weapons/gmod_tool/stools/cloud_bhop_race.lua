-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/gmod_tool/stools/cloud_bhop_race.lua
TOOL.Category = "Cloud"
TOOL.Name = "BHop Race Builder"
TOOL.Command = nil
TOOL.ConfigName = ""

if CLIENT then
	language.Add("tool.cloud_bhop_race.name", "BHop Race Builder")
	language.Add("tool.cloud_bhop_race.desc", "Create BHop races with checkpoints and save to DB.")
	language.Add("tool.cloud_bhop_race.0", "Left: add checkpoint | Right: remove last | Reload: sync/save/load via panel")
end

TOOL.ClientConVar = {
	name = "New Race",
}

local function isDevOrQA()
	return Cloud and (Cloud.DevMode or Cloud.QAMode) or false
end

local function isAdmin(ply)
	if isDevOrQA() then
		return IsValid(ply) and ply:IsPlayer()
	end
	return IsValid(ply) and ply:IsPlayer() and ply:IsSuperAdmin()
end

function TOOL:LeftClick(trace)
	if CLIENT then return true end
	if not isAdmin(self:GetOwner()) then return false end
	if not trace or not trace.HitPos then return false end

	Cloud.BHopRace = Cloud.BHopRace or {}
	local b = Cloud.BHopRace.Builder and Cloud.BHopRace.Builder[self:GetOwner()]
	if not b then
		Cloud.BHopRace.Builder = Cloud.BHopRace.Builder or {}
		Cloud.BHopRace.Builder[self:GetOwner()] = {points = {}}
		b = Cloud.BHopRace.Builder[self:GetOwner()]
	end

	b.points = b.points or {}
	b.points[#b.points + 1] = {pos = trace.HitPos, ang = Angle(0, self:GetOwner():EyeAngles().y, 0)}

	net.Start("BHopRace.Builder.Sync")
		net.WriteTable(b.points)
	net.Send(self:GetOwner())

	return true
end

function TOOL:RightClick(trace)
	if CLIENT then return true end
	if not isAdmin(self:GetOwner()) then return false end

	local b = Cloud.BHopRace.Builder and Cloud.BHopRace.Builder[self:GetOwner()]
	if not b or not b.points then return true end

	b.points[#b.points] = nil

	net.Start("BHopRace.Builder.Sync")
		net.WriteTable(b.points)
	net.Send(self:GetOwner())

	return true
end

function TOOL:Reload(trace)
	if CLIENT then return true end
	if not isAdmin(self:GetOwner()) then return false end

	local b = Cloud.BHopRace.Builder and Cloud.BHopRace.Builder[self:GetOwner()]
	net.Start("BHopRace.Builder.Sync")
		net.WriteTable((b and b.points) or {})
	net.Send(self:GetOwner())

	return true
end

if CLIENT then
	local function exportRace()
		local name = GetConVar("cloud_bhop_race_name"):GetString():Trim()
		local points = Cloud.BHopRace and Cloud.BHopRace.BuilderPoints or {}
		if name == "" or #points < 2 then
			Cloud.Message.Show(Cloud.BHopRace.MessageID, "Name the race and place at least 2 checkpoints first.")
			return
		end

		local path = "bhop_races/" .. name:lower():gsub("[^%w]+", "_") .. ".json"
		file.CreateDir("bhop_races")
		file.Write(path, util.TableToJSON({name = name, map = game.GetMap(), points = points}))
		Cloud.Message.Show(Cloud.BHopRace.MessageID, "Exported to garrysmod/data/" .. path)
	end

	local function importRace(fileName)
		local race = util.JSONToTable(file.Read("bhop_races/" .. fileName, "DATA") or "")
		if not istable(race) or not istable(race.points) then
			Cloud.Message.Show(Cloud.BHopRace.MessageID, fileName .. " is not a race file.")
			return
		end
		if race.map ~= game.GetMap() then
			Cloud.Message.Show(Cloud.BHopRace.MessageID, fileName .. " was made on " .. tostring(race.map) .. ".")
			return
		end

		local name = tostring(race.name or "")
		RunConsoleCommand("cloud_bhop_race_name", name)
		net.Start("BHopRace.Builder.Import")
			net.WriteString(name)
			net.WriteTable(race.points)
		net.SendToServer()
	end

	local function openImportMenu()
		local files = file.Find("bhop_races/*.json", "DATA")
		if #files == 0 then
			Cloud.Message.Show(Cloud.BHopRace.MessageID, "No race files in garrysmod/data/bhop_races.")
			return
		end

		local menu = DermaMenu()
		for _, fileName in ipairs(files) do
			menu:AddOption(fileName, function() importRace(fileName) end)
		end
		menu:Open()
	end

	function TOOL.BuildCPanel(panel)
		panel:AddControl("Header", {
			Text = "BHop Race Builder",
			Description = "Place checkpoints with the Toolgun, then Save/Load by name.",
		})

		panel:AddControl("TextBox", {
			Label = "Race name",
			Command = "cloud_bhop_race_name",
			MaxLenth = "64",
		})

		panel:Button("Clear builder points", "cloud_bhop_race_clear")
		if isDevOrQA() or LocalPlayer():IsOwner() or LocalPlayer():IsDeveloper() then
			panel:Button("Save to DB (map-scoped)", "cloud_bhop_race_save")
		end
		panel:Button("Load from DB into builder", "cloud_bhop_race_load")

		if isDevOrQA() then
			panel:Button("Export to file").DoClick = exportRace
		end

		if LocalPlayer():IsOwner() or LocalPlayer():IsDeveloper() then
			panel:Button("Import from file").DoClick = openImportMenu
		end

		panel:Help("After saving, admins can start a race with: bhop_race_start <name>")
	end

	concommand.Add("cloud_bhop_race_clear", function()
		net.Start("BHopRace.Builder.Clear")
		net.SendToServer()
	end)

	concommand.Add("cloud_bhop_race_save", function()
		local name = GetConVar("cloud_bhop_race_name"):GetString() or ""
		local points = Cloud.BHopRace and Cloud.BHopRace.BuilderPoints or {}
		net.Start("BHopRace.Builder.Save")
			net.WriteString(name)
			net.WriteTable(points)
		net.SendToServer()
	end)

	concommand.Add("cloud_bhop_race_load", function()
		local name = GetConVar("cloud_bhop_race_name"):GetString() or ""
		net.Start("BHopRace.Builder.Load")
			net.WriteString(name)
		net.SendToServer()
	end)
end


