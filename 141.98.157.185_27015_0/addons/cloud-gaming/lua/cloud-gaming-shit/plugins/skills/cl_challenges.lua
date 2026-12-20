-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/skills/cl_challenges.lua
local function DrawProgressPanel(parent, count, info, goalProgress, tier)
    if !goalProgress then goalProgress = 0 end

    local goal = info.goal
    if tier then
        goal = tier < #info.tiers && info.tiers[tier + 1] || info.tiers[tier]
    elseif info.tiers then
		goal = info.tiers[1]
	end
    local goalStr, goalProgressStr = goal, goalProgress
    if info.goalFormat then
        goalStr = info.goalFormat(goalStr)
        goalProgressStr = info.goalFormat(goalProgress)
    end

    local completed = goalProgress >= goal
    local progress = vgui.Create(completed and "moat_fireworks" or "DPanel", parent)
    if completed then
        progress:SetBackgroundColor(DankUI.LightGrey)
        progress:SetOutlineColor(DankUI.Outline)
    end
    progress:SetHeight(parent:GetTall() * 0.1)
    parent:AddItem(progress)

    local name = string.format(info.name, goalStr)
    if tier && tier > 0 then
        name = name .. " Tier: " .. tier
        if tier >= #info.tiers && goalProgress >= goal then
            name = name .. " (Max)"
        end
    end
    local level = DankUI.CreateLabel(progress, name, "dank_ui.small")
    level:SetPos(10, 5)
    local nxtLevel = DankUI.CreateLabel(progress, info.reward .. " SP", "dank_ui.small")
    nxtLevel:SetPos(progress:GetWide() - nxtLevel:GetWide() - 10, 2.5)

	local bar = vgui.Create("DPanel", progress)
	bar:SetSize(progress:GetWide() - 20, progress:GetTall() - (15 + nxtLevel:GetTall()))
	bar:SetPos(10, level.y + level:GetTall() + 2.5)

    local bar_col = Cloud.Skills.TierColors[1]
    if tier && tier > 0 then
        bar_col = Cloud.Skills.TierColors[tier != #info.tiers && tier + 1 || tier]
    end
    bar_col.a = 200
	bar.Paint = function(s, w, h)
		draw.RoundedBox(6, 0, 0, w, h, Color(60, 60, 60))
		draw.RoundedBox(6, 0, 0, w / (goal / (goalProgress or 0)), h, bar_col)
		draw.SimpleText((goalProgressStr or 0) .. "/" .. goalStr, "dank_ui.20", w/2, h/2, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local LAST_PAGE = "CP"

local function GetChallengesBy(category)
	local tbl = {}
	for k, v in pairs(Cloud.Skills.Challenges) do
		if v.category == category then
			tbl[k] = v
		end
	end
	return tbl
end

function Cloud.Skills.ChallengesMenu(challenges)
    local w, h = ScrW() * 0.5, ScrH() * 0.7
    local fr = vgui.Create("dank_ui.frame")
    fr:SetSize(w, h)
    fr:Center()
    fr:SetTitle("Challenges")

	local menu = vgui.Create("token.menu", fr)
	menu:SetSize(fr:GetWide(), fr:GetTall() - 30)
	menu:SetPos(0, 30)
	menu:SetLastPage(LAST_PAGE)
	menu.OnNewPage = function(s, page)
		LAST_PAGE = page
	end

	for cat, v in SortedPairs(Cloud.Skills.ChallengeCategories) do
		if !LAST_PAGE then 
			LAST_PAGE = cat 
			menu:SetLastPage(LAST_PAGE)
		end
		local panel = vgui.Create("DPanel", menu)
		menu:AddPage(cat, panel, function(panel)
			local scroll = vgui.Create("dank_ui.scroll", panel)
			scroll:SetSize(panel:GetWide(), panel:GetTall())
			scroll:SetPadding(-1)
			local count = 0
			for id, info in SortedPairsByMemberValue(GetChallengesBy(cat), "reward", true) do
				local tier = (challenges[id] && info.tiers) && challenges[id][2] or false
				local progress = challenges[id] && challenges[id][1] or 0
				DrawProgressPanel(scroll, count, info, progress, tier)
				count = count + 1
			end
		end)
	end
end
