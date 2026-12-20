-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/vgui/money.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("dank_ui")
	self.m_bBackground = false
	self.Speed = 350
	self.Fall = false
end

function PANEL:CreateIcons()
	for i=0, (self:GetWide() / 64) do
		local SpawnI = vgui.Create( "SpawnIcon", self)
		SpawnI:SetModel("models/props/cs_assault/dollar.mdl")
		SpawnI.Paint = function() end
		SpawnI.PaintOver = function() end
		local pos = {x = i * SpawnI:GetWide(), y = math.random(-300, 0)}
		SpawnI:SetPos(pos.x, pos.y)
		local startPos, endPos = pos.y, self:GetTall()
		local startTime = CurTime()
		local totalDistance = endPos - startPos
		SpawnI.Think = function(icon)
			local duration = (CurTime() - startTime) * self.Speed 
			local joruneyFraction = duration / totalDistance 
			pos.y = Lerp(joruneyFraction, startPos, endPos)
			icon:SetPos(pos.x, pos.y)
			if pos.y > self:GetTall() then
				icon:Remove()
			end
		end
	end
end

function PANEL:StartMoneyFalling()
	self.Fall = true
end

function PANEL:Think()
	if self.NextFall and self.NextFall > CurTime() then return end
	if self.Fall then
		self.NextFall = CurTime() + 0.5
		self:CreateIcons()
	end
end

function PANEL:StopMoneyFalling(cback)
	self.Fall = false
	timer.Simple(3.5, cback) -- lol
end

function PANEL:PerformLayout()
end
vgui.Register("tokens_money", PANEL, "Panel")
