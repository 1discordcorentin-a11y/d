-- oink.industries
-- lua source: lua/restvideo/sh_source.lua
return function(url)
	if type(url) ~= "string" or #url > 2048 then return false end
	if url:match("^https?://%S+$") then return true end
	return url:match("^rtsp://[%w.%-]+/[%w_~./%-]+$") ~= nil or url:match("^rtsp://[%w.%-]+:%d+/[%w_~./%-]+$") ~= nil
end

