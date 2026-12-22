-- oink.industries
-- lua source: lua/autorun/client/markup_fix.lua
local markup = {}

local MarkupObject = {}
MarkupObject.__index = MarkupObject
debug.getregistry().MarkupObject = MarkupObject

--[[---------------------------------------------------------
	Name: Temporary information used when building text frames.
-----------------------------------------------------------]]
local colour_stack = { Color( 255, 255, 255 ) }
local font_stack = { "DermaDefault" }
local blocks = {}

local colourmap = {

-- it's all black and white
	["black"] =		Color( 0, 0, 0 ),
	["white"] =		Color( 255, 255, 255 ),

-- it's greys
	["dkgrey"] =	Color( 64, 64, 64 ),
	["grey"] =		Color( 128, 128, 128 ),
	["ltgrey"] =	Color( 192, 192, 192 ),

-- account for speeling mistakes
	["dkgray"] =	Color( 64, 64, 64 ),
	["gray"] =		Color( 128, 128, 128 ),
	["ltgray"] =	Color( 192, 192, 192 ),

-- normal colours
	["red"] =		Color( 255, 0, 0 ),
	["green"] =		Color( 0, 255, 0 ),
	["blue"] =		Color( 0, 0, 255 ),
	["yellow"] =	Color( 255, 255, 0 ),
	["purple"] =	Color( 255, 0, 255 ),
	["cyan"] =		Color( 0, 255, 255 ),
	["turq"] =		Color( 0, 255, 255 ),

-- dark variations
	["dkred"] =		Color( 128, 0, 0 ),
	["dkgreen"] =	Color( 0, 128, 0 ),
	["dkblue"] =	Color( 0, 0, 128 ),
	["dkyellow"] =	Color( 128, 128, 0 ),
	["dkpurple"] =	Color( 128, 0, 128 ),
	["dkcyan"] =	Color( 0, 128, 128 ),
	["dkturq"] =	Color( 0, 128, 128 ),

-- light variations
	["ltred"] =		Color( 255, 128, 128 ),
	["ltgreen"] =	Color( 128, 255, 128 ),
	["ltblue"] =	Color( 128, 128, 255 ),
	["ltyellow"] =	Color( 255, 255, 128 ),
	["ltpurple"] =	Color( 255, 128, 255 ),
	["ltcyan"] =	Color( 128, 255, 255 ),
	["ltturq"] =	Color( 128, 255, 255 ),

}

--[[---------------------------------------------------------
	Name: colourMatch(c)
	Desc: Match a colour name to an rgb value.
	Usage: ** INTERNAL ** Do not use!
-----------------------------------------------------------]]
local function colourMatch( c )
	return colourmap[ string.lower( c ) ]
end

--[[---------------------------------------------------------
	Name: ExtractParams(p1,p2,p3)
	Desc: This function is used to extract the tag information.
	Usage: ** INTERNAL ** Do not use!
-----------------------------------------------------------]]
local function ExtractParams( p1, p2, p3 )

	if ( string.sub( p1, 1, 1 ) == "/" ) then

		local tag = string.sub( p1, 2 )

		if ( tag == "color" or tag == "colour" ) then
			table.remove( colour_stack )
		elseif ( tag == "font" or tag == "face" ) then
			table.remove( font_stack )
		end

	else

		if ( p1 == "color" or p1 == "colour" ) then

			local rgba = colourMatch( p2 )

			if ( rgba == nil ) then
				rgba = {}
				local x = { "r", "g", "b", "a" }
				local n = 1
				for k, v in string.gmatch( p2, "(%d+),?" ) do
					rgba[ x[ n ] ] = k
					n = n + 1
				end
			end

			table.insert( colour_stack, rgba )

		elseif ( p1 == "font" or p1 == "face" ) then

			table.insert( font_stack, tostring( p2 ) )

		end

	end
end

--[[---------------------------------------------------------
	Name: CheckTextOrTag(p)
	Desc: This function places data in the "blocks" table
		  depending of if p is a tag, or some text
	Usage: ** INTERNAL ** Do not use!
-----------------------------------------------------------]]
local function CheckTextOrTag( p )
	if ( p == "" ) then return end
	if ( p == nil ) then return end

	if ( string.sub( p, 1, 1 ) == "<" ) then
		string.gsub( p, "<([/%a]*)=?([^>]*)", ExtractParams )
	else

		local text_block = {}
		text_block.text = p
		text_block.colour = colour_stack[ #colour_stack ]
		text_block.font = font_stack[ #font_stack ]
		table.insert( blocks, text_block )

	end
end

--[[---------------------------------------------------------
	Name: ProcessMatches(p1,p2,p3)
	Desc: CheckTextOrTag for 3 parameters. Called by string.gsub
	Usage: ** INTERNAL ** Do not use!
-----------------------------------------------------------]]
local function ProcessMatches( p1, p2, p3 )
	if ( p1 ) then CheckTextOrTag( p1 ) end
	if ( p2 ) then CheckTextOrTag( p2 ) end
	if ( p3 ) then CheckTextOrTag( p3 ) end
end

--[[---------------------------------------------------------
	Name: MarkupObject:GetWidth()
	Desc: Returns the width of a markup block
	Usage: ml:GetWidth()
-----------------------------------------------------------]]
function MarkupObject:GetWidth()
	return self.totalWidth
end

--[[---------------------------------------------------------
	Name: MarkupObject:GetMaxWidth()
	Desc: Returns the maximum width of a markup block
	Usage: ml:GetMaxWidth()
-----------------------------------------------------------]]
function MarkupObject:GetMaxWidth()
	return self.maxWidth or self.totalWidth
end

--[[---------------------------------------------------------
	Name: MarkupObject:GetHeight()
	Desc: Returns the height of a markup block
	Usage: ml:GetHeight()
-----------------------------------------------------------]]
function MarkupObject:GetHeight()
	return self.totalHeight
end

function MarkupObject:Size()
	return self.totalWidth, self.totalHeight
end

--[[---------------------------------------------------------
	Name: MarkupObject:Draw(xOffset, yOffset, halign, valign, alphaoverride)
	Desc: Draw the markup text to the screen as position xOffset, yOffset.
		  Halign and Valign can be used to align the text relative to its offset.
		  Alphaoverride can be used to override the alpha value of the text-colour.
		  textAlign can be used to align the actual text inside of its bounds.
	Usage: MarkupObject:Draw(100, 100)
-----------------------------------------------------------]]
function MarkupObject:Draw( xOffset, yOffset, halign, valign, alphaoverride, textAlign )
	for i, blk in ipairs( self.blocks ) do
		local y = yOffset + ( blk.height - blk.thisY ) + blk.offset.y
		local x = xOffset

		if ( halign == TEXT_ALIGN_CENTER ) then		x = x - ( self.totalWidth / 2 )
		elseif ( halign == TEXT_ALIGN_RIGHT ) then	x = x - self.totalWidth
		end

		x = x + blk.offset.x

		if ( valign == TEXT_ALIGN_CENTER ) then		y = y - ( self.totalHeight / 2 )
		elseif ( valign == TEXT_ALIGN_BOTTOM ) then	y = y - self.totalHeight
		end

		local alpha = blk.colour.a
		if ( alphaoverride ) then alpha = alphaoverride end

		surface.SetFont( blk.font )
		surface.SetTextColor( blk.colour.r, blk.colour.g, blk.colour.b, alpha )

		surface.SetTextPos( x, y )
		if ( textAlign ~= TEXT_ALIGN_LEFT ) then
			local lineWidth = self.lineWidths[ blk.offset.y ]
			if ( lineWidth ) then
				if ( textAlign == TEXT_ALIGN_CENTER ) then
					surface.SetTextPos( x + ( ( self:GetMaxWidth() - lineWidth ) / 2 ), y )
				elseif ( textAlign == TEXT_ALIGN_RIGHT ) then
					surface.SetTextPos( x + ( self:GetMaxWidth() - lineWidth ), y )
				end
			end
		end

		surface.DrawText( blk.text )
	end
end

--[[---------------------------------------------------------
	Name: Escape(str)
	Desc: Converts a string to its escaped, markup-safe equivalent
	Usage: markup.Escape("<font=Default>The font will remain unchanged & these < > & symbols will also appear normally</font>")
-----------------------------------------------------------]]
local escapeEntities, unescapeEntities = {
	["&"] = "&amp;",
	["<"] = "&lt;",
	[">"] = "&gt;"
}, {
	["&amp;"] = "&",
	["&lt;"] = "<",
	["&gt;"] = ">"
}
function markup_Escape( str )
	return ( string.gsub( tostring( str ), "[&<>]", escapeEntities ) )
end

--[[---------------------------------------------------------
	Name: Parse(ml, maxwidth)
	Desc: Parses the pseudo-html markup language, and creates a
		  MarkupObject, which can be used to the draw the
		  text to the screen. Valid tags are: font and colour.
		  \n and \t are also available to move to the next line,
		  or insert a tab character.
		  Maxwidth can be used to make the text wrap to a specific
		  width and allows for text alignment (e.g. centering) inside
		  the bounds.
	Usage: markup.Parse("<font=Default>changed font</font>\n<colour=255,0,255,255>changed colour</colour>")
-----------------------------------------------------------]]
function markup_Parse( ml, maxwidth )

	ml = utf8_force( ml ) -- Ensure we have valid UTF-8 data

	colour_stack = { Color( 255, 255, 255 ) }
	font_stack = { "DermaDefault" }
	blocks = {}

	if ( !string.find( ml, "<" ) ) then
		ml = ml .. "<nop>"
	end

	string.gsub( ml, "([^<>]*)(<[^>]+.)([^<>]*)", ProcessMatches )

	local xOffset = 0
	local yOffset = 0
	local xSize = 0
	local xMax = 0
	local thisMaxY = 0
	local new_block_list = {}
	local ymaxes = {}
	local lineWidths = {}

	local lineHeight = 0
	for i, blk in ipairs( blocks ) do

		surface.SetFont( blk.font )
		
		blk.text = string.gsub( blk.text, "(&.-;)", unescapeEntities )

		local thisY = 0
		local curString = ""
		for j, c in utf8_codes( blk.text ) do

			local ch = utf8_char( c )

			if ( ch == "\n" ) then

				if ( thisY == 0 ) then
					thisY = lineHeight
					thisMaxY = lineHeight
				else
					lineHeight = thisY
				end

				if ( string.len( curString ) > 0 ) then
					local x1 = surface.GetTextSize( curString )

					local new_block = {
						text = curString,
						font = blk.font,
						colour = blk.colour,
						thisY = thisY,
						thisX = x1,
						offset = {
							x = xOffset,
							y = yOffset
						}
					}
					table.insert( new_block_list, new_block )
					if ( xOffset + x1 > xMax ) then
						xMax = xOffset + x1
					end
				end

				xOffset = 0
				xSize = 0
				yOffset = yOffset + thisMaxY
				thisY = 0
				curString = ""
				thisMaxY = 0

			elseif ( ch == "\t" ) then

				if ( string.len( curString ) > 0 ) then
					local x1 = surface.GetTextSize( curString )

					local new_block = {
						text = curString,
						font = blk.font,
						colour = blk.colour,
						thisY = thisY,
						thisX = x1,
						offset = {
							x = xOffset,
							y = yOffset
						}
					}
					table.insert( new_block_list, new_block )
					if ( xOffset + x1 > xMax ) then
						xMax = xOffset + x1
					end
				end
				
				curString = ""

				local xOldSize = xSize
				xSize = 0
				local xOldOffset = xOffset
				xOffset = math.ceil( ( xOffset + xOldSize ) / 50 ) * 50

				if ( xOffset == xOldOffset ) then
					xOffset = xOffset + 50
					
					if ( maxwidth and xOffset > maxwidth ) then
						-- Needs a new line
						if ( thisY == 0 ) then
							thisY = lineHeight
							thisMaxY = lineHeight
						else
							lineHeight = thisY
						end
						xOffset = 0
						yOffset = yOffset + thisMaxY
						thisY = 0
						thisMaxY = 0
					end
				end
			else
				local x, y = surface.GetTextSize( ch )

				if ( x == nil ) then return end

				if ( maxwidth and maxwidth > x ) then
					if ( xOffset + xSize + x >= maxwidth ) then

						-- need to: find the previous space in the curString
						--          if we can't find one, take off the last character
						--          and insert as a new block, incrementing the y etc

						local lastSpacePos = string.len( curString )
						for k = 1,string.len( curString ) do
							local chspace = string.sub( curString, k, k )
							if ( chspace == " " ) then
								lastSpacePos = k
							end
						end

						local previous_block = new_block_list[ #new_block_list ]
						local wrap = lastSpacePos == string.len( curString ) && lastSpacePos > 0
						if ( previous_block and previous_block.text:match(" $") and wrap and surface.GetTextSize( blk.text ) < maxwidth ) then
							-- If the block was preceded by a space, wrap the block onto the next line first, as we can probably fit it there
							local trimmed, trimCharNum = previous_block.text:gsub(" +$", "")
							if ( trimCharNum > 0 ) then
								previous_block.text = trimmed
								previous_block.thisX = surface.GetTextSize( previous_block.text )
							end
						else
							if ( wrap ) then
								-- If the block takes up multiple lines (and has no spaces), split it up
								local sequenceStartPos = utf8_offset( curString, 0, lastSpacePos )
								ch = string.match( curString, utf8_charpattern, sequenceStartPos ) .. ch
								j = utf8_offset( curString, 1, sequenceStartPos )
								curString = string.sub( curString, 1, sequenceStartPos - 1 )
							else
								-- Otherwise, strip the trailing space and start a new line
								ch = string.sub( curString, lastSpacePos + 1 ) .. ch
								j = lastSpacePos + 1
								curString = string.sub( curString, 1, math.max( lastSpacePos - 1, 0 ) )
							end

							local m = 1
							while string.sub( ch, m, m ) == " " do
								m = m + 1
							end
							ch = string.sub( ch, m )

							local x1,y1 = surface.GetTextSize( curString )

							if ( y1 > thisMaxY ) then
								thisMaxY = y1
								ymaxes[ yOffset ] = thisMaxY
								lineHeight = y1
							end

							local new_block = {
								text = curString,
								font = blk.font,
								colour = blk.colour,
								thisY = thisY,
								thisX = x1,
								offset = {
									x = xOffset,
									y = yOffset
								}
							}
							table.insert( new_block_list, new_block )

							if ( xOffset + x1 > xMax ) then
								xMax = xOffset + x1
							end

							curString = ""
						end

						xOffset = 0
						xSize = 0
						x, y = surface.GetTextSize( ch )
						yOffset = yOffset + thisMaxY
						thisY = 0
						thisMaxY = 0
					end
				end

				curString = curString .. ch

				thisY = y
				xSize = xSize + x

				if ( y > thisMaxY ) then
					thisMaxY = y
					ymaxes[ yOffset ] = thisMaxY
					lineHeight = y
				end
			end
		end

		if ( string.len( curString ) > 0 ) then

			local x1 = surface.GetTextSize( curString )

			local new_block = {
				text = curString,
				font = blk.font,
				colour = blk.colour,
				thisY = thisY,
				thisX = x1,
				offset = {
					x = xOffset,
					y = yOffset
				}
			}
			table.insert( new_block_list, new_block )

			lineHeight = thisY

			if ( xOffset + x1 > xMax ) then
				xMax = xOffset + x1
			end
			xOffset = xOffset + x1
		end
		xSize = 0
	end

	local totalHeight = 0
	for i, blk in ipairs( new_block_list ) do
		blk.height = ymaxes[ blk.offset.y ]

		if ( blk.offset.y + blk.height > totalHeight ) then
			totalHeight = blk.offset.y + blk.height
		end

		lineWidths[ blk.offset.y ] = math.max( lineWidths[ blk.offset.y ] or 0, blk.offset.x + blk.thisX )
	end

	return setmetatable( {
		totalHeight = totalHeight,
		totalWidth = xMax,
		maxWidth = maxwidth,
		lineWidths = lineWidths,
		blocks = new_block_list
	}, MarkupObject )
end

function fixmarkuppls()
	_G.markup = markup
end

-- wmat: a bad good idea
wmat = {
	Queue = {},
	Cache = {},
	Busy = false,
	HandlerURL = ''
}

if (not file.IsDir('wmat', 'DATA')) then 
	file.CreateDir 'wmat'
end

function wmat.Create(name, opts, onsuccess, onfailure)
	local crc = util.CRC(name .. '.' .. opts.URL)
	table.insert(wmat.Queue, {
		Name 		= name,
		URL 		= string.JavascriptSafe(opts.URL),
		CRC			= crc,
		Cache		= opts.Cache,
		UseHTTP 	= opts.UseHTTP,
		W 			= (opts.W or 4096),
		H 			= (opts.H or 4096),
		Timeout 	= (opts.Timeout or 5),
		UseHandler 	= opts.UseHandler != false and true or false,
		OnSuccess 	= function(this, html_mat, w, h)
			local mat
			if this.Cache and this.LoadedFromCache then
				opts.MaterialData 					= opts.MaterialData 				or {}
				opts.MaterialData['$basetexture'] 	= opts.MaterialData['$basetexture'] or html_mat:GetName()
				opts.MaterialData['$translucent'] 	= opts.MaterialData['$translucent'] or 1

				mat = CreateMaterial('wmat_' .. crc, (opts.Shader or 'UnlitGeneric'), opts.MaterialData)
				mat:SetTexture('$basetexture', html_mat:GetTexture('$basetexture'))
			else
				local rt = GetRenderTarget('wmat_' .. crc, w, h, RT_SIZE_NO_CHANGE, 0, 0, 0, 0)

				opts.MaterialData 					= opts.MaterialData 				or {}
				opts.MaterialData['$basetexture'] 	= opts.MaterialData['$basetexture'] or rt:GetName()
				opts.MaterialData['$translucent'] 	= opts.MaterialData['$translucent'] or 1

				mat = CreateMaterial('wmat_' .. crc, (opts.Shader or 'UnlitGeneric'), opts.MaterialData)
				local oldrt = render.GetRenderTarget()

				render.SetViewPort(0, 0, w, h)
				render.SetRenderTarget(rt)
				render.Clear(0, 0, 0, 0)
					cam.Start2D()
						surface.SetDrawColor(255, 255, 255, 255)
						surface.SetMaterial(html_mat)
						surface.DrawTexturedRect(0, 0, 4096, 4096)
					cam.End2D()
				render.SetViewPort(0, 0, ScrW(), ScrH())
				render.SetRenderTarget(oldrt)
			end
			
			if this.Cache and (not this.LoadedFromCache) then this:CompleteCache() end

			wmat.Cache[name] = mat

			if onsuccess then onsuccess(mat) end
		end,
		OnFailure = function(this)
			if onfailure then onfailure() end
		end,
		Data = '',
		CacheChunk = function(this, chunk)
			this.Data = this.Data .. chunk		
		end,
		CompleteCache = function(this)
			if opts.UseHTTP then
				file.Write('wmat/' .. crc .. '.png', this.Data)
			else
				local p = string.find(this.Data, ',')
				if p then
					this.Data = string.sub(this.Data, p)
				else
					print('Error parsing base64 string ' .. this.URL)
				end
				--if opts.WriteStaggered then
				--	file.WriteStaggered('wmat/' .. crc .. '.png', util.Base64Decode(this.Data), function() end)
				--else
				file.Write('wmat/' .. crc .. '.png', util.Base64Decode(this.Data))
			end	
		end
	})
end

function wmat.Get(name)
	return wmat.Cache[name]
end

function wmat.Delete(name)
	wmat.Cache[name] = nil
end

function wmat.ClearCache()
	wmat.Cache = {}
end

function wmat.SetHandler(handler)
	wmat.HandlerURL = handler
end

function wmat.Succeed()
	wmat.Handler:UpdateHTMLTexture()

	local inf = wmat.Queue[1]

	if (inf) then
		if inf.Cache and (inf.Data == '') then -- tends to happen if the handler URL goes down or lags
			inf:OnFailure()
		else
			inf:OnSuccess(wmat.Handler:GetHTMLMaterial(), inf.W, inf.H)
		end
	end
	table.remove(wmat.Queue, 1)
	wmat.Busy = false
end

function wmat.Fail()
	local inf = wmat.Queue[1]
	
	if (inf) then
		inf:OnFailure()
	end
	
	table.remove(wmat.Queue, 1)
	wmat.Busy = false
end

function wmat.Chunk(data)
	local inf = wmat.Queue[1]
	
	if (inf) then
		inf:CacheChunk(data)
	end
end

hook.Add('InitPostEntity', 'wmat.InitPostEntity', function()
	wmat.Handler = vgui.Create 'DHTML'
	wmat.Handler:SetSize(4096, 4096)
	wmat.Handler:SetPaintedManually(true)
	wmat.Handler:SetMouseInputEnabled(false)
	wmat.Handler:SetAllowLua(true)
	wmat.Handler:SetHTML([[
		<body style='margin: 0; overflow: hidden;'>
			<div id='cont'></div>
			<canvas id='canvas'/>
		</body>
		<script type='text/JavaScript'>
			var base64 = '';
			var b64size = 0;
			var step = 0;
			var chunkSize = 100 * 1024;
			var timerVar = 0;
			var w = 0;
			var h = 0;
			function handleChunk() {
				console.log('RUNLUA:wmat.Chunk("' + base64.substring(step, step+chunkSize) + '")');
				step = step + chunkSize;
				
				if (b64size < step) {
					console.log('RUNLUA:timer.Simple(0.1, wmat.Succeed)');
					clearInterval(timerVar);
				}
			}
				
			function SetImage(handler, url, imgW, imgH, timeout, shouldCache){
				base64 = '';
				b64size = 0;
				step = 0;
				timerVar = 0;
				w = imgW;
				h = imgH;
				
				var loaded = false;

				document.getElementById('cont').innerHTML = "<img id='img' width = '" + w + "' height = '" + h + "'>";
				document.getElementById('img').crossOrigin = 'Anonymous';
				
				setTimeout(function() {
					if (!loaded) {
						console.log('RUNLUA:wmat.Fail()');
					}
				}, timeout);
			
				document.getElementById('img').onload = function(){
					loaded = true;
					
					var canvas = document.getElementById('canvas');
					canvas.width = w;
					canvas.height = h;
					var ctx = canvas.getContext('2d');
					var img = document.getElementById('img');
					ctx.drawImage(img, 0, 0, w, h);
					
					if (shouldCache == 1) {
						base64 = canvas.toDataURL();
						b64size = base64.length;
						timerVar = setInterval(handleChunk, 100);
					} else {
						console.log('RUNLUA:timer.Simple(0.1, wmat.Succeed)');
					}
				}

				if (handler != 0){
					document.getElementById('img').src = handler + encodeURIComponent(url);
				}

				if (handler == 0){
					document.getElementById('img').src = url;
				}
			}
			
			function SetImageData(data, w, h){
				document.getElementById('cont').innerHTML = "<img id='img' width = '" + w + "' height = '" + h + "'>";
				document.getElementById('img').src = data;
				
				console.log('RUNLUA:timer.Simple(0.5, wmat.Succeed)');
			}
		</script>
	]])
	
	wmat.Handler.Think = function(self)               
		if (not wmat.Busy) and (#wmat.Queue > 0) then
			local info = wmat.Queue[1]
			local fexists = file.Exists('wmat/' .. info.CRC .. '.png', 'DATA')
			if fexists then
				local mat = Material('data/wmat/' .. info.CRC .. '.png', 'smooth')
				info.LoadedFromCache = true
				info:OnSuccess(mat, info.W, info.H)
				table.remove(wmat.Queue, 1)
			elseif info.UseHTTP and (not fexists) then
				wmat.Busy = true
				http.Fetch(info.URL, function(data)
					wmat.Chunk(data)
					info:CompleteCache()
					local mat = Material('data/wmat/' .. info.CRC .. '.png', 'smooth')
					info.LoadedFromCache = true
					info:OnSuccess(mat, info.W, info.H)
					table.remove(wmat.Queue, 1)
					wmat.Busy = false
				end, wmat.Fail)
			else
				self:RunJavascript('SetImage("' .. ((info.UseHandler == false) and '0' or wmat.HandlerURL) .. '", "' .. info.URL.. '", "' .. math.Clamp(info.W, 0, 4096)  .. '", "' .. math.Clamp(info.H, 0, 4096) .. '", "' .. info.Timeout * 1000 .. '", ' .. (info.Cache and 1 or 0) .. ')')
				wmat.Busy = true
			end
		end
	end
end)


--[[
wmat.Create('SUP', {
	URL = 'http://portal.superiorservers.co/static/images/favicon.png',
	W 	= 184,
	H 	= 184,
}, function(material)
	print(material)
end, function()
	print 'cunt'
end)

hook.Add('HUDPaint', 'awdawd', function()
	if wmat.Get('SUP') then 
		surface.SetDrawColor(255,255,255,255)
		surface.SetMaterial(wmat.Get('SUP'))
		surface.DrawTexturedRect(10, 10, 184, 184)
	end
end)]]
