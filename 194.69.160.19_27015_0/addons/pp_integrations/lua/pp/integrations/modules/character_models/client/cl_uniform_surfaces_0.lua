-- oink.industries
-- lua source: addons/pp_integrations/lua/pp/integrations/modules/character_models/client/cl_uniform_surfaces.lua
-- Surfaces partagées. L'image de base de chaque pièce est celle du pack.
-- Les noms et les fonctions sont des inscriptions ajoutées dans le canal de détail.
local S={}
local glass={}
local root="models/pp/fim/"
local white=Vector(1,1,1)
local cellCount,age=0,0
local entries,tiles={},{}
local pending,waiting={},{}
local advanced=render.GetDXLevel()>=90
local irisEnabled=advanced and file.Exists("shaders/fxc/pp_fim_iris_ps20b.vcs","GAME")
local visorEnabled=advanced and file.Exists("shaders/fxc/pp_fim_visiere_ps20b.vcs","GAME")
local function texture(name,w,h)
    return GetRenderTargetEx("pp_fim_"..name,w,h,RT_SIZE_NO_CHANGE,MATERIAL_RT_DEPTH_NONE,12,0,IMAGE_FORMAT_BGRA8888)
end
local function program(name,ps,base,mask)
    local vars={
        ["$pixshader"]="pp_fim_"..ps.."_ps20b",["$basetexture"]=base,["$texture1"]=mask,
        ["$linearread_basetexture"]="1",["$linearread_texture1"]="1",["$linearwrite"]="1",
        ["$copyalpha"]="1",["$ignorez"]="1",["$writedepth"]="0",["$vertextransform"]="1",
        ["$c0_x"]="1",["$c0_y"]="1",["$c0_z"]="1",["$c0_w"]="1",
        ["$c1_x"]="0",["$c1_y"]="0",["$c1_z"]="1",["$c1_w"]="1"
    }
    return CreateMaterial("pp_fim_"..name,"screenspace_general",vars)
end
local function start(target,clear)
    render.PushRenderTarget(target)
    render.OverrideAlphaWriteEnable(true,true)
    if clear then render.Clear(0,0,0,0,false,false) end
    cam.Start2D()
end
local function finish()
    cam.End2D()
    render.OverrideAlphaWriteEnable(false)
    render.PopRenderTarget()
end

local function font(name,size,weight,mono)
    local id="PP.FIM."..name
    surface.CreateFont(id,{font=mono and "Consolas" or "Roboto",size=size,weight=weight,extended=true,antialias=true})
    return id
end
local medium=font("Badge",50,900)
local small=font("Service",34,850,true)
local role=font("Duty",26,900)
local lettering=font("Embroidery",80,900)
local dataFont=font("Data",19,650,true)
local codes={"0","1","F","A","2","E","0","1","9","8","3","D","C","1","7","B"}
local embroidery = Material("pp_ui/uniform/insignes.png","smooth mips")
local stitchAreas = {
    officer={10,13,876,283}, stripes={895,13,1764,283},
    laurel={10,308,876,578}, chevron={895,308,1764,578},
    clinic={10,605,876,871}, provost={895,604,1764,871}
}
local insignia = {
    CAD="chevron", REC="chevron", SDT="chevron", CPL="stripes", CCH="stripes",
    SGT="laurel", SCH="laurel", ADJ="laurel", ADC="laurel", MJR="laurel",
    SLT="officer", LTN="officer", CNE="officer", CDT="officer"
}
local dim=Color(113,113,113)
local plate=Color(5,5,5)
local trim=Color(37,37,37)
local silver=Color(228,230,227)
local header=font("Signal",21,750,true)
local macro=font("Macro",60,900,true)
local idSizes={macro,medium,small,role,dataFont}
local slim={small,role,dataFont}
local function fitted(value,x,y,limit,fonts,tint)
    if not value or value=="" then return end
    local f=fonts[#fonts]
    for _,candidate in ipairs(fonts) do
        surface.SetFont(candidate)
        f=candidate
        if surface.GetTextSize(value)<=limit then break end
    end
    while #value>1 and surface.GetTextSize(value)>limit do
        local n=utf8.offset(value,0,#value)
        if not n then break end
        value=value:sub(1,n-1)
    end
    draw.SimpleText(value,f,x,y,tint or color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
end
local function stitched(kind,x,y,w,h,plain)
    local box=stitchAreas[kind]
    if not box or embroidery:IsError() then return false end
    local left,top,right,bottom=unpack(box)
    if plain then left=left+(right-left)*.34 end
    surface.SetMaterial(embroidery)
    surface.SetDrawColor(255,255,255,255)
    surface.DrawTexturedRectUV(x,y,w,h,left/1774,top/887,right/1774,bottom/887)
    return true
end
-- Rapport largeur / hauteur mesuré sur les UV des manches, puis des deux
-- protections d’épaule. Seules les cellules différentes sont composées.
local sleeveRatios = {
    male   = {1.25, 1.30, 1.10, 1.23, 1.31, 1.27, 1.27},
    female = { .89,  .94,  .74,  .85,  .95,  .93,  .93}
}
local motifs = {
    officer={73,69,238,226}, stripes={943,101,1123,194},
    laurel={49,345,263,547}, chevron={943,386,1123,506}
}
local function gradeMotif(design,cx,cy,stretch)
    if embroidery:IsError() then return end
    local left,top,right,bottom=unpack(motifs[design])
    local w,h=right-left,bottom-top
    local scale=math.min(56/h,222/(w*stretch))
    w,h=w*scale*stretch,h*scale
    surface.SetMaterial(embroidery)
    surface.SetDrawColor(255,255,255,255)
    surface.DrawTexturedRectUV(cx-w*.5,cy-h*.5,w,h,left/1774,top/887,right/1774,bottom/887)
end
local function inscription(text,cx,cy,height,stretch)
    if not text or text=="" then return end
    surface.SetFont(lettering)
    local w,h=surface.GetTextSize(text)
    if w<=0 or h<=0 then return end
    -- Grades à proportions constantes. Les libellés de fonction occupent
    -- toute la largeur du ruban avec une hauteur réservée par ligne.
    local sy=math.min(height/h,stretch and 226/(w*stretch) or height/h)
    local sx=stretch and sy*stretch or 230/w
    local transform=Matrix()
    transform:SetField(1,1,sx) transform:SetField(2,2,sy)
    transform:SetField(1,4,cx) transform:SetField(2,4,cy)
    cam.PushModelMatrix(transform,true)
    draw.SimpleText(text,lettering,0,0,silver,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    cam.PopModelMatrix()
end
local function caption(tile)
    local x,y=tile.x,tile.y
    local midX,midY=x+128,y+64
    local label,sub,kind=tile.label,tile.sub,tile.kind
    surface.SetDrawColor(12,14,17,255)
    surface.DrawRect(x,y,256,128)
    if kind=="band" then
        local design=label=="PM" and "provost" or "clinic"
        -- Le milieu de la couture UV est à l'extérieur du bras.
        if stitched(design,x+86,y,84,128) then
            stitched(design,x,y,86,128)
            stitched(design,x+170,y,86,128)
        else
            for i=-1,1 do fitted(label,midX+i*84,midY,80,slim) end
        end
    elseif kind=="medical" and stitched("clinic",x,y,256,128) then
        return
    elseif kind=="spectre" or kind=="grade" and label~="" then
        stitched("stripes",x,y,256,128,true)
        local stretch=(252/124)/(tile.ratio or 1.25)
        if kind=="spectre" then
            local ui=PP and PP.UI
            ui=ui and (ui.Modern or ui)
            if ui and ui.DrawSquadGlyph then
                local h=math.min(104,224/stretch)
                ui.DrawSquadGlyph(label,midX-h*stretch*.5,midY-h*.5,h,silver,h*stretch)
            end
        else
            gradeMotif(insignia[label] or "chevron",midX,y+38,stretch)
            inscription(label,midX,y+92,54,stretch)
        end
    elseif kind=="duty" then
        stitched("stripes",x,y,256,128,true)
        if sub~="" then
            inscription(label,midX,y+40,48)
            inscription(sub,midX,y+88,48)
        else
            inscription(label,midX,midY,80)
        end
    else
        stitched("stripes",x,y,256,128,true)
        if sub~="" then
            fitted(label,midX,midY-19,222,slim,silver)
            fitted(sub,midX,midY+20,222,slim,silver)
        else
            fitted(label,midX,midY,222,idSizes,silver)
        end
    end
end

-- Le contenu OLED est composé localement dans une cellule opaque de l'atlas.
-- Plusieurs porteurs et leurs aperçus peuvent partager la même cellule.
local function illuminate(tile,now,reduced)
    local x,y=tile.x,tile.y
    local pages=tile.pages
    local cursor=(now+tile.phase)/(reduced and 4 or 2.85)
    local index=math.floor(cursor)%#pages+1
    local fraction=cursor%1
    local page=pages[index]
    local reveal=reduced and 1 or math.min(fraction*9,1)
    local turn=1-(1-reveal)^3
    surface.SetDrawColor(plate)
    surface.DrawRect(x,y,256,128)
    surface.SetDrawColor(trim)
    surface.DrawRect(x+11,y+31,234,1)
    surface.DrawRect(x+11,y+91,234,1)
    draw.SimpleText(page[1],header,x+12,y+16,silver,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    draw.SimpleText(index.."/"..#pages,dataFont,x+244,y+16,dim,TEXT_ALIGN_RIGHT,TEXT_ALIGN_CENTER)
    render.SetScissorRect(x+8,y+32,x+248,y+91,true)
    fitted(page[2],x+128,y+62+math.floor((1-turn)*55),232,idSizes)
    render.SetScissorRect(0,0,0,0,false)
    draw.SimpleText(tile.foot,dataFont,x+12,y+105,silver,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
    local span=232/#pages
    for i=1,#pages do
        local start=x+12+math.floor((i-1)*span)
        surface.SetDrawColor(i==index and dim or trim)
        surface.DrawRect(start,y+118,math.floor(span)-4,3)
        if i==index then
            surface.SetDrawColor(color_white)
            surface.DrawRect(start,y+118,math.ceil((span-4)*(reduced and 1 or fraction)),3)
        end
    end
    if not reduced then
        -- Balayage lumineux sur une zone de pixels, indépendant du défilement.
        surface.SetDrawColor(175,175,175,34)
        surface.DrawRect(x+10,y+33+math.floor(fraction*54),236,2)
    end
    tile.next=now+(reduced and math.max(.2,(1-fraction)*4) or .08)
end
local function position(tile)
    local m=Matrix()
    m:SetField(1,1,252/2048) m:SetField(2,2,124/2048)
    m:SetField(1,4,(tile.x+2)/2048) m:SetField(2,4,(tile.y+2)/2048)
    return m
end

local function selectTile(label,sub,kind,display,ratio)
    if (not label or label=="") and kind~="grade" then return tiles[1] end
    sub=sub or ""
    local key=display and display.key or (kind or "text").."|"..label.."|"..sub
    if ratio then key=key.."|"..ratio end
    local tile=entries[key]
    if tile then tile.last=age return tile end
    if not waiting[key] and #pending<128 then
        waiting[key]=true
        pending[#pending+1]={key=key,label=label,sub=sub,kind=kind,display=display,ratio=ratio}
    end
    return tiles[1]
end
-- Chaque page contient 128 inscriptions. Réserver la première cellule
-- au motif vide. Une nouvelle page n'est utile que si toutes les cellules
-- ont réellement servi à l'image précédente, jamais pour un simple passage.
local function addPage()
    local first = #tiles
    local atlas = texture(first == 0 and "markings" or "markings_" .. first, 2048, 2048)
    if not atlas or atlas:IsErrorTexture() then return false end
    for i = 0, 127 do
        local tile = {x=i%8*256, y=math.floor(i/8)*128, label="", sub="", last=0, atlas=atlas}
        tile.matrix = position(tile)
        tiles[first+i+1] = tile
    end
    start(atlas,true)
    finish()
    return true
end
local cursor=1
local function flushCaptions(now,reduced)
    local drawing
    local function paint(tile)
        if drawing ~= tile.atlas then
            if drawing then finish() end
            drawing = tile.atlas
            start(drawing,false)
        end
        if tile.pages then illuminate(tile,now,reduced) else caption(tile) end
    end
    for _=1,math.min(10,#pending) do
        local req=table.remove(pending,1)
        local i
        if cellCount == #tiles then
            i=2
            for n=3,cellCount do if tiles[n].last<tiles[i].last then i=n end end
            if tiles[i].last >= age-1 and cellCount < 384 then
                if drawing then finish() drawing = nil end
                if addPage() then i = nil end
            end
        end
        if i then
            entries[tiles[i].key] = nil
        else
            cellCount = cellCount + 1
            i = cellCount
        end
        local tile=tiles[i]
        waiting[req.key]=nil
        tile.key,tile.label,tile.sub,tile.kind,tile.last=req.key,req.label,req.sub,req.kind,age
        tile.ratio=req.ratio
        tile.pages=req.display and req.display.pages
        tile.foot=req.display and req.display.foot
        tile.phase=(i*.397)%2.85
        entries[req.key]=tile
        paint(tile)
    end
    -- Tourniquet borné. Aucun rendu hors écran lorsque tous les porteurs sont absents.
    local updates=0
    for _=2,cellCount do
        cursor=cursor>=cellCount and 2 or cursor+1
        local tile=tiles[cursor]
        if tile.pages and tile.last>=age-2 and now>=tile.next then
            paint(tile)
            updates=updates+1
            if updates>=4 then break end
        end
    end
    if drawing then finish() end
end


local ready=false
local glyphs,vision
local function display(name,rt,additive)
    return CreateMaterial("pp_fim_display_"..name,"UnlitGeneric",{
        ["$basetexture"]=rt and rt:GetName() or "color/white",["$model"]="1",["$nocull"]="1",
        ["$additive"]=additive and "1" or "0",["$translucent"]="1",["$vertexcolor"]="0",
        ["$color2"]="[1 1 1]",["$alpha"]="1",["$ignorez"]="0",["$nodecal"]="1"})
end
local EYE_SHADER = "shaders/fxc/pp_fim_regard_ps20b.vcs"
local IRIS_FILE = "pp_ui/uniform/spectre_iris.png"
local styles = {
	{name = "spectre", slope = 0.32, curve = 0.02, height = 9.5, center = 0.497},
	{name = "spectre_m50", slope = 0.19, curve = 0.31, height = 8.55, center = 0.55},
	{name = "spectre_round", slope = 0, curve = 0.99, height = 6.9, center = 0.57},
}
local portrait, irisMaterial

local function prepareDisplays()
	irisMaterial = Material(IRIS_FILE, "smooth mips")
	if irisMaterial:IsError() then irisMaterial = nil end
	if not advanced or not file.Exists(EYE_SHADER, "GAME") or not irisMaterial then return end
	local source = irisMaterial:GetTexture("$basetexture")
	if not source or source:IsErrorTexture() then return end

	portrait = program("spectre_gaze", "regard", source:GetName())
	if portrait:IsError() then portrait = nil return end
	portrait:SetTexture("$basetexture", source)
end

local function ease(t, start, duration)
	local x = math.Clamp((t - start) / duration, 0, 1)

	return x * x * (3 - 2 * x)
end

local function gaze(time, reduced)
	if reduced then return 0, 1, 0, 0 end
	local t = time % 5.2
	local left = ease(t, 0.72, 0.15) - ease(t, 1.53, 0.24)
	local right = ease(t, 2.67, 0.21) - ease(t, 3.9, 0.22)
	local close = ease(t, 1.88, 0.10) - ease(t, 2, 0.15)
		+ ease(t, 4.43, 0.10) - ease(t, 4.56, 0.16)

	return right * 0.078 - left * 0.067, 1 - close, left * 0.06 - right * 0.045, (time * 0.43) % 1
end

local function drawGaze(screen, style, time, reduced)
	local x, open, y, sweep = gaze(time, reduced)
	start(screen.rt, true)
	if portrait then
		portrait:SetFloat("$c0_x", x)
		portrait:SetFloat("$c0_y", open)
		portrait:SetFloat("$c0_z", y)
		portrait:SetFloat("$c0_w", sweep)
		portrait:SetFloat("$c1_x", style.slope)
		portrait:SetFloat("$c1_y", style.curve)
		portrait:SetFloat("$c1_z", style.height)
		portrait:SetFloat("$c1_w", style.center)
		render.SetMaterial(portrait)
		render.DrawScreenQuad()
	elseif irisMaterial then
		-- Repli sur la pupille texturée pour les cartes sans le programme VCS.
		local half = 35 * open
		surface.SetMaterial(irisMaterial)
		surface.SetDrawColor(255, 255, 255, 255)
		for side = -1, 1, 2 do
			local center = 256 * (1 + style.center * side + x)
			local top = 128 + y * 24 - half
			surface.DrawTexturedRectUV(center - 32, top, 64, half * 2, 0, 0.5 - open * 0.5, 1, 0.5 + open * 0.5)
		end
	end
	finish()
	screen.initialized = true
end


local function init()
    if not addPage() then return end
    cellCount=1
    glyphs=texture("glyphs",512,256)
    start(glyphs,true)
    for x=0,23 do
        for y=0,12 do
            local choice=1+math.floor(util.SharedRandom("PP.FIM.Glyph",0,15.999,x*13+y))
            draw.SimpleText(codes[choice],dataFont,(x+.5)*512/24,(y+.5)*256/13,color_white,TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
        end
    end
    finish()
    if visorEnabled then vision=program("hologram","visiere",glyphs:GetName()) end
	local echo = vision and texture("echo12", 512, 256)
	glass.echo12 = {rt = echo, surface = display("echo12", echo or glyphs, true)}
	prepareDisplays()
	for _, style in ipairs(styles) do
		local rt = texture(style.name, 512, 256)
		glass[style.name] = {rt = rt, surface = display(style.name, rt, false)}
		drawGaze(glass[style.name], style, 0, true)
	end
    glass.nvg={surface=display("nvg",nil,true)}
    glass.flat={surface=display("flat",nil,false)}
    ready=true
end

-- Les couleurs sont préparées avant la scène. Les deux cibles de travail
-- du shader Eyes restent disponibles pour les vues à faible diversité.
local masks,live={},{}
local tones,pool={},{}
local queue,queued={},{}
local active,painter
local function requestTone(key,color)
    local pair=tones[key]
    if pair then pair.last=age return pair end
    if not queued[key] and #queue<48 then
        queued[key]=true queue[#queue+1]={key=key,color=color}
    end
end
local function irisPair(n)
    return {l=texture("iris_l_"..n,128,128),r=texture("iris_r_"..n,128,128)}
end
local function drawIris(pair,side,color)
    local shader=masks[side]
    shader:SetFloat("$c0_x",color.x)
    shader:SetFloat("$c0_y",color.y)
    shader:SetFloat("$c0_z",color.z)
    start(pair[side],true)
    render.SetMaterial(shader)
    render.DrawScreenQuad()
    finish()
end
local function prepareEyes()
    if not irisEnabled or #queue==0 then return end
    if not painter then
        for _,side in ipairs({"l","r"}) do
            local mask=root.."shared/textures/iris_masque_"..(side=="l" and "left" or "right").."_albedo"
            masks[side]=program("eye_"..side,"iris","models/humans/male/pupil_"..side,mask)
        end
        painter=irisPair(0)
    end
    for _=1,math.min(3,#queue) do
        local tone=table.remove(queue,1)
        queued[tone.key]=nil
        -- Garder les couleurs encore visibles ensemble. Une couleur sortie du
        -- champ libère sa place avant d'agrandir la réserve au-delà de 24.
        local pair
        if #pool>=24 then
            pair=pool[1]
            for i=2,#pool do if pool[i].last<pair.last then pair=pool[i] end end
            if pair.last>=age-1 and #pool<math.Clamp(game.MaxPlayers(),64,128) then pair=nil end
        end
        if pair then
            tones[pair.key]=nil
        else
            pair=irisPair(#pool+1)
            pool[#pool+1]=pair
        end
        pair.key,pair.last=tone.key,age
        drawIris(pair,"l",tone.color)
        drawIris(pair,"r",tone.color)
        tones[tone.key]=pair
    end
end
local function bindIris(mat,texture)
    if live[mat]==texture then return end
    if not live[mat] then
        local source=mat:GetTexture("$iris")
        if not source or source:IsErrorTexture() then return end
    end
    mat:SetTexture("$iris",texture)
    live[mat]=texture
end
local switches,directIris=0,false
local function eyes(left,right,p)
    if not irisEnabled then return end
    local pair=requestTone(p.irisKey,p.iris) or pool[1]
    if not pair then return end
    if active~=pair.key then
        switches=switches+1
        if not directIris then
            render.CopyTexture(pair.l,painter.l)
            render.CopyTexture(pair.r,painter.r)
        end
        active=pair.key
    end
    local target=directIris and pair or painter
    bindIris(left,target.l)
    bindIris(right,target.r)
end

local untilTime=0
local nextTick=-1
function S.Update()
    age=age+1
    if not ready then
        init()
        if not ready then return end
    end
    local t=RealTime()
    local reduced=PP and PP.UI and PP.UI.ReducedMotion and PP.UI.ReducedMotion()
    flushCaptions(t,reduced)
    prepareEyes()
    -- Une liaison directe économise deux copies GPU par changement de
    -- couleur, mais elle impose un recalcul du matériau. Garder les cibles
    -- fixes en petit groupe. Deux seuils évitent d'osciller entre les modes.
    if not directIris and switches>=24 then
        directIris=true
    elseif directIris and switches<=12 then
        directIris,active=false,nil
    end
    switches=0
	if t > untilTime then return end
	local due = t >= nextTick or reduced ~= S.reduced
	S.reduced = reduced
	if due then nextTick = t + (reduced and 1 or 1 / 30) end
	local echo = glass.echo12
	if vision and (echo.requested or 0) >= t and (due or not echo.initialized) then
		vision:SetFloat("$c0_x", t % 2048)
		vision:SetFloat("$c0_y", 1)
		vision:SetFloat("$c0_z", reduced and 0 or 1)
		start(echo.rt, true)
		render.SetMaterial(vision)
		render.DrawScreenQuad()
		finish()
		echo.initialized = true
	end

	for i, style in ipairs(styles) do
		local screen = glass[style.name]
		if (screen.requested or 0) >= t and (due or not screen.initialized) then
			drawGaze(screen, style, t + (i - 1) * 0.53, reduced)
		end
	end
end

function S.Optical(name,accent,opacity)
    local p=glass[name]
    if not p then return end
    untilTime=RealTime()+.25 p.requested=untilTime
    if p.rt and not p.initialized then return end
    if p.drawAge~=age or p.accent~=accent then
        p.surface:SetVector("$color2",accent)
        p.accent=accent
    end
    if p.drawAge~=age or p.opacity~=opacity then
        p.surface:SetFloat("$alpha",opacity)
        p.opacity=opacity
    end
    p.drawAge=age
    return p.surface
end

local labels = {}
-- Les matériaux sont partagés par les porteurs, leurs bras, les corps et les aperçus.
-- Mémoriser la dernière écriture sur la matière elle-même, jamais sur le joueur.
-- Reprendre la main à chaque PreRender et après un rechargement du contenu.
local applied = {}
local function stateFor(mat)
    local state = applied[mat]
    if not state then
        state = {}
        applied[mat] = state
    end
    return state
end
local function writeMark(mat,ink,primary,second,kind,displayData,ratio)
    if not ready then return end
    local state=labels[mat]
    if not state then
        state={} labels[mat]=state
        mat:SetInt("$detailblendmode",2)
        mat:SetFloat("$detailscale",1)
        mat:SetFloat("$detailblendfactor",1)
    end
    local tile = state.tile
    if not tile or tile.key ~= state.key or state.primary ~= primary or state.second ~= second
        or state.kind ~= kind or state.display ~= displayData or state.ratio ~= ratio or tile == tiles[1] then
        tile = selectTile(primary,second,kind,displayData,ratio)
        state.primary, state.second, state.kind = primary,second,kind
        state.display, state.ratio, state.key = displayData,ratio,tile.key
    else
        tile.last = age
    end
    if state.atlas ~= tile.atlas then
        mat:SetTexture("$detail",tile.atlas)
        state.atlas = tile.atlas
    end
    if state.tile~=tile then
        mat:SetMatrix("$detailtexturetransform",tile.matrix)
        state.tile=tile
    end
    if kind~="oled" and state.color~=ink then
        mat:SetVector("$detailtint",ink)
        state.color=ink
    end
end

-- Résoudre chaque VMT au premier besoin. Les sections restent distinctes
-- et sont entièrement invalidées quand le contenu est rechargé.
local function sectionMaterials(section)
    local prefix = root .. section .. "/"
    return setmetatable({}, {__index = function(t, name)
        local mat = Material(prefix .. name)
        if not mat or mat:IsError() then mat = false end
        rawset(t, name, mat)
        return mat
    end})
end
local common, canine = sectionMaterials("shared"), sectionMaterials("k9")
local female, male = sectionMaterials("female"), sectionMaterials("male")
local function tint(m,rgb,blend)
    if not m then return end
    local state = applied[m] or stateFor(m)
	if blend ~= nil and (state.tinted ~= age or state.blend ~= blend) then
		m:SetFloat("$blendtintcoloroverbase", blend)
		state.blend = blend
	end
    if state.tinted ~= age or state.tint ~= rgb then
        m:SetVector("$pp_tint",rgb)
        m:SetVector("$color2",rgb)
        state.tinted, state.tint = age, rgb
    end
    return state
end
local function both(section,name,color,blend)
    tint(section[name],color,blend)
    tint(section["lod3_"..name],color,blend)
end

-- Le noir des protections est légèrement vert. Une part de couleur directe
-- dans le masque évite cette dominante sans teinter les plaques grises.
local function armorBlend(profile)
	return profile.branch ~= "" and .29 or 0
end
local reflectionDark,reflection=Vector(.026,.026,.026),Vector(.15,.15,.15)
local function pane(m,profile,lod,opacity)
    if not m then return end
    local state = tint(m,profile.glass)
    if state.pane ~= age or state.opacity ~= opacity or state.black ~= profile.black then
        -- Les VMT PP copient eux-mêmes la valeur vers $frame au dessin.
        -- SetInt recalculait l'état du matériau à chaque changement de joueur.
        if state.frameProxy == nil then state.frameProxy = m:GetFloat("$pp_glass_frame") ~= nil end
        if state.frameProxy then m:SetFloat("$pp_glass_frame", opacity)
        else m:SetInt("$frame", opacity) end
        if not lod then m:SetVector("$envmaptint",opacity==255 and profile.black and reflectionDark or reflection) end
        state.pane, state.opacity, state.black = age, opacity, profile.black
    end
end
local function glazing(section,name,profile,opacity)
    opacity=opacity or profile.opacity
    pane(section[name],profile,false,opacity)
    pane(section["lod3_"..name],profile,true,opacity)
end
local function roleMaterial(name,enabled,color,bound)
    local mat=bound or common[name]
    if not mat then return end
    local state = applied[mat] or stateFor(mat)
    if enabled and color and (state.role ~= age or state.color ~= color) then
        mat:SetVector("$color2", color)
        state.color = color
    end
    local value=enabled and 1 or 0
    if state.role == age and state.visible == value then return end
    if not enabled then state.color = nil end
    state.role, state.visible = age, value
    if state.visibilityProxy == nil then state.visibilityProxy = mat:GetFloat("$pp_visibility") ~= nil end
    if state.visibilityProxy then mat:SetFloat("$pp_visibility", value)
    else mat:SetInt("$frame", value) end
    mat:SetFloat("$alpha",value)
end
local function patch(name,tintColor,text,sub,optional,kind,ratio,bound)
    local m=bound or common[name]
    if not m then return end
    local state = applied[m] or stateFor(m)
    if state.stitch ~= age or state.thread ~= tintColor then
        m:SetVector("$pp_stitch_rgb",tintColor)
        m:SetVector("$color2",tintColor)
        state.stitch, state.thread = age, tintColor
    end
    if optional then
        local visible=text and text~="" and 1 or 0
        if state.badge ~= age or state.visible ~= visible then
            m:SetFloat("$pp_opacity",visible)
            m:SetFloat("$alpha",visible)
            state.badge, state.visible = age, visible
        end
        if visible==0 then return end
    end
    writeMark(m,white,text,sub,kind,nil,ratio)
end
local function screen(name,p,bound)
    local m=bound or common[name]
    if not m then return end
    local state = applied[m] or stateFor(m)
    if state.oled ~= age or state.accent ~= p.accent then
        m:SetVector("$color2",p.accent)
        state.accent = p.accent
    end
    writeMark(m,white,p.name,nil,"oled",p.display)
    if state.oled ~= age then
        m:SetFloat("$detailblendfactor",1)
        state.oled = age
    end
end

-- Révision 32 du pack. Les huit skins gardent ces indices sur les deux K9
-- et sur les deux opérateurs. Éviter qu'un dessin différé lise la tenue précédente.
local LEAF_SLOT = 7
local LEAF_VISIBLE = root .. "shared/fim_ghillie_leaf_visible"
local LOCAL_SCREENS = {
	{index = 7, name = "oled_k9_droite"},
	{index = 8, name = "oled_k9_gauche"},
}
for _, part in ipairs(LOCAL_SCREENS) do
	local id = "pp_fim_self_" .. part.name
	part.override = "!" .. id
	part.material = CreateMaterial(id, "UnlitGeneric", {
		["$basetexture"] = root .. "shared/" .. part.name,
		["$model"] = "1",
		["$nodecal"] = "1",
	})
end

function S.ReleaseSlots(ent)
	if not ent.PPFIMSlots then return end
	for index, name in pairs(ent.PPFIMSlots) do
		local current = ent:GetSubMaterial(index)
		if current == "" or current == name then ent:SetSubMaterial(index, nil) end
	end
	ent.PPFIMSlots = nil
	ent.PPFIMSlotCheck = nil
	ent.PPFIMSlotModel = nil
end

local function assign(ent, index, name)
	-- Le moteur peut perdre une surcharge locale sans que GetSubMaterial
	-- change. Seuls les porteurs visibles réarment leurs emplacements.
	local now = RealTime()
	if ent.PPFIMSlots and ent.PPFIMSlots[index] == name and ent.PPFIMSlotCheck
		and (ent.PPFIMSlotCheck[index] or 0) > now then return true end
	local current = ent:GetSubMaterial(index)
	if current ~= "" and current ~= name then return false end
	if current ~= name then ent:SetSubMaterial(index, name) end
	ent.PPFIMSlots = ent.PPFIMSlots or {}
	ent.PPFIMSlotCheck = ent.PPFIMSlotCheck or {}
	ent.PPFIMSlotCheck[index] = now + .25
	ent.PPFIMSlots[index] = name
	ent.PPFIMSlotModel = ent:GetModel()

	return true
end

local function localScreens(ent, p)
	for _, part in ipairs(LOCAL_SCREENS) do
		if assign(ent, part.index, part.override) then screen(nil, p, part.material) end
	end
end

local function dog(ent,p)
	local blend = armorBlend(p)
	both(canine,"k9_armor",p.armor,blend)
	both(canine,"k9_armor_metal",p.armor,blend)
    both(canine,"k9_harness",p.dye)
    local skin=ent:GetSkin()
    both(canine,skin>0 and string.format("k9_eye_left_%02d",skin+1) or "k9_eye_left",p.iris)
    local hat=ent:GetBodygroup(3)
    if hat==2 then glazing(canine,"k9_goggle_glass",p)
    elseif hat==3 then glazing(canine,"k9_gasmask_glass",p) end
    if ent:GetBodygroup(1)==0 then
        local coin=common.medaille_k9
        if coin then writeMark(coin,p.thread,"K9",p.number,"tag") end
    end
	if ent:GetBodygroup(2) == 1 then
		if ent == LocalPlayer() then
			localScreens(ent, p)
		else
			screen("oled_k9_gauche", p)
			screen("oled_k9_droite", p)
		end
	end
end

local function translucentParts(p, hat, mask)
    if hat>=7 and hat<=11 or mask==1 or mask==2 or mask==6 then
        local visor = p.branch=="spectre" and hat>=7 and hat<=9
        glazing(common,"t_helmet_glass_glass_basecolor",p,visor and 128 or p.opacity)
    end
    if mask==3 then glazing(common,"fim_m50_lenses",p) end
    if mask==4 then glazing(common,"fim_nrbc_glass",p) end
    if hat==12 then glazing(common,"fim_pilot_display",p) end
    patch("patch_fonction",white,p.functionTitle,p.functionExtra,true,"duty")
    patch("patch_medical",white,p.medic and "MÉDECIN" or "",nil,true,"medical")
    -- Le badge de soin reste visible en cas de cumul avec la police militaire.
    patch("patch_brassard",white,p.police and "PM" or p.medic and "MEDECIN" or "",nil,true,"band")
end

local hairMaterials = {"fim_female_hair", "lod3_fim_female_hair"}
local function led(m, p)
    if m then
        local state = applied[m] or stateFor(m)
        if state.led ~= age or state.accent ~= p.accent then
            m:SetVector("$pp_tint",p.accent)
            m:SetVector("$emissiveblendtint",p.accent)
            state.accent = p.accent
        end
        if state.led ~= age then
            m:SetFloat("$pp_led_strength",1)
            m:SetFloat("$emissiveblendstrength",1)
            m:SetFloat("$detailblendfactor",0)
            state.led = age
        end
    end
end
local function gradePatch(ent, p, vest, bound)
	local ratios = p.female and sleeveRatios.female or sleeveRatios.male
	local ratio = ratios[(vest == 2 or vest == 3) and vest + 4 or ent:GetBodygroup(4) + 1] or ratios[1]
	if p.branch == "spectre" then
		patch("patch_grade", white, p.medic and "spectre_medic" or "spectre", nil, false, "spectre", ratio, bound)
	else
		patch("patch_grade", white, p.rank, nil, false, "grade", ratio, bound)
	end
end

local function opaqueParts(ent, p, preview, hat)
    local vest = ent:GetBodygroup(6)
    both(common,"fim_clothing_atlas",p.dye)
    if hat==1 then both(common,"t_beret_black_basecolor",p.beret) end
    if vest>0 then both(common,"fim_kevlar_atlas",white) end
    if p.female then
        local full = ent:GetBodygroup(2) == 1
        for _, id in ipairs(hairMaterials) do
            local m = female[id]
            local state = tint(m,p.hair)
            if state and (state.hair ~= age or state.full ~= full) then
                m:SetFloat("$alpha",full and 0 or 1)
                m:SetFloat("$alphatestreference",full and 1.01 or .35)
                state.hair, state.full = age, full
            end
        end
    end
    if ent:GetBodygroup(12)==1 then led(common.fim_infiltration_devices, p) end
	-- Le VMT de base reste toujours invisible. Seul le porteur reçoit la variante visible.
	if p.ghillie then
		if assign(ent, LEAF_SLOT, LEAF_VISIBLE) then roleMaterial("fim_ghillie_leaf_visible", true, p.leaf) end
	elseif ent.PPFIMSlots then
		S.ReleaseSlots(ent)
	end
    roleMaterial("medical_medbag_1",p.medic)
    gradePatch(ent, p, vest)
    patch("patch_regiment",p.thread,p.regiment)
    if vest>0 then screen("oled",p) end
    if preview or EyePos():DistToSqr(ent:GetRenderOrigin() or ent:GetPos()) < 360 * 360 then
        local materials = p.female and female or male
        local left = materials[p.female and "female_eye_1" or "t_eyeball_left"]
        local right = materials[p.female and "female_eye_0" or "t_eyeball_right"]
        if left and right then eyes(left,right,p) end
    end
    local far=common.lod3_iris_neutres
    if far then
        if not labels[far] then
            local mask=common.iris_masque_far
            if mask then
                far:SetInt("$detailblendmode",2)
                far:SetFloat("$detailscale",1)
                far:SetFloat("$detailblendfactor",1)
                far:SetTexture("$detail",mask:GetTexture("$basetexture"))
            end
            labels[far]={}
        end
        local state=labels[far]
        if state.irisAge~=age or state.iris~=p.iris then
            far:SetVector("$detailtint",p.iris)
            state.irisAge,state.iris=age,p.iris
        end
    end
end

-- N'isoler que les deux passes connues des opérateurs. Laisser les aperçus,
-- les remplacements de matériau et les autres vues sur le chemin complet.
local opaquePass = bit.bor(STUDIO_RENDER or 1, STUDIO_TWOPASS or 8)
local transparentPass = bit.bor(opaquePass, STUDIO_TRANSPARENCY or 0x80000000)
local lastOpaque, lastTransparent, passAge
local lastSource, lastProfile, sourceAge, hiddenLeaf
local sequence = 0
function S.Apply(ent, p, preview, flags)
	sequence = sequence + 1
	lastSource, lastProfile, sourceAge = ent, p, age
	if passAge ~= age then lastOpaque, lastTransparent, passAge = nil, nil, age end
	if p.dog then
		dog(ent, p)
		lastOpaque, lastTransparent = ent, ent

		return
	end
    local hat = ent:GetBodygroup(1)
    local pass = flags and bit.tobit(flags)
    local separate = not preview and (pass == opaquePass or pass == transparentPass)
        and (ent:IsPlayer() or ent.PPUniformOwnDraw or ent.PPUniformBound)
        and ent:GetRenderMode() == RENDERMODE_NORMAL and ent:GetMaterial() == ""
    if not separate or pass == opaquePass then
		opaqueParts(ent, p, preview, hat)
		lastOpaque = ent
	end
    if not separate or pass == transparentPass then
		translucentParts(p, hat, ent:GetBodygroup(3))
		lastTransparent = ent
	end
end

-- Le moteur peut lier un matériau après le dessin d'un autre porteur.
-- Les appels habituels sont déjà prêts. Sur un dessin manuel ou différé,
-- ne rétablir que la surface demandée, sans refaire les yeux ni les cibles GPU.
local overlays = {patch_fonction = true, patch_medical = true, patch_brassard = true}
function S.ProxyInit(proxy, _, values)
	proxy.slot = values.slot
	proxy.overlay = overlays[values.slot]
end
function S.Bind(proxy, mat, ent)
	local slot = proxy.slot
	if slot == "leaf" then
		if mat ~= hiddenLeaf then
			roleMaterial(nil, false, nil, mat)
			hiddenLeaf = mat
		end

		return
	end
	local overlay = proxy.overlay
	if slot ~= "oled" and passAge == age and ((overlay and ent == lastTransparent) or (not overlay and ent == lastOpaque)) then return end

	-- Le moteur rappelle le même proxy pour plusieurs maillages. Le cache
	-- expire au prochain dessin, changement de porteur ou début d'image.
	local state = applied[mat]
	if state and state.source == ent and state.sequence == sequence and state.boundAge == age then return end
	if ent ~= lastSource or not lastProfile or sourceAge ~= age then
		if not IsValid(ent) then return end
		local model = ent:GetModel()
		local uniform = PPChar.Uniform
		if not uniform.Supported(model) then return end
		if not ent.RenderOverride and ent:GetClass() == "prop_ragdoll" then uniform.Attach(ent) end
		lastSource, lastProfile, sourceAge = ent, S.ReadProfile(ent, model), age
	end
	local p = lastProfile
	state = state or stateFor(mat)
	state.source, state.sequence, state.boundAge = ent, sequence, age
	if overlay then
		if ent ~= lastTransparent then lastTransparent = nil end
	elseif ent ~= lastOpaque then
		lastOpaque = nil
	end
	if slot == "dye" then
		tint(mat, p.dye)
	elseif slot == "beret" then
		tint(mat, p.beret)
	elseif slot == "armor" and p.armor then
		tint(mat, p.armor, armorBlend(p))
	elseif slot == "led" then
		led(mat, p)
	elseif slot == "oled" then
		screen(nil, p, mat)
	elseif slot == "medaille_k9" then
		writeMark(mat, p.thread, "K9", p.number, "tag")
	elseif slot == "patch_grade" then
		gradePatch(ent, p, ent:GetBodygroup(6), mat)
	elseif slot == "patch_regiment" then
		patch(nil, p.thread, p.regiment, nil, false, nil, nil, mat)
	elseif slot == "patch_fonction" then
		patch(nil, white, p.functionTitle, p.functionExtra, true, "duty", nil, mat)
	elseif slot == "patch_medical" then
		patch(nil, white, p.medic and "MÉDECIN" or "", nil, true, "medical", nil, mat)
	elseif slot == "patch_brassard" then
		patch(nil, white, p.police and "PM" or p.medic and "MEDECIN" or "", nil, true, "band", nil, mat)
	elseif slot == "medbag" then
		roleMaterial(nil, p.medic, nil, mat)
	end
end

function S.Hands(p)
	sequence = sequence + 1
	lastOpaque = nil
    both(common,"fim_clothing_atlas",p.dye)
end
function S.Changed()
	lastSource, lastProfile, hiddenLeaf = nil, nil, nil
	lastOpaque, lastTransparent = nil, nil
    table.Empty(common)
    table.Empty(canine)
    table.Empty(female)
    table.Empty(male)
    labels,live,applied={},{},{}
	if ready then
		portrait = nil
		prepareDisplays()
        for _, screen in pairs(glass) do
            screen.initialized = false
            screen.drawAge = nil
        end
	end
end
return S

