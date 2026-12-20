-- oink.industries
-- lua source: addons/zeros-methlab_v1.6.5/lua/zmlab/cl/zmlab_player_cl.lua
/*
    Addon id: be62fefd-7d41-4d1b-93e3-68f56df7d547
    Version: v1.6.5 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7d0e679eb416257b201fd5716db621a352e314e9d80199ccad980b86e54397c6

if SERVER then return end

zmlab = zmlab or {}
zmlab.f = zmlab.f or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 29c271aa37a7dfd495e2f7c89dbdc8333cc6eacca473f2f481f8435cf971b839

function zmlab.f.Player_Initialize()
	zmlab.f.Debug("zmlab.f.Player_Initialize")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

	net.Start("zmlab_Player_Initialize")
	net.SendToServer()
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199210590857

// Sends a net msg to the server that the player has fully initialized and removes itself
hook.Add("HUDPaint", "a_zmlab_PlayerInit_HUDPaint", function()
	zmlab.f.Debug("zmlab_PlayerInit_HUDPaint")

	zmlab.f.Player_Initialize()

	hook.Remove("HUDPaint", "a_zmlab_PlayerInit_HUDPaint")
end)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 1bbec087da02709c8c9af9e10051a2d4e355eb3eb70aad1a918c94ae3e872bc0

