-- oink.industries
-- lua source: addons/igs/lua/igs/utils/ut_sh.lua

local PLAYER=FindMetaTable("Player")

function PLAYER:IGSFunds()
return self:GetIGSVar("igs_balance")||0
end

function PLAYER:HasPurchase(sUID)
return IGS.PlayerPurchases(self)[sUID]
end




function IGS.PlayerHasOneOf(pl,tItems)
if!tItems then return end

 for _,ITEM in ipairs(tItems)do
 if pl:HasPurchase(ITEM:UID())then
 return ITEM
 end
 end

 return false
end

function IGS.isUser(pl)
return pl:GetIGSVar("igs_balance")~=nil
end



function IGS.CanAfford(pl,sum,assert)
if sum>=0&&pl:IGSFunds()- sum>=0 then
 return true
 end

 if!assert then
 return false
 end

 if isfunction(assert)then
 assert()
else


 do
 IGS.WIN.Deposit(sum)
end
 end

 return false
end



function IGS.PlayerPurchases(pl)
return CLIENT&&(pl:GetIGSVar("igs_purchases")||{})||pl:GetVar("igs_purchases",{})
end



function IGS.TotalTransaction(pl)
return pl:GetIGSVar("igs_total_transactions")||0
end


function IGS.PlayerLVL(pl)
return pl:GetIGSVar("igs_lvl")
end



function IGS.GetMinCharge()
return 10
end


function IGS.IsLoaded()
return IGS.SERVERS:ID()&&!GetGlobalBool("IGS_DISABLED")
end




local terms={
[1]="бесконечно",
[2]="единоразово",
[3]="%s"
}

function IGS.TermType(term)
return
!term&&1||
term==0&&2||
term&&3
end

function IGS.TermToStr(term)
return terms[ IGS.TermType(term)]:format(term&&PL_DAYS(term))
end

function IGS.TimestampToDate(ts,bShowFull)
if!ts then return end
 return os.date(bShowFull&&IGS.C.DATE_FORMAT||IGS.C.DATE_FORMAT_SHORT,ts)
end


function IGS.FormItemInfo(ITEM,pl)
return{
["Категория"]=ITEM:Category(),
["Действует"]=IGS.TermToStr(ITEM:Term()),
["Цена"]=PL_MONEY(ITEM:GetPrice(pl)),
["Без скидки"]=ITEM.discounted_from&&PL_MONEY(ITEM.discounted_from)||nil,
["Покупки стакаются"]=ITEM:IsStackable()&&"да"||"нет",
}
end





function IGS.prints(...)
local base_color=color_white
 local highlight_color=Color(50,50,255)

local input={...}
if!input[1]then input[1]=highlight_color end
 if istable(input[2])then base_color=input[2]table.remove(input,2)end
 if istable(input[1])then highlight_color=input[1]table.remove(input,1)end

 local output={}

for i,psc in ipairs(input)do
 output[#output+1]=(i%2==0)&&highlight_color||base_color
 output[#output+1]=psc
 end

 output[#output+1]="\n"
MsgC(Color(50,200,255),"[IGS] ",unpack(output))
end

function IGS.SignPrice(iPrice)
return math.Truncate(tonumber(iPrice)||-1,2).. " ".. IGS.C.CURRENCY_SIGN
end

PL_MONEY=PLUR(IGS.C.CurrencyPlurals)
PL_DAYS=PLUR({"день","дня","дней"})
