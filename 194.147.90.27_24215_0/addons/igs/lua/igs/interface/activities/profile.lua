-- oink.industries
-- lua source: addons/igs/lua/igs/interface/activities/profile.lua




local LP
hook.Add("IGS.CatchActivities","profile",function(activity,sidebar)
LP=LP||LocalPlayer()

local bg=sidebar:AddPage("Информация профиля")
local ava_bg=uigs.Create("Panel",function(self)
local y=5


 local sw=bg.side:GetWide()
local margin=(sw - 184)/ 2
 uigs.Create("AvatarImage",function(ava)
ava:SetSize(184,184)
ava:SetPos(margin,y)
ava:SetPlayer(LP,184)

y=y+184
 end,self)


uigs.Create("DLabel",function(nick)
nick:SetSize(sw,24)
nick:SetPos(0,y)
nick:SetFont("igs.24")
nick:SetTextColor(IGS.col.HIGHLIGHTING)
nick:SetText(LP:Nick())
nick:SetContentAlignment(5)

y=y+nick:GetTall()
end,self)


uigs.Create("DLabel",function(sid)
sid:SetSize(sw,18)
sid:SetPos(0,y)
sid:SetFont("igs.18")
sid:SetTextColor(IGS.col.TEXT_SOFT)
sid:SetText("(".. LP:SteamID().. ")")
sid:SetContentAlignment(5)

y=y+sid:GetTall()+10
 end,self)

function self:AddRow(sName,sVal)
local row_bg=uigs.Create("Panel",self)
row_bg:SetSize(sw,20)
row_bg:SetPos(0,y)


local n=uigs.Create("DLabel",function(name)
name:SetSize(80,row_bg:GetTall())
name:SetPos(0,0)
name:SetFont("igs.17")
name:SetTextColor(IGS.col.TEXT_SOFT)
name:SetText(sName)
name:SetContentAlignment(6)
end,row_bg)


for i,line in ipairs(string.Wrap("igs.18",sVal,sw - n:GetWide()- 5))do
 uigs.Create("DLabel",function(val)
val:SetSize(sw - n:GetWide()- 5,n:GetTall())
val:SetPos(n:GetWide()+5,(i - 1)*val:GetTall())
val:SetFont("igs.18")
val:SetTextColor(IGS.col.TEXT_HARD)
val:SetText(line)

y=y+val:GetTall()
row_bg:SetTall(row_bg:GetTall()+val:GetTall())
end,row_bg)
end

 self:SetTall(y+5)
end

 self:SetTall(y+5)
end)

local lvl=IGS.PlayerLVL(LP)
local mybal=LP:IGSFunds()
local next_lvl=!lvl&&IGS.LVL.MAP[1]||lvl:GetNext()

ava_bg:AddRow("Статус",lvl&&lvl:Name()||"Никто :(")
if next_lvl then
 local next_desc=next_lvl:Description()

ava_bg:AddRow("След. статус",next_lvl:Name()..(next_desc&&("\n\n%s"):format(next_desc)||""))
ava_bg:AddRow("Нужно",IGS.SignPrice(next_lvl:Cost()- IGS.TotalTransaction(LP)))
end

 bg.side:AddItem(ava_bg)




uigs.Create("igs_table",function(pnl)
pnl:Dock(FILL)
pnl:DockMargin(5,5,5,5)

pnl:SetTitle("Транзакции")

local multisv=IGS.SERVERS.TOTAL>1
 if multisv then
 pnl:AddColumn("Сервер",100)
else
 pnl:AddColumn("#",40)
end

 pnl:AddColumn("Сумма",60)
pnl:AddColumn("Баланс",60)
pnl:AddColumn("Действие")
pnl:AddColumn("Дата",130)


IGS.GetMyTransactions(function(dat)
if!IsValid(pnl)then return end

 local bit_num_limit=2^IGS.BIT_TX - 1
 if#dat==bit_num_limit then
 pnl:SetTitle("Последние ".. bit_num_limit .. " транзакций")
end

 for i,v in ipairs(dat)do
 v.note=v.note||"-"

local function name_or_uid(sUid)
local ITEM=IGS.GetItemByUID(sUid)
return ITEM.isnull&&sUid||ITEM:Name()
end


 local note=
v.note:StartsWith("P: ")&&name_or_uid(v.note:sub(4))||
v.note:StartsWith("A: ")&&("Пополнение счета (".. v.note:sub(4).. ")")||
v.note:StartsWith("C: ")&&("Купон ".. v.note:sub(4,13).. "...")||
v.note

 pnl:AddLine(

multisv&&IGS.ServerName(v.server)||#dat - i+1,
v.sum,
math.Truncate(mybal,2),
note,
IGS.TimestampToDate(v.date,true)
):SetTooltip(("%s\n\nID транзакции в системе: %i%s"):format(
note,
v.id,
note~=v.note&&("\nОригинальная отметка: ".. v.note)||""
))

mybal=mybal - v.sum
 end

 local spent=IGS.isUser(LP)&&(IGS.TotalTransaction(LP)- mybal)||0

 local first=dat[#dat]
ava_bg:AddRow("## Операций",#dat .. " шт.")
ava_bg:AddRow("∑ Операций",IGS.SignPrice(spent))
ava_bg:AddRow("1 Операция",first&&IGS.TimestampToDate(first.date)||"Не было")

IGS.AddButton(bg.side,"Активировать купон",IGS.WIN.ActivateCoupon)

bg.side:AddItem(uigs.Create("Panel",function(s)
s:SetTall(5)
end))

end)
end,bg)

activity:AddTab("Профиль",bg,"materials/icons/fa32/user.png")
end)
