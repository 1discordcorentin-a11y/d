-- oink.industries
-- lua source: addons/cloud-gaming/lua/includes/util/workshop_files.lua
function WorkshopFileBase( namespace, requiredtags )

	local ret = {}
	ret.HTML = nil

	function ret:Fetch( type, offset, perpage, extratags, searchText, filter )
	end

	function ret:FetchSubscribed( offset, perpage, tags, searchText, isUGC, filter )
	end

	function ret:RetrieveUserName( steamid, func )
	end

	function ret:FillFileInfo( results, isUGC )
	end

	function ret:Publish( filename, image )
	end

	return ret
end
