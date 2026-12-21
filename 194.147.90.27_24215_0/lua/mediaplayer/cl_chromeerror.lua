-- oink.industries
-- lua source: lua/mediaplayer/cl_chromeerror.lua
























MediaPlayer.ChromeError={}

local DEBOUNCE_TIME=10
local _lastShown={}

local ChromeErrorMessages={

["ERR_NAME_NOT_RESOLVED"]="DNS lookup failed — site may be blocked or unreachable",
["DNS_PROBE_FINISHED_NXDOMAIN"]="Domain does not exist — site may be blocked or the URL is wrong",
["DNS_PROBE_FINISHED_NO_INTERNET"]="DNS probe finished — no internet connection",
["DNS_PROBE_FINISHED_BAD_CONFIG"]="DNS probe finished — bad network/DNS configuration",
["DNS_PROBE_STARTED"]="DNS probe started — DNS resolution is failing",
["ERR_DNS_MALFORMED_RESPONSE"]="Malformed DNS response from server",
["ERR_DNS_SERVER_FAILED"]="DNS server returned an error",
["ERR_DNS_TIMED_OUT"]="DNS lookup timed out",
["ERR_DNS_CACHE_MISS"]="DNS cache miss",
["ERR_DNS_SORT_ERROR"]="DNS address sorting error",
["ERR_DNS_SECURE_RESOLVER_HOSTNAME_RESOLUTION_FAILED"]="Secure DNS resolver hostname could not be resolved",


["ERR_CONNECTION_REFUSED"]="Connection refused by server",
["ERR_CONNECTION_TIMED_OUT"]="Connection timed out",
["ERR_CONNECTION_RESET"]="Connection reset — possible network filtering or DPI block",
["ERR_CONNECTION_CLOSED"]="Connection closed unexpectedly",
["ERR_INTERNET_DISCONNECTED"]="No internet connection",
["ERR_ADDRESS_UNREACHABLE"]="Address unreachable",
["ERR_NETWORK_CHANGED"]="Network changed during request",


["ERR_SSL_PROTOCOL_ERROR"]="SSL/TLS handshake failed",
["ERR_CERT_AUTHORITY_INVALID"]="Invalid certificate authority",
["ERR_CERT_COMMON_NAME_INVALID"]="Certificate name mismatch",
["ERR_CERT_DATE_INVALID"]="Certificate has expired",


["ERR_BLOCKED_BY_RESPONSE"]="Blocked by server response",
["ERR_BLOCKED_BY_CLIENT"]="Blocked by client",


["ERR_ABORTED"]="Request aborted",
["ERR_TIMED_OUT"]="Request timed out",
["ERR_TOO_MANY_REDIRECTS"]="Too many redirects",
["ERR_EMPTY_RESPONSE"]="Server sent an empty response",
["ERR_HTTP2_PROTOCOL_ERROR"]="HTTP/2 protocol error",
["ERR_TUNNEL_CONNECTION_FAILED"]="Proxy tunnel connection failed",
}




function MediaPlayer.ChromeError.Resolve(errorCode)
if!isstring(errorCode)||errorCode==""||errorCode=="UNKNOWN"then
 return "Network error"
end
 return ChromeErrorMessages[errorCode]||"Network error"
end




function MediaPlayer.ChromeError.ExtractHostname(url)
if!isstring(url)then return nil end
 return url:match("https?://([^/]+)")
end







function MediaPlayer.ChromeError.ShowError(responseText,errorCode,hostname)
local consoleMsg="[Media Player] Chrome error: ".. tostring(errorCode).. " on ".. tostring(hostname)
print(consoleMsg)


local key=tostring(errorCode).. ":".. tostring(hostname||"")
local now=RealTime()

if _lastShown[key]&&(now - _lastShown[key])<DEBOUNCE_TIME then
 return
 end

 _lastShown[key]=now

 local message=tostring(errorCode).. ": ".. tostring(responseText)
MediaPlayer.ChatError(message)
end















function MediaPlayer.ChromeError.HandleConsoleMessage(msg,hostname,onError)
if!isstring(msg)then return false end


 if msg:StartWith("CHROME_ERROR:")then
 local errorCode=msg:sub(14)
local responseText=MediaPlayer.ChromeError.Resolve(errorCode)
MediaPlayer.ChromeError.ShowError(responseText,errorCode,hostname)

if onError then
 onError(responseText,errorCode)
end

 return true
 end


 if msg:StartWith("HEARTBEAT:")then
 local payload=msg:sub(11)
local url,code=payload:match("^(.-)%|(.*)$")

if isstring(url)&&url:StartWith("chrome-error://")then
 local errorCode=(code&&code~="")&&code||"UNKNOWN"
local responseText=MediaPlayer.ChromeError.Resolve(errorCode)
MediaPlayer.ChromeError.ShowError(responseText,errorCode,hostname)

if onError then
 onError(responseText,errorCode)
end

 return true
 end


 return true
 end

 return false
end












function MediaPlayer.ChromeError.HandleDocumentReady(panel,url,opts)
if!isstring(url)||!url:StartWith("chrome-error://")then
 return false
 end

 opts=opts||{}
local hostname=opts.hostname


 timer.Simple(0.5,function()
if IsValid(panel)&&!panel._chromeErrorHandled then
 panel:RunJavascript(MediaPlayer.ChromeError.EXTRACT_JS)
end
 end)


timer.Simple(2,function()
if IsValid(panel)&&!panel._chromeErrorHandled then
 panel._chromeErrorHandled=true

 local responseText="Page failed to load (network error)"
MediaPlayer.ChromeError.ShowError(responseText,"UNKNOWN",hostname)

if opts.onError then
 opts.onError(responseText,"UNKNOWN")
end
 end
 end)

return true
end






MediaPlayer.ChromeError.EXTRACT_JS=[[(function() {
	var el = document.querySelector('.error-code');
	var code = el ? el.textContent.trim() : 'UNKNOWN';
	console.log('CHROME_ERROR:' + code);
})();]]


MediaPlayer.ChromeError.MONITOR_JS=[[(function() {
	window.addEventListener('error', function(e) {
		if (e.target && e.target.tagName) {
			var tag = e.target.tagName.toLowerCase();
			if (tag === 'script' || tag === 'iframe' || tag === 'link') {
				var src = e.target.src || e.target.href || 'unknown';
				console.log('ERROR:Failed to load ' + tag + ': ' + src);
			}
		}
	}, true);

	window.addEventListener('unhandledrejection', function(e) {
		console.log('ERROR:Unhandled promise rejection: ' + (e.reason || 'unknown'));
	});
})();]]


MediaPlayer.ChromeError.HEARTBEAT_JS=[[(function() {
	var url = window.location.href;
	var code = '';
	if (url.indexOf('chrome-error://') === 0) {
		var el = document.querySelector('.error-code');
		code = el ? el.textContent.trim() : '';
	}
	console.log('HEARTBEAT:' + url + '|' + code);
})();]]
