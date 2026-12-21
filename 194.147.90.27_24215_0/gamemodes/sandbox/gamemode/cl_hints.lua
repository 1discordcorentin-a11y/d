-- oink.industries
-- lua source: gamemodes/sandbox/gamemode/cl_hints.lua


local cl_showhints=CreateClientConVar("cl_showhints","1",true,false,"Whether to display popup hints.")


local ProcessedHints={}




local function LookupBinding(group)

local key=input.LookupBinding(group)

if!key then
 return "'".. string.lower(group).. " not bound'"
end

 return "'".. string.upper(key).. "'"

end




local function ThrowHint(name)
if!cl_showhints:GetBool()||engine.IsPlayingDemo()then return end

 local text=language.GetPhrase("Hint_".. name)
text=string.gsub(text,"%%([^%%]+)%%",LookupBinding)

GAMEMODE:AddNotify(text,NOTIFY_HINT,20)

surface.PlaySound("ambient/water/drip".. math.random(1,4).. ".wav")

end





function GM:AddHint(name,delay)

if ProcessedHints[ name]then return end

 timer.Create("HintSystem_".. name,delay,1,function()ThrowHint(name)end)
ProcessedHints[ name]=true

end




function GM:SuppressHint(name)

timer.Remove("HintSystem_".. name)

end


GM:AddHint("OpeningMenu",30)


GM:AddHint("Annoy1",5)
GM:AddHint("Annoy2",7)
