-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/gmod_tool/stools/turf.lua
TOOL.Category = "Construction"
TOOL.Name = "Turf Tool"

if CLIENT then
    language.Add("tool.turf.name", "Turf Tool")
    language.Add("tool.turf.0", "Left click to select area, reload to reset, right click to process area")
    language.Add("tool.turf.desc", "Run random turf or save new location")

    function TOOL:Holster()
        hook.Remove("Think", "Turf.Tool")
		if IsValid(self.Circle) then
			self.Circle:Remove()
			self.Circle = nil
		end
    end

    function TOOL:Save(position, name)
        local json = util.TableToJSON({position = position, name = name})
        if !file.Exists("cloud_turfs", "DATA") then
            file.CreateDir("cloud_turfs")
        end
        file.Write("cloud_turfs/" .. name .. ".dat", json)
        LocalPlayer():ChatPrint("Saved " .. name)
    end

    function TOOL:Deploy()
        self:AddHook()
		self.StopMovingCircle = false
    end

    function TOOL:AddHook()
		if !LocalPlayer():IsAdminPlus() then return end
        hook.Remove("Think", "Turf.Tool")
        hook.Add("Think", "Turf.Tool", function()
			if !self.Circle then
				self.Circle = ClientsideModel("models/hunter/tubes/circle2x2.mdl")
				self.Circle:SetModelScale(7.5)
				self.Circle:SetMaterial("models/shiny")
				self.Circle:SetRenderMode(RENDERGROUP_TRANSLUCENT)
				self.Circle:SetColor(Color(255, 0, 0, 100))
			end
			if !self.StopMovingCircle then
				self.Circle:SetPos(self:GetOwner():GetEyeTrace().HitPos)
			end
        end)
    end

    function TOOL:DrawToolScreen( width, height )
        -- Draw black background
        surface.SetDrawColor( Color( 20, 20, 20 ) )
        surface.DrawRect( 0, 0, width, height )
        
        -- Draw white text in middle
        draw.SimpleText('Turf 2025', "DermaLarge", width / 2, height / 2, Color( 200, 200, 200 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    function TOOL:LeftClick(tr)
		if !LocalPlayer():IsAdminPlus() then return end
        if self.NextTool and self.NextTool > CurTime() then return false end

		self.StopMovingCircle = true

        self.NextTool = CurTime() + 0.2
        return true
    end

    function TOOL:RightClick()
		if !LocalPlayer():IsAdminPlus() then return end
        if self.NextTool and self.NextTool > CurTime() then return false end
        self.NextTool = CurTime() + 0.2

		if IsValid(self.Circle) && self.StopMovingCircle then
			local fr = vgui.Create('dank_ui.frame')
			fr:SetSize(400, 600)
			fr:SetTitle("Turf Tool")
			fr:Center()
			fr:MakePopup()
		
			local name = vgui.Create("DTextEntry", fr)
			name:SetPos(10, 50)
			name:SetSize(380, 40)
			name:SetPlaceholderText("Area name for turf notification")
			
			local reward_num = 1
			local reward = vgui.Create("DComboBox", fr)
			reward:SetPos(10, 100)
			reward:SetSize(380, 30)
			reward:SetValue("Reward")
			reward:AddChoice("1")
			reward:AddChoice("2")
			reward:AddChoice("3")
			reward.OnSelect = function(panel, index, value)
				reward_num = tonumber(value)
			end

			local nlr_num = true
			local nlr = vgui.Create("DComboBox", fr)
			nlr:SetPos(10, 140)
			nlr:SetSize(380, 30)
			nlr:SetValue("NLR")
			nlr:AddChoice("No NLR")
			nlr:AddChoice("NLR")
			nlr.OnSelect = function(panel, index, value)
				if value == "NLR" then
					nlr_num = true
				else
					nlr_num = false
				end
			end

			local run = vgui.Create("DButton", fr)
			run:SetPos(10, nlr.y + nlr:GetTall() + 10)
			run:SetSize(380, 30)
			run:SetText("Run")
			run.DoClick = function()
				if name:GetValue() == "" then
					Cloud.Notify("Please enter a name for the turf")
					return
				end

				net.Start("Turf.Custom")
				net.WriteString(name:GetValue())
				net.WriteVector(self.Circle:GetPos())
				net.WriteBool(nlr_num)
				net.WriteUInt(reward_num, 8)
				net.SendToServer()
			end
			
			local save = vgui.Create("DButton", fr)
			save:SetPos(10, run.y + run:GetTall() + 10)
			save:SetSize(380, 30)
			save:SetText("Save")
			save.DoClick = function()
				if name:GetValue() == "" then
					Cloud.Notify("Please enter a name for the turf")
					return
				end
				local pos = self.Circle:GetPos()
				self:Save(pos, name:GetValue())
			end

			local files = vgui.Create("DComboBox", fr)
			files:SetPos(10, save.y + save:GetTall() + 10)
			files:SetSize(380, 30)
			files:SetValue("Select a saved turf")
			files.OnSelect = function(panel, index, value)
				local file_name = string.sub(value, 1, -5)
				local json = file.Read("cloud_turfs/" .. file_name .. ".dat", "DATA")
				local data = util.JSONToTable(json)
				if data then
					self.Circle:SetPos(data.position)
					self.Circle:SetColor(Color(255, 0, 0, 100))
					self.Circle:SetMaterial("models/shiny")
					self.Circle:SetRenderMode(RENDERGROUP_TRANSLUCENT)
					name:SetValue(data.name)
				end
			end
			local files_list = file.Find("cloud_turfs/*.dat", "DATA")
			for k, v in pairs(files_list) do
				files:AddChoice(v)
			end
		end
    end

    function TOOL.BuildCPanel(panel)

    end

    function TOOL:Reload()
		self.StopMovingCircle = false
		self:AddHook()
    end
end
