-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/weapon_radio/shared.lua
SWEP.PrintName = "Рация"
    
SWEP.Author = ""
SWEP.Purpose = "При использование на человеке объявляет его в розыск.\nПри использовании на пропе/двери выдает ордер на обыск его владельца."


SWEP.Category = "RP" 

SWEP.Spawnable= true
SWEP.AdminSpawnable= true
SWEP.AdminOnly = true

SWEP.ViewModelFOV = 54
SWEP.ViewModel = "models/weapons/custom/rad15.mdl" 
SWEP.WorldModel = "models/weapons/custom/w_rad15.mdl"	

SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true

SWEP.ViewModelFlip = false
SWEP.AutoSwitchTo = true
SWEP.AutoSwitchFrom = true
SWEP.Slot = 3
SWEP.SlotPos = 1

SWEP.Primary.ClipSize 			= -1
SWEP.Primary.DefaultClip 		= 0
SWEP.Primary.Automatic 			= false
SWEP.Primary.Ammo 				= ''

SWEP.Secondary.ClipSize 		= -1
SWEP.Secondary.DefaultClip 		= 0
SWEP.Secondary.Automatic 		= false
SWEP.Secondary.Ammo 			= ''
 
SWEP.UseHands = true
SWEP.HoldType = 'Pistol'
SWEP.Base = 'weapon_base'

function SWEP:Initialize()
	self:SetWeaponHoldType( self.HoldType )
end 
		
local function cmdrun(ent, reason)
	if ent:IsPlayer() then
		cmd.Run('want', ent:SteamID(), reason)
	elseif ent:IsVehicle() and ent:DoorGetOwner() then
		cmd.Run('want', ent:DoorGetOwner():SteamID(), reason)
	elseif IsValid(ent:GetNWString('PropOwnedd')) then
		cmd.Run('warrant', ent:GetNWString('PropOwnedd'):SteamID(), reason)
	elseif ent:IsDoor() and ent:DoorGetOwner() then
		cmd.Run('warrant', ent:DoorGetOwner():SteamID(), reason)
	end
end	

local savedreasons = {}
local function loadreason()
	if CLIENT then
		local dir = 'badmin/warr'
		local data
		local find = file.Read(dir .. '/warrreasons.dat', 'DATA')
		if find then
			data = util.JSONToTable(find)
			for k, v in pairs(data) do
				if string.utf8len(v) <= 4 then data[k] = nil end
			end

			savedreasons = data
		end
	end
end

local function exreason(reason)
	if CLIENT then
		for _, v in pairs(savedreasons) do
			if reason == v then return true end
		end
	end
end

local function savereason(reason)
	if CLIENT then
		local dir = 'badmin/warr'
		if (not file.IsDir(dir, 'DATA')) then
			file.CreateDir(dir)
		end


		if not reason then file.Write(dir .. '/warrreasons.dat', util.TableToJSON(savedreasons, true)) loadreason() end
		if reason and string.utf8len(reason) < 3 then LocalPlayer():ChatPrint('Минимальное количество символов: 3. Исходное: ' .. string.utf8len(reason)) return end
		if reason and string.utf8len(reason) >= 55 then LocalPlayer():ChatPrint('Превышен лимит символов в причине!\nМаксимально допустимый: 35. Исходный: ' .. string.utf8len(reason)) return end
		if reason and exreason(reason) then return end
		if table.Count(savedreasons) >= 5 then LocalPlayer():ChatPrint('Максимальное количество сохраненных причин: 5.') return end

		if reason then
			savedreasons[#savedreasons + 1] = util.Base64Encode(reason)
			file.Write(dir .. '/warrreasons.dat', util.TableToJSON(savedreasons, true))
			loadreason()
		end
	end
end

local warr_reasons = {'Нелегальные предметы', 'Похищение', 'Стрельба из помещения', 'Укрывается розыскиваемый', 'Своя причина', 'Сохранить свою причину'}
local want_reasons = {'Убийство', 'Нанесение увечий', 'Нелегал', 'Оскорбление госслужащего', 'Похищение', 'Своя причина'}
function SWEP:PrimaryAttack()
	if SERVER then return end
	if self:GetNextFire() > CurTime() then return end
	local w = self
	self:SetNextFire(CurTime() + 1)
	local ent = self.Owner:GetEyeTrace().Entity
    if (!IsValid(ent)) then return end

	if not ent:IsPlayer() and ent:GetClass() == 'prop_physics' or (ent:IsDoor() and ent:DoorGetOwner()) then
		local m = ui.Create('ui_frame', function(self)
			self:SetTitle((ent:IsPlayer() and ent:Nick()) or (ent:IsDoor() and ent:DoorGetOwner():Nick()) or 'Выберите причину')
			self:SetSize(.2, .208)
			self:Center()
			self:MakePopup()
			
			function self:OnClose()
				w:SetNextFire(CurTime() + 1)
			end
		end)

		loadreason()
		local x, y = m:GetDockPos()
		local scr = ui.Create('ui_scrollpanel', function(self, p)
			self:SetPos(x, y)
			self:SetSize(p:GetWide() - 10, p:GetTall() - y - 5)
			function self:FullList()
				for k, v in pairs(warr_reasons) do
					local p = ui.Create('DButton', function(self, p)
						self:SetTall(30)
						self:SetText(v)
						function self:DoClick()
							if v ~= 'Своя причина' and v ~= 'Сохранить свою причину' then
								cmdrun(ent, v)
								m:Close()
								w:SetNextFire(CurTime() + 2)
							elseif v == 'Сохранить свою причину' then
								ui.StringRequest('Сохранить свою причину', 'Введите причину?', '', function(s)
									if not exreason(s) then
										savereason(s)
										m.ConstructButtons()
									else
										LocalPlayer():ChatPrint('Причина (' .. s .. ') уже существует!')
										return
									end
								end)
							else
								ui.StringRequest('Своя причина', 'Введите причину?', '', function(s)
									cmdrun(ent, s)
									m:Close()
									w:SetNextFire(CurTime() + 2)
								end)
							end
						end
					end)
					self:AddItem(p)
				end
			end
		end, m)
		scr:FullList()

		m.ConstructButtons = function()
			scr:Reset()
			scr:FullList()
			for k, v in pairs(savedreasons) do
				local txt = util.Base64Decode(v)
				m.newbutton = ui.Create('DButton', function(self, p)
					self:SetTall(30)
					self:SetText(txt)

					function self:DoRightClick()
						local menu = ba.ui.DermaMenu()

						menu:AddOption('Удалить причину (' .. txt .. ')?', function() 
							savedreasons[k] = nil
							savereason(nil)

							LocalPlayer():ChatPrint('Причина (' .. txt .. ') была удалена!')
							scr:Reset()
							scr:FullList()
							m.ConstructButtons()
						end)
						menu:Open()
					end

					function self:DoClick()
						cmdrun(ent, txt)
						m:Close()
						w:SetNextFire(CurTime() + 2)
					end
				end)
				scr:AddItem(m.newbutton)
			end
		end
		m.ConstructButtons()
		m:Focus()
	elseif ent:IsPlayer() and (!ent:IsSOD()) and (!ent:IsRoot()) then
		local m = ui.Create('ui_frame', function(self)
			self:SetTitle((ent:IsPlayer() and ent:Nick()) or 'Выберите причину')
			self:SetSize(.2, .208)
			self:Center()
			self:MakePopup()
			
			function self:OnClose()
				w:SetNextFire(CurTime() + 1)
			end
		end)

		local x, y = m:GetDockPos()
		local scr = ui.Create('ui_scrollpanel', function(self, p)
			self:SetPos(x, y)
			self:SetSize(p:GetWide() - 10, p:GetTall() - y - 5)
			function self:FullList()
				for k, v in pairs(want_reasons) do
					local p = ui.Create('DButton', function(self, p)
						self:SetTall(30)
						self:SetText(v)
						function self:DoClick()
							if v ~= 'Своя причина' then
								cmdrun(ent, v)
								m:Close()
								w:SetNextFire(CurTime() + 2)
							else
	
								ui.StringRequest('Своя причина', 'Введите причину?', '', function(s)
									cmdrun(ent, s)
									m:Close()
									w:SetNextFire(CurTime() + 2)
								end)
							end
						end
					end)
					self:AddItem(p)
				end
			end
		end, m)
		scr:FullList()
		m:Focus()
	end
end 

function SWEP:SecondaryAttack()
	self:PrimaryAttack()
end

SWEP.nextFire = 0

function SWEP:GetNextFire()
	return self.nextFire
end

function SWEP:SetNextFire(t)
	self.nextFire = t
end

function SWEP:ViewModelDrawn()
	local vm = self.Owner:GetViewModel()
	if (!IsValid(vm)) then return end
		local bone = vm:LookupBone('radio')

	if (!bone) then return end
	
	pos, ang = Vector(0, 0, 0), Angle(0, 0, 0)

	local m = vm:GetBoneMatrix(bone)
	if (m) then
		pos, ang = m:GetTranslation(), m:GetAngles()
	else
		return 
	end

	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), 180)
	ang:RotateAroundAxis(ang:Up(), -270)
	
	cam.Start3D2D(pos + ang:Right() * 3.85 + ang:Forward() * -7.90 + ang:Up() * -0.28, ang, 0.03)
		self:DrawScreen(50,50,65,123)
	cam.End3D2D() 
end

local dots = 1
function SWEP:DrawScreen(x, y, w, h)
	local text
	local tr = LocalPlayer():GetEyeTrace().Entity
	if (!IsValid(tr)) then return end

	if self:GetNextFire() > CurTime() then
		text = '....'
	elseif tr:IsPlayer() or tr:IsVehicle() then
		text = 'РОЗЫСК'
	elseif tr:GetClass() == 'prop_physics' or tr:IsDoor() then
		text = 'ОРДЕР'
	else
		local str = "..."
		if dots <= 100 then
			str = '.'
		elseif dots <= 200 then
			str = '..'
		elseif dots >= 300 then
			dots = 1
		end

		dots = dots + 1
		text = 'Поиск' .. str
	end

	draw.SimpleText(text, 'Default' , 240, -260, Color(5, 5, 5, 200))
end
