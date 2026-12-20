-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/coin-flips/cl_flips.lua
local cvar = CreateClientConVar("cg_chat_flips", 1)

local function Notify(msg)
	if cvar:GetBool() then
		chat.AddText(Color(50, 80, 200), "Flips | ", Color(240, 240, 240), msg)
	end
end

local T = 0
local CT = 1
local inFlip = false
local flips = {}
local flipPanels = {}

local function FlipCoin(opponent, winningTeam, yourTeam)
	local size = 256
	local num = size
	local currentTeam = CT
	local decreasing = true
	local finished = false
	local host = yourTeam == CT and LocalPlayer() or opponent
	if not IsValid(opponent) then
		Notify("Your opponent has left the server, you " .. winningTeam == yourTeam and "won" or "lost" .. " the flip.")
		return
	end
	local total = DarkRP.formatMoney(flips[host] * 2)
	local amount = DarkRP.formatMoney(flips[host])
	inFlip = true

	if IsValid(Cloud.Flips.Frame) then 
		Cloud.Flips.Frame:Close()
	end
	
	hook.Add("Think", "StartFlip", function()
		if num > 0 and decreasing then
			num = num - 10
			if num <= 0 then
				decreasing = false
				if currentTeam == CT then
					currentTeam = T
				else
					currentTeam = CT
				end
			end
		elseif !decreasing then
			num = num + 10
			if num >= size then
				if finished and currentTeam == winningTeam then 
					hook.Remove("Think", "StartFlip")
					return
				end
				decreasing = true
			end
		end
	end)

	local CoinFrame = Cloud.CreateFrame(500, 500, "Flips")
	CoinFrame.OnClose = function()
		hook.Remove("Think", "StartFlip")
	end

	local panel = vgui.Create("DPanel", CoinFrame)
	panel:SetSize(CoinFrame:GetWide(), CoinFrame:GetTall() - 30)
	panel:SetPos(0, 30)
	panel.Paint = function(s, w, h)
		local mat = Material(currentTeam == T and "coins/t.png" or "coins/ct.png")
		surface.SetMaterial(mat)
		surface.SetDrawColor(Color( 255, 255, 255 )) 
		surface.DrawTexturedRect((w - size + 10) - num / 2, h - size - 20, num, size)

		local size2 = 128
		local mat = Material("coins/ct.png")
		surface.SetMaterial(mat)
		surface.SetDrawColor(Color(255, 255, 255)) 
		surface.DrawTexturedRect(30, 60, size2, size2)
		
		local mat = Material("coins/t.png")
		surface.SetMaterial(mat)
		surface.SetDrawColor(Color(255, 255, 255)) 
		surface.DrawTexturedRect(w - size2 - 30, 60, size2, size2)
	end

	local vs = vgui.Create("DLabel", panel)
	vs:SetText(yourTeam == CT and "You vs " .. opponent:Nick() .. " for " .. total or opponent:Nick() .. " vs You for " .. total)
	vs:SetFont("DermaLarge")
	vs:SizeToContents()
	vs:SetPos(panel:GetWide() / 2 - vs:GetWide() / 2, 20)

	timer.Simple(3.5, function()
		finished = true
		inFlip = false
		flips[host] = nil
		timer.Simple(0.5, function()
			local text
			local opponentName = IsValid(opponent) and opponent:IsPlayer() and opponent:Nick() or "Player left"
			if winningTeam == yourTeam then
				text = "You won!"
				Notify("You won " .. total .. " against " .. opponentName .. ".")
			else
				text = "You lost."
				Notify("You lost " .. amount .. " against " .. opponentName .. ".")
			end
			if IsValid(vs) then
				vs:SetText(text)
				vs:SizeToContents()
				vs:SetPos(panel:GetWide() / 2 - vs:GetWide() / 2, 20)	
			end
		end)
	end)
end

net.Receive("Cloud.Flips.Flip", function()
	local opponent = net.ReadPlayer()
	local winningTeam = net.ReadUInt(2)
	local yourTeam = net.ReadUInt(2)
	FlipCoin(opponent, winningTeam, yourTeam)
end)

local function AddFlip(frame, scroll, ply, money)
	if flipPanels[ply] then
		flipPanels[ply]:Remove()
	end
	local flip = vgui.Create("DPanel", scroll)
	flip:SetHeight(60)
	scroll:AddItem(flip)
	flipPanels[ply] = flip

	local name = vgui.Create("DLabel", flip)
	name:SetFont("DermaLarge")
	name:SetText(ply:Nick() .. " | ")
	name:SizeToContents()
	name:SetPos(10, flip:GetTall() / 2 - name:GetTall() / 2)

	local amount = vgui.Create("DLabel", flip)
	amount:SetFont("cg.font.24")
	amount:SetText(DarkRP.formatMoney(money))
	amount:SizeToContents()
	amount:SetPos(name.x + name:GetWide(), name.y + (name:GetTall() / 2 - amount:GetTall() / 2))

	local join = vgui.Create("DButton", flip)
	join:SetSize(100, 50)
	join:SetPos(scroll:GetWide() - join:GetWide() - 20, 5)
	if ply == LocalPlayer() then
		join:SetText("Remove")
		join.DoClick = function()
			RunConsoleCommand("_remove_flip")
		end
	else
		join:SetText("Join")
		join.DoClick = function()
			if (LocalPlayer():GetNetVar('money') + money) > 2147483647 then Notify("You cannot join flips that might exceed the money limit.") return end
			if LocalPlayer():canAfford(tonumber(money)) then
				frame:Close()
				RunConsoleCommand("_join_flip", ply:SteamID())
				timer.Simple(1, function()
					if !inFlip then
						Notify("That flip no longer exists.")
					end
				end)
			else
				Notify("You cannot afford this.")
			end
		end
	end
end

net.Receive("Cloud.Flips.New", function()
	local ply = net.ReadPlayer()
	if !IsValid(ply) then return end
	local money = tonumber(net.ReadString())
	local amount = DarkRP.formatMoney(money)
	Notify(ply:Nick() .. " just created a flip for " .. amount .. ".")
	if IsValid(Cloud.Flips.Frame) and IsValid(Cloud.Flips.Scroll) then
		AddFlip(Cloud.Flips.Frame, Cloud.Flips.Scroll, ply, money)
	end
	flips[ply] = money
end)

net.Receive("Cloud.Flips.Menu", function()
	local flipsTable = net.ReadTable()
	Cloud.Flips.Frame = Cloud.CreateFrame(ScrW() * 0.5, ScrH() * 0.7, "Flips")
	Cloud.Flips.Scroll = vgui.Create("dank_ui.scroll", Cloud.Flips.Frame)
	Cloud.Flips.Scroll:SetSize(Cloud.Flips.Frame:GetWide(), Cloud.Flips.Frame:GetTall() - 30)
	Cloud.Flips.Scroll:SetPos(0, 30)
	Cloud.Flips.Scroll:SetPadding(-1)
	local create = vgui.Create("DButton", Cloud.Flips.Scroll)
	create:SetHeight(30)
	create:SetText("Create Flip")
	if flipsTable[LocalPlayer()] then
		create:SetEnabled(false)
	end
	Cloud.Flips.Scroll:AddItem(create)
	local btn
	create.DoClick = function()
		create:SetVisible(false)
		local entry = vgui.Create("DTextEntry", Cloud.Flips.Scroll)
		entry:SetSize(create:GetWide() / 2, create:GetTall())
		entry:SetPos(create:GetPos())
		local btn = vgui.Create("DButton", Cloud.Flips.Scroll)
		btn:SetSize(entry:GetSize())
		btn:SetPos(entry.x + entry:GetWide(), 0)
		btn:SetText("Create " .. DarkRP.formatMoney(tonumber(entry:GetValue()) or 0) .. " flip")
		local pressed = false 
		btn.DoClick = function()
			if pressed then return end
			local value = entry:GetValue()
			if !value then Notify("Please enter a valid number.") return end
			local money = tonumber(value)
			if !money then Notify("Please enter a valid number.") return end
			if !LocalPlayer():canAfford(money) then Notify("You cannot afford this.") return end
			if money < 10000 then Notify("Please enter an amount higher then 10k.") return end
			if (LocalPlayer():GetNetVar('money') + money) > 2147483647 then Notify("You cannot create flips that might exceed the money limit.") return end
			RunConsoleCommand("_create_flip", money)
			pressed = true
		end
		entry.OnChange = function()
			btn:SetText("Create  " .. DarkRP.formatMoney(tonumber(entry:GetValue()) or 0) .. "  flip")
		end
	end
	for ply, money in pairs(flipsTable) do
		AddFlip(Cloud.Flips.Frame, Cloud.Flips.Scroll, ply, money)
		if !flips[ply] then
			flips[ply] = money
		end
	end
end)

net.Receive("Cloud.Flips.RemovedFlip", function()
	Notify("You removed your flip.")
	if IsValid(Cloud.Flips.Frame) then
		Cloud.Flips.Frame:Close()
	end
end)
