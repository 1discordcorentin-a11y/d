-- oink.industries
-- lua source: addons/script_cinema/lua/cinema/core/util.lua
local YOUTUBE_PARSER = { // https://github.com/alexyorke/YouTubeLinkParser/tree/main
    '[?&]v=([%w_%-]+)', // youtube.com/watch?v=ID
    'youtu%.be/([%w_%-]+)', // youtu.be/ID
    '/embed/([%w_%-]+)', // embed/ID
    '/shorts/([%w_%-]+)', // shorts/ID
    '/live/([%w_%-]+)', // live/ID
    '/v/([%w_%-]+)', // v/ID
}

local function isID(s)
    if #s ~= 11 then return end

    return s:match('^[%w_%-]+$') ~= nil
end

function CINEMA.parseVideo(text)
    text = text:Trim()

    if text == '' then return end
    if isID(text) then return text end

    for _, v in ipairs(YOUTUBE_PARSER) do
        local matched = text:match(v)

        if not (matched and #matched >= 11) then continue end
        if not isID(matched) then continue end
        
        return matched
    end
    
    return
end

function CINEMA.videoURL(id)
    return 'https://www.youtube.com/watch?v=' .. id
end
