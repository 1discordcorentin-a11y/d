-- oink.industries
-- lua source: lua/autorun/textscreens_util.lua
if SERVER then
	CreateConVar("sbox_maxtextscreens", "1", FCVAR_NOTIFY)
end

if CLIENT then

	properties.Add("addPermaScreen", {
		MenuLabel = "Make perma textscreen",
		Order = 2001,
		MenuIcon = "icon16/transmit.png",

		Filter = function(self, ent, ply)
			return ent:GetClass() == "sammyservers_textscreen" and not ent:GetNWBool("isPermaTextScreen") and ply:IsSuperAdmin()
		end,

		Action = function(self, ent)
			if not ent:IsValid() then return false end
			RunConsoleCommand("SS_TextScreen", "add", ent:EntIndex())
		end
	})

	properties.Add("removePermaScreen", {
		MenuLabel = "Remove perma textscreen",
		Order = 2002,
		MenuIcon = "icon16/transmit_delete.png",

		Filter = function(self, ent, ply)
			return ent:GetClass() == "sammyservers_textscreen" and ent:GetNWBool("isPermaTextScreen") and ply:IsSuperAdmin()
		end,

		Action = function(self, ent)
			if not ent:IsValid() then return end
			RunConsoleCommand("SS_TextScreen", "delete", ent:EntIndex())
		end
	})

elseif SERVER then

	local textscreens = {}

	hook.Add("InitPostEntity", "sammyservers_textscreen", function()
		local data = file.Read("sammyservers_textscreens.txt", "DATA")
		if not data then return end
		textscreens = util.JSONToTable(data)
		local n = 0
		for k, v in next, textscreens do
			if v.map == game.GetMap() then
				local ent = ents.Create("sammyservers_textscreen")
				ent:SetPos(v.pos)
				ent:SetAngles(v.ang)
				ent.uniqueid = v.uniqueid
				ent:Spawn()
				ent:UpdateSettings(v.text, v.twoway)
				ent:SetNWBool("isPermaTextScreen", true)
				n = n + 1
			end
		end
		print("Spawned " .. n .. " textscreens for map " .. game.GetMap())
	end)


	concommand.Add("SS_TextScreen", function(ply, cmd, args)		
		if not (ply:IsSuperAdmin() and #args == 2 and (args[1] == "delete" or args[1] == "add")) then
			return 
		end

		local ent = Entity(args[2])

		if not (ent:IsValid() and ent:GetClass() == "sammyservers_textscreen") then return end

		if args[1] == "add" then
			ent.uniqueid = math.random(0, 2^32)
			local tbl = {
				uniqueid = ent.uniqueid,
				map = game.GetMap(),
				pos = ent:GetPos(),
				ang = ent:GetAngles(),
				twoway = ent:GetNWBool("twoway"),
				text = {}
			}
			for n = 1, 5 do
				tbl.text[n] = {text = ent:GetNWString("text" .. n), color = {r = ent:GetNWInt("r" .. n), g = ent:GetNWInt("g" .. n), b = ent:GetNWInt("b" .. n), a = ent:GetNWInt("a" .. n)}, size = ent:GetNWInt("size" .. n)}
			end
			table.insert(textscreens, tbl)
			file.Write("sammyservers_textscreens.txt", util.TableToJSON(textscreens))
			ent:SetNWBool("isPermaTextScreen", true)

			ply:ChatPrint("Textscreen made permament and saved.")
		else
			for k, v in next, textscreens do
				if v.uniqueid == ent.uniqueid then
					table.remove(textscreens, k)
					break
				end
			end
			ent:Remove()
			file.Write("sammyservers_textscreens.txt", util.TableToJSON(textscreens))
			ply:ChatPrint("Textscreen removed and is no longer permanent.")
		end
	end)

end
