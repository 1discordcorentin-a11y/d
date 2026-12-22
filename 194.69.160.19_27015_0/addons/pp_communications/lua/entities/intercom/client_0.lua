-- oink.industries
-- lua source: addons/pp_communications/lua/entities/intercom/client.lua
if not PPIntercom then include("pp/communications/modules/intercom/sh_adapter.lua") end
function ENT:Draw()
    self:DrawModel()
    local ui = PP and PP.UI and (PP.UI.Modern or PP.UI)
    if not ui or not ui.World or not ui.World.ServiceLabel or not PPIntercom.ProviderReady() then return end
	local caption = self:GetIntercomUsing() and PPIntercom.Labels.INTERCOM_Live
    ui.World.ServiceLabel(self, "Intercom", "mic", caption)
end

net.Receive("RDV.INTERCOM.TOGGLE", function()
    local ENABLED = net.ReadBool()
    if not PPIntercom.ProviderReady() then return end

    if ENABLED then
		local SOUND = PPIntercom.GetConfigOption("INT_soundStart")

        surface.PlaySound(SOUND)
    else
		local SOUND = PPIntercom.GetConfigOption("INT_soundEnd")

        surface.PlaySound(SOUND)
    end
end)

