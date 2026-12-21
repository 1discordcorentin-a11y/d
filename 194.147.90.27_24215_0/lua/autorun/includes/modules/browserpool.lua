-- oink.industries
-- lua source: lua/autorun/includes/modules/browserpool.lua
















if browserpool then return end

local table=table
local vgui=vgui

_G.browserpool={}





local DEBUG=false





local available={}





local active={}





local pending={}





local numMin=0





local numMax=4





local numActive=0





local numPending=0





local numRequests=0





local defaultUrl="data:text/html,"





local JS_RemoveProp="delete %s.%s;"







local function setupPanel(panel)


if panel then
 panel:Stop()
else
 panel=vgui.Create("DMediaPlayerHTML")
end



 panel:SetPos(0,0)


panel:SetKeyboardInputEnabled(false)
panel:SetMouseInputEnabled(false)


panel:SetPaintedManually(true)


panel:SetHTML("")


panel:OpenURL(defaultUrl)


for obj,tbl in pairs(panel.Callbacks)do
 if obj~="console"then
 for funcname,_ in pairs(tbl)do
 panel:QueueJavascript(JS_RemoveProp:format(obj,funcname))
end
 end
 end

 return panel

end







local function removePromise(promise)
local id=promise:GetId()

if!pending[id]then
 ErrorNoHalt("browserpool: Failed to remove promise.\n")
print(promise,id)
debug.Trace()
return false
 end

 pending[id]=nil
 numPending=numPending - 1

 return true
end





local BrowserPromise={}
local BrowserPromiseMeta={__index=BrowserPromise}

function BrowserPromise:New(callback,id)
return setmetatable(
{__cb=callback,__id=id||-1},
BrowserPromiseMeta
)
end

function BrowserPromise:GetId()
return self.__id
end

function BrowserPromise:Resolve(value)
self.__cb(value)
end

function BrowserPromise:Cancel(reason)
self.__cb(false,reason)
removePromise(self)
end







function browserpool.get(callback)

numRequests=numRequests+1

 if DEBUG then
 print(string.format("browserpool: get [Active: %s][Available: %s][Pending: %s]",
numActive,#available,numPending))
end

 local panel


 if#available>0 then

 panel=table.remove(available)
table.insert(active,panel)

callback(panel)

elseif numActive<numMax then

 panel=setupPanel()
numActive=numActive+1

 if DEBUG then
 print("browserpool: Spawned new browser [Active: ".. numActive .. "]")
end

 table.insert(active,panel)
callback(panel)

else

 local promise=BrowserPromise:New(callback,numRequests)

pending[numRequests]=promise
 numPending=numPending+1

 return promise

 end

end











function browserpool.release(panel,destroy)

if!panel then return end

 local key=table.KeyFromValue(active,panel)


if!key then
 ErrorNoHalt("browserpool: Attempted to release unactive browser.\n")
debug.Trace()


if IsValid(panel)then
 panel:Remove()
end

 return false
 end


 if numPending>0&&!destroy then


 local id=table.GetFirstKey(pending)
local promise=pending[id]


setupPanel(panel)

promise:Resolve(panel)
removePromise(promise)

else

 if!table.remove(active,key)then
 ErrorNoHalt("browserpool: Failed to remove panel from active browsers.\n")
debug.Trace()


if IsValid(panel)then
 panel:Remove()
end

 return false
 end


 if numActive>numMin then

 panel:Remove()
numActive=numActive - 1

 if DEBUG then
 print("browserpool: Destroyed browser [Active: ".. numActive .. "]")
end

 elseif!destroy then


 setupPanel(panel)


table.insert(available,panel)

if DEBUG then
 print("browserpool: Pooled browser [Active: ".. numActive .. "]")
end

 end

 end

 return true

end






function browserpool.status()
return{
active=numActive,
max=numMax,
pending=numPending,
available=#available,
}
end
