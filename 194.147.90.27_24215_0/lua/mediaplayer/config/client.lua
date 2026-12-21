-- oink.industries
-- lua source: lua/mediaplayer/config/client.lua




























local baseUrl="https://gm-mediaplayer.purrcoding.com/"

MediaPlayer.SetConfig({




html={





base_url=baseUrl

},




request={





url=baseUrl .. "request.html"

},




youtube={





url=baseUrl .. "youtube.html",
url_meta=baseUrl .. "youtube_meta.html",
}

})
