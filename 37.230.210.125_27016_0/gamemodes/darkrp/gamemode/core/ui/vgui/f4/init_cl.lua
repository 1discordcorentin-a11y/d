-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/ui/vgui/f4/init_cl.lua
local Tabs = {
	["Профессии"] = {
		["size"] = ScrW()*0.06,
		["tab"] = function(self) return ui.Create 'rp_jobslist' end,
	},
	["Предметы"] = {
		["size"] = ScrW()*0.1,
	},
	["Инвентарь"] = {
		["size"] = ScrW()*0.1,
	},
	["Правила"] = {
		["size"] = ScrW()*0.1,
	},
	["Донат"] = {
		["size"] = ScrW()*0.06,
	},

}

local function Tab_Job()
	local main = ui.Create('DPanel', function(self, p)
		self:SetTall(20)
		self.Paint = function() end
		
	end)
end


function OpenF4Menu()

	local w,h = ScrW()*0.7,ScrH()*0.7
	MainFrame = ui.Create('ui_frame', function(self)
		self:SetTitle('')
		self:SetSize(w, h)
		self:MakePopup()
		self:Center()
  
		local padding = ScrW()*0.005
		local leftpadding = ScrW()*0.01
		local NormalPos = leftpadding
		for k,v in pairs(Tabs) do
			
			self:AddTopButton(NormalPos,v.size,k,function()
				v.tab()
			end ) 
			NormalPos = NormalPos + v.size + padding 
		end 

		--[[
		local keydown = false
		function self:Think()
			if input.IsKeyDown(KEY_F4) and keydown then
			self:Close()
			elseif (not input.IsKeyDown(KEY_F4)) then
				keydown = true
			end
		end
		function self:OnClose()
			id = self.tabs:GetActiveTabID()
		end
		]]
	end)


end
--OpenF4Menu()
 
