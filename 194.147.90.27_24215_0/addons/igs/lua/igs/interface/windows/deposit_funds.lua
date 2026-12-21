-- oink.industries
-- lua source: addons/igs/lua/igs/interface/windows/deposit_funds.lua
local function niceSum(i,iFallback)
return math.Truncate(tonumber(i)||iFallback,2)
end

local m
function IGS.WIN.Deposit(iRealSum)
if IsValid(m)then return end
 iRealSum=tonumber(iRealSum)

surface.PlaySound("ambient/weather/rain_drip1.wav")
hook.Run("IGS.OnDepositWinOpen",iRealSum)

local realSum=math.max(IGS.GetMinCharge(),niceSum(iRealSum,0))

m=uigs.Create("igs_frame",function(self)
self:SetSize(450,400)



self:SetTitle("Автодонат")


self:MakePopup()
self:Center()




uigs.Create("DLabel",function(real)
real:SetSize(450,25)
real:SetPos(0,self:GetTitleHeight())
real:SetText("Введите ниже сумму пополнения счета")
real:SetFont("igs.22")
real:SetTextColor(IGS.col.HIGHLIGHTING)
real:SetContentAlignment(2)
end,self)

self.real_m=uigs.Create("DTextEntry",self)
self.real_m:SetPos(10,50)
self.real_m:SetSize(450 - 10 - 10,30)
self.real_m:SetNumeric(true)
self.real_m.Think=function(s)
local sum=tonumber(s:GetValue())
self.purchase:SetText("Пополнить счет на ".. niceSum(sum,0).. " руб")
self.purchase:SetActive(sum&&sum>0)
end
 self.real_m:SetValue(realSum)
self.real_m:OnChange()

self.purchase=uigs.Create("igs_button",function(p)
local _,ry=self.real_m:GetPos()

p:SetSize(400,40)
p:SetActive(true)
p:SetPos((self:GetWide()- p:GetWide())/ 2,ry+self.real_m:GetTall()+10)

p.DoClick=function()
local want_money=niceSum(self.real_m:GetValue())
if!want_money then
 self.log:AddRecord("Указана некорректная сумма пополнения",false)
return

 elseif want_money<realSum then
 self.log:AddRecord("Минимальная сумма пополнения ".. PL_MONEY(realSum),false)
return
 end

 self.log:AddRecord("Запрос цифровой подписи запроса от сервера...")

IGS.GetPaymentURL(want_money,function(url)
IGS.OpenURL(url)
if!IsValid(self)then return end
 self.log:AddRecord("Подпись получена. начинаем процесс оплаты")

timer.Simple(.7,function()
self.log:AddRecord("Счет пополнится моментально или после перезахода")
end)
end)
end
 end,self)






self.log=uigs.Create("igs_scroll",function(log)
log:SetSize(250,200)
log:SetPos(10,self:GetTall()- log:GetTall()- 10)

function log:AddRecord(text,pay)
local col=
(pay==true&&IGS.col.LOG_SUCCESS)||
(pay==false&&IGS.col.LOG_ERROR)||IGS.col.LOG_NORMAL


 if pay||pay==false then
 self:GetParent():RequestFocus()
self:GetParent():MakePopup()
end

 return log:AddItem(uigs.Create("Panel",function(bg)
text="> ".. os.date("%H:%M:%S",os.time()).. "\n".. text

 local y=2
 for i,line in ipairs(string.Wrap("igs.18",text,log:GetWide()- 0 - 0))do
 uigs.Create("DLabel",function(l)
l:SetPos(0,y)
l:SetText(line)
l:SetFont("igs.18")
l:SizeToContents()
l:SetTextColor(i==1&&IGS.col.HIGHLIGHTING||col)


y=y+l:GetTall()
end,bg)
end

 bg:SetTall(y+2)
log:ScrollTo(log:GetCanvas():GetTall())
end,log))
end
 end,self)

local log_t=uigs.Create("DLabel",function(log_title)
local log_x,log_y=self.log:GetPos()

log_title:SetSize(self.log:GetWide(),22)
log_title:SetPos(log_x,log_y - log_title:GetTall())
log_title:SetText("Лог операций")
log_title:SetTextColor(IGS.col.HIGHLIGHTING)
log_title:SetFont("igs.22")
log_title:SetContentAlignment(1)
end,self)


local _,log_t_y=log_t:GetPos()
uigs.Create("DPanel",function(line)
line:SetPos(10,log_t_y - 2 - 10)
line:SetSize(self:GetWide()- line:GetPos()*2,2)
line.Paint=function(s,w,h)
draw.RoundedBox(0,0,0,w,h,IGS.col.SOFT_LINE)
end
 end,self)


uigs.Create("igs_button",function(btn)
local _,log_y=self.log:GetPos()

btn:SetSize(170,30)
btn:SetPos(self:GetWide()- 10 - btn:GetWide(),log_y - 20)
btn:SetText("Активировать купон")
btn.DoClick=function()
IGS.WIN.ActivateCoupon()
end
 end,self)













local function log(delay,text,status)
timer.Simple(delay,function()
if!IsValid(self.log)then return end
 self.log:AddRecord(text,status)
end)
end

 log(0,"Открыт диалог пополнения счета",nil)
log(math.random(3),"Соединение установлено!",true)
log(math.random(20,40),"Деньги будут зачислены мгновенно и автоматически",nil)
end)

return m
end


hook.Add("IGS.PaymentStatusUpdated","UpdatePaymentStatus",function(dat)
local text=
dat.method=="check"&&("Проверка возможности платежа через ".. dat.paymentType)||
dat.method=="pay"&&("Начислено ".. PL_MONEY(dat.orderSum))||
dat.method=="error"&&("Ошибка пополнения счета: ".. dat.errorMessage)||
"С сервера пришел неизвестный метод ".. tostring(dat.method).. " и возникла ошибка"

if!IsValid(m)then
 IGS.ShowNotify(text,"Обновление статуса платежа")
return
 end

 local pay=nil
 if dat.method=="pay"then
 pay=true
 elseif dat.method=="error"then
 pay=false
 end

 m.log:AddRecord(text,pay)
end)
