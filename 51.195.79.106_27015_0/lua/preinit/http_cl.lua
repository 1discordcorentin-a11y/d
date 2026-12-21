-- oink.industries
-- lua source: lua/preinit/http_cl.lua
nxui = nxui or {}

-- nxui.isCEF = BRANCH == "chromium" or BRANCH == "x86-64" or BRANCH == "x86-64-temp"
nxui.isCEF = true
nxui.http = isCEF and "https" or "http"
nxui.webHost = system.GetCountry() == "RU" and "ru.nxserv.gg" or "nxserv.gg"
nxui.baseURL = nxui.http .. "://" .. nxui.webHost

