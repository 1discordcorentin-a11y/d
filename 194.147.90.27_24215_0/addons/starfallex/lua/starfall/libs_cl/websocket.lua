-- oink.industries
-- lua source: addons/starfallex/lua/starfall/libs_cl/websocket.lua




local WebSocket={}
WebSocket.__index=WebSocket

local function make_js(address)
address=string.JavascriptSafe(address)
return [[
		var sf_websocket = new WebSocket("]].. address .. [[");

		sf_websocket.onmessage = function(event) { sf.on_message(event.data);             };
		sf_websocket.onopen = function()         { sf.on_open();                          };
		sf_websocket.onclose = function()        { sf.on_close(false);                    };
		sf_websocket.onerror = function()        { sf.on_close(true);                     };

		// Exposed functions to lua
		sf.send = function(data) { sf_websocket.send(data); };

		console.log("SF: Opened websocket to ]].. address .. [[");
	]]
end

local READYSTATE={
CONNECTING=0,
OPEN=1,
CLOSING=2,
CLOSED=3
}

function WebSocket.new(domain,port,path,secure)
return setmetatable({
address=(secure&&"wss"||"ws").. "://".. domain .. ":"..(port||"443")..(path&&("/".. path)||""),
state=READYSTATE.CONNECTING
},WebSocket)
end

function WebSocket:connect()
assert(self.state==READYSTATE.CONNECTING&&self.html==nil,"WebSocket is already connected")

local html=vgui.Create("DHTML")
html:AddFunction("sf","on_message",function(msg)
if self.onMessage then self.onMessage(self,msg)end
 end)

html:AddFunction("sf","on_open",function()
self.state=READYSTATE.OPEN
 if self.onConnected then self.onConnected(self)end
 end)

html:AddFunction("sf","on_close",function(errored)
self.state=READYSTATE.CLOSED
 if self.onDisconnected then self.onDisconnected(self,errored)end
 end)

html.OnDocumentReady=function()
html:RunJavascript(make_js(self.address))
end


 html:SetHTML("")

self.html=html
end

function WebSocket:close()
local html=assert(self.state<=READYSTATE.OPEN&&self.html,"WebSocket not connected")

self.state=READYSTATE.CLOSING

 html:RunJavascript("sf_websocket.close();")
self.html:Remove()



if self["onDisconnected"]then
 self["onDisconnected"](self,false)
end
end

function WebSocket:write(msg)
local html=assert(self.state==READYSTATE.OPEN&&self.html,"WebSocket not connected")
html:RunJavascript([[
		if (sf_websocket.readyState == 1) {
			sf_websocket.send("]].. string.JavascriptSafe(msg).. [[");
		}
	]])
end





local checkluatype=SF.CheckLuaType






SF.RegisterType("WebSocket",true,false,WebSocket)

return function(instance)

if LocalPlayer()~=instance.player then return end

local websocket_methods,websocket_meta,wrap,unwrap=instance.Types.WebSocket.Methods,instance.Types.WebSocket,instance.Types.WebSocket.Wrap,instance.Types.WebSocket.Unwrap

local websocket_list={}










function instance.env.WebSocket(domain,port,secure,path)
checkluatype(domain,TYPE_STRING)
if port~=nil then checkluatype(port,TYPE_NUMBER)end
 if secure~=nil then checkluatype(secure,TYPE_BOOL)end
 if path~=nil then checkluatype(path,TYPE_STRING)end

 local websocket=WebSocket.new(domain,port,path,secure)
websocket_list[websocket]=true
 return wrap(websocket)
end


function websocket_methods:close()
unwrap(self):close()
end



function websocket_methods:write(msg)
unwrap(self):write(msg)
end


function websocket_methods:connect()
unwrap(self):connect()
end








function websocket_methods:getState()
return unwrap(self).state
end








function websocket_meta:__newindex(k,v)
if k=="onMessage"||k=="onConnected"||k=="onDisconnected"then
 if type(v)=="function"then
 unwrap(self)[k]=function(_,arg)instance:runFunction(v,self,arg)end
 elseif v==nil then
 unwrap(self)[k]=nil
 else
 SF.ThrowTypeError("function",SF.GetType(v),2)
end
 else
 rawset(self,k,v)
end
end



function websocket_meta:__tostring()
return "WebSocket: ".. unwrap(self).address
end

instance:AddHook("deinitialize",function()
for socket in pairs(websocket_list)do
 if socket.state<=READYSTATE.OPEN&&socket.html then
 socket:close()
end
 end
end)

end
