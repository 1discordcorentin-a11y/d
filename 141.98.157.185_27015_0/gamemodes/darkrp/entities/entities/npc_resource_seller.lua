-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/npc_resource_seller.lua
AddCSLuaFile()
ENT.PrintName = "NPC Resources"
ENT.Author = "roast"
ENT.Base = "npc_base"
ENT.Spawnable = true
ENT.Category = "Roast"
ENT.Freeze = true

ENT.Name = "Resources"
ENT.Model = "models/Humans/Group03m/male_09.mdl"

local sold_items = {
	["microchip"] = {name="Micro Chip", price=15000},
	["carbon"] = {name="Carbon", price=50000},
	["nitric_acid"] = {name="Nitric Acid", price=9000}
}

if SERVER then
	util.AddNetworkString("NPC.Seller")
	function ENT:AcceptInput(name, activator, caller, data)
		if caller.NPCNextUse and caller.NPCNextUse > CurTime() then
			return
		end
		caller.NPCNextUse = CurTime() + 3
		if name == "Use" and IsValid(caller) and caller:IsPlayer() && !caller:isCP() then
			net.Start("NPC.Seller")
			net.Send(caller)
		end
	end

	net.Receive("NPC.Seller", function(l, ply)
		local item = net.ReadString()
		if sold_items[item] && ply:canAfford(sold_items[item].price) then
			if Inventory.Count(ply) + 1 > Inventory.GetLimit(ply) then return DarkRP.NotifyWithID(ply, "Inventory is full!") end
			ply:addMoney(-sold_items[item].price)
			Inventory.AddItem(ply, item, 1)
		end
	end)

	Cloud.NPC.Register("resource_seller", Vector(-5533.375000, 3369.656250, -203.968750), Angle(0, 0, 0), "Industrial")
	Cloud.NPC.Register("resource_seller", Vector(2879.531250, 926.656250, -195.968750), Angle(0, 180, 0), "Courtyard")
	Cloud.NPC.Register("resource_seller", Vector(2845.031250, 8351.531250, -169.812500), Angle(0, -128.936, 0), "Extended")
	Cloud.NPC.Register("resource_seller", Vector(-1549, -8050.937500, -195.968750), Angle(0, 88.193, 0), "Residential")
	Cloud.NPC.Register("resource_seller", Vector(607.625000, -9914.718750, -195.968750), Angle(0, 89.264, 0), "Suburban")
	Cloud.NPC.Alternate("resource_seller", function() 
		if Cloud.DevMode then return 2 end
		return 2 
	end, Cloud.TestMode && 300 || 3600, Cloud.TestMode && 65 || 7200)
else
	net.Receive("NPC.Seller", function()
		local fr = vgui.Create("dank_ui.frame")
		fr:SetSize(500, 400)
		fr:Center()
		fr:SetTitle("What do you need?")
		local scroll = vgui.Create("dank_ui.scroll", fr)
		scroll:SetPos(0, 30)
		scroll:SetSize(fr:GetWide(), fr:GetTall() - 30)
		for class, v in pairs(sold_items) do
			local btn = vgui.Create("DButton", scroll)
			btn:SetText(v.name .." | ".. DarkRP.formatMoney(v.price))
			btn:SetHeight(60)
			btn.DoClick = function()
				net.Start("NPC.Seller")
					net.WriteString(class)
				net.SendToServer()
			end
			scroll:AddItem(btn)
		end
	end)
end
