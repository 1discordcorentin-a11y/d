-- oink.industries
-- lua source: addons/vg_framework/lua/vg/framework/thirdparty/image_cl.lua
--[[
	PIXEL UI - Copyright Notice
	© 2023 Thomas O'Sullivan - All rights reserved

	This program is free software: you can redistribute it and/or modify
	it under the terms of the GNU General Public License as published by
	the Free Software Foundation, either version 3 of the License.

	This program is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
	GNU General Public License for more details.

	You should have received a copy of the GNU General Public License
	along with this program.  If not, see <https://www.gnu.org/licenses/>.
--]]

local PIXEL = {}

local materials = {}
local queue = {}

local useProxy = false

local path = 'vg_materials'
file.CreateDir(path)

local function endsWithExtension(str)
    local fileName = str:match(".+/(.-)$")
    if not fileName then
        return false
    end
    local extractedExtension = fileName and fileName:match("^.+(%..+)$")

    return extractedExtension and string.sub(str, -#extractedExtension) == extractedExtension or false
end

local function processQueue()
    if queue[1] then
        local pending = queue[1]
        local url, filePath, matSettings, callback, validate = pending.url, pending.filePath, pending.matSettings, pending.callback, pending.validate
        http.Fetch((useProxy and ("https://proxy.duckduckgo.com/iu/?u=" .. url)) or url,
            function(body, len, headers, code)
                if len > 2097152 or code ~= 200 or (validate and not validate(body)) then
                    materials[filePath] = Material("nil")
                else
                    local writeFilePath = filePath
                    if not endsWithExtension(filePath) then
                        writeFilePath = filePath .. ".png"
                    end

                    file.Write(writeFilePath, body)
                    materials[filePath] = Material("../data/" .. writeFilePath, matSettings or "noclamp smooth mips")
                end

                callback(materials[filePath])
            end,
            function(error)
                if useProxy then
                    materials[filePath] = Material("nil")
                    callback(materials[filePath])
                else
                    useProxy = true
                    processQueue()
                end
            end
        )
    end
end

function PIXEL.GetImage(url, callback, matSettings, validate)
    local protocol = url:match("^([%a]+://)")

    local hasTrailingSlash = url:sub(-1) == "/"
    local urlWithoutTrailingSlash = url
    if hasTrailingSlash then
        urlWithoutTrailingSlash = url:sub(1, -2)
    end

    local fileNameStart = urlWithoutTrailingSlash:find("[^/]+$")
    if not fileNameStart then
        return
    end

    local urlWithoutProtocol = url
    if not protocol then
        protocol = "http://"
    else
        urlWithoutProtocol = string.gsub(urlWithoutTrailingSlash, protocol, "")
    end

    local urlWithoutFileName = urlWithoutTrailingSlash:sub(protocol:len() + 1, fileNameStart - 1)

    local dirPath = path .. urlWithoutFileName
    local filePath = path .. urlWithoutProtocol

    file.CreateDir(dirPath)

    local readFilePath = filePath
    if not endsWithExtension(filePath) and file.Exists(filePath .. ".png", "DATA") then
        readFilePath = filePath .. ".png"
    end

    if validate and file.Exists(readFilePath, "DATA") and not validate(file.Read(readFilePath, "DATA")) then
        file.Delete(readFilePath)
    end

    if materials[filePath] then
        callback(materials[filePath])
    elseif file.Exists(readFilePath, "DATA") then
        materials[filePath] = Material("../data/" .. readFilePath, matSettings or "noclamp smooth mips")
        callback(materials[filePath])
    else
        table.insert(queue, {
            url = url,
            filePath = filePath,
            matSettings = matSettings,
            callback = function(mat)
                callback(mat)
                table.remove(queue, 1)
                processQueue()
            end,
            validate = validate
        })

        if #queue == 1 then
            processQueue()
        end
    end
end


function PIXEL.GetImgur(id, callback, _, matSettings)
    local url = "https://i.imgur.com/" .. id .. ".png"
    PIXEL.GetImage(url, callback, matSettings)
end

vg.PIXEL = PIXEL

