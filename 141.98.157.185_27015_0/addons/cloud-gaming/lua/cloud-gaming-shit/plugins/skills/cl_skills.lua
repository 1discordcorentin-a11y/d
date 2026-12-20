-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/skills/cl_skills.lua
local skills_cache = {}
local SP = 0
local challenges_cache = {}
local cached = false

net.Receive("Skills.New", function()
    skills_cache[net.ReadString()] = 1
end)

net.Receive("Skills.Challenge", function()
    local id = net.ReadString()
    local progress = net.ReadUInt(25)
    local challenge = Cloud.Skills.Challenges[id]
    local newProgress = (challenges_cache[id] and challenges_cache[id][1] or 0) + progress
    local currentTier = challenges_cache[id] && challenges_cache[id][2] or 0
    local goal = challenge.goal
    local isMaxTier = challenge.tiers && currentTier >= #challenge.tiers
    if challenge.tiers then
        goal = challenge.tiers[isMaxTier && currentTier || currentTier + 1]
    end
    local newProgressStr, goalStr = newProgress, goal
    if challenge.goalFormat then
        newProgressStr = challenge.goalFormat(newProgressStr)
        goalStr = challenge.goalFormat(goalStr)
    end
    local name = string.format(challenge.name, goalStr)
    if newProgress >= goal then
        challenges_cache[id] = {newProgress, isMaxTier && currentTier || currentTier + 1}
        if challenge.tiers then
            if (currentTier + 1 == #challenge.tiers) then
	            Cloud.Message.Show(Cloud.Skills.MessageID, name .. " All tiers completed!")
            else
	            Cloud.Message.Show(Cloud.Skills.MessageID, name .. " Tier " .. currentTier + 1 .. " unlocked!")
            end
        else
	        Cloud.Message.Show(Cloud.Skills.MessageID, name .. " Completed!")
        end
        SP = SP + challenge.reward
	    Cloud.Message.Show(Cloud.Skills.MessageID, "Congratulations, you just got " .. challenge.reward .. " skill points. New balance: " .. SP .. ".")
    else
        challenges_cache[id] = {newProgress, currentTier}
	    Cloud.Message.Show(Cloud.Skills.MessageID, "["..newProgressStr .. "/" .. goalStr.."] " .. name)
    end
end)

net.Receive("Skills.Data", function()
    SP = net.ReadUInt(16)
    if net.ReadBool() then
        skills_cache = net.ReadTable()
        challenges_cache = net.ReadTable()
    end
end)

local fr
function Cloud.Skills.DeductSP(amount)
    SP = SP - amount
    fr:SetTitle("Skills | " .. SP .. " SP")
end

function Cloud.Skills.HasSkill(skill_id)
    return skills_cache[skill_id]
end

function Cloud.Skills.IncrementTier(skill_id)
    skills_cache[skill_id] = (skills_cache[skill_id] or 0) + 1
end

function Cloud.Skills.CanAfford(skill_price)
    return SP >= skill_price
end

function Cloud.Skills.Notify(msg)
    Cloud.Message.Show(Cloud.Skills.MessageID, msg)
end

local function GetSkills(category)
    local skills = {}
    for k, v in pairs(Cloud.Skills.All) do
        if v.category == category then
            skills[k] = v
        end
    end
    return skills
end

local icon_size = 100
local function CreatePanel(category, panel, fr)
    local scroll = vgui.Create("dank_ui.scroll", panel)
    scroll:SetSize(panel:GetWide(), panel:GetTall())
    scroll:SetPos(10, 10)
    local list = vgui.Create("DIconLayout", scroll)
    list:Dock(FILL)
    list:SetSpaceX(5)
    list:SetSpaceY(5)
	local num = (panel:GetWide() / icon_size)
    local skills = GetSkills(category)
    for id, skill in pairs(skills) do
        local pnl = list:Add("skill_icon")
        pnl:SetSkill(id, skill)
        pnl:SetSize(icon_size, icon_size)
        pnl:SetFrame(fr)
    end
	scroll:AddItem(list)
    return scroll
end

local red = Color(255, 0, 0, 50)
local LAST_PAGE = "CP"
local function CreateMenu()
    local w, h = math.Clamp(ScrW() * 0.5, 645, 3000), ScrH() * 0.65
	local count = math.floor(w / icon_size)
	w = (count * icon_size) + ((count + 3) * 5) + math.Clamp(ScrW() * 0.1, 100, 150)
    fr = vgui.Create("dank_ui.frame")
    fr:SetSize(w, h)
    fr:Center()
    fr:SetTitle("Skills | " .. SP .. " SP")
	local menu = vgui.Create("token.menu", fr)
	menu:SetSize(fr:GetWide(), fr:GetTall() - 30)
	menu:SetPos(0, 30)
	menu:SetLastPage(LAST_PAGE)
	menu.OnNewPage = function(s, page)
		LAST_PAGE = page
	end
	menu:AddDivider("- Player -")
	menu:AddButton("Challenges", function()
	    Cloud.Skills.ChallengesMenu(challenges_cache)
        fr:Close()
	end)
	menu:AddButton("Respec (£5M)", function()
        fr.DisableFocusLoss = true
		local confirm = vgui.Create("dank_ui.confirm")
		confirm:SetQuestion("Are you sure you want to respec for £5,000,000?\nThis refunds all skill points and removes all skills.")
		confirm.OnYes = function()
            fr:Close()
			confirm:Remove()
			if LocalPlayer():canAfford(5000000) then
				RunConsoleCommand("_skills_respec")
			end
		end
        confirm.OnRemove = function()
            fr.DisableFocusLoss = false
        end
	end)
	menu:AddButton("Buy SP", function()
		Tokens.CreateMenu("Skills")
		fr:Close()
	end, function(self, w, h, col, t)
		draw.Gradient(self, menu, w - 2, h - 2, col, 0.2, "top", red, 1, 1)
	end)
	menu:AddDivider("- Skills -")
	for cat, v in pairs(Cloud.Skills.Categories) do
		if !LAST_PAGE then 
			LAST_PAGE = cat 
			menu:SetLastPage(LAST_PAGE)
		end
		local panel = vgui.Create("DPanel", menu)
		menu:AddPage(cat:len() == 2 && cat:upper() || cat:sub(1,1):upper()..cat:sub(2), panel, function(panel)
			CreatePanel(cat, panel, fr)
		end)
	end
end

net.Receive("Skills.Menu", function()
    if net.ReadBool() then
        Cloud.Skills.ChallengesMenu(challenges_cache)
    else
        CreateMenu()
    end
end)
