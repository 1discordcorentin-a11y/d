-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/skills/vgui/skill_icon.lua
local PANEL = {}

function PANEL:Init()
	self.icon = ""
	self.skill_id = ""
	self.tool_tip = vgui.Create("DPanel")
	self.tool_tip:SetSkin("dank_ui")
	self.tool_tip:SetVisible(false)
	self.title = DankUI.CreateLabel(self.tool_tip, "", "dank_ui.medium")
	self.desc = DankUI.CreateLabel(self.tool_tip, "", "dank_ui.small")
	self.cost = DankUI.CreateLabel(self.tool_tip, "", "dank_ui.small")
	self.tool_tip.Paint = function(s, w, h)
		DankUI.DrawOutlinedRect(0, 0, w, h, 255)
	end
end

function PANEL:SetSkill(skill_id, skill)
	self.icon = skill.icon
	self.skill_id = skill_id
	self.title:SetText(skill.title)
	self.desc:SetText(skill.desc)
	self.tier = Cloud.Skills.HasSkill(self.skill_id)
	self.hasTiers = skill.tiers
	if (self.hasTiers) then
		self.maxTier = #skill.tiers
		if self.tier then
			self.title:SetText(skill.title .. (self.tier && " ("..(self.tier == self.maxTier && "Max" || "Tier " .. self.tier)..")"))
		end
		local tierStrings = {}
		for k, v in SortedPairs(skill.tiers) do
			if (skill.tierFormat) then
				table.insert(tierStrings, "Tier " .. k .. ": " .. skill.tierFormat(v))
			else
				local percent
				if (skill.increment) then
					if (skill.tiers[1] < 1 && skill.tiers[1] * 100 > skill.increment) then
						percent = skill.tiers[k] * 100
					else
						percent = k * skill.increment
					end
				elseif skill.baseNum then
					percent = math.Round(((v - skill.baseNum) / skill.baseNum) * 100, 1)
				else
					percent = v
				end
				table.insert(tierStrings, "Tier " .. k .. ": " .. math.abs(percent) .. "%")
			end
		end
		self.desc:SetText(skill.desc .. "\n" .. table.concat(tierStrings, "\n"))
	end
	self.skill = skill
	self.skill_id = skill_id
	local cost = skill.price
	local discountPercent = hook.Run("Skills.PriceDiscount", LocalPlayer(), skill_id)
	if discountPercent then
		cost = cost - (cost * discountPercent)
	end
	self.price = cost
	self.cost:SetText("SP Cost: " .. cost .. " ")
end

local green, red = Color(0, 200, 0), Color(200, 0, 0)
local clear, dark = Color(200, 200, 200), Color(100, 100, 100)

function PANEL:Paint(w, h)
	local tier = Cloud.Skills.HasSkill(self.skill_id) or self.tier
	local darken_skill = !self:IsHovered() or (IsValid(self.Frame) and self.Frame.DisableFocusLoss)
	local colour = (tier and color_white) or (!darken_skill and clear or dark)
	draw.WebImage(self.icon, 0, 0, w, h, colour)
	local outlineColour = tier and Cloud.Skills.TierColors[tier] or red
	surface.SetDrawColor(outlineColour)
	surface.DrawOutlinedRect(0, 0, w, h)
end

function PANEL:OnRemove()
	self.tool_tip:Remove()
end

function PANEL:OnCursorEntered()
	if IsValid(self.Frame) and self.Frame.DisableFocusLoss then return end
	self:SetCursor("hand")
	self.tool_tip:SetVisible(true)
	self.tool_tip:MakePopup()
	self.tool_tip:SetMouseInputEnabled(false)
end

function PANEL:OnCursorExited()
	self.tool_tip:SetVisible(false)
end

function PANEL:SetFrame(frame)
	self.Frame = frame
end

function PANEL:OnMousePressed()
	local canBuy = ((self.hasTiers && self.tier) && self.maxTier > self.tier) || !self.tier
	if canBuy then
		self.Frame:SetMouseInputEnabled(false)
		self.tool_tip:SetVisible(false)
		local confirm = vgui.Create("dank_ui.confirm")
		local isUpgrade = self.hasTiers && (self.tier && self.tier > 0)
		if (isUpgrade) then
			confirm:SetQuestion("Are you sure you would like to upgrade this skill\nto tier " .. self.tier + 1 .. " for " .. self.price .. " SP?")
		else
			confirm:SetQuestion("Are you sure you would like to unlock this skill for\n" .. self.price .. " SP?")
		end
		confirm.OnYes = function()
			self.Frame:SetMouseInputEnabled(true)
			if Cloud.Skills.CanAfford(self.price) then
				if isUpgrade then
					self.tier = self.tier + 1
					self.title:SetText(self.skill.title .. " (Tier "..(self.tier == self.maxTier && "Max" || self.tier)..")")
					self.title:SizeToContents()
					RunConsoleCommand("_upgrade_skill", self.skill_id)
					Cloud.Skills.Notify(self.skill.title .. " upgraded.")
					Cloud.Skills.IncrementTier(self.skill_id)
				else
					RunConsoleCommand("_buy_skill", self.skill_id)
					Cloud.Skills.Notify(self.skill.title .. " unlocked.")
					self.tier = 1
				end
				Cloud.Skills.DeductSP(self.price)
				-- Close Skills to re-price the skills on the client side, to avoid desync
				if self.skill_id == "skills_discount" then
					self.Frame:Close()
				end
			else
				Cloud.Skills.Notify("You cannot afford this skill.")
			end
			confirm:Remove()
		end
		confirm.OnRemove = function()
			self.Frame:SetMouseInputEnabled(true)
		end
	end
end

function PANEL:OnCursorMoved()
	local x, y = gui.MousePos()
	self.tool_tip:SetPos( x, y - self.tool_tip:GetTall() )
end

function PANEL:PerformLayout()
	self.title:SizeToContents()
	self.title:SetPos(5, 5)
	self.desc:SizeToContents()
	self.desc:SetPos(5, self.title.y + self.title:GetTall())
	local maxW = self.desc:GetWide() > self.title:GetWide() && self.desc:GetWide() || self.title:GetWide()
	self.cost:SizeToContents()
	self.cost:SetPos(5, self.desc.y + self.desc:GetTall())
	self.tool_tip:SetSize(maxW + 20, self.cost.y + self.cost:GetTall() + 5)
end
vgui.Register("skill_icon", PANEL, "Panel") 
