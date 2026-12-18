-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_rp_org/cl_init.lua
plib.IncludeSH 'shared.lua'



function ENT:Draw()
	self:DrawModel()
	if FastRP_DrawNPCName then FastRP_DrawNPCName(self, 'Регистрация организации') end
end

local fr

net.Receive( "orgcrate", function( len)
	
	if (LocalPlayer():GetOrg() == nil) then
			ui.StringRequest('Создать организацию', 'Вы не состоите в организации. хотите создать организацию ? ' .. rp.FormatMoney(rp.cfg.OrgCost) .. '?\n Введите название вашей организации.', '', function(s)
                 RunConsoleCommand("rp", "createorg", s)
			end)
		else
			RunConsoleCommand("rp", "orgmenu")
		end

	
end)
