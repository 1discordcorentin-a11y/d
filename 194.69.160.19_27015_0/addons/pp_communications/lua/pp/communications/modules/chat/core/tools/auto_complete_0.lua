-- oink.industries
-- lua source: addons/pp_communications/lua/pp/communications/modules/chat/core/tools/auto_complete.lua
echat.auto_complete = echat.auto_complete or {}

function echat:AddAutoComplete(uid, func)
	if echat.config.autocompleters[uid] ~= false then
		echat.auto_complete[uid] = func
	end
end

function echat:AddCommandHelper(command_text)
	local fn = function(text)
		local command_input = (text or ""):match("^%S+") or ""
		local is_typing_args = string.find(text or "", "%s") ~= nil

		if string.find(command_input, "/", 1, true) ~= 1 then return nil end

    	if is_typing_args then
    		if command_text == command_input then
				return {{type="command", replace="command", text=command_text}}
			end

			return nil
    	end

    	if (string.find(command_text, command_input, 1, true) ~= nil) && not string.find(command_input, command_text, 1, true) then
			return {{type="command", replace="command", text=command_text}}
		end
		return nil
	end
	self:AddAutoComplete(command_text,fn)
end

