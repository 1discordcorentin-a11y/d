-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/defcon/cl_derma.lua
local activeFrame

local function sortedLevels()
    local levels = {}
    for level in pairs(RDV.DEFCON.LIST or {}) do levels[#levels + 1] = tonumber(level) end
    table.sort(levels, function(a, b) return a > b end)
    return levels
end

local function entries()
    local entries={}
    for _,level in ipairs(sortedLevels()) do
        local definition=RDV.DEFCON.LIST[level]
        entries[#entries+1]={id=level,name=tostring(definition.Name or level),
            description=tostring(definition.Description or ""),
            color=PP.UI.Themes.Alert(level, IsColor(definition.Color) and definition.Color or nil)}
    end
    return entries
end

function RDV.DEFCON.TabletEntries()
    return entries()
end

local function changeConsole(serial, level, request)
    net.Start("RDV.DEFCON.CONSOLE_CHANGE")
    net.WriteUInt(serial, 32)
    net.WriteUInt(request or 0, 16)
    net.WriteUInt(level, 8)
    net.SendToServer()
end

local function open()
    if IsValid(activeFrame) then activeFrame:Remove() end
    local frame=PP.UI.AlertLevelsWindow(entries(),RDV.DEFCON.GetDefcon,function(level,window)
        if activeFrame ~= window or not IsValid(window) then return end
        net.Start("RDV.DEFCON.CHANGE")
        net.WriteUInt(level,8) net.SendToServer()
        window:Close()
    end)
    activeFrame=frame
    frame.OnRemove=function() if activeFrame==frame then activeFrame=nil end end
end

net.Receive("RD_DEFCON_MENU",function(bits)
    local defcon = RDV.DEFCON
    if bits == 0 then
        if defcon.CloseWorldConsole then defcon.CloseWorldConsole() end
        open()
        return
    end
    local console, serial = net.ReadEntity(), net.ReadUInt(32)
    if not IsValid(console) or console:GetClass() ~= "rd_defcon_console" then return end
    if vgui.CursorVisible() or gui.IsGameUIVisible() or gui.IsConsoleVisible()
        or IsValid(vgui.GetKeyboardFocus()) then return end
    if IsValid(activeFrame) then activeFrame:Remove() end
    if defcon.BeginWorldConsole then defcon.BeginWorldConsole(console, serial, entries(), changeConsole) end
end)

net.Receive("RDV.DEFCON.CONSOLE_RESULT", function()
    local serial, request, success, message = net.ReadUInt(32), net.ReadUInt(16), net.ReadBool(), net.ReadString()
    if request == 0 then
        notification.AddLegacy(message, success and NOTIFY_GENERIC or NOTIFY_ERROR, 4)
    elseif RDV.DEFCON.SetWorldConsoleResult then
        RDV.DEFCON.SetWorldConsoleResult(serial, request, message)
    end
end)

net.Receive("RDV.DEFCON.TABLET_MENU", function(bits)
    if bits ~= 32 then return end
    local serial = net.ReadUInt(32)
    if not PPAirSupport or not PPAirSupport.ReceiveTabletAlerts then return end
    PPAirSupport.ReceiveTabletAlerts(entries(), RDV.DEFCON.GetDefcon, function(level)
        net.Start("RDV.DEFCON.TABLET_CHANGE")
        net.WriteUInt(serial, 32)
        net.WriteUInt(level, 8)
        net.SendToServer()
    end)
end)
net.Receive("RDV.DEFCON.TABLET_CLOSE",function()
    if PPAirSupport and PPAirSupport.CloseTabletAlerts then PPAirSupport.CloseTabletAlerts() end
end)

