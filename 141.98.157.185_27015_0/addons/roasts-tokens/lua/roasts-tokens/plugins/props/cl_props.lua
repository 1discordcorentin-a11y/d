-- oink.industries
-- lua source: addons/roasts-tokens/lua/roasts-tokens/plugins/props/cl_props.lua
local function AddRecursive( pnl, folder, path, wildcard )
	local files, folders = file.Find( folder .. "*", path )
	if ( !files ) then MsgN( "Warning! Not opening '" .. folder .. "' because we cannot search in it!"  ) return end
	for k, v in pairs( files ) do
		if ( !string.EndsWith( v, ".mdl" ) ) then continue end
		local cp = spawnmenu.GetContentType( "model" )
		if ( cp ) then
			cp( pnl, { model = folder .. v } )
		end
	end
	for k, v in pairs( folders ) do
		AddRecursive( pnl, folder .. v .. "/", path, wildcard )
	end
end

hook.Add( "PopulateContent", "TokenProps", function( pnlContent, tree, node )
	local ViewPanel = vgui.Create( "ContentContainer", pnlContent )
	ViewPanel:SetVisible( false )
	local MyNode = tree:AddNode( "Prop Packs", "icon16/folder_heart.png" )
	for _, addon in SortedPairsByMemberValue( engine.GetAddons(), "title" ) do
		if ( !addon.downloaded || !addon.mounted || !Tokens.CFG.PropPacks[addon.title] ) then continue end
		if ( addon.models <= 0 ) then continue end
		local models = MyNode:AddNode( addon.title, "icon16/bullet_green.png" )
		models.DoClick = function()
			ViewPanel:Clear( true )
			AddRecursive( ViewPanel, "", addon.title, "*.mdl" )
			pnlContent:SwitchPanel( ViewPanel )
		end
	end
end)
