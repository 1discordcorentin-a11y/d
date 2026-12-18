-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/keypad.lua
TOOL.Category = "Roleplay"
TOOL.Name = "Кейпад"
TOOL.Command = nil


TOOL.ClientConVar['password'] = ''
TOOL.ClientConVar['secure'] = '0'

TOOL.ClientConVar['key_granted'] = '0'
TOOL.Information = {
	{ name = 'left'},
	{ name = 'right'},
}
cleanup.Register("keypads")

if(CLIENT) then
	language.Add("tool.keypad.name", "Кейпад")
	language.Add("tool.keypad.left", "Для создания")
	language.Add("Tool.keypad.right", "По кейпаду для обновления")
	language.Add("tool.keypad.desc", "Создавайте кейпады для получения доступа")

	language.Add("Undone_Keypad", "Отмена кейпада")
	language.Add("Cleanup_keypads", "Кейпады")
	language.Add("Cleaned_keypads", "Удалены все кейпады")

	language.Add("SBoxLimit_keypads", "Вы достигли лимита кейпадов!")
end

function TOOL:SetupKeypad(ent, pass)
	local data = {
		Password = pass,

		KeyGranted = self:GetClientNumber("key_granted"),

		Secure = util.tobool(self:GetClientNumber("secure")),

		Owner = self:GetOwner()
	}

	ent:SetData(data)
end

function TOOL:RightClick(tr)
	if(IsValid(tr.Entity) and tr.Entity:GetClass() ~= "keypad") then return false end

	if(CLIENT) then return true end

	local ply = self:GetOwner()
	local password = tonumber(ply:GetInfo("keypad_password"))

	local spawn_pos = tr.HitPos
	local trace_ent = tr.Entity

	if(password == nil or (string.len(tostring(password)) > 4) or (string.find(tostring(password), "0"))) then
		ply:ChatPrint("Некорректный пароль!")
		return false
	end

	if(trace_ent:GetClass() == "keypad" and trace_ent.KeypadData.Owner == ply) then
		self:SetupKeypad(trace_ent, password) -- validated password

		return true
	end
end

function TOOL:LeftClick(tr)
	if(IsValid(tr.Entity) and tr.Entity:GetClass() == "player") then return false end

	if(CLIENT) then return true end

	local ply = self:GetOwner()
	local password = self:GetClientNumber("password")

	local spawn_pos = tr.HitPos
	local trace_ent = tr.Entity

	if(password == nil or (string.len(tostring(password)) > 4) or (string.find(tostring(password), "0"))) then
		ply:ChatPrint("Некорректный пароль!")
		return false
	end

	if(not self:GetWeapon():CheckLimit("keypads")) then return false end
	if (tr.HitNormal:Angle().p > 10 and tr.HitNormal:Angle().p < 280  ) then return false end
	local ent = ents.Create("keypad")
	ent:SetPos(spawn_pos)
	ent:SetAngles(tr.HitNormal:Angle())
	ent:Spawn()
	ent:SetPlayer(ply)
	ent:Activate()
	local phys = ent:GetPhysicsObject() -- rely on this being valid
	self:SetupKeypad(ent, password)

	undo.Create("Keypad")
	phys:Sleep()
	phys:EnableMotion(false) -- The timer allows the keypad to fall slightly, no thanks
	undo.AddEntity(ent)
	undo.SetPlayer(ply)
	undo.Finish()

	ply:AddCount("keypads", ent)
	ply:AddCleanup("keypads", ent)

	return true
end

if(CLIENT) then


	function TOOL.BuildCPanel(CPanel)
		CPanel:Help('Используйте кейпады для исчезающей двери')
		CPanel:Help('Примечание: кейпады не крепятся на пол/потолок')
		CPanel:CheckBox("Защищенный режим", "keypad_secure")



		local ctrl = vgui.Create("CtrlNumPad", CPanel)
			ctrl:SetConVar1("keypad_key_granted")
			ctrl:SetLabel1("Привязанная кнопка")
		CPanel:AddPanel(ctrl)

		local rentry = vgui.Create("DTextEntry", CPanel)
			local lentry = vgui.Create("DLabel", CPanel )
			lentry:SetText("Пароль (длина 4)")
			lentry:SetDark( true )
			rentry:SetConVar("keypad_password")
			rentry:Dock( TOP )
			rentry:SetUpdateOnType(true)
			CPanel:AddItem(lentry, rentry )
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

		CPanel:ControlHelp("Разрешенные символы: 1-9")
	end
end

