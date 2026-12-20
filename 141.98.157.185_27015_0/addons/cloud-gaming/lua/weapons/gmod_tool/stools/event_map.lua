-- oink.industries
-- lua source: addons/cloud-gaming/lua/weapons/gmod_tool/stools/event_map.lua
TOOL.Category = "Construction"
TOOL.Name = "Event Map"
TOOL.ClientConVar["class"] = "event_spawn"

if CLIENT then
    language.Add("tool.event_map.name", "Event Map")
    language.Add("tool.event_map.0", "Left click to select, right click to save, reload to spawn entity")
    language.Add("tool.event_map.desc", "Captures areas to save props")

    function TOOL:Holster()
        hook.Remove("PostDrawTranslucentRenderables", "Event.Map.Tool")
        hook.Remove("Think", "Turf.Tool")
		if IsValid(self.Circle) then
			self.Circle:Remove()
			self.Circle = nil
		end
    end

    function TOOL:Save(props, entz, name, author)
        local json = util.TableToJSON({props = props, entities = entz, date=os.time(), author=author})
        if !file.Exists("cloud_events/maps", "DATA") then
            file.CreateDir("cloud_events/maps")
        end
        file.Write("cloud_events/maps/" .. name .. ".dat", json)
        LocalPlayer():ChatPrint("Saved " .. name)
    end

    function TOOL:Deploy()
        self.Stage = 1
        self.Point1 = nil
        self.Point2 = nil
        self:AddHook()
    end

    function TOOL:AddHook()
        hook.Add("PostDrawTranslucentRenderables", "Event.Map.Tool", function()
            if self.Point1 and self.Point2 then
                local p1, p2 = self.Point1, self.Point2
                local size = (p1-p2) * 0.5
                local center_x = (p2.x-p1.x) /2 + p1.x
                local center_y = (p2.y-p1.y) /2 + p1.y
                local center_z = (p2.z-p1.z) /2 + p1.z
                local center = Vector(center_x, center_y, center_z)
                render.SetColorMaterial()
                render.DrawBox(center, Angle(0, 0, 0), -size, size, color_white, false)
            end
        end)

        hook.Remove("Think", "Turf.Tool")
        hook.Add("Think", "Turf.Tool", function()
			local ent_class = self:GetClientInfo("class")
			if (ent_class != "event_capture") then 
				if IsValid(self.Circle) then
					self.Circle:Remove()
					self.Circle = nil
				end

				return 
			end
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
        local text = self.Stage == 3 and "Save" or "Select point " .. (self.Stage == 1 and "one" or "two")
        draw.SimpleText(text, "DermaLarge", width / 2, height / 2, Color( 200, 200, 200 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    end

    function TOOL:LeftClick(tr)
        if self.NextTool and self.NextTool > CurTime() then return false end
        if self.Stage == 1 then
            self.Point1 = tr.HitPos
            self.Stage = 2
        elseif self.Stage == 2 then
            self.Point2 = tr.HitPos
            self.Stage = 3
		elseif self.Stage == 3 then
            self.Stage = 1
			self.Point1 = nil
			self.Point2 = nil
        end
        self.NextTool = CurTime() + 0.2
        return true
    end

    function TOOL:RightClick()
        if self.NextTool and self.NextTool > CurTime() then return false end
        self.NextTool = CurTime() + 0.2
        if self.Stage == 3 then
			if self.Point1.z > self.Point2.z then
				self.Point2.z = self.Point2.z - 50
			else
				self.Point1.z = self.Point1.z - 50
			end

            local entz = ents.FindInBox(self.Point1, self.Point2)
            local props = {}
            local event_ents = {}
            for k, v in pairs(entz) do
                if v:GetClass() == "prop_physics" then
                    table.insert(props, {pos = v:GetPos(), mdl = v:GetModel(), no_collide=(v:GetCollisionGroup()==COLLISION_GROUP_WORLD), ang = v:GetAngles(), mat = v:GetMaterial(), col = v:GetColor()})
                elseif v:GetClass() == "event_weapon" then
                    table.insert(event_ents, {class = v:GetClass(), pos = v:GetPos(), weapon_table = util.TableToJSON(v:GetNetVar("WeaponTable"))})
				elseif v:GetClass() == "event_capture" then
                    table.insert(event_ents, {pos = v:GetPos(), ang = v:GetAngles(), class = v:GetClass(), vars = "",mdl = v:GetModel(), mat = v:GetMaterial(), col = v:GetColor(), mdl = v:GetModel()})
                elseif string.StartWith(v:GetClass(), "event_") then
                    local network_vars = istable(v.dt) and util.TableToJSON(v:GetNetworkVars()) or ""
                    table.insert(event_ents, {pos = v:GetPos(), ang = v:GetAngles(), class = v:GetClass(), vars = network_vars,mdl = v:GetModel(), mat = v:GetMaterial(), col = v:GetColor(), mdl = v:GetModel()})
                end
            end
            if #props > 0 or #event_ents > 0 then
                local entry = vgui.Create("dank_ui.entry")
                entry:SetQuestion("Name The Map")
                entry.OnYes = function(s, name)
                    local entry = vgui.Create("dank_ui.entry")
                    entry:SetQuestion("Who Made The Map")
                    entry.OnYes = function(s, author)
                        self:Save(props, event_ents, name, author)
                        self.Stage = 1
                    end
                end
            end
        end
    end

    local ConVarsDefault = {
        entity_class = "event_spawn"
    }

    function TOOL.BuildCPanel(panel)
        panel:ClearControls()
        panel:AddControl("Header", {
            Text = "Event Map",
            Description = "Create an event map."
        })
        panel:AddControl( "ListBox", { Label = "Entity To Spawn", Options = list.Get( "EventEntities" ) } )

        local remove_single = vgui.Create("DButton", panel)
        remove_single:SetSize(100, 100)
        remove_single:SetText("Remove your last entity")

        remove_single.DoClick = function()
            RunConsoleCommand("_remove", 2)
        end
        panel:AddItem(remove_single)

        local remove_all = vgui.Create("DButton", panel)
        remove_all:SetSize(100, 100)
        remove_all:SetText("Remove all your entities")

        remove_all.DoClick = function()
            RunConsoleCommand("_remove", 1)
        end
        panel:AddItem(remove_all)

        local remove_global = vgui.Create("DButton", panel)
        remove_global:SetSize(100, 100)
        remove_global:SetText("Remove all entities")

        remove_global.DoClick = function()
            RunConsoleCommand("_remove", 3)
        end
        panel:AddItem(remove_global)
    end
    list.Set( "EventEntities", "event_spawn", {event_map_class = "event_spawn"})
    list.Set( "EventEntities", "event_ent", {event_map_class = "event_ent"})
    list.Set( "EventEntities", "event_weapon", {event_map_class = "event_weapon"})
    list.Set( "EventEntities", "event_capture", {event_map_class = "event_capture"})

    function TOOL:Reload()
        if self.next_reload and self.next_reload > CurTime() then 
            return 
        end
        self.next_reload = CurTime() + 0.2
        local ent_class = self:GetClientInfo("class")
        net.Start("Events.Entity")
            net.WriteBit(1)
            net.WriteString(ent_class)
			net.WriteBit(ent_class == "event_capture" && 1 or 0)
			if ent_class == "event_capture" then
				net.WriteVector(self.Circle:GetPos())
			end
        net.SendToServer()
    end

    concommand.Add("_remove", function(ply, cmd, args)
        net.Start("Events.Entity")
            net.WriteBit(0)
            net.WriteUInt(args[1], 2)
        net.SendToServer()
    end)
end

if SERVER then
    local entz = {}
    local ALL, SINGLE, GLOBAL = 1, 2, 3

    local function FindPlayerEnts(ply)
        local ply_ents = {}
        for k, v in pairs(entz) do
            if v.ply == ply and IsValid(v.ent) then
                table.insert(ply_ents, v.ent)
            end
        end
        return ply_ents
    end

    local function RemoveEnts(ply, operation)
        local ply_ents = FindPlayerEnts(ply)
        if operation == ALL then
            for k, v in pairs(ply_ents) do
                if IsValid(v) then
                    v:Remove()
                end
            end
        elseif operation == SINGLE then
            ply_ents[#ply_ents]:Remove()
        elseif operation == GLOBAL then
            for k, v in pairs(entz) do
                if IsValid(v.ent) then
                    v.ent:Remove()
                end
            end
        end
    end

    function Event.Custom.SpawnEnt(ply, class)
        local trace = {}
        trace.start = ply:EyePos()
        trace.endpos = trace.start + ply:GetAimVector() * 85
        trace.filter = ply
        local tr = util.TraceLine(trace)

        local ent = ents.Create(class)
        ent:SetPos(tr.HitPos)
        ent:Spawn()
        ent:Activate()
        table.insert(entz, {ent = ent, ply = ply})
        return ent
    end

    util.AddNetworkString("Events.Entity")
    net.Receive("Events.Entity", function(l, ply)
        if Cloud.QAMode or ply:IsSuperAdmin() then
            local removal = net.ReadBit() == 0
			local class = !removal && net.ReadString()

            if removal then
                RemoveEnts(ply, net.ReadUInt(2))
            elseif !removal then
				if net.ReadBit() == 1 then
					local pos = net.ReadVector()
					local ent = ents.Create(class)
					ent:SetPos(pos)
					ent:Spawn()
					ent:Activate()
					table.insert(entz, {ent = ent, ply = ply})
				else
                	Event.Custom.SpawnEnt(ply, class)
				end
            end
        end
    end)
end
