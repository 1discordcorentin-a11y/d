-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/fading_door.lua
	-- First off, make meta functions for entities fading
	local ent = FindMetaTable("Entity")

	function ent:Fade()
		 
		self.Faded = true
		self.FadedMaterial = self:GetMaterial()
		self.fCollision = self:GetCollisionGroup()
		
		
		self:SetMaterial("sprites/heatwave")
		self:DrawShadow(false)
		self:SetCollisionGroup(10 )
		local obj = self:GetPhysicsObject()
		if (IsValid(obj)) then
			self.FadedMotion = obj:IsMoveable()
			obj:EnableMotion(false)
		end
	end
	
	function ent:UnFade()
		if (!self:IsValid()) then return end
		self.Faded = false
		
		self:SetMaterial(self.FadedMaterial or "")
		self:DrawShadow(false) -- [fastrp] тени выключены
		self:SetCollisionGroup( 4 )
		local obj = self:GetPhysicsObject()
		if (IsValid(obj)) then
			obj:EnableMotion(false)
		end
	end
	
	
	function ent:MakeFadingDoor(pl, key, inversed)
		local makeundo = true
		if (self.FadingDoor) then
			self:UnFade()
			numpad.Remove(self.NumpadFadeUp)
			numpad.Remove(self.NumpadFadeDown)
			makeundo = false
		end
		
		self.FadeKey = key
		self.FadingDoor = true
		self:SetNWBool("FadingDoorBool",true)
		self.FadeInversed = inversed
		
		self:CallOnRemove("Fading Door", self.UndoFadingDoor)
		
		self.NumpadFadeUp = numpad.OnUp(pl, key, "FadeDoor", self, false)
		self.NumpadFadeDown = numpad.OnDown(pl, key, "FadeDoor", self, true)
		
		if (inversed) then self:Fade() end
		return makeundo
	end
	
	-- Utility Functions
	local function ValidTrace(tr)
		return ((tr.Entity) and (tr.Entity:IsValid())) and !((tr.Entity:IsPlayer()) or (tr.Entity:IsNPC()) or (tr.Entity:IsVehicle()) or (tr.HitWorld))
	end
	
	local function ChangeState(pl, ent, state)
		if !(ent:IsValid()) then return end
		
		if (state == false) then return end
		if (ent.Faded) then ent:UnFade() else ent:Fade() end
	end
	if (SERVER) then numpad.Register("FadeDoor", ChangeState) end
	
	TOOL.Category	= "Roleplay"
	TOOL.Name		= "#tool.fading_door.name"
	TOOL.Stage = 1
	
	TOOL.ClientConVar["key"] = "5"
	TOOL.ClientConVar["reversed"] = "0"
	TOOL.ClientConVar["password"] = ""
	TOOL.ClientConVar['secure'] = '0'
	TOOL.Information = {
		{ name = 'left'},
		{ name = 'right'},
	}
	
	if (CLIENT) then
		language.Add("Tool.fading_door.name", "Фэдинг дур")
		language.Add("Tool.fading_door.desc", "Превращает пропы в ФД")
		language.Add("Tool.fading_door.left",    "По объекту для создания ФД")
		language.Add("Tool.fading_door.right",    "По объекту для создания ФД с кейпадами")
		language.Add("Undone_fading_door", "Отмена исчезающей двери")
		
		function TOOL:BuildCPanel()
			self:Help('Превращает пропы в исчезающую дверь')
			self:Help('Примечание: кейпады не крепятся на пол/потолок')
			self:CheckBox('Реверс (сразу активен)', "fading_door_reversed")
			self:CheckBox('Защищенный режим', "fading_door_secure")
	
			local ctrl = vgui.Create("CtrlNumPad", self)
			ctrl:SetConVar1("fading_door_key")
			ctrl:SetLabel1("Привязанная кнопка")
			self:AddPanel(ctrl)

			local rentry = vgui.Create("DTextEntry", self)
			local lentry = vgui.Create("DLabel", self )
			lentry:SetText("Пароль (длина 4)")
			lentry:SetDark( true )
			rentry:SetConVar("fading_door_password")
			rentry:Dock( TOP )
			rentry:SetUpdateOnType(true)
			self:AddItem(lentry, rentry )
			function rentry:OnValueChange()
				evalue = rentry:GetValue() 
				if (#evalue < 4) then
					rentry.AllowInput = function( self, stringValue )
						if string.find('123456789', stringValue, 1, true) then
							return false
						else
							return true
						end
					end
				else
					rentry.AllowInput = function( self, stringValue )
						return true
					end
				end
			end
			self:ControlHelp('Разрешенные символы 1-9')
		end
		
		TOOL.LeftClick = ValidTrace
		return
	end	
	
	function TOOL:LeftClick(tr)
		if (!ValidTrace(tr)) then return false end
		if !IsValid(tr.Entity) then return false end
		if (self:GetOwner().LastfdTime and self:GetOwner().LastfdTime + 1.5 > CurTime() ) then return false end
		local ent = tr.Entity
		local pl = self:GetOwner()
		if (ent:GetClass() == "ent_textscreen") then return false end
		if (ent:MakeFadingDoor(pl, self:GetClientNumber("key"), self:GetClientNumber("reversed") == 1)) then
			self.key = self:GetClientNumber("key")
			self.key2 = -1
			undo.Create("fading_door")
				undo.AddFunction(function()
					ent:UnFade()
					ent.FadingDoor = nil
					numpad.Remove(ent.NumpadFadeUp)
					numpad.Remove(ent.NumpadFadeDown)
				end)
				undo.SetPlayer(pl)
			undo.Finish()
		end
		self:GetOwner().LastfdTime = CurTime()
		rp.Notify(pl, NOTIFY_ERROR, term.Get('FadeDoorCreated'))
		return true
	end
	
	function TOOL:LinkKeypad(Ent, Key, Password, Secure)
		local data = {
			['Owner']            = self:GetOwner(),
			['Secure']           = util.tobool(Secure),
			['Password']         = Password,
			['KeyGranted']       = Key,
		}
	
		Ent:SetData(data)
		Ent:GetPhysicsObject():EnableMotion(false)
		Ent:CPPISetOwner(self:GetOwner())
		self:GetOwner():AddCount("keypads", Ent)
		self:GetOwner():AddCleanup("keypads", Ent)
		
		Ent.keypad_keygroup1 = self:GetClientNumber("key")
		Ent.keypad_keygroup2 = -1
	end
	
	function TOOL:RightClick(tr)
		if not SERVER then return end
		
		local pl = self:GetOwner()
		
		if not self.Stage or self.Stage == 1 then
			if (!ValidTrace(tr)) then return false end
			if (self:GetOwner().LastfdTime1 and self:GetOwner().LastfdTime1 + 1.5 > CurTime() ) then return false end
			local ent = tr.Entity
			if (ent:GetClass() == "ent_textscreen") then return false end
			if (ent:MakeFadingDoor(pl, self:GetClientNumber("key"), self:GetClientNumber("reversed") == 1, self:GetClientNumber("toggle") == 1)) then
				undo.Create("fading_door")
					undo.AddFunction(function()
						ent:UnFade()
						ent:SetNWBool("FadingDoorBool",false)
						ent.FadingDoor = nil
						numpad.Remove(ent.NumpadFadeUp)
						numpad.Remove(ent.NumpadFadeDown)
					end)
					undo.SetPlayer(pl)
				undo.Finish()
			end
			rp.Notify(pl, NOTIFY_ERROR, term.Get('FadeDoorCreatedExtra'))
			self.Stage = 2
		else
			if not (pl:CheckLimit("keypads")) then return false end
			if (tr.HitNormal:Angle().p > 10 and tr.HitNormal:Angle().p < 280  ) then return false end
			local Password = tonumber(self:GetClientNumber("password"))
			
			if (Password == nil) or (string.len(tostring(Password)) > 4) or (string.find(tostring(Password), "0")) or Password < 0 then
				rp.Notify(pl, NOTIFY_ERROR, term.Get('InvalidPassword'))
				return false
			end
			
			
			local SpawnPos = tr.HitPos
			
			local Keypad = ents.Create("keypad")
			Keypad:SetPos(SpawnPos)
			Keypad:SetAngles(tr.HitNormal:Angle())
			Keypad:Spawn()
			Keypad:Activate()
	
			self:LinkKeypad(Keypad, self:GetClientNumber("key"), self:GetClientNumber("password"), self:GetClientNumber("secure"))
			
			undo.Create("Keypad")
				undo.AddEntity(Keypad)
				undo.SetPlayer(pl)
			undo.Finish()
	
			rp.Notify(pl, NOTIFY_ERROR, term.Get('KeypadCreated'))
			self.Stage = 1
			self:GetOwner().LastfdTime1 = CurTime()
		end
		
		return true
	end
	
