-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/hud/cl_support.lua
local UI = PP.UI
local active
local staffs = {}

local function requestStaffs()
    net.Start("PP.HUD.SupportRequest")
    net.WriteUInt(1, 2)
    net.SendToServer()
end

local function refreshStaffs(frame)
    if not IsValid(frame) then return end
    frame.StaffList:Clear()
    frame.StaffTitle:SetText("Staffs connectés : " .. tostring(#staffs))
    if #staffs == 0 then
        UI.Empty(frame.StaffList, "Aucun staff connecté actuellement. Vous pouvez quand même envoyer une demande.")
        return
    end
    for _, staff in ipairs(staffs) do
        local status = staff.afk and "AFK" or staff.duty and "En service" or "En jeu"
        local details = staff.rank .. " · " .. status
        if not staff.receives then details = details .. " · Ne reçoit pas les tickets" end
        UI.Label(frame.StaffList, staff.name, "medium", "text")
        UI.Label(frame.StaffList, details, "caption", staff.afk and "muted" or "secondary")
    end
end

function PP.HUD.OpenSupportMenu(parent)
    local embedded = IsValid(parent)
    local UI = embedded and (PP.UI.Modern or PP.UI) or PP.UI
    if IsValid(active) then
        if active.PPHost == parent then
            if not embedded then active:MakePopup() end
            return active
        end
        active:Remove()
    end
    local frame = embedded and UI.Canvas(parent) or UI.Graphite.Frame("Assistance staff", 720, 660)
    frame.PPHost = parent
    if embedded then frame:Dock(FILL) end
    active = frame
    UI.Label(frame, "Décrivez brièvement votre demande pour l’envoyer au staff.", "caption", "secondary")
    local entry = UI.Entry(frame, "Votre demande aux staffs")
    entry:SetMultiline(true)
    entry:SetTall(UI.Scale(110))
    entry:Dock(TOP)
    entry:DockMargin(0, 0, 0, UI.Scale(10))
    frame.TicketEntry = entry
    frame.Feedback = UI.Label(frame, "", "caption", "secondary")
    local actions = UI.ActionStrip(frame, {
        {label = "Envoyer le ticket", icon = "support_ticket", run = function()
            if frame.Pending then return end
            local message = string.Trim(entry:GetValue() or "")
            if message == "" or #message > 120 then
                frame.Feedback:SetText(message == "" and "Décrivez votre demande avant de l'envoyer." or "Votre message est trop long, raccourcissez-le.")
                frame.Feedback:SetTextColor(UI.Color("danger"))
                return
            end
            frame.Pending = RealTime() + 10
            frame.PPButtons[1]:SetEnabled(false)
            frame.Feedback:SetText("Envoi du ticket…")
            frame.Feedback:SetTextColor(UI.Color("secondary"))
            net.Start("PP.HUD.SupportRequest")
            net.WriteUInt(0, 2)
            net.WriteString(message)
            net.SendToServer()
        end},
        {label = "Actualiser les staffs", icon = "refresh", run = requestStaffs}
    })
    frame.PPButtons = actions.PPButtons
    frame.StaffTitle = UI.Section(frame, "Staffs connectés")
    frame.StaffList = UI.Scroll(frame)
    frame.StaffList:Dock(FILL)
    refreshStaffs(frame)
    requestStaffs()
    frame.NextStaffRefresh = RealTime() + 8
    frame.Think = function(self)
        if self.Pending and RealTime() >= self.Pending then
            self.Pending = nil
            self.PPButtons[1]:SetEnabled(true)
            self.Feedback:SetText("Aucune confirmation reçue. Vérifiez votre connexion avant de réessayer.")
            self.Feedback:SetTextColor(UI.Color("danger"))
        end
        if RealTime() >= self.NextStaffRefresh then
            self.NextStaffRefresh = RealTime() + 8
            requestStaffs()
        end
    end
    frame.OnRemove = function() if active == frame then active = nil end end
    return frame
end

net.Receive("PP.HUD.SupportStaffs", function()
    local count = net.ReadUInt(8)
    local changed = count ~= #staffs
    local rows = {}
    for index = 1, count do
        local row = {name = net.ReadString(), rank = net.ReadString(),
            duty = net.ReadBool(), afk = net.ReadBool(), receives = net.ReadBool()}
        rows[index] = row
        if not changed then
            local current = staffs[index]
            changed = row.name ~= current.name or row.rank ~= current.rank or row.duty ~= current.duty
                or row.afk ~= current.afk or row.receives ~= current.receives
        end
    end
    if not changed then return end
    staffs = rows
    refreshStaffs(active)
end)

net.Receive("PP.HUD.SupportResult", function()
    local success, message = net.ReadBool(), net.ReadString()
    if not IsValid(active) then return end
    active.Pending = nil
    active.PPButtons[1]:SetEnabled(true)
    active.Feedback:SetText(message)
    active.Feedback:SetTextColor(UI.Color(success and "success" or "danger"))
    if success then active.TicketEntry:SetValue("") end
end)

return true

