-- oink.industries
-- lua source: addons/outfitter_choose_your_player_model_160/lua/outfitter/ui.lua
local Tag='outfitter'
local NTag = 'OF'

module(Tag,package.seeall)

local GENERIC = "ui/buttonclick.wav"

local NOUI=OUTFITTER_NO_UI

function SOUND(s,force)
	if NOUI or (not force and not CanPlaySounds()) then return end
	surface.PlaySound(s)
end


local mounting
local _mounting
hook.Add('DrawOverlay',Tag,function()
	if not _mounting and not mounting then return end

	if _mounting == true or mounting then _mounting = RealTime() + .5 return end
	if _mounting < RealTime() then _mounting = false end

	local sw,sh = ScrW(),ScrH()
	surface.SetTextColor(255,255,255,255)
	surface.SetFont"closecaption_normal"
	local txt = "ЗАГРУЗКА КОСТЮМА..."
	local tw, th = surface.GetTextSize(txt)
	local bw,bh =	tw + 24*2,
					th + 8*2
	local bx,by = 	sw*.5 - bw*.5,
					sh*.2 - bh*.9
	local tx,ty = 	bx + bw*.5 - tw*.5,
					by + bh*.5 - th*.5
					
	-- Анимированное неоновое свечение (блики)
	local glowAlpha = 150 + math.sin(RealTime() * 5) * 105
	draw.RoundedBox(8, bx - 2, by - 2, bw + 4, bh + 4, Color(0, 200, 255, glowAlpha * 0.15))
	draw.RoundedBox(8, bx - 1, by - 1, bw + 2, bh + 2, Color(0, 200, 255, glowAlpha * 0.4))
	
	-- Основной фон
	draw.RoundedBox(8, bx, by, bw, bh, Color(20, 20, 25, 245))
	
	-- Неоновая рамка
	surface.SetDrawColor(0, 200, 255, 255)
	-- surface.DrawOutlinedRect не закругляет края, используем линии поверх бокса для жесткого контура, 
	-- либо оставляем glow-эффект основным. Glow-эффекта с закруглениями достаточно для профи-уровня.
	
	surface.SetTextPos(tx,ty)
	surface.DrawText(txt)
end)


function UIMounting(yes)
	
	dbg("UIMounting",yes)
	
	if yes then
		_mounting = true
		if mounting then return end
		notification.AddProgress( Tag,
			"(ВНИМАНИЕ: ЛАГИ) Монтирование костюма Outfitter!" )
		SOUND( GENERIC )
	else
		if not mounting then return end
		timer.Simple(1,function()
			
			if mounting then return end
			
			notification.Kill( Tag )
		end)
		notification.AddProgress( Tag, "Костюм смонтирован!" )
		SOUND "garrysmod/content_downloaded.wav"
	end
	mounting = yes
end

function UIFullupdate()
	notification.AddLegacy( "Обновление состояния игрока...", NOTIFY_ERROR, 4 )
	SOUND'items/cart_explode_trigger.wav'
end

function UIOnEnforce(pl)
	--TODO: exists check. alt: ambient/alarms/warningbell1.wav
	if CanPlaySounds() then
		pl:EmitSound'items/powerup_pickup_agility.wav'
	end
end

local fstatus = {}
function SetUIFetching(wsid,is,FR,force)
	local ID=Tag..wsid
	local canDlNotify = force or CanDownloadNotification()
	
	if is then
		local title = fstatus[wsid]
		if title then return end
		title = true
		fstatus[wsid] = title
		if canDlNotify then
			notification.AddProgress( ID, "Загрузка "..wsid )
		end
		SOUND( 'ui/hint.wav' )

		co(function()
			local fileinfo = co_steamworks_FileInfo(wsid)
			
			if not fileinfo then return end
			local name = fileinfo.title
			if not name then return end
			
			co.waittick()
			co.waittick()
			local title2 = fstatus[wsid]
			
			if not title2 or title2~=title then return end
			fstatus[wsid] = name
			if canDlNotify then
				notification.AddProgress( ID, name..' (Загрузка)' )
			end
			--TODO: Timeout?
		end)

	else
		local title = fstatus[wsid] fstatus[wsid] = false
		if not title then return end
		local _title = title
		title = title~=true and title or wsid
		if canDlNotify then
			notification.AddProgress( ID, title.." ("..(FR and tostring(FR) or "Завершено")..")" )
		end
		co(function()
			co.sleep(FR and 4 or 1.5)
			
			local status = fstatus[wsid]
			
			if status then return end
			
			notification.Kill( ID )
		end)
		
	end
end



local function Command(com,v1)
	com = com:lower()
	
	if NOUI then return end
	
	if com=="outfit" or com=="otufit" or com=="oufit" or com=="fouti" then
		local n = v1 and tonumber(v1:Trim())
		v1=v1 and v1:lower():Trim()
		
		if not n and v1 then
			n = UrlToWorkshopID(tostring(v1))
			if n then
				n=tonumber(n)
			end
		end
		
		dbg("outfitcmd",v1,n)
		if n then
			UIChangeModelToID(n)
			
		elseif v1 == "apply" or v1=='aply' or v1=='a' or v1 == "send" or v1=='snd' or v1=='s'  then
			UIBroadcastMyOutfit()
		elseif v1 == "cancel" or v1=='c' or v1=='canecl'  or v1=='d'  or v1=='del'  or v1=='delete' or v1=='remove' then
			UICancelAll()
		elseif v1 == "autowear" or v1== "save" then
			SetAutowear()
		elseif v1 == "fixanims" then
			FixLocalPlayerAnimations(true)
		elseif v1 == "fullupdate" then
			Fullupdate()
		else
			GUIOpen()
			--UIError"Неверная команда"
		end
		return true
		
	elseif com==Tag or com=='outfiter'  or com=='oufiter'  or com=='oufitr' or com=='utfitter' or com=='utfiter' then
		local n = v1 and tonumber(v1)
		if not n and v1 then
			n = UrlToWorkshopID(tostring(v1))
			if n then
				n=tonumber(n)
			end
		end
		if n then
			UIChoseWorkshop(n)
		elseif v1 == "fixanims" then
			FixLocalPlayerAnimations(true)
		elseif v1 == "fullupdate" then
			Fullupdate()
		elseif v1 and v1:len()>0 then
			GUIWantChangeModel(v1)
		else
			GUIOpen()
		end
		return true
	end
end


concommand.Add(Tag..'_cmd',function(_,_,args,line)
	if not line then
		chat.AddText("[Outfitter] Что-то мешает работе concommand (устаревший аддон?)")
		line=args[1]
	end
	if line:find"https?:$" then
		MsgC(Color(0,255,255,255),'Неверное использование! ',Color(200,200,255,255),'Возьмите URL в кавычки. Пример: outfitter "https://steamcommunity.com/sharedfiles/filedetails/?id=1234"\n')
		return
	end
	if args and args[1]then
		local n = UrlToWorkshopID(line)
		if n then
			args={n}
		end
	end
	Command('outfit',unpack(args))
end)

concommand.Add(Tag,function(_,_,args,line)
	if not line then
		chat.AddText("[Outfitter] Что-то мешает работе concommand (устаревший аддон?)")
		line=args[1]
	end
	if line:find"https?:$" then
		MsgC(Color(0,255,255,255),'Неверное использование! ',Color(200,200,255,255),'Возьмите URL в кавычки. Пример: outfitter "https://steamcommunity.com/sharedfiles/filedetails/?id=1234"\n')
		return
	end
	if args and args[1]then
		local n = UrlToWorkshopID(line)
		if n then
			args={n}
		end
	end
	
	Command(Tag,unpack(args))
end)

hook.Add("ChatCommand",Tag,function(com,v1)
	return Command(com,v1)
end)

concommand.Add("outfitter_bodygroups_list",function(pl,_,_,mdl)
	if not mdl or mdl:Trim()=="" then
		mdl = pl:GetModel()
	end
	
	MsgN("Список бодигрупп для ",mdl)
	local ok,mdl = pcall(mdlinspect.Open,mdl)
	if not ok then print(mdl) return end
	
	local t = mdl:BodyParts()
	MsgN"================"
	local found
	for i,dat in next,t do
		found=true
		if dat.nummodels and dat.nummodels>1 then
			Msg(' '..tostring(dat.nummodels)..' групп  |  ')
			print(dat.name)
		else
			Msg(' Нет групп |  ')
			print(dat.name)
		end
		
	end
	if not found then print"Нет бодигрупп??" end
	MsgN"================"
end)

concommand.Add("outfitter_skin_set",function(pl,cmd,args,line)
	n = tonumber(args[1] or 1) or 1
	RequestSkin(n)
	pl.outfitter_skin = n
end)


concommand.Add("outfitter_bodygroups_set",function(pl,cmd,args,line)
	if not line then
		chat.AddText("[Outfitter] Что-то мешает работе concommand (устаревший аддон?)")
		line=args[1]
	end
	if line:Trim()=="" then 
		print("Использование: outfitter_bodygroups_set HeadAttachment=0,Backpack=2,Shorts=1")
		return
	end
	
	local t={}
	for entry in line:gmatch'[^%,]+' do
		local k,v = entry:match'([^%="]+)%=(%d%d?)' --TODO: parse a-z
		if k then
			t[k]=tonumber(v)
		end
	end
	
	local mdl = mdlinspect.Open(pl:GetModel())
	local bodyparts = mdl:BodyParts()
	local bp = mdlinspect.BodyPartBuilder(bodyparts,0)

	print(table.ToString(t))

	pl.outfitter_bodygroups = {}
	--pl.outfitter_skin = 1

	for k,v in next,t do
		local ok,a,b,c = bp:Set(k,v)

		if ok then
			pl.outfitter_bodygroups[k] = v
		else
			Msg("[Set Bodygroup] Ошибка установки ",k,": ")print(b)
		end
	end

	pl:SetBodyGroupData(bp:GetValue())
end)


CWHITE = Color(255,255,255,255)
CBLACK = Color(0,0,0,0)
local ns = 0
function UIError(...)
	dbgn(2,...)
	local t= {Color(255,50,50),'[Outfitter ОШИБКА] ',CWHITE,...}
	local now = RealTime()
	if ns<now then
		ns=now + 1
		SOUND("common/warning.wav")
	end
	local t2={}
	for i=1,select('#',...) do
		local v=select(i,...)
		v=tostring(v) or "нет значения"
		t2[i]=v
	end
	local str = table.concat(t2,' ')
	
	notification.AddLegacy( str, NOTIFY_ERROR, 4 )
	chat.AddText(CWHITE,unpack(t))
end

local ns = 0
function UIMsg(...)
	local t= {Color(0,255,255),'[Outfitter] ',CWHITE,...}
	local now = RealTime()
	if ns<now then
		ns=now + 1
		SOUND("weapons/grenade/tick1.wav")
	end
	chat.AddText(unpack(t))
end

local mdllist
local handslist
local chosen_download_info
local tried_mounting
local mount_path
local chosen_mdl
local mdllist_extra
function UIGetMDLList()
	return mdllist
end

function UIGetMDLListExtra()
	return mdllist_extra
end

function UITriedMounting()
	return tried_mounting
end
function UIGetChosenMDL()
	return chosen_mdl
end
function UIGetWSID()
	return tonumber(chosen_download_info)
end
function UIGetDownloadInfo()
	return not tonumber(chosen_download_info) and chosen_download_info
end

function UIGetDownloadInfoX()
	return chosen_download_info
end

function UICancelAll()
	UIMsg"Сброс всех настроек..."
	
	mdllist = nil
	mdllist_extra = nil
	chosen_download_info = nil
	mount_path = nil
	tried_mounting = nil
	chosen_mdl = nil
	
	RemoveOutfit()
	EnforceHands()
	UIClearBodyGroupData()
	UIClearSkin()
end

function UIClearBodyGroupData()
	LocalPlayer():SetBodyGroupData(0)
end
function UIClearSkin()
	LocalPlayer().outfitter_skin = 1
	RequestSkin(1)
end

function UIBroadcastMyOutfit()
	 
	local mdl,wsid = BroadcastMyOutfit()
	if mdl then
		SOUND"ui/item_robot_arm_pickup.wav"
	else
		SOUND"ui/item_robot_arm_drop.wav"
	end
	return mdl,wsid
end

local relay_opengui
function UIChangeModelToID(n,opengui)

	if co.make(n,opengui) then return end
	
	dbg("UIChangeModelToID",n)
	
	UIClearBodyGroupData()
	UIClearSkin()

	chosen_mdl = nil
	
	if not chosen_download_info then
		if opengui then GUIOpen() end
		return UIError"Сначала напишите !outfit для выбора аддона из мастерской"
	end
	if not mdllist or #mdllist==0 then
		if opengui then GUIOpen() end
		return UIError"Нет моделей для выбора"
	end
	local mdl = mdllist[n]
	if not mdl then
		if opengui then GUIOpen() end
		return UIError"Неверный индекс модели"
	end
	
	assert(mount_path,"mount_path missing for "..tostring(chosen_download_info))
	local ok,err = coMountWS( mount_path )

	if not ok then
		if opengui then GUIOpen() end
		return UIError("Не удалось смонтировать аддон мастерской: "..tostring(err))
	end
	
	assert(mdl.Name)
	
	chosen_mdl = n
	relay_opengui = opengui
	
	-- returns instantly, but should be instant anyway
	OnChangeOutfit(LocalPlayer(),mdl.Name,chosen_download_info)
	dbg("EnforceHands?",ShouldHands(),n,mdllist[2]==nil,handslist,handslist and handslist[1])
	if n==1 and nil==mdllist[2] and handslist and next(handslist)~=nil and ShouldHands() then
		local _,entry = next(handslist)
		EnforceHands(entry.Name)
	else
		EnforceHands()
	end
		
end

local silent_apply_mdl
function UISetSilentApplyModel(mdl)
	silent_apply_mdl = mdl
end
hook.Add("OutfitApply",Tag,function(pl,mdl)
	
	if pl==LocalPlayer() and mdl then
		local opengui = relay_opengui
		relay_opengui=false
		
		if NOUI then return end
		
		notification.AddLegacy( "Костюм успешно применен!", NOTIFY_UNDO, 2 )
		SOUND( GENERIC )
		if silent_apply_mdl ~= mdl then
			UIMsg"Нажмите '!outfit send' или кнопку в меню, чтобы показать костюм всем"
		end
		silent_apply_mdl = nil
		if opengui then
			GUIOpen()
		end
		
	end
end)

function UIChoseWorkshop(wsid,opengui)
	assert(tonumber(wsid))
	
	if co.make(wsid,opengui) then return end
	
	mdllist = nil
	chosen_download_info = nil
	mount_path = nil
	tried_mounting = nil
	chosen_mdl = nil
	
	SetUIFetching(wsid,true)
		co.sleep(.5)
			local path,err,err2 = coFetchWS( wsid ) -- also decompresses
		co.sleep(.2)
	SetUIFetching(wsid,false,not path and (err and tostring(err) or "ОШИБКА?"))
	
	if not path then
		dbg("UIChoseWorkshop",wsid,"FetchWS failed:",err,err2)
		if opengui then GUIOpen() end
		return UIError("Ошибка загрузки мастерской "..wsid..": "..tostring(err~=nil and tostring(err) or GetLastMountErr and GetLastMountErr()))
	end
	co.sleep(.2)
	
	local mdls,extramodelinfos,err = GMAPlayerModels( path )
	--PrintTable(mdls)
	
	if not mdls and extramodelinfos=='notgma' then
		dbgn(2," TestLZMA(",path,") ==", ("%q"):format(file.Read(path,'GAME'):sub(1,14)),TestLZMA(path) )
	end
	if not mdls and extramodelinfos=='notgma' and TestLZMA(path) then
		local newpath,extramodelinfos = coDecompress(path)
		if not newpath then
			if opengui then GUIOpen() end
			return UIError("Ошибка загрузки мастерской "..wsid..": "..tostring(extramodelinfos~=nil and tostring(extramodelinfos) or GetLastMountErr and GetLastMountErr())) 
		end
		path = newpath
		
		-- retry --
		mdls,extramodelinfos,err = GMAPlayerModels( path )
		-----------
	end
	
	
	if not mdls then
		dbge("UIChoseWorkshop",wsid,"GMAPlayerModels failed for:",extramodelinfos,err)
		notification.AddLegacy( '[Outfitter] '..tostring(extramodelinfos=="nomdls" and "не найдены валидные модели" or extramodelinfos), NOTIFY_ERROR, 2 )
		if opengui then GUIOpen() end
		return UIError("Ошибка анализа аддона "..wsid..": "..tostring(extramodelinfos=="nomdls" and "не найдены валидные модели" or extramodelinfos))
	end
	
	local ok,err = GMABlacklist(path)
	if not ok then
		if opengui then GUIOpen() end
		return UIError("КОСТЮМ ЗАБЛОКИРОВАН: "..tostring(err=="oversize vtf" and "Содержит слишком большие текстуры" or err))
	end
	
	if not mdls[1] then
		dbg("UIChoseWorkshop","GMAPlayerModels",wsid,"no valid models!?")
		
		if opengui then GUIOpen() end
		
		UIError("В аддоне мастерской "..wsid.." нет валидных моделей игрока")
		if extramodelinfos and istable(extramodelinfos) and extramodelinfos.discards and next(extramodelinfos.discards) then
			for mdl,dat in next,extramodelinfos.discards or {} do
				mdl = MDLToUI(mdl)
				if dat.error_vvd then
					UIError(mdl,":",tostring(TranslateError(dat.error_vvd)))
				elseif dat.error_player then
					UIError(mdl,":",tostring(TranslateError(dat.error_player)))
				end
			end
		end
		
	end
	
	co.sleep(.2)
	
	if mdls[2] then
		UIMsg("Модели:")
		for k,mdl in next,mdls do
			UIMsg(" "..k..". "..tostring(mdl and MDLToUI(mdl.Name)))
		end
	elseif mdls[1] then
		UIMsg("Получена модель: "..tostring(MDLToUI(mdls[1].Name)))
	end
	
	chosen_download_info = wsid
	mdllist = mdls
	mdllist_extra = extramodelinfos
	handslist = extramodelinfos.hands
	mount_path = path
	
	if mdls[2] then
		UIMsg("Напишите !outfit <номер модели>, чтобы выбрать её")
		if opengui then GUIOpen() end
	else
		UIChangeModelToID(1,opengui)
	end
	

end

function UIChoseHTTPGMA(download_info,opengui)
	if co.make(download_info,opengui) then return end
	assert(not tonumber(download_info))

	mdllist = nil
	chosen_download_info = nil
	mount_path = nil
	tried_mounting = nil
	chosen_mdl = nil
	
	local id = URLFilename(download_info) or "httpgma:"..util.CRC(download_info)

	SetUIFetching(id,true)
		co.sleep(.1)
			local data,err,err2 = coFetchGMA( download_info )
		co.sleep(.1)
	SetUIFetching(id,false,not data and (err and tostring(err) or "ОШИБКА?"))
	if not data then
		dbg("UIChoseHTTPGMA",id,"FetchWS failed:",err,err2)
		if opengui then GUIOpen() end
		return UIError("Ошибка загрузки HTTP аддона "..id..": "..tostring(err~=nil and tostring(err) or GetLastMountErr and GetLastMountErr()))
	end
	co.sleep(.2)
	
	local path = data.path
	local mdls,extramodelinfos,err = GMAPlayerModels( path )
	--PrintTable(mdls)
	
	if not mdls and extramodelinfos=='notgma' then
		dbgn(2," TestLZMA(",path,") ==", ("%q"):format(file.Read(path,'GAME'):sub(1,14)),TestLZMA(path) )
	end
	if not mdls and extramodelinfos=='notgma' and TestLZMA(path) then
		local newpath,extramodelinfos = coDecompress(path)
		if not newpath then
			if opengui then GUIOpen() end
			return UIError("Ошибка распаковки HTTP аддона "..id..": "..tostring(extramodelinfos~=nil and tostring(extramodelinfos) or GetLastMountErr and GetLastMountErr())) 
		end
		path = newpath
		
		-- retry --
		mdls,extramodelinfos,err = GMAPlayerModels( path )
		-----------
	end
	
	
	if not mdls then
		dbge("UIChoseHTTPGMA",id,"GMAPlayerModels failed for:",extramodelinfos,err)
		notification.AddLegacy( '[Outfitter] '..tostring(extramodelinfos=="nomdls" and "не найдены валидные модели" or extramodelinfos), NOTIFY_ERROR, 2 )
		if opengui then GUIOpen() end
		return UIError("Ошибка анализа аддона "..id..": "..tostring(extramodelinfos=="nomdls" and "не найдены валидные модели" or extramodelinfos))
	end
	
	local ok,err = GMABlacklist(path)
	if not ok then
		if opengui then GUIOpen() end
		return UIError("КОСТЮМ ЗАБЛОКИРОВАН: "..tostring(err=="oversize vtf" and "Содержит слишком большие текстуры" or err))
	end
	
	if not mdls[1] then
		dbg("UIChoseHTTPGMA","GMAPlayerModels",id,"no valid models!?")
		
		if opengui then GUIOpen() end
		
		UIError("В аддоне "..id.." нет валидных моделей игрока")
		if extramodelinfos and istable(extramodelinfos) and extramodelinfos.discards and next(extramodelinfos.discards) then
			for mdl,dat in next,extramodelinfos.discards or {} do
				mdl = MDLToUI(mdl)
				if dat.error_vvd then
					UIError(mdl,":",tostring(TranslateError(dat.error_vvd)))
				elseif dat.error_player then
					UIError(mdl,":",tostring(TranslateError(dat.error_player)))
				end
			end
		end
		
	end
	
	co.sleep(.2)
	
	if mdls[2] then
		UIMsg("Модели:")
		for k,mdl in next,mdls do
			UIMsg(" "..k..". "..tostring(mdl and MDLToUI(mdl.Name)))
		end
	elseif mdls[1] then
		UIMsg("Получена модель: "..tostring(MDLToUI(mdls[1].Name)))
	end
	
	chosen_download_info = download_info
	mdllist = mdls
	mdllist_extra = extramodelinfos
	handslist = extramodelinfos.hands
	mount_path = path
	
	if mdls[2] then
		UIMsg("Напишите !outfit <номер модели>, чтобы выбрать её")
		if opengui then GUIOpen() end
	else
		UIChangeModelToID(1,opengui)
	end
	

end





-- autowear --



function SetAutowear()
	local pl = LocalPlayer()
	
	local mdl,wsid,skin,bodygroup = pl:OutfitInfo()
	
	local t = {mdl=mdl,wsid=wsid,skin=skin,bodygroup=bodygroup,setbodygroupdata = pl:GetBodyGroupData(),hands = pl.outfitter_hands}
	
	
	if mdl then
		util.SetPData("0",Tag..'_autowear',json.encode(t))
		UIMsg("Авто-надевание ВКЛЮЧЕНО")
	else
		util.RemovePData("0",Tag..'_autowear')
		UIMsg("Авто-надевание ВЫКЛЮЧЕНО")
	end

end

			
local oversized = {}
function coUIOversizeMsg(pl,wsid)

	
	if oversized[wsid] then return end
	oversized[wsid] = true
	
	local fileinfo = co_steamworks_FileInfo(wsid)
	
	local maxsz = outfitter_maxsize:GetFloat()
	maxsz = maxsz*1000*1000
	maxsz = string.NiceSize(maxsz)
	local szstr=""
	if fileinfo and istable(fileinfo) and fileinfo.size then
		szstr = ("(%s) "):format(string.NiceSize(fileinfo.size or 0))
	end
	
	UIMsg("Костюм игрока ",pl,(" слишком велик %sсогласно вашим настройкам лимита (%s) и не был загружен!"):format(szstr,maxsz))

end



-- This is a horrible hack because of forethought was lacking when the rest of the code was made
-- duplicated from two different functions, etc
function coDoAutowear()
	local dat = util.GetPData("0",Tag..'_autowear')
	if not dat or dat=="" or dat=="nil" then return end
	local t = json.decode(dat)
	if not t then return end
	if not t.mdl then return end
	if t.mdl=="" then return end
	
	local mdl,wsid,skin,bodygroup,setbodygroupdata = t.mdl,t.wsid,t.skin,t.bodygroup,t.setbodygroupdata
	local hands = t.hands
	
	if not mdl then return end
	
	dbg("Autowearing",mdl,"from",wsid,"setbodygroupdata=",setbodygroupdata)

	SetUIFetching(wsid,true)
		co.sleep(.5)
			local path,err,err2 = coFetchWS( wsid )
		co.sleep(.2)
	SetUIFetching(wsid,false,not path and (err and tostring(err) or "ОШИБКА?"))
	
	if not path then
		dbg("coDoAutowear",wsid,"FetchWS failed:",err,err2)
		if opengui then GUIOpen() end
		return UIError("Ошибка загрузки мастерской "..wsid..": "..tostring(err~=nil and tostring(err) or GetLastMountErr and GetLastMountErr()))
	end
	co.sleep(.2)

	local mdl_exists = file.Exists(mdl,'GAME')
	local skip_additional_checks = mdl_exists
	if not IsUGCFilePath(path) then
		skip_additional_checks = false
	end
	
	local mdls,extramodelinfos,err
	
	if not skip_additional_checks then		
		mdls,extramodelinfos,err = GMAPlayerModels( path )
		
		if not mdls and extramodelinfos=='notgma' then
			dbgn(2," TestLZMA(",path,") ==", ("%q"):format(file.Read(path,'GAME'):sub(1,14)),TestLZMA(path) )
		end
		if not mdls and extramodelinfos=='notgma' and TestLZMA(path) then
			local newpath,extramodelinfos = coDecompress(path)
			if not newpath then
				if opengui then GUIOpen() end
				return UIError("Ошибка распаковки мастерской "..wsid..": "..tostring(extramodelinfos~=nil and tostring(extramodelinfos) or GetLastMountErr and GetLastMountErr())) 
			end
			path = newpath
			
			-- retry --
			mdls,extramodelinfos,err = GMAPlayerModels( path )
			-----------
		end
		
	
		if not mdls then
			dbge("coDoAutowear",wsid,"GMAPlayerModels failed for:",extramodelinfos,err)
			notification.AddLegacy( '[Outfitter] '..tostring(extramodelinfos=="nomdls" and "не найдены валидные модели" or extramodelinfos), NOTIFY_ERROR, 2 )
			return UIError("Ошибка анализа аддона "..wsid..": "..tostring(extramodelinfos=="nomdls" and "не найдены валидные модели" or extramodelinfos))
		end
		
		local ok,err = GMABlacklist(path)
		if not ok then
			return UIError("КОСТЮМ ЗАБЛОКИРОВАН: "..tostring(err=="oversize vtf" and "Содержит слишком большие текстуры" or err))
		end
		
		if not mdls[1] then
			dbge("coDoAutowear","GMAPlayerModels",wsid,"no models!?")
			return UIError("В аддоне мастерской "..wsid.." нет моделей игрока")
		end
	
	end
	
	co.sleep(.2)
	
	local chosen_download_info = wsid
	local handslist = extramodelinfos and extramodelinfos.hands
	local mount_path = path
	
	if not skip_additional_checks then
		assert(mount_path,"mount_path missing for "..tostring(chosen_download_info))
		local ok,err = coMountWS( mount_path )

		if not ok then
			return UIError("Не удалось смонтировать аддон мастерской: "..tostring(err))
		end
	end
	
	assert(mdl)
	
	UISetSilentApplyModel(mdl)
	
	-- returns instantly, but should be instant anyway
	OnChangeOutfit(LocalPlayer(),mdl,chosen_download_info)
	
	-- cannot enforce hands without crashing at the moment
	dbg("coDoAutowear","EnforceHands",ShouldHands(),next(handslist or {}))
	if next(handslist or {})~=nil and ShouldHands() then
		local _,entry = next(handslist)
		EnforceHands(entry.Name)
	else
		EnforceHands()
	end
	
	--LocalPlayer():SetWantOutfit(mdl,wsid,skin,bodygroup)
	
	if setbodygroupdata and setbodygroupdata~=0 then
		dbg("SetBodyGroupData",setbodygroupdata)
		LocalPlayer():SetBodyGroupData(setbodygroupdata)
	end
	if skin then
		skin = tonumber(skin or 1) or 1
		LocalPlayer().outfitter_skin = skin
		RequestSkin(skin)
	end
	BroadcastMyOutfit()

	return true
end

local warned
function UIWarnDownloadFailures(wsid)
	wsid=tostring(wsid or "0")
	SetUIFetching(wsid,false,"ОШИБКА ТАЙМ-АУТА")
	SOUND("common/warning.wav")
	if not warned then
		warned=true
		chat.AddText(Color(255,100,100,255),"!!! ВНИМАНИЕ !!! ",Color(255,144,144,255),"Возможно, время ожидания загрузки из Workshop истекло (ошибка Steam). Откройте вкладку загрузок в Steam и проверьте, не приостановлено ли обновление GarrysMod, попробуйте возобновить его. Больше информации: https://steamcommunity.com/workshop/filedetails/discussion/882463775/3096727865549498026/ Остальные загрузки не продолжатся, пока это не будет сделано.")
	end	
end
