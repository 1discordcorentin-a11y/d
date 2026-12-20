-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/core/vgui/item_panel.lua
local PANEL = {}

function PANEL:Init()
	self:SetSkin("dank_ui")
	self.panel = vgui.Create("DPanel", self)
	self.mdl = vgui.Create("DModelPanel", self)
	self.mdl:SetFOV(35)
	self.mdl.OnMousePressed = function(s, btn)
		if IsValid(self.Tip) then self.Tip:SetVisible(false) end

		if btn == MOUSE_FIRST then
			if self.OnMousePressed then self:OnMousePressed() end
			self.mdl:DoClick()
		end
		
		if self.item.IsWeaponSkin || self.item.Rated then
			if btn == MOUSE_RIGHT && self.ShouldShowOptions then
				local menu = DermaMenu()
				menu:AddOption("Marketplace", function() 
					-- local rarity = DynaWep.GetCaseRarityFromRating(self.item.Rating)
					Marketplace.SellItemMenu(Marketplace.TOKEN_ITEM, self.item:GetID(), self.item:GetModel(), self.item:GetName(), Inventory.TokenRarityToID[rarity] || 0)
				end):SetIcon( "icon16/money_add.png" )
				menu:AddSpacer()
				menu:AddOption("Destroy", function()
					local confirm = vgui.Create("dank_ui.confirm")
					if LocalPlayer():GetItemAmount(self.item:GetID()) > 1 then
						confirm:SetQuestion("Are you sure you want to destroy one of this item?")
					else
						confirm:SetQuestion("Are you sure you want to destroy this item?")
					end
					confirm.OnYes = function()
						net.Start("Tokens.RemoveItem")
							net.WriteString(self.item:GetID())
						net.SendToServer()
						LocalPlayer():RemoveItem(self.item:GetID())
						self:DecreaseAmount()
						confirm:Remove()
					end
				end):SetIcon("icon16/delete.png")
				
				menu:Open()
			end
		end
	end
	self.drawPrice = true
	self.nameColour = Color(240, 240, 240, 245)
	self.BackgroundColor = Color(35, 35, 35, 255)
end

function PANEL:ShowOptions()
	self.ShouldShowOptions = true
end

local white = Color(240, 240, 240)
local orange = Color(235, 140, 0)
local black = Color(45,45,45,255)
local green = Color(0, 100, 0)
function PANEL:DrawPrettyPrice(parent, x, y)
	local price
	if !self.item:OnlyRPCash() then
		price = vgui.Create("DLabel", parent)
		price:SetFont("dank_ui.small")
		price:SetText(self.item:GetPrice() .. " TKN")
		price:SetColor(white)
		price:SetColor(orange)
		price:SizeToContents()
		price:SetPos(x - price:GetWide() - 5, y)
	end

	if !self.item:OnlyTokens() then
		local cashPrice = vgui.Create("DLabel", parent)
		cashPrice:SetFont("dank_ui.small")
		local explode = string.Explode(",", DarkRP.formatMoney(self.item:GetRPCashPrice()))
		cashPrice:SetText(explode[1]..(#explode > 2 and "M" or "K"))
		cashPrice:SetColor(green)
		cashPrice:SizeToContents()
		cashPrice:SetPos(x - cashPrice:GetWide() - 5, y - (price && price:GetTall() || 0))
	end
	return tkn, price
end

function PANEL:SetDrawPrice(bool)
	self.drawPrice = bool
end

function PANEL:ShowOwnedBadge()
	self.showOwnedBadge = true
end

function PANEL:DecreaseAmount()
	if self.amount then
		self.amount = self.amount - 1
		if self.amount <= 0 then
			self:Remove()
		end

		if self.amountLabel then
			self.amountLabel:SetText("x" .. self.amount)
			self.amountLabel:SizeToContents()
			self.amountLabel:SetPos(self:GetWide() - self.amountLabel:GetWide() - 5, 5)
		end
	end
end

function PANEL:IncreaseAmount()
	if self.amount then
		self.amount = self.amount + 1
		if self.amount <= 0 then
			self:Remove()
		end

		if self.amountLabel then
			self.amountLabel:SetText("x" .. self.amount)
			self.amountLabel:SizeToContents()
			self.amountLabel:SetPos(self:GetWide() - self.amountLabel:GetWide() - 5, 5)
		end
	end
end

function PANEL:DrawItemInfo()
	self.name = vgui.Create("DLabel", self.mdl)
	self.name:SetFont("dank_ui.small")
	self.name:SetText((self.item.OnSale and "(" .. self.item.SalePercent .. "%) " or "") .. self.item:GetName())
	self.name:SetColor(self.nameColour)
	self.name:SizeToContents()
	self.name:SetPos(self:GetWide() - self.name:GetWide() - 5, self:GetTall() - self.name:GetTall())

	if self.amount then
		self.amountLabel = vgui.Create("DLabel", self.mdl)
		self.amountLabel:SetFont("dank_ui.small")
		self.amountLabel:SetText("x" .. self.amount)
		self.amountLabel:SetColor(self.nameColour)
		self.amountLabel:SizeToContents()
		self.amountLabel:SetPos(self:GetWide() - self.amountLabel:GetWide() - 5, 5)
	end

	if self.drawPrice && !self.item.IsWeaponSkin && !self.item.Rated then 
		self:DrawPrettyPrice(self.mdl, self.mdl:GetWide(), self.name.y - self.name:GetTall())
	end
end

function PANEL:SetBackgroundColor(color)
	if !color then return end
	self.BackgroundColor = color
end

function PANEL:Paint(w, h)
	draw.RoundedBox(0, 0, h - self.name:GetTall(), w, self.name:GetTall(), self.BackgroundColor)
	if self.item.URL then
		draw.WebImage(self.item.URL, 0, 0, 256, 64, Color(255, 255, 255, 200))
	end
end

-- PaintOver draws above the model panel, so the badge isn't hidden behind the model.
function PANEL:PaintOver(w, h)
	if !self.drawPrice && !self.showOwnedBadge || self.amount then return end -- store pages and case contents, not inventory or pickers
	if !self.item || !LocalPlayer():OwnsItem(self.item:GetID()) then return end

	surface.SetFont("dank_ui.small")
	local tw, th = surface.GetTextSize("OWNED")
	local bw, bh = tw + 10, th + 4
	draw.RoundedBox(3, 5, 5, bw, bh, orange)
	draw.SimpleText("OWNED", "dank_ui.small", 5 + bw / 2, 5 + bh / 2, black, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:SetTip(tip)
	self.Tip = tip
end

function PANEL:SetItem(item, amount)
	self.item = item

	if amount then
		self.amount = amount
	end

	if item.URL then
	else
		if item:GetID() == "nothing" then
			self.mdl:SetVisible(true)
			return
		end
		self.mdl:SetModel(item:GetModel())
		if item.Bodygroups then
			for k, v in pairs(item.Bodygroups) do
				self.mdl.Entity:SetBodygroup(k, v)
			end
		end

		local shouldRoate = false
		local function newLayoutFunc(ent)
			local count = ent:GetBoneCount()
			local defaultBoneNumber = count == 1 and 0 or count / 2
			local index = item:GetBoneNumber() and item:GetBoneNumber() or defaultBoneNumber
			local bonePos = ent:GetBonePosition(index)

			if item.IsSkinCase then
				local skin_id = table.Random(Tokens.Cases.Contents[item:GetID()]['yellow'])
				local class, data = Tokens.Skins.GetData(skin_id)
				SH_EASYSKINS.ApplySkinToModel(ent, data.material, ent, false, class, data.whitelist)
			end

			if !bonePos then 
				local min, max = ent:GetRenderBounds()
				self.mdl:SetCamPos( Vector( 0.55, 0.55, 0.55 ) * min:Distance( max ) )
				self.mdl:SetLookAt( ( min + max ) / 2 )
				return 
			end
			local pos = bonePos
			
			if item.Model == 'models/mannco/manncrate.mdl' then
				pos = Vector(125, -130, 100)
			elseif string.StartWith(item:GetID(), "halloween") then
				self.mdl:SetFOV(60)
			elseif string.StartWith(item:GetID(), "csgo_karambit") then
				pos = Vector(-12, 20, -18)
			elseif string.StartWith(item:GetID(), "css") then
				pos = bonePos + Vector(7.5, 5, -2.5)
			elseif string.StartWith(item:GetID(), "csgo_") then
				pos = Vector(-15, 20, -10)
			elseif item:GetID() == "mac_bo2_kard" then
				pos = Vector(15, 5, -5)
			elseif item.IsPlayerModel then
				pos = Vector(0, 0, 55)
			end
			self.mdl:SetLookAt(pos)
			self.mdl:SetCamPos(pos-Vector(-40, 40, -25))

			ent:SetModelScale(item.Scale)

			if item:GetSkin() then
				ent:SetSkin(item:GetSkin())
			end

			if item.IsWeaponSkin then
				local class, data = Tokens.Skins.GetData(item:GetID())
				SH_EASYSKINS.ApplySkinToModel(ent, data.material, ent, false, class, data.whitelist)
			end

			if item.material then
				ent:SetMaterial(item.material)
			end

			if item.color then
				ent:SetColor(item.color)
			end

			if shouldRoate then
				local y = ent:GetAngles().y + 0.35
				ent:SetAngles(Angle( 0, y, 0 ))
			end
		end

		function self.mdl:LayoutEntity(ent)
			newLayoutFunc(ent)
		end

		self.mdl.OnCursorEntered = function() 
			shouldRoate = true 

			if item.Description && IsValid(self.Tip) then
				self.Tip:SetVisible(true)

				if IsValid(self.Tip.title) then self.Tip.title:Remove() end
				self.Tip.title = DankUI.CreateLabel(self.Tip, "Description", "dank_ui.medium")
				self.Tip.title:SetPos(self.Tip:GetWide() / 2 - self.Tip.title:GetWide() / 2, 5)

				if IsValid(self.Tip.bait) then self.Tip.bait:Remove() end

				self.Tip.bait = DankUI.CreateLabel(self.Tip, item:GetDescription(self.Tip:GetWide(), 'dank_ui.small'), "dank_ui.small")
				self.Tip.bait:SetPos(7.5, self.Tip.title.y + self.Tip.title:GetTall() + 5)

				local x, y = gui.MousePos()
				self.Tip:SetPos(x, y - self.Tip:GetTall())
				self.Tip:SetHeight(self.Tip.bait.y + self.Tip.bait:GetTall() - 10)
			-- elseif item.Rated && IsValid(self.Tip) then
			-- 	self.Tip:SetVisible(true)

			-- 	for k, v in pairs(self.Tip:GetChildren()) do
			-- 		if IsValid(v) then v:Remove() end
			-- 	end

			-- 	local end_y = DynaWep.DrawStats(self.Tip, weapons.GetStored(item.Swep))
			-- 	self.Tip:SetHeight(end_y)
			end
		end
		self.mdl.OnCursorExited = function() 
			shouldRoate = false 

			if IsValid(self.Tip) then
				self.Tip:SetVisible(false)
			end
		end

		self.mdl.OnCursorMoved = function()
			if IsValid(self.Tip) then
				local x, y = gui.MousePos()
				self.Tip:SetPos( x, y - self.Tip:GetTall() )
			end
		end
	end
end

function PANEL:PerformLayout()
	self.mdl:SetSize(self:GetWide(), self:GetTall())
	self.panel:SetSize(self.mdl:GetWide(), self.mdl:GetTall())
	if !self.DrawnItemInfo then
		if IsValid(self.name) then self.name:Remove() end
		self:DrawItemInfo()
		self.DrawnItemInfo = true
	end
end
vgui.Register("tokens_itempanel", PANEL, "Panel")
