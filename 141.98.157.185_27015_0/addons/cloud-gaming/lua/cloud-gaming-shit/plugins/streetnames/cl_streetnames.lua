-- oink.industries
-- lua source: addons/cloud-gaming/lua/cloud-gaming-shit/plugins/streetnames/cl_streetnames.lua
StreetNames = StreetNames or {}
StreetNames.Streets = StreetNames.Streets or {}
StreetNames.CurrentStreetID = nil
StreetNames.IsAdding = false

local street_id_cache = {}

net.Receive("Cloud.StreetNames.Load", function(len)
    local data = net.ReadTable()
    StreetNames.Streets = data
    street_id_cache = {}
end)

local function GetStreetByStreetID(streetID)
    if street_id_cache[streetID] then return street_id_cache[streetID] end
    for _,street in pairs(StreetNames.Streets) do
        if street.ID == streetID then
            street_id_cache[streetID] = street
            return street
        end
    end
    return nil
end

local function IsInStreetBox(pos, box)
    return pos.z > box.vector_1.z && pos.z < box.vector_2.z &&
            pos.x > box.vector_1.x && pos.x < box.vector_2.x &&
            pos.y > box.vector_1.y && pos.y < box.vector_2.y
end

local function GetPlayerStreet(pos)
    for _,street in pairs(StreetNames.Streets) do
        for _,street_box in pairs(street.Boxes) do
            if IsInStreetBox(pos, street_box) then
                return street
            end
        end
    end
    return nil
end

-- Full opacity while inside a zone; fade in on enter, fade out only after leaving.
local FADE_IN = 0.2
local LEAVE_FADE = 0.35

local streetDisplayFade = 0
local streetDisplayCache = nil

hook.Add("HUDPaint", "StreetNames.HUDPaint", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local currentStreet = GetPlayerStreet(ply:GetPos())
    local ft = FrameTime()

    if currentStreet then
        StreetNames.CurrentStreetID = currentStreet.ID
        streetDisplayCache = {
            name = currentStreet.Name,
            r = currentStreet.Color.r,
            g = currentStreet.Color.g,
            b = currentStreet.Color.b,
            a = currentStreet.Color.a
        }
        streetDisplayFade = math.min(255, streetDisplayFade + (255 / FADE_IN) * ft)
    else
        StreetNames.CurrentStreetID = nil
        streetDisplayFade = math.max(0, streetDisplayFade - (255 / LEAVE_FADE) * ft)
        if streetDisplayFade == 0 then
            streetDisplayCache = nil
        end
    end

    if streetDisplayFade <= 0 or not streetDisplayCache then return end

    local drawAlpha = math.floor(streetDisplayFade)
    local baseA = streetDisplayCache.a or 255
    local textA = math.min(baseA, drawAlpha)
    local streetName = streetDisplayCache.name
    local streetColor = Color(streetDisplayCache.r, streetDisplayCache.g, streetDisplayCache.b, textA)

    -- Match `DrawHUD` in `gamemode/base/hud/cl_hud.lua`: box at bottom-left, same w/h/position.
    local scrw, scrh = ScrW(), ScrH()
    local hud_h = scrh <= 600 and 118 or 140
    local hud_w = math.Clamp(scrw * 0.2, 250, 332)
    local relative_x = 5
    local relative_y = scrh - hud_h - 5
    local textAboveGap = 10
    local text_x = relative_x + hud_w * 0.5
    local text_y = relative_y - textAboveGap

    draw.SimpleTextOutlined(
        streetName,
        "Trebuchet24",
        text_x,
        text_y,
        streetColor,
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_BOTTOM,
        1.2,
        Color(0, 0, 0, drawAlpha)
    )
end)

streetTable = {}
function StreetNames.CreateStreet(data)
    if not LocalPlayer():IsSuperAdmin() then return end

    local main = vgui.Create("dank_ui.frame")
    main:SetSize(ScrW() * .2, 700)
    main:MakePopup()
    main:Center()
    main.btnClose:SetVisible(false)
    main:SetTitle("Create new street")

    local identifierLabel = vgui.Create("DLabel", main)
    identifierLabel:SetSize(main:GetWide() / 2, 25)
    identifierLabel:SetPos(20, 50)
    identifierLabel:SetText("Identifier")
    identifierLabel:SetColor(Color(255,255,255,122))
    identifierLabel:SetFont("cg.font.20")
    
    local identifierEntry = vgui.Create("DTextEntry", main)
    identifierEntry:SetSize(main:GetWide() / 2, 25)
    identifierEntry:SetPos(main:GetWide() - (main:GetWide() / 2) - 20, 50)
    identifierEntry:SetPlaceholderText("Identifier")

    local identifierDescription = vgui.Create("DLabel", main)
    identifierDescription:SetSize(main:GetWide(), 30)
    identifierDescription:SetPos(20, 80)
    identifierDescription:SetText("The identifier cannot be changed after the street has been created.\n It must be unique to other streets.")
    identifierDescription:SetColor(Color(255,255,255,80))
    identifierDescription:SetFont("cg.font.14")

    local nameLabel = vgui.Create("DLabel", main)
    nameLabel:SetSize(main:GetWide() / 2, 25)
    nameLabel:SetPos(20, 115)
    nameLabel:SetText("Street Name")
    nameLabel:SetColor(Color(255,255,255,122))
    nameLabel:SetFont("cg.font.20")

    local nameEntry = vgui.Create("DTextEntry", main)
    nameEntry:SetSize(main:GetWide() / 2, 25)
    nameEntry:SetPos(main:GetWide() - (main:GetWide() / 2) - 20, 115)
    nameEntry:SetPlaceholderText("Street Name")
    nameEntry:SetUpdateOnType(true)

    local streetColorPicker = vgui.Create("DColorMixer", main)
	streetColorPicker:SetAlphaBar( false )
	streetColorPicker:SetPalette( false )
	streetColorPicker:SetColor(Color(255,193,23))
	streetColorPicker:SetSize(main:GetWide() - 50, 200)
	streetColorPicker:SetPos(main:GetWide() / 2 - streetColorPicker:GetWide() / 2, nameEntry:GetTall() + nameEntry.y + 10)

    local streetListLabel = vgui.Create("DLabel", main)
    streetListLabel:SetSize(main:GetWide() * .5, 20)
    streetListLabel:SetFont("cg.font.20")
    streetListLabel:SetText("Areas List")
    streetListLabel:SizeToContentsX()
    streetListLabel:SetPos( ( main:GetWide() / 2 ) - ( streetListLabel:GetWide() / 2 ), streetColorPicker:GetTall() + streetColorPicker.y + 10)
    streetListLabel:SetColor(Color(255,255,255))

    local streetBoxesList = vgui.Create("dank_ui.scroll", main)

    streetBoxesList:SetSize(main:GetWide() - 20, 220)
    streetBoxesList:SetPos(10, streetListLabel.y + streetListLabel:GetTall() + 5)

    streetTable[#streetTable + 1] = {
        vector_1 = data.Vectors[1],
        vector_2 = data.Vectors[2]
    }

    for k,v in pairs(streetTable) do

        local vec1,vec2,vec3 = v.vector_1:Unpack()
        vec1,vec2,vec3 = math.Round(vec1,2), math.Round(vec2,2), math.Round(vec3,2)

        local streetFrame = vgui.Create("DPanel", streetBoxesList)
        streetFrame:SetSize(streetBoxesList:GetWide(), 50)
        function streetFrame:Paint(w,h)
            surface.SetDrawColor(Color(51,51,51))
            surface.DrawRect(0,0,w,h)
        end

        local streetpos1 = vgui.Create("DLabel", streetFrame)
        streetpos1:SetSize(streetFrame:GetWide() * .9, streetFrame:GetTall() * .3)
        streetpos1:SetPos(streetFrame:GetWide() * .01, streetFrame:GetTall() * .1)
        streetpos1:SetFont("dank_ui.small")
        streetpos1:SetText("Pos 1: "..vec1..", "..vec2..", "..vec3)
        streetpos1:SetColor(Color(255,255,255))

        vec1,vec2,vec3 = v.vector_2:Unpack()
        vec1,vec2,vec3 = math.Round(vec1,2), math.Round(vec2,2), math.Round(vec3,2)

        local streetpos2 = vgui.Create("DLabel", streetFrame)
        streetpos2:SetSize(streetFrame:GetWide() * .9, streetFrame:GetTall() * .3)
        streetpos2:SetPos(streetFrame:GetWide() * .01, streetFrame:GetTall() * .5)
        streetpos2:SetFont("dank_ui.small")
        streetpos2:SetText("Pos 2: "..vec1..", "..vec2..", "..vec3)
        streetpos2:SetColor(Color(255,255,255))

        local remove = vgui.Create("DButton", streetFrame)
        remove:SetText("Remove")
        remove:SetFont("cg.font.14")
        remove:SetSize(70, 20)
        remove:SetColor(Color(255,255,255))
        remove:SetPos(streetFrame:GetWide() - 80, ( streetFrame:GetTall() / 2 ) - ( remove:GetTall() / 2 ) )
        function remove:Paint(w,h)
            surface.SetDrawColor(Color(255,0,0,50))
            surface.DrawRect(0,0,w,h)
        end
        function remove:DoClick()
            table.remove(streetTable, k)
            streetFrame:Remove()
        end
        streetBoxesList:AddItem(streetFrame)
    end

    local addBtn = vgui.Create("DButton", main)
    addBtn:SetSize(80, 20)
    addBtn:SetPos(main:GetWide() - 100, streetListLabel.y)
    addBtn:SetText("Add Area")
    addBtn:SetFont("cg.font.14")
    addBtn:SetColor(Color(255,255,255))
    function addBtn:DoClick()
        StreetNames.IsAdding = true
        main:Remove()
    end

    local confirm = vgui.Create("DButton", main)
    confirm:SetSize(main:GetWide() * .35, 30)
    confirm:SetPos(main:GetWide() * .55, main:GetTall() - 50)
    confirm:SetColor(Color(255,255,255))
    confirm:SetText("Create")
    confirm:SetFont("cg.font.20")
    function confirm:Paint(w,h)
        surface.SetDrawColor(Color(0,255,0,50))
        surface.DrawRect(0,0,w,h)
    end
    function confirm:DoClick()
        net.Start("Cloud.StreetNames.Create")
            net.WriteString(identifierEntry:GetValue())
            net.WriteString(nameEntry:GetValue())
            net.WriteColor(streetColorPicker:GetColor())
            net.WriteTable(streetTable)
        net.SendToServer()
        main:Remove()
        StreetNames.IsAdding = false
        streetTable = {}
    end

    local cancel = vgui.Create("DButton", main)
    cancel:SetSize(main:GetWide() * .35, 30)
    cancel:SetPos(main:GetWide() * .1, main:GetTall() - 50)
    cancel:SetColor(Color(255,255,255))
    cancel:SetText("Cancel")
    cancel:SetFont("cg.font.20")
    function cancel:Paint(w,h)
        surface.SetDrawColor(Color(255,0,0,50))
        surface.DrawRect(0,0,w,h)
    end
    function cancel:DoClick()
        main:Remove()
        StreetNames.IsAdding = false
        streetTable = {}
    end
end

local function EditStreet(streetID)
    local street = StreetNames.Streets[streetID]
    if not street then return end

    local main = vgui.Create("dank_ui.frame")
    main:SetSize(ScrW() * .2, ScrH() * .6)
    main:MakePopup()
    main:Center()
    main:SetTitle("Edit Street: " .. street.Name)

    local identifierLabel = vgui.Create("DLabel", main)
    identifierLabel:SetSize(main:GetWide() / 2, 25)
    identifierLabel:SetPos(20, 50)
    identifierLabel:SetText("Identifier")
    identifierLabel:SetColor(Color(255,255,255,122))
    identifierLabel:SetFont("cg.font.20")
    
    local identifierEntry = vgui.Create("DLabel", main)
    identifierEntry:SetSize(main:GetWide() / 2, 25)
    identifierEntry:SetPos(main:GetWide() - (main:GetWide() / 2) - 20, 50)
    identifierEntry:SetText(street.Name)
    identifierEntry:SetFont("cg.font.20")
    identifierEntry:SetTextColor(Color(255,255,255,122))

    local nameLabel = vgui.Create("DLabel", main)
    nameLabel:SetSize(main:GetWide() / 2, 25)
    nameLabel:SetPos(20, 100)
    nameLabel:SetText("Street Name")
    nameLabel:SetColor(Color(255,255,255,122))
    nameLabel:SetFont("cg.font.20")

    local nameEntry = vgui.Create("DTextEntry", main)
    nameEntry:SetSize(main:GetWide() / 2, 25)
    nameEntry:SetPos(main:GetWide() - (main:GetWide() / 2) - 20, 100)
    nameEntry:SetPlaceholderText("Street Name")
    nameEntry:SetValue(street.Name)
    nameEntry:SetUpdateOnType(true)

    local streetColorPicker = vgui.Create("DColorMixer", main)
	streetColorPicker:SetAlphaBar( false )
	streetColorPicker:SetPalette( false )
	streetColorPicker:SetColor(Color(255,255,255))
	streetColorPicker:SetSize(main:GetWide() - 50, 200)
	streetColorPicker:SetPos(main:GetWide() / 2 - streetColorPicker:GetWide() / 2, nameEntry:GetTall() + nameEntry.y + 25)

    local streetListLabel = vgui.Create("DLabel", main)
    streetListLabel:SetSize(main:GetWide() * .5, 20)
    streetListLabel:SetText("Street List")
    streetListLabel:SetFont("cg.font.20")
    streetListLabel:SizeToContentsX()
    streetListLabel:SetPos( ( main:GetWide() / 2 ) - ( streetListLabel:GetWide() / 2 ), streetColorPicker:GetTall() + streetColorPicker.y + 10)
    streetListLabel:SetColor(Color(255,255,255,122))

    local streetBoxesList = vgui.Create("dank_ui.scroll", main)

    streetBoxesList:SetSize(main:GetWide() - 20, 200)
    streetBoxesList:SetPos(10, streetListLabel.y + streetListLabel:GetTall() + 5)

    for k,v in pairs(street.Boxes) do

        local streetFrame = vgui.Create("DPanel", streetBoxesList)
        streetFrame:SetSize(streetBoxesList:GetWide(), 100)
        function streetFrame:Paint(w,h)
            surface.SetDrawColor(Color(51,51,51))
            surface.DrawRect(0,2,w,h-2)
        end

        local streetFrameVector1 = vgui.Create("Panel", streetFrame)
        streetFrameVector1:SetSize(streetFrame:GetWide()/2, 100)
        streetFrameVector1:SetPos(0,0)

        local vec1,vec2,vec3 = v.vector_1:Unpack()
        vec1,vec2,vec3 = math.Round(vec1,2), math.Round(vec2,2), math.Round(vec3,2)

        local streetpos1 = vgui.Create("DLabel", streetFrameVector1)
        streetpos1:SetSize(streetFrameVector1:GetWide(), 20)
        streetpos1:SetText("Vector 1")
        streetpos1:SetFont("dank_ui.small")
        streetpos1:SizeToContents()
        streetpos1:SetPos(streetFrameVector1:GetWide() / 2 - streetpos1:GetWide() / 2, 5)
        streetpos1:SetColor(Color(255,255,255))

        local vectorLabel = vgui.Create("DLabel", streetFrameVector1)
        vectorLabel:SetSize(20, 60)
        vectorLabel:SetPos(20, streetpos1:GetTall() + streetpos1.y + 10)
        vectorLabel:SetText("X\nY\nZ")

        local vectorNumber1 = vgui.Create("DTextEntry", streetFrameVector1)
        vectorNumber1:SetSize(80, 22)
        vectorNumber1:SetPos(streetFrameVector1:GetWide() / 2 - vectorNumber1:GetWide() / 2, streetpos1:GetTall() + streetpos1.y + 5)
        vectorNumber1:SetValue(vec1)

        local vectorNumber2 = vgui.Create("DTextEntry", streetFrameVector1)
        vectorNumber2:SetSize(80, 22)
        vectorNumber2:SetPos(streetFrameVector1:GetWide() / 2 - vectorNumber2:GetWide() / 2, vectorNumber1:GetTall() + vectorNumber1.y)
        vectorNumber2:SetValue(vec2)

        local vectorNumber3 = vgui.Create("DTextEntry", streetFrameVector1)
        vectorNumber3:SetSize(80, 22)
        vectorNumber3:SetPos(streetFrameVector1:GetWide() / 2 - vectorNumber3:GetWide() / 2, vectorNumber2:GetTall() + vectorNumber2.y)
        vectorNumber3:SetValue(vec3)

        local streetFrameVector2 = vgui.Create("Panel", streetFrame)
        streetFrameVector2:SetSize(streetFrame:GetWide()/2, 100)
        streetFrameVector2:SetPos(streetFrameVector1:GetWide(),0)

        vec1,vec2,vec3 = v.vector_2:Unpack()
        vec1,vec2,vec3 = math.Round(vec1,2), math.Round(vec2,2), math.Round(vec3,2)

        local streetpos2 = vgui.Create("DLabel", streetFrameVector2)
        streetpos2:SetSize(streetFrameVector2:GetWide(), 20)
        streetpos2:SetFont("dank_ui.small")
        streetpos2:SetText("Vector 2")
        streetpos2:SizeToContents()
        streetpos2:SetPos(streetFrameVector2:GetWide() / 2 - streetpos2:GetWide() / 2, 5)
        streetpos2:SetColor(Color(255,255,255))

        streetBoxesList:AddItem(streetFrame)
    end
    
    local saveButton = vgui.Create("DButton", main)
    saveButton:SetFont("dank_ui.small")
    saveButton:SetSize(main:GetWide() - 40, 30)
    saveButton:SetPos(20, main:GetTall() - 50)
    saveButton:SetColor(Color(255,255,255))
    saveButton:SetText("Save Changes")

    function saveButton:DoClick()
        net.Start("Cloud.StreetNames.Edit")
            net.WriteUInt(streetID, 10)
            net.WriteString(nameEntry:GetValue())
            net.WriteColor(streetColorPicker:GetColor())
        net.SendToServer()
        main:Remove()
    end

end

local function AdminPanel()
    local main = vgui.Create("dank_ui.frame")
    main:SetSize(ScrW() * .4, ScrH() * .8)
    main:MakePopup()
    main:Center()
    main:SetTitle("Street Names Admin")

    local streetsScroll = vgui.Create("dank_ui.scroll", main)
	streetsScroll:SetPos(0, 30)
	streetsScroll:SetSize(main:GetWide() - 0, main:GetTall() - 30)

    for _,street in pairs(StreetNames.Streets) do

        local streetFrame = vgui.Create("DPanel", streetsScroll)
        streetFrame:SetSize(streetsScroll:GetWide() - 20, 50)
        function streetFrame:Paint(w,h)
            surface.SetDrawColor(Color(51,51,51))
            surface.DrawRect(0,2.5,w,h-2.5)

            draw.SimpleText("[" .. --[[ street.ID ]]_ .. "]", "cg.font.14", 25,h/2, Color(255,255,255,122), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText("Name: " .. street.Name, "cg.font.24", 50,15, street.Color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Identifier: " .. street.Identifier, "cg.font.14", 50,38, Color(255,255,255,122), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local removeButton = vgui.Create("DButton", streetFrame)
        removeButton:SetText("Delete")
        removeButton:SetFont("dank_ui.small")
        removeButton:SetColor(Color(255,255,255))
        removeButton:SetSize(50, 30)
        removeButton:SetPos(streetFrame:GetWide() - 50, 10)
        function removeButton:Paint(w,h)
            surface.SetDrawColor(Color(255,0,0,50))
            surface.DrawRect(0,0,w,h)
        end

        function removeButton:DoClick()
            net.Start("Cloud.StreetNames.Delete")
                net.WriteUInt(street.ID, 10)
            net.SendToServer()
            streetFrame:Remove()
        end

        local editButton = vgui.Create("DButton", streetFrame)
        editButton:SetText("Edit")
        editButton:SetFont("dank_ui.small")
        editButton:SetColor(Color(255,255,255))
        editButton:SetSize(50, 30)
        editButton:SetPos(streetFrame:GetWide() - 110, 10)
        function editButton:Paint(w,h)
            surface.SetDrawColor(Color(255,200,0,100))
            surface.DrawRect(0,0,w,h)
        end

        function editButton:DoClick()
            EditStreet(street.ID)
        end

        streetsScroll:AddItem(streetFrame)
    end
end

net.Receive("Cloud.StreetNames.AdminPanel", function(len)
    AdminPanel()
end)

