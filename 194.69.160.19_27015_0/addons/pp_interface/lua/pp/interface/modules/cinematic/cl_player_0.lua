-- oink.industries
-- lua source: addons/pp_interface/lua/pp/interface/modules/cinematic/cl_player.lua
local I = PPIntroduction

function I.ClosePlayer()
    local panel = I.PlayerPanel
    I.PlayerPanel = nil
    if IsValid(panel) then
        panel:QueueJavascript("if(window.ppStop)ppStop()")
        panel:Remove()
    end
end

-- Le navigateur n'est créé que pour un film à lire. La vérification et les deux
-- codecs utilisent le même document, sans requête HTTP ni navigation externe.
local document = [[<!doctype html><html><head><meta charset="utf-8">
<style>body{margin:0;overflow:hidden;background:black}video{position:absolute}video::cue{font-size:3.35vh;background-color:rgba(0,0,0,.78)}</style></head>
<body><script>
var v=null, track=null;
function fit(){
    if(!v)return;
    var w=Math.min(window.innerWidth,window.innerHeight*16/9),h=w*9/16;
    v.style.width=w+'px';v.style.height=h+'px';
    v.style.left=(window.innerWidth-w)/2+'px';v.style.top=(window.innerHeight-h)/2+'px';
}
window.onresize=fit;
function ppStop(){
    var prior=v;v=null;track=null;
    if(prior){prior.pause();prior.removeAttribute('src');prior.load();if(prior.parentNode)prior.parentNode.removeChild(prior);}
}
function ppPlay(cfg){
    ppStop();
    var video=v=document.createElement('video');
    document.body.appendChild(video);fit();
    var notify=function(kind,value){if(v===video)ppintro.event(cfg.id,kind,value||0);};
    video.onplaying=function(){notify('playing');};
    video.onended=function(){notify('ended');};
    video.onerror=function(){notify('error',video.error?video.error.code:0);};
    video.onwaiting=function(){notify('waiting');};
    // Un changement de piste est local. Le moteur vidéo synchronise les sous-titres.
    window.ppCaptions=function(enabled){
        if(v!==video||!cfg.cues)return;
        if(track){track.mode=enabled?'showing':'disabled';return;}
        if(!enabled)return;
        try{
            track=video.addTextTrack('subtitles','Français','fr');
            track.mode='hidden';
            for(var i=0;i<cfg.cues.length;i++){
                var row=cfg.cues[i], cue=new VTTCue(row[0]/1000,row[1]/1000,String(row[2]));
                cue.line=row[3]===1?1:-3;track.addCue(cue);
            }
            track.mode='showing';
        }catch(e){if(track)track.mode='disabled';notify('nocaptions');}
    };
    video.src=cfg.src;
    video.load();
    var attempt=video.play();
    if(attempt&&attempt.catch)attempt.catch(function(e){
        if(e.name!=='AbortError')notify('error',e.name==='NotSupportedError'?4:0);
    });
}
var probe=document.createElement('video'),a=false,b=false;
try{
    a=!!probe.canPlayType('video/webm; codecs="vp8, vorbis"');
    b=!!probe.canPlayType('video/webm; codecs="vp9, opus"');
}catch(e){}
var sent=false;
function done(smooth){
    if(sent)return;
    sent=true;
    ppintro.ready(a,b,!!smooth,!!(probe.addTextTrack&&window.VTTCue));
}
if(b&&navigator.mediaCapabilities&&navigator.mediaCapabilities.decodingInfo){
    setTimeout(function(){done(false);},800);
    navigator.mediaCapabilities.decodingInfo({type:'file',video:{
        contentType:'video/webm; codecs="vp09.00.40.08"',width:1920,height:1080,bitrate:6200000,framerate:30
    },audio:{contentType:'audio/webm; codecs="opus"',channels:'2',bitrate:160000,samplerate:48000}})
    .then(function(r){done(r.supported&&r.smooth&&r.powerEfficient);},function(){done(false);});
}else{done(false);}
</script></body></html>]]

function I.ProbeCapabilities(callback)
    I.ClosePlayer()
    local panel = vgui.Create("DHTML", I.Frame)
    if not IsValid(panel) then callback(nil) return end
    I.PlayerPanel = panel
    panel:SetSize(ScrW(), ScrH())
    panel:SetPos(0, 0)
    panel:SetAlpha(0)
    panel:SetZPos(0)
    panel:SetMouseInputEnabled(false)
    panel:SetKeyboardInputEnabled(false)
    local done = false
    local function ready(caps)
        if done or I.PlayerPanel ~= panel then return end
        done = true
        callback(caps, panel)
    end
    panel:AddFunction("ppintro", "ready", function(vp8, vp9, efficient, captions)
        ready({vp8 = vp8 == true, vp9 = vp9 == true, efficient = efficient == true, captions = captions == true})
    end)
    panel:AddFunction("ppintro", "event", function(id, kind, value)
        if I.PlayerPanel == panel and IsValid(panel) and panel.PPAttempt == tonumber(id) and panel.PPEvent then
            panel.PPEvent(tostring(kind), value)
        end
    end)
    panel:SetHTML(document)
    timer.Simple(4, function() ready(nil) end)
end

local function subtitles(path)
    local size = file.Size(path, "GAME")
    if not size or size < 1 or size > 32768 then return end
    local cues = util.JSONToTable(file.Read(path, "GAME") or "")
    if istable(cues) and istable(cues[1]) and #cues <= 256 then return cues end
end

function I.PlayProfile(s, panel, profile, onEvent)
    if not IsValid(panel) or I.PlayerPanel ~= panel then return false end
    local film = I.Config.Films[s.version]
    local def = film and film.profiles[profile]
    if not def then return false end
    if s.capabilities.captions and s.cues == nil then s.cues = subtitles(film.captions) or false end
    panel.PPAttempt, panel.PPEvent = s.attempt, onEvent
    panel:SetAlpha(255)
    local data = util.TableToJSON({src = "asset://garrysmod/" .. def.path, id = s.attempt, cues = s.cues or nil})
    if not data then return false end
    panel:QueueJavascript("ppPlay(" .. data .. ")")
    return true
end

function I.SetCaptions(s, enabled)
    if not s.cues or not IsValid(I.PlayerPanel) then return end
    s.caption = enabled == true
    I.PlayerPanel:QueueJavascript("if(window.ppCaptions)ppCaptions(" .. tostring(s.caption) .. ")")
end

