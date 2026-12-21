-- oink.industries
-- lua source: lua/autorun/shared/dupeshare.lua
dupeshare = {}
dupeshare.Version = 1.72

dupeshare.BaseDir		= "adv_duplicator"

dupeshare.PathMaxLen = 190
dupeshare.MaxFileSize = 32 * 1024 * 1024


//checks if the player's active weapon is a duplicator
function dupeshare.CurrentToolIsDuplicator(tool)
	if not IsValid(tool) or tool:GetClass() ~= "gmod_tool" then return false end

	local activeTool = tool:GetToolObject()
	return not not (activeTool and activeTool.IsAdvDuplicator)
end



/*---------------------------------------------------------
	table util functions
---------------------------------------------------------*/

-- from http://lua-users.org/wiki/StringRecipes
function dupeshare.split(str, pat)
   local t = {}
   local fpat = "(.-)" .. pat
   local last_end = 1
   local s, e, cap = str:find(fpat, 1)
   while s do
      if s ~= 1 or cap ~= "" then
	 table.insert(t,cap)
      end
      last_end = e+1
      s, e, cap = str:find(fpat, last_end)
   end
   if last_end <= #str then
      cap = str:sub(last_end)
      table.insert(t, cap)
   end
   return t
end


/*---------------------------------------------------------
	file and folder util functions
---------------------------------------------------------*/
/*---------------------------------------------------------
	Check if dir and filename exist and if so renames
	returns filepath (dir.."/"..filename..".txt")
---------------------------------------------------------*/
function dupeshare.FileNoOverWriteCheck( dir, filename )
	dir = dir:lower()

	if !file.Exists(dir, "DATA") then
		file.CreateDir(dir, "DATA")
	elseif !file.IsDir(dir, "DATA") then
		local x = 0
		while x ~= nil do
			x = x + 1
			if not file.Exists(dir.."_"..tostring(x), "DATA") then
				dir = dir.."_"..tostring(x)
				file.CreateDir(dir, "DATA")
				x = nil
			end
		end
	end

	if file.Exists(dir .. "/" .. filename .. ".txt", "DATA") then
		local x = 0
		while x ~= nil do
			x = x + 1
			if not file.Exists(dir.."/"..filename.."_"..tostring(x)..".txt", "DATA") then
				filename = filename.."_"..tostring(x)
				x = nil
			end
		end
	end

	local filepath = dir .. "/" .. filename .. ".txt"

	return filepath, filename, dir
end

function dupeshare.GetFileFromFilename(path)

	for i = string.len(path), 1, -1 do
		local str = string.sub(path, i, i)
		if str == "/" or str == "\\" then path = string.sub(path, (i + 1)) end
	end

	//removed .txt from the end if its there.
	if (string.sub(path, -4) == ".txt") then
		path = string.sub(path, 1, -5)
	end

	return path
end

