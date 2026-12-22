-- oink.industries
-- lua source: addons/msd_ui/lua/msd/sh_config.lua
MSD.Config.Language = "fr"
MSD.Config.Rounded = 8
MSD.Config.Blur = false
MSD.Config.Vignette = false
MSD.Config.BgrColor = Color(45, 45, 45)
MSD.Config.MainColor = {
	["p"] = Color(0, 155, 255),
	["r"] = Color(255, 0, 0),
	["rd"] = Color(220, 0, 0),
}

MSD.ConfigContract=MSD.ConfigContract or {}
local R=MSD.ConfigContract
local function core()
	return PP_Core and PP_Core.Critical
end
function R.IsActor(ply,actor)
	local C=core()
	if not C or not IsValid(ply) or not ply:IsPlayer() or not C.ValidActor(actor) then return false end
	if ply:UserID()~=actor.user_id or ply:SteamID64()~=actor.steam_id or not C.SameActor(actor,C.Actor(ply)) then return false end
	if SERVER then
		local id=Aden_DC and Aden_DC.GetCharacterUniqueID and Aden_DC:GetCharacterUniqueID(ply)
		if (tonumber(id) or ply:GetNWInt('PPChar_CharacterID',0))~=actor.character_id then return false end
	end
	return true
end
function R.Actor(ply)
	local C=core() local actor=C and IsValid(ply) and C.Actor(ply)
	if R.IsActor(ply,actor) then return {epoch=actor.epoch,user_id=actor.user_id,steam_id=actor.steam_id,character_id=actor.character_id,selection=actor.selection} end
end
if SERVER then
	R.Sessions=R.Sessions or setmetatable({}, {__mode='k'})
	local function session(ply)
		local state=R.Sessions[ply]
		if not state or state.uid~=ply:UserID() or state.steam~=ply:SteamID64() then
			state={uid=ply:UserID(),steam=ply:SteamID64(),tokens=16,time=CurTime(),cadence={},nonce=0} R.Sessions[ply]=state
		end
		return state
	end
	function R.Take(ply,key,cost)
		if not IsValid(ply) or not ply:IsPlayer() then return false end
		local state=session(ply) local now=CurTime()
		state.tokens=math.min(16,state.tokens+math.max(0,now-state.time)*8) state.time=now
		if now<(state.cadence[key] or 0) or state.tokens<cost then return false end
		state.tokens=state.tokens-cost state.cadence[key]=now+1
		return true
	end
	function R.Current(context)
		return context and R.IsActor(context.ply,context.actor) and context.ply:IsSuperAdmin() and R.IsActor(context.ply,context.actor) or false
	end
	function R.ReadSave(bits,ply)
		local C=core()
		if not C or not C.ReadActor or not C.UInt(bits) or bits<221 or bits>504372 or not R.Take(ply,'save',4) then return end
		if net.ReadUInt(8)~=C.Protocol then return end
		local actor=C.ReadActor(bits-40)
		if not actor then return end
		local nonce=net.ReadUInt(32) local context={ply=ply,actor=actor,nonce=nonce,used=173+#actor.steam_id*8,bits=bits}
		if not C.UInt(nonce) or nonce<1 or nonce>2147483647 or not R.Current(context) then return end
		local state=session(ply)
		if nonce<=state.nonce then return end
		state.nonce=nonce
		return context
	end
else
	R.ClientNonce=R.ClientNonce or 0
end

local function SanitizeColor(value, fallback)
	if not IsColor(value) and not istable(value) then return Color(fallback.r, fallback.g, fallback.b, fallback.a) end
	local function channel(channelValue, fallbackValue)
		channelValue = tonumber(channelValue)
		if not channelValue or channelValue ~= channelValue or channelValue == math.huge or channelValue == -math.huge then
			channelValue = fallbackValue
		end
		return math.Clamp(math.floor(channelValue), 0, 255)
	end

	return Color(
		channel(value.r or value[1], fallback.r),
		channel(value.g or value[2], fallback.g),
		channel(value.b or value[3], fallback.b),
		channel(value.a or value[4], fallback.a)
	)
end

local function SanitizeConfig(config)
	config = istable(config) and config or {}
	local current = MSD.Config
	local language = isstring(config.Language) and string.sub(config.Language, 1, 16) or current.Language

	if istable(MSD.Language) and not table.IsEmpty(MSD.Language) and not MSD.Language[language] then
		language = MSD.Language.fr and "fr" or "en"
	end

	local mainColor = istable(config.MainColor) and config.MainColor or {}
	return {
		Language = language,
		Rounded = math.Clamp(math.floor(tonumber(config.Rounded) or current.Rounded), 0, 64),
		Blur = config.Blur == true,
		Vignette = config.Vignette == true,
		BgrColor = SanitizeColor(config.BgrColor, current.BgrColor),
		MainColor = {
			p = SanitizeColor(mainColor.p, current.MainColor.p),
			r = SanitizeColor(mainColor.r, current.MainColor.r),
			rd = SanitizeColor(mainColor.rd, current.MainColor.rd),
		}
	}
end

local saveStoredConfig,loadStoredConfig,receiveStoredConfig
if SERVER then
	local path="msd_data/config.txt"
	local candidate="msd_data/config.new.txt"
	local previous="msd_data/config.previous.txt"
	local archive="msd_data/config.previous.new.txt"
	local hold="msd_data/config.previous.old.txt"
	local function finite(value) return type(value)=="number" and value==value and value~=math.huge and value~=-math.huge end
	local function copy(value,seen)
		if type(value)~="table" then return value end
		seen=seen or {} assert(not seen[value],"MSD cyclic value") seen[value]=true
		local result={} for key,item in pairs(value) do result[key]=copy(item,seen) end seen[value]=nil return result
	end
	local function same(a,b)
		if type(a)~=type(b) then return false end
		if type(a)~="table" then return a==b end
		for key,value in pairs(a) do if not same(value,b[key]) then return false end end
		for key in pairs(b) do if a[key]==nil then return false end end return true
	end
	local function jsonValue(value,seen)
		local kind=type(value)
		if kind=="number" then return finite(value) end
		if kind=="string" or kind=="boolean" then return true end
		if kind~="table" then return false end
		seen=seen or {} if seen[value] then return false end seen[value]=true
		local names={}
		for key,item in pairs(value) do
			if type(key)~="string" and not (finite(key) and key>0 and key==math.floor(key)) then return false end
			local name=tostring(key) if names[name] or not jsonValue(item,seen) then return false end names[name]=true
		end
		seen[value]=nil return true
	end
	local function coherent(value)
		if not istable(value) or not isstring(value.Language) or #value.Language>16 or not finite(value.Rounded) or value.Rounded~=math.floor(value.Rounded) or value.Rounded<0 or value.Rounded>64 then return false end
		if type(value.Blur)~="boolean" or type(value.Vignette)~="boolean" or not istable(value.MainColor) then return false end
		for _,color in ipairs({value.BgrColor,value.MainColor.p,value.MainColor.r,value.MainColor.rd}) do
			if not istable(color) then return false end
			for _,key in ipairs({"r","g","b","a"}) do local channel=color[key] if not finite(channel) or channel~=math.floor(channel) or channel<0 or channel>255 then return false end end
		end
		return value.BgrColor~=nil and value.MainColor.p~=nil and value.MainColor.r~=nil and value.MainColor.rd~=nil
	end
	local S=R._ConfigStorage
	local compatible=not S or istable(S) and S.owner=="msd_config_v1"
	if not S then
		S={owner="msd_config_v1",path=path,good=copy(MSD.Config),degraded=true,loaded=false}
		R._ConfigStorage=S
	end
	local function currentOwner() return compatible and MSD and MSD.ConfigContract==R and R._ConfigStorage==S and S.path==path end
	local function restorePublic() if currentOwner() then MSD.Config=copy(S.good) end end
	local function owns(token) return currentOwner() and S.operation==token end
	local function guard(token,context)
		assert(owns(token) and not S.locked,"MSD operation owner changed")
		assert(not context or R.Current(context),"MSD actor changed")
		assert(owns(token) and not S.locked,"MSD operation owner changed")
	end
	local function release(token)
		if owns(token) then S.operation=nil else if istable(S) then S.locked=true end end
	end
	local function broadcast(token,connectedOnly)
		pcall(function()
			if not owns(token) or connectedOnly and #player.GetAll()==0 then return end
			if not owns(token) then return end
			net.Start("MSD.GetConfigData") if not owns(token) then return end
			net.WriteTable(MSD.Config) if owns(token) then net.Broadcast() end
		end)
	end
	local function qualify(raw)
		assert(isstring(raw),"MSD stored read refused")
		local doc=util.JSONToTable(raw,false,true)
		assert(istable(doc) and (raw:match("^%s*{") or next(doc)==nil and raw:match("^%s*%[%s*%]%s*$")),"MSD incompatible stored root")
		assert(jsonValue(doc),"MSD incompatible stored metadata")
		local round=util.TableToJSON(doc,false)
		assert(isstring(round) and same(doc,util.JSONToTable(round,false,true)),"MSD metadata roundtrip failed")
		local historical=util.JSONToTable(raw)
		assert(istable(historical),"MSD historical codec failed")
		local projected=SanitizeConfig(historical)
		assert(coherent(projected),"MSD incoherent projection")
		return doc,projected
	end
	local function readStored(name)
		if not file.Exists(name,"DATA") then return nil end
		local raw=file.Read(name,"DATA") local doc,projected=qualify(raw)
		return raw,doc,projected
	end
	local fields={Language=true,Rounded=true,Blur=true,Vignette=true,BgrColor=true,MainColor=true}
	local colors={p=true,r=true,rd=true}
	local channels={r=true,g=true,b=true,a=true,[1]=true,[2]=true,[3]=true,[4]=true,["1"]=true,["2"]=true,["3"]=true,["4"]=true}
	local function unknown(result,input,known)
		if istable(input) then for key,value in pairs(input) do if not known[key] then result[key]=copy(value) end end end
	end
	local function colorDocument(raw,projected,confirmed,input,force)
		local changed=force or not same(projected,confirmed)
		local extension=false if istable(input) then for key in pairs(input) do if not channels[key] then extension=true end end end
		if not changed and not extension then return copy(raw) end
		assert(changed or raw==nil or istable(raw),"MSD incompatible color metadata edit")
		local result=not changed and istable(raw) and copy(raw) or {}
		if changed then unknown(result,raw,channels) for _,key in ipairs({"r","g","b","a"}) do result[key]=projected[key] end end
		unknown(result,input,channels)
		return result
	end
	local function document(projected,intent,trusted)
		local force=S.document==nil
		local original=S.document or {}
		local result=copy(original)
		if trusted then unknown(result,intent,fields) end
		for _,key in ipairs({"Language","Rounded","Blur","Vignette"}) do if force or not same(projected[key],S.good[key]) then result[key]=projected[key] end end
		result.BgrColor=colorDocument(original.BgrColor,projected.BgrColor,S.good.BgrColor,trusted and intent.BgrColor or nil,force)
		local old=original.MainColor
		local supplied=trusted and istable(intent.MainColor) and intent.MainColor or nil
		local changed=force
		for _,key in ipairs({"p","r","rd"}) do if not same(projected.MainColor[key],S.good.MainColor[key]) then changed=true end end
		local extension=false
		if supplied then for key in pairs(supplied) do if not colors[key] then extension=true end end for _,key in ipairs({"p","r","rd"}) do if istable(supplied[key]) then for name in pairs(supplied[key]) do if not channels[name] then extension=true end end end end end
		if changed or extension then
			assert(changed or old==nil or istable(old),"MSD incompatible MainColor metadata edit")
			local main=istable(old) and copy(old) or {}
			for _,key in ipairs({"p","r","rd"}) do main[key]=colorDocument(istable(old) and old[key] or nil,projected.MainColor[key],S.good.MainColor[key],supplied and supplied[key] or nil,force) end
			unknown(main,supplied,colors) result.MainColor=main
		end
		assert(jsonValue(result),"MSD invalid candidate metadata")
		return result
	end
	local function transaction(doc,context,token)
		local primaryRaw,previousRaw,encoded,primaryTouched,previousTouched
		local ok,reason=pcall(function()
			guard(token,context)
			encoded=util.TableToJSON(doc,true)
			local encodedDoc,projected=qualify(encoded)
			assert(same(doc,encodedDoc),"MSD candidate metadata changed")
			guard(token,context)
			local readOK,raw=pcall(readStored,path)
			if not readOK then S.readOnly=true error(raw,0) end
			primaryRaw=raw
			if primaryRaw~=S.raw then S.readOnly=true error("MSD stored document changed",0) end
			readOK,raw=pcall(readStored,previous)
			if not readOK then S.readOnly=true error(raw,0) end previousRaw=raw
			local function written(name,value)
				guard(token,context) file.Write(name,value) guard(token,context)
				assert(file.Read(name,"DATA")==value,"MSD staging reread failed") qualify(value) guard(token,context)
			end
			guard(token,context) file.CreateDir("msd_data") guard(token,context)
			written(candidate,encoded)
			if primaryRaw~=nil then
				written(archive,primaryRaw)
				if previousRaw~=nil then written(hold,previousRaw) end
				guard(token,context) previousTouched=true file.Delete(previous)
				assert(not file.Exists(previous,"DATA"),"MSD archive delete failed") guard(token,context)
				file.Rename(archive,previous) assert(file.Read(previous,"DATA")==primaryRaw,"MSD archive promotion failed") guard(token,context)
			end
			primaryTouched=true file.Delete(path) assert(not file.Exists(path,"DATA"),"MSD primary delete failed") guard(token,context)
			file.Rename(candidate,path)
			local durable=file.Read(path,"DATA") assert(durable==encoded,"MSD primary promotion failed")
			encodedDoc,projected=qualify(durable) guard(token,context)
			S.document=encodedDoc S.raw=durable S.good=copy(projected) S.loaded=true S.degraded=false S.readOnly=false S.reason=nil S.source="primary"
			MSD.Config=projected
		end)
		if not ok then
			if not owns(token) then S.locked=true
			else
				local function rollback(name,raw,allowed)
					assert(owns(token),"MSD rollback owner changed")
					local exists=file.Exists(name,"DATA") local current=exists and file.Read(name,"DATA") or nil
					assert(owns(token),"MSD rollback owner changed")
					assert(not exists or isstring(current),"MSD rollback read refused")
					assert(current==nil or current==raw or allowed[current],"MSD unowned rollback bytes")
					if raw==nil then file.Delete(name) assert(owns(token),"MSD rollback owner changed") assert(not file.Exists(name,"DATA"),"MSD absence rollback failed")
					else file.Write(name,raw) assert(owns(token),"MSD rollback owner changed") assert(file.Read(name,"DATA")==raw,"MSD rollback reread failed") end
					assert(owns(token),"MSD rollback owner changed")
				end
				local restored=true
				if primaryTouched then restored=pcall(rollback,path,primaryRaw,{[encoded]=true}) if not restored then S.locked=true end end
				if previousTouched and restored then local allowed={} if primaryRaw then allowed[primaryRaw]=true end if not pcall(rollback,previous,previousRaw,allowed) then S.locked=true end end
			end
			S.reason="storage_failed" restorePublic()
		end
		return ok
	end
	saveStoredConfig=function(intent,context,notify,trusted,token)
		if not currentOwner() then return false end
		local inherited=token~=nil
		if S.locked or S.readOnly or not S.loaded or inherited and not owns(token) or not inherited and S.operation then restorePublic() return false end
		if not inherited then token={} S.operation=token end restorePublic()
		local ran,ok=pcall(function()
			guard(token,context)
			local request=copy(intent) local projected=SanitizeConfig(request)
			assert(coherent(projected),"MSD invalid requested projection") guard(token,context)
			return transaction(document(projected,request,trusted),context,token)
		end)
		if not ran or not ok then S.reason=S.reason or "request_failed" restorePublic()
		elseif notify then broadcast(token,false) end
		if not inherited then release(token) end
		return ran and ok or false
	end
	receiveStoredConfig=function(body)
		if not currentOwner() then return end
		if S.operation or S.locked or S.readOnly or not S.loaded then restorePublic() return end
		local token={} S.operation=token restorePublic()
		if not pcall(body,token) then S.reason="request_failed" restorePublic() end
		release(token)
	end
	loadStoredConfig=function()
		if not currentOwner() then return end
		if S.operation or S.locked then restorePublic() return end
		local token={} S.operation=token restorePublic()
		local source="primary"
		local ok=pcall(function()
			local raw,doc,projected=readStored(path)
			local primaryRaw=raw
			if raw==nil then source="previous" raw,doc,projected=readStored(previous) end
			guard(token)
			if raw~=nil then
				S.raw=primaryRaw S.document=doc S.good=copy(projected) S.loaded=true S.readOnly=false S.degraded=false S.reason=nil S.source=source MSD.Config=projected
			else
				S.loaded=true S.raw=nil S.document=nil S.readOnly=false S.degraded=true S.source="defaults"
				transaction(document(copy(S.good),copy(S.good),false),nil,token)
			end
		end)
		if not ok then S.readOnly=true S.degraded=true S.reason="stored_invalid" restorePublic()
		elseif source=="primary" and not S.degraded then broadcast(token,true) end
		release(token)
	end
	restorePublic()
end

function MSD.AddModule(name, menu, icon)
	local mod = {
		name = name,
		icon = icon,
		menu = menu
	}

	local id = MSD.ModuleIds[name]

	if id then
		MSD.Modules[id] = mod
	else
		id = table.insert(MSD.Modules, mod)
		MSD.ModuleIds[name] = id
	end

	return id
end

net.Receive("MSD.GetConfigData", function(l, ply)
	if CLIENT then
		if l > 262144 then return end
		local config = net.ReadTable()
		MSD.Config = SanitizeConfig(config)
	else
		if l ~= 0 then return end
		if not R.Take(ply,'get',1) then return end

		net.Start("MSD.GetConfigData")
		net.WriteTable(MSD.Config)
		net.Send(ply)
	end
end)

MSD.SaveConfig = function(context)
	if CLIENT then
		local actor=context or R.Actor(LocalPlayer())
		if not R.IsActor(LocalPlayer(),actor) or not LocalPlayer():IsSuperAdmin() then return false end
		local json_data = util.TableToJSON(MSD.Config, false)
		if not json_data or #json_data > 262144 then return false end
		local cd = util.Compress(json_data)
		if not cd or #cd == 0 or #cd > 63000 or R.ClientNonce>=2147483647 then return false end
		if not R.IsActor(LocalPlayer(),actor) or not LocalPlayer():IsSuperAdmin() or not R.IsActor(LocalPlayer(),actor) then return false end
		local bn = string.len(cd)
		R.ClientNonce=R.ClientNonce+1
		net.Start("MSD.SaveConfig")
			local C=core() net.WriteUInt(C.Protocol,8) C.WriteActor(actor) net.WriteUInt(R.ClientNonce,32)
			net.WriteUInt(bn, 32)
			net.WriteData(cd, bn)
		net.SendToServer()
		return true
	else
		return saveStoredConfig(MSD.Config,context,true,context==nil)
	end
end

function MSD.LoadConfig()
	if CLIENT then
		net.Start("MSD.GetConfigData")
		net.SendToServer()
	end

	if SERVER then
		net.Receive("MSD.SaveConfig", function(l, ply)
			receiveStoredConfig(function(token)
			local context=R.ReadSave(l,ply)
			if not context then return end

			local bytes_number = net.ReadUInt(32)
			local expected=context.used+32+bytes_number*8
			if bytes_number<1 or bytes_number>63000 or l<expected or l>expected+7 then return end

			local compressed_data = net.ReadData(bytes_number)
			if not compressed_data or #compressed_data ~= bytes_number then return end
			local ok,json_data=pcall(util.Decompress,compressed_data,262144)
			if not ok or not isstring(json_data) or #json_data>262144 or not R.Current(context) then return end
			local parsed,config=pcall(util.JSONToTable,json_data)
			if not parsed or not istable(config) or not R.Current(context) then return end

			saveStoredConfig(config,context,true,false,token)
			end)
		end)
		loadStoredConfig()
	end
end

if SERVER then
	hook.Add("PostGamemodeLoaded", "MQMSDS.Load.SV", function()
		MSD.LoadConfig()
	end)
else
	hook.Add("InitPostEntity", "MSD.Load.CL", function()
		MSD.LoadConfig()
	end)
end

if GAMEMODE then
	MSD.LoadConfig()
end

