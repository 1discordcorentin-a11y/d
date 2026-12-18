-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_rp_copshop/cl_init.lua
plib.IncludeSH 'shared.lua'



function ENT:Draw()
	self:DrawModel()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(self, 'Оружейник') end
end

local fr
net('rp.CopshopMenu', function()
	if IsValid(fr) then fr:Close() end

	local w, h = ScrW() * .3, ScrH() * .5

	fr = ui.Create('ui_frame', function(self)
		self:SetTitle('')
		self:SetSize(w, h)
		self:Center()
		self:MakePopup()
	end)

	local list = ui.Create('ui_scrollpanel', function(self, p)
		self:SetSpacing(-1)
		self:DockToFrame()
	end, fr) 

	for k, v in pairs(rp.CopItems) do
		if v.customCheck(LocalPlayer()) then 
			list:AddItem(ui.Create('rp_shopbutton', function(self)
				self:SetTall(50)
				self:SetInfo(v.Model, v.Name, v.Price, function()
					cmd.Run('copbuy', v.Name)
				end)
			end))
		end
	end
end)

