-- oink.industries
-- lua source: gamemodes/darkrp/entities/entities/letter/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "letter"
ENT.CanPocket = true
ENT.PhysgunDisabled = true

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "owning_ent")
	self:NetworkVar("String", 0, "Sign")
	self:NetworkVar("Bool", 0, "Proof")
end

DarkRP.declareChatCommand{
	command = "write",
	description = "Write a letter.",
	delay = 5
}

DarkRP.declareChatCommand{
	command = "type",
	description = "Type a letter.",
	delay = 5
}

DarkRP.declareChatCommand{
	command = "removeletters",
	description = "Remove all of your letters.",
	delay = 5
}

if CLIENT then
	local PANEL = {}

	function PANEL:Init()
		self.maxCharacters = 1000
		self:AddTitle(DarkRP.getPhrase("write_letter"))

		local input = nxui.CreateTextEntry(self)
		self.input = input
		input:SetMultiline(true)
		input:SetEnterAllowed(false)
		input:RequestFocus()
		input:SetDrawLanguageID(false)
		input.OnTextChanged = function()
			self:updateMaxChars()
		end

		local send = vgui.Create("NxButton", self)
		send:SetText(DarkRP.getPhrase("send"))
		send:SizeBig()
		send:DockMargin(LargeMargin*2, LargeMargin, LargeMargin*2, 0)
		send:SetPrimaryMainColors()
		send:Dock(BOTTOM)

		send.DoClick = function()
			local fail, len = string.BadLen(self.input:GetValue(), 1, self.maxCharacters)

			if fail then return end

			net.Start("TypeLetter")
				net.WriteString(input:GetValue())
			net.SendToServer()

			self:Remove()
		end

		send.Think = function(s)
			s:SetDisabled(tobool(LocalPlayer():IsDisabled(2)))
		end

		self.maxchars = self:Add("DLabel")
		self.maxchars:Dock(BOTTOM)
		self.maxchars:SetFont("DermaNotDefault")
		self.maxchars:SetText("0 / 1000")
		self.maxchars:SetContentAlignment(6)
		self.maxchars:SizeToContents()
	end

	function PANEL:updateMaxChars()
		local fail, len = string.BadLen(self.input:GetValue(), 1, self.maxCharacters)

		if fail or not len then
			self.maxchars:SetText(fail or "???")
			self.maxchars:SetTextColor(Color(0xD3, 0x2F, 0x2F))
		else
			self.maxchars:SetText(("%d / %d"):format(len, self.maxCharacters))
			self.maxchars:SetTextColor(Color(180, 180, 180))
		end
	end

	derma.DefineControl("WriteLetter", "", PANEL, "NxGenericFrame")

	local letterFrame
	concommand.Add("_StartLetter", function()
		if IsValid(letterFrame) and not letterFrame:IsMarkedForDeletion() then return end

		letterFrame = vgui.Create("WriteLetter")
	end)
end

