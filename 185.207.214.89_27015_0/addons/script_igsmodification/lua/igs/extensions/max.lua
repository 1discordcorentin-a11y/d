-- oink.industries
-- lua source: addons/script_igsmodification/lua/igs/extensions/max.lua
local STORE_ITEM = FindMetaTable("IGSItem")

-- Âîçâîëÿåò íàñòðîèòü ìàêñèìàëüíîå êîëè÷åñòâî ÏÎÊÓÏÎÊ îäíîãî ïðåäìåòà
-- Ðàáîòàåò òîëüêî äëÿ îäíîãî ñåðâåðà, íåçàâèñèìî îò òîãî, óêàçàí ëè bGlobal
function STORE_ITEM:SetMaxPurchases(iLimit)
	return self:SetMeta("purchasesLimit", iLimit)
end

if CLIENT then return end

local function bibKey(pl,ITEM)
	return "igs:purchases:" .. pl:UniqueID() .. ":" .. ITEM:UID()
end

util.AddNetworkString("IGS_PurchasesRequest")
util.AddNetworkString("IGS_PurchasesSync")
local nextReqAt = {}
net.Receive("IGS_PurchasesRequest", function(_, pl)
	if not IsValid(pl) then return end

	local ct = CurTime()
	if (nextReqAt[pl] or 0) > ct then return end
	nextReqAt[pl] = ct + 1.5

	local wantCount = net.ReadUInt(8)
	local want = {}
	for i = 1, wantCount do
		want[i] = net.ReadString()
	end

	local src = pl.igslimits or {}
	local list = {}

	if wantCount > 0 then
		for _, uid in ipairs(want) do
			list[uid] = true
		end
	else
		for uid in pairs(src) do
			list[uid] = true
		end
	end

	local data = {}
	for uid in pairs(list) do
		data[uid] = bib.getNum(bibKey(pl, IGS.GetItemByUID(uid)), 0)
	end

	net.Start("IGS_PurchasesSync")
		net.WriteEntity(pl)
		net.WriteUInt(table.Count(data), 12)
		for uid, num in pairs(data) do
			net.WriteString(uid)
			net.WriteUInt(num, 32)
		end
	net.Send(pl)
end)


hook.Add("IGS.CanPlayerBuyItem", "purchasesLimit", function(pl, ITEM) -- bGlobal
	local limit = ITEM:GetMeta("purchasesLimit")
	local locallimit = pl.igslimits[ITEM:UID()]
	if (locallimit and bib.getNum(bibKey(pl, ITEM),0) >= locallimit) then
		return false, "Сейчас этот предмет можно купить только " .. locallimit .. " раз(а), чтобы купить больше - повышайте уровень"
	end
	if (limit and bib.getNum(bibKey(pl, ITEM),0) >= limit) then
		return false, "Этот предмет можно купить только " .. limit .. " раз(а)"
	end
end)

hook.Add("IGS.PlayerPurchasedItem", "purchasesLimit", function(pl, ITEM) -- bGlobal, iID
	local limit = ITEM:GetMeta("purchasesLimit")
	if limit then
		local key = bibKey(pl, ITEM)
		bib.setNum(key, bib.getNum(key,0) + 1)
		IGS.Notify(pl, "Вы купили " .. ITEM:Name() .. " " .. bib.getNum(key,0) .. " раз из " .. limit)
	end
end)


//hook.Add('PlayerSpawnProp', 'proplimit_donate', function(ply)
//	local prop10 = ply:HasPurchase('10proplimit')
//	local prop50 = ply:HasPurchase('50proplimit')
//	local lim = ply:GetCount('props')
//
//
//
//	if (prop10 or false) or (prop50 or false) then
//		print(prop10)
//		local max = 100 + ((prop10 or 0) * 10) + ((prop50 or 0) * 50)
//		if (lim >= max) and (lim ) < 600 then
//			DarkRP.notify(ply, 4, 5, 'Ты достиг лимита пропов ('..lim ..'/'..max..')')
//			return false
//		else
//			return true
//		end
//	end
//	
//	if lim >= 100 then
//		DarkRP.notify(ply, 4, 5, 'Ты достиг лимита пропов ('..lim ..'/100)')
//		DarkRP.notify(ply, 0, 3, 'Увеличить лимит можно в /donate')
//		return false
//	end
//end)
