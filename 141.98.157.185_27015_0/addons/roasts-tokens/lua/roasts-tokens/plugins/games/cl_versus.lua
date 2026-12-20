-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/games/cl_versus.lua
local matches = {}
local scroll

net.Receive("Versus.Chat", function()
    local ply, amount = net.ReadEntity(), net.ReadUInt(16)
    if !IsValid(ply) or !amount then return end
	chat.AddText(Color(235, 140, 0), "Versus | ", Color(240, 240, 240), ply:Nick() .. " created a " .. amount .. " TKN match.")
end)

net.Receive("Versus.Update", function()
    local allData = net.ReadBool()
    if allData then
        matches = net.ReadTable()
        if IsValid(scroll) then scroll:Reload() end
    else
        local removal = net.ReadBool()
        local host = net.ReadEntity()
        if removal then
            matches[host] = false
            if IsValid(scroll) then 
                scroll.Rows[host]:AlphaTo(0, 0.25, 0, function()
                    scroll.Rows[host]:Remove() 
                end)
            end
        else
            local in_progress, amount = net.ReadBool(), net.ReadUInt(16)
            matches[host] = {in_progress = in_progress, amount = amount}
            if in_progress then
                local opponent, winner = net.ReadEntity(), net.ReadEntity()
                matches[host].opponent = opponent
                if IsValid(scroll) then scroll:UpdateRow(host, opponent, winner) end
            else
                if IsValid(scroll) then scroll:AddRow(host, amount) end
            end
        end
    end
end)

hook.Add("Tokens.Menu.NewPage", "Versus.SubscribeToView", function(title, last_title)
    if title == "Games" then
        RunConsoleCommand("_versus_menu_sub")
    elseif title != "Games" and last_title == "Games" then
        RunConsoleCommand("_versus_menu_unsub")
    end
end)

function Tokens.Games.VersusPanel(parent)
    matches = {}
    local pnl = vgui.Create("DPanel", parent)
    pnl:SetSize(parent:GetSize())
    pnl:SetVisible(false)
    pnl.OnRemove = function()
        RunConsoleCommand("_versus_menu_unsub")
    end
    local amount = DankUI.CreateLabel(pnl, "Amount: ", "dank_ui.medium")
    amount:SetPos(10, 29 + 5)
    local entry = vgui.Create("DTextEntry", pnl)
    local space_left = pnl:GetWide() - amount:GetWide() - 5
    entry:SetSize(space_left / 2 - 20, amount:GetTall())
    entry:SetPos(amount.x + amount:GetWide() + 5, amount.y)
    entry:SetValue(1)
    entry:SetNumeric(true)
    local create = vgui.Create("DButton", pnl)
    create:SetText("Create")
    create:SetSize(space_left / 2 - 10, amount:GetTall())
    create:SetPos(entry.x + entry:GetWide() + 10, entry.y)
    create.DoClick = function()
        local amount = tonumber(entry:GetValue())
        if amount >= 1 and LocalPlayer():GetTokens() >= amount then
            RunConsoleCommand("_versus_create", amount)
        end
    end
    scroll = vgui.Create("dank_ui.scroll", pnl)
    scroll:SetSize(pnl:GetWide(), pnl:GetTall() - 74)
	scroll:SetPadding(-1)
    scroll:SetPos(0, 74)
    scroll.Rows = {}
    function scroll:AddRow(host, amount)
        local row = vgui.Create("versus_row", scroll)
        row:SetAlpha(0)
        row:SetSize(scroll:GetWide(), 64 + 20)
        row:SetAmount(amount)
        row:SetHost(host)
        scroll:AddItem(row)
        row:AlphaTo(255, 0.5, 0)
        scroll.Rows[host] = row
    end
    function scroll:UpdateRow(host, opponent, winner)
        for k, v in pairs(scroll.Rows) do
            if IsValid(v) and v:GetHost() == host then
                v:SetInProgress(opponent, winner)
            end
        end
    end
    function scroll:Reload()
        for k, v in pairs(scroll.Rows) do
            v:Remove()
        end
        for host, v in pairs(matches) do
            scroll:AddRow(host, v.amount)
        end
    end
    scroll:Reload()
    return pnl
end
