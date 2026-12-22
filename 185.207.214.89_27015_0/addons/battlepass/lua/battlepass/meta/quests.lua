-- oink.industries
-- lua source: addons/battlepass/lua/battlepass/meta/quests.lua
BATTLEPASS.Quests = BATTLEPASS.Quests or {}

BATTLEPASS.Quests.Stored = BATTLEPASS.Quests.Stored or {}
BATTLEPASS.Quests.Data = BATTLEPASS.Quests.Data or {}

local meta = {}
meta.__index = meta

do
	function meta:SetName(str)
		self.Name = str
		return self
	end

	function meta:GetName()
		return self.Name
	end

	function meta:SetDescription(str)
		self.Description = str
		return self
	end

	function meta:GetDescription()
		return self.Title
	end

	function meta:SetGoal(tbl)
		self.Goal = tbl
		return self
	end

	function meta:GetGoal()
		return self.Goal
	end

	function meta:SetExperience(int)
		self.Experience = int
		return self
	end

	function meta:GetExperience(int)
		return self.Experience
	end

	function meta:SetSeasonal(bool)
		self.Seasonal = bool
		return self
	end

	function meta:GetSeasonal()
		return tobool(self.Seasonal)
	end

	function meta:SetHooks(func)
		self.Hooks = func
		return self
	end

	function meta:RunHooks()
		if not self.Hooks then
			return
		end

		local goal = self:GetGoal()

		self.Hooks(self, istable(goal) and
			math.random(goal[1], goal[2]) or
			goal
		)
	end

	function meta:SetInit(func)
		self.Init = func
		return self
	end

	function meta:RunInit()
		if not self.Init then
			return
		end

		local goal = self:GetGoal()

		self.Init(self, istable(goal) and
			math.random(goal[1], goal[2]) or
			goal
		)
	end
end

if SERVER then
	function BATTLEPASS.Quests.SaveProgress()
		local tbl = {}

		for id, progress in pairs(BATTLEPASS.Quests.Data) do
			if not progress.Seasonal then
				continue
			end

			tbl[id] = progress
		end

		local serialized = util.TableToJSON(tbl)
		file.Write("battlepass/progress.json", serialized)
	end
end

function BATTLEPASS.Quests:AddDaily(name)
	local quest = {
		Name = name,
		Description = "Без уточнений",
		Seasonal = false,
		Experience = 50,
		Goal = {},
		Init = function() end
	}

	setmetatable(quest, meta)
	BATTLEPASS.Quests.Stored[name] = quest

	return quest
end

function BATTLEPASS.Quests:AddSeasonal(name)
	local quest = {
		Name = name,
		Description = "Без уточнений",
		Seasonal = true,
		Experience = 250,
		Goal = {},
		Init = function() end
	}

	setmetatable(quest, meta)
	BATTLEPASS.Quests.Stored[name] = quest

	return quest
end
