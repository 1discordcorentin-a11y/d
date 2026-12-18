-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/core/inventory/init_cl.lua

local PANEL = {}

function PANEL:Init()
  
  self.Title = "ITEM"
  self.SubTitle = ''
  self.CooldownDrop = 0
  self:SetSize(iconWidth, 74)

end 

function PANEL:SetItem(itemData, Key)
  self.ID = Key
  self.Title = itemData.Title
  self.SubTitle = itemData.SubTitle
  self.Model = itemData.Model
  self.Class = itemData.Class
  self.Count = itemData.Count

  if ITEMS[itemData.Class].Stackable then 
    if self.Count and self.Count > 1 then 
    --  self.SubTitle = 'Кол-во: ' .. self.Count
    end 
  end 
  
  self.Icon = vgui.Create('DModelPanel', self)
  self.Icon:SetModel(self.Model)
	
  self.Icon:SetPos(5, 5)
  self.Icon:SetSize(60, 50)
		local PrevMins, PrevMaxs = self.Icon.Entity:GetRenderBounds()
		self.Icon:SetCamPos(PrevMins:Distance(PrevMaxs) * Vector(0.5, 0.5, 0.8))
		self.Icon:SetLookAt((PrevMaxs + PrevMins) / 2)
		
		function self.Icon:LayoutEntity(ent)
			if self:GetParent().Hovered then
				ent:SetAngles(Angle(0, ent:GetAngles().y + 0.3, 0))
			end
			 
		end
		
		function self.Icon:DoClick()
			self:GetParent():DoClick()
		end
		
		function self.Icon:OnCursorEntered()
			self:GetParent():OnCursorEntered()
		end
		
		function self.Icon:OnCursorExited()
			self:GetParent():OnCursorExited()
		end

end


function PANEL:Paint(w, h)
  draw.Blur(self)
	draw.OutlinedBox(0, 0, w, h, self:IsHovered() and ui.col.SUP or ui.col.Background, ui.col.Outline)

	surface.SetFont("ui.20")
	surface.SetTextColor(255, 255, 255)

	local title = self.Title or "ITEM"

	local tw, th = surface.GetTextSize(title)
	if (!self.SubTitle or self.SubTitle == "") then
		surface.SetTextPos(74, (h - th) * 0.5)
    
		surface.DrawText(title)
	else
		local stw, sth = surface.GetTextSize(self.SubTitle)

		surface.SetTextPos(74, (h * 0.25) - (th * 0.5))
		surface.DrawText(title)

		surface.SetTextPos(74, (h * 0.75) - (sth * 0.5))
		surface.DrawText(self.SubTitle)

    
	end
  if self.Count then 
    surface.SetFont("ui.17")
    surface.SetTextPos(1,1)
    surface.DrawText("x"..self.Count)
  end 
end
    
function PANEL:DropItem()
  cmd.Run('invdrop', tostring(self.ID))
  if self.Count and self.Count > 1 and not ITEMS[self.Class].DropStack then
    self.Count = self.Count - 1
  else
    self:Remove()
  end
end

function PANEL:OnMousePressed(mb)
  if self.DisableClick then return end
  if mb == MOUSE_LEFT then
    self:DropItem()
  elseif mb == MOUSE_RIGHT then
    local m = ui.DermaMenu()
    m:AddOption("Выбросить", function()
      if IsValid(self) then self:DropItem() end
    end)
    m:AddOption("Удалить", function()
      local id = tostring(self.ID)
      if self.Count == 1 then 
        ui.BoolRequest("Улаление", 'Вы хотите удалить этот предмет?', function(ans)
          if (ans == true) then
            cmd.Run('invremove', id, 1)
          end
        end)
      else
        ui.StringRequest('Улаление Х', 'Укажите количество (в цифрах)', '', function(h)
          if (!isnumber(tonumber(h))) then ply:ChatPrint('Используйте только числа!') return end
          cmd.Run('invremove', id, tonumber(h))
        end)
      end 
      self:Remove()
    end)
    
    if ITEMS[self.Class].Use then 
      m:AddOption("Использовать", function()
        cmd.Run('invuse', tostring(self.ID))
        self:Remove()
      end)
    end
		m:Open()
	end
end
  
vgui.Register("INV_List", PANEL, "DButton")

local ScrW = ScrW() 
local ScrH = ScrH() 
hook.Add("HUDPaint", "Inventory.Pickup", function()
  local ply = LocalPlayer()
  local tr = util.TraceLine({
    start = ply:EyePos(),
    endpos = ply:EyePos() + ply:EyeAngles():Forward() * 100,
    filter = ply
  }) 
  local ent = tr.Entity
  if IsValid(ent) and ITEMS[ent:GetClass()] then 

    draw.SimpleText("Нажмите Ctrl + E чтобы добавить его в инвентарь." ,"TargetID", ScrW/2,ScrH/1.2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.Box(ScrW/2-165,ScrH/1.178, 330, 3, ui.col.SUP)

  end 


end)


hook.Add("OnContextMenuOpen", "InvOnContextMenuOpen", function()

  if not IsValid(LocalPlayer().MainInventory) then
    LocalPlayer().MainInventory = ui.Create('ui_frame', function(self)
        self:SetTitle('FastRP | Инвентарь')
        self:SetSize(640, 480)
        self:Center()
        self:MakePopup()
    end) 
    LocalPlayer().MainInventory:MakePopup()
    local ItemsList = ui.Create('ui_scrollpanel', function(self, p)
    self:SetPos(5,35)
    self:SetTall( 440 ) 
    self:SetWide( 300 )
    end, LocalPlayer().MainInventory) 
    local function HaveItem(name)
      local ret = false

      for z,x in pairs(ItemsList:GetChildren()[1]:GetChildren() or {}) do
        x.SubTitle = tonumber(x.SubTitle)
        if x.Title == name then 
          x.SubTitle = (x.SubTitle or 0)  + 1
          ret = true 
        end 
      end 
      return ret
    end 
    --[[
    local TestTB = {}
    for k,v in pairs(rp.inv.Data) do
      if ITEMS[v.Class].Stackable then 
        if TestTB[v.Title] then 
          TestTB[v.Title].Count = TestTB[v.Title].Count + 1
          table.insert(TestTB[v.Title].IDS, v.ID)
        else
          TestTB[v.Title] = v
          TestTB[v.Title].Count = 1
          TestTB[v.Title].IDS = {}
          table.insert(TestTB[v.Title].IDS, v.ID)
        end
      else
        v.IDS = {v.ID}
        table.insert(TestTB,v)

      end 
    end ]]
    for k,v in pairs(rp.inv.Data) do
      
      
 
        local Item = ItemsList:AddItem(ui.Create('INV_List', function(self)
            self:SetTall(50)
            self:SetItem(v, k)
            self:SetText('')
        end))	
     
    end    
    local prev = ui.Create('rp_playerpreview', function(self, p)
    self:SetPos(310,25)
    self:SetSize(325, 365)
    self:SetFOV(25)
    end, LocalPlayer().MainInventory) 

    local DCount = ui.Create('DLabel', function(self, p)
    self:SetPos(310,35)
    self:SetText( "" )
    end, LocalPlayer().MainInventory) 
  
 
      DCount:SetText( table.Count(rp.inv.Data) .. ' Предметов' )
      DCount:SizeToContents()
   
    
    local Slot1 = vgui.Create("DPanel", LocalPlayer().MainInventory)
    Slot1:SetSize(72.5, 72.5)
    Slot1:SetPos(310, LocalPlayer().MainInventory:GetTall()-77.5)

    local Slot2 = vgui.Create("DPanel", LocalPlayer().MainInventory)
    Slot2:SetSize(72.5, 72.5)
    Slot2:SetPos(387.5, LocalPlayer().MainInventory:GetTall()-77.5)
    
    local Slot3 = vgui.Create("DPanel", LocalPlayer().MainInventory)
    Slot3:SetSize(72.5, 72.5)
    Slot3:SetPos(465, LocalPlayer().MainInventory:GetTall()-77.5)
    
    local Slot4 = vgui.Create("DPanel", LocalPlayer().MainInventory)
    Slot4:SetSize(72.5, 72.5)
    Slot4:SetPos(542.5, LocalPlayer().MainInventory:GetTall()-77.5)
  end
end)
hook.Add("OnContextMenuClose", "InvOnContextMenuClose", function()
  if IsValid(LocalPlayer().MainInventory) then 
    LocalPlayer().MainInventory:Remove()
  end 
end)
