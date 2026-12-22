-- oink.industries
-- lua source: addons/vg_addons/lua/vg/addons/f4/jobs/jobslist_cl.lua
if not GAMEMODE then return end

function rp.GetJobModel(index)
	local job = rp.teams[index]
	if isstring(job.model) then
		return job.model
	end
	local index = cvar.GetValue('TeamModel' .. job.name)
	if isnumber(index) and job.model[index] then
		return job.model[index]
	end
	return job.model[1]
end
function rp.SetJobModel(index, modelIndex)
	local job = rp.teams[index]
	cvar.SetValue('TeamModel' .. job.name, modelIndex)
end

local f = {Personal = false}

local categoryOrder = {
    ['Мирные профессии'] = 1,
    ['Граждане/Другие'] = 1,
    ['Криминальные профессии'] = 2,
    ['Правительство'] = 3,
    ['Тени'] = 4,
    ['Администрирование'] = 5,
    ['Крафтовые профессии'] = 7,
}

function f:Init()
    self.JobList = ui.Create('ui_listview', self)
    self.JobList:SetSpacing(1)
    self.JobPreview = ui.Create('vg.f4.jobinfo', self)
    self.JobPreview:SetJob(LocalPlayer():Team())
    self:AddTeams()
end

function f:AddTeams(g, h)
    local i = {}

    for j, k in ipairs(h or rp.teams) do
        local personal = string.find(k.customCheckInfo or '', 'Личная', 1, true) ~= nil or string.find(k.customCheckInfo or '', 'ЛИЧНАЯ', 1, true) ~= nil

        if not k.hidden and k.team ~= TEAM_BANNED and personal == (self.Personal == true) then
            local l = k.customCheckInfo == 'КРАФТ' and 'Крафтовые профессии' or k.category or 'Граждане/Другие'

            if not i[l] then
                i[l] = {}
            end

            i[l][#i[l] + 1] = k
        end
    end

    local categories = table.GetKeys(i)
    table.sort(categories, function(a, b)
        local left, right = categoryOrder[a] or 6, categoryOrder[b] or 6
        if left == right then return a < b end
        return left < right
    end)

    for _, l in ipairs(categories) do
        local m = i[l]
        self.JobList:AddSpacer(l)
        local n = ui.Create('Panel', self)

        function n:PerformLayout(o, p)
            local q, r = 0, 1
            local s, t = o / 3 - 1, 100
            local u = 1

            for j, k in ipairs(self:GetChildren()) do
                if u > 3 then
                    q = 0
                    r = r + t + 1
                    u = 1
                end

                k:SetPos(q, r)
                k:SetSize(s, t)
                q = q + s + 1
                u = u + 1
            end
        end

        for v, w in ipairs(m) do
            self:AddJob(w, n)
        end

        n:SetTall(math.ceil(#m / 3) * 101)
        self.JobList:AddItem(n)
    end
end

local x = WebMaterial('sup/gui/generic/vip.png', 'smooth')
local y = WebMaterial('sup/gui/generic/clock.png', 'smooth')
local z = vg.color('FFD43B', 50)

function f:AddJob(w, n)
    local A = ui.Create('vg.f4.modelbutton', n)
    A:SetDoubleClickingEnabled(false)
    A:SetModel(rp.GetJobModel(w.team))
    local craft = w.customCheckInfo == 'КРАФТ'
    A:SetTopText(w.name .. (craft and ' (крафт)' or ''))

    if w.team == LocalPlayer():Team() then
        A:SetBottomText('Текущая Работа')
    else
        local B = isfunction(w.max) and w.max(w) or w.max
        A:SetBottomText(B == 0 and '∞' or #team.GetPlayers(w.team) .. '/' .. B)
    end

    A:SetHoverText('Выбрать')
    local C = craft and Color(250, 197, 103) or w.color:Copy()
    if craft then A.TextColor = Color(29, 28, 26) end
    C.a = 125
    A:SetColor(C)
    local D = w.team == LocalPlayer():Team()

    if D then
        A:SetActive(D)
        self.Selected = A
    end

    A._PaintOver = A.PaintOver

    A.PaintOver = function(E, o, p)
        local F, G = LocalPlayer():IsVIP(), LocalPlayer():GetPlayTime()

        if w.vip and not LocalPlayer():IsVIP() then
            surface.SetDrawColor(z:Unpack())
            surface.SetMaterial(x)
            surface.DrawTexturedRect(5, p * 0.5 - 16, 32, 32)
        end

        if w.playtime and w.playtime > G and not F then
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(y)
            surface.DrawTexturedRect(5, p * 0.5 - 16, 32, 32)
        end

        E._PaintOver(E, o, p)
    end

    A.DoClick = function(E)
        if IsValid(self.Selected) then
            self.Selected:SetActive(false)
        end

        E:SetActive(true)
        self.Selected = E
        self.JobPreview:SetJob(w.team)

        if self.DoClick then
            self.JobPreview.DoClick = self.DoClick
        end

        if self.DoubleClick and self.DoubleClick > CurTime() then
            if self.JobPreview.DoClick then
                self.JobPreview.DoClick(self.JobPreview)
            else
                self.JobPreview.ChangeJob.DoClick(self.JobPreview.ChangeJob)
            end
        end

        self.DoubleClick = CurTime() + 0.5
    end

    return A
end

function f:PerformLayout(o, p)
    if not IsValid(self.JobPreview) then return end

    self.JobList:SetPos(5, 5)
    self.JobList:SetSize(o * 0.5 - 7.5, p - 10)
    self.JobPreview:SetPos(o * 0.5 + 2.5, 5)
    self.JobPreview:SetSize(o * 0.5 - 7.5, p - 10)
end

local personal = table.Copy(f)
function personal:Init()
    self.Personal = true
    f.Init(self)
end

vgui.Register('vg.f4.jobslist', f, 'Panel')
vgui.Register('vg.f4.personaljobslist', personal, 'Panel')

