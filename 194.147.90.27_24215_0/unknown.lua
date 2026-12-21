-- oink.industries
-- lua source: easychat_macro_processor
			-- MACRO_INPUT: string, the input passed to the macro
			-- ^ this does not exclude other macros, tags, whatsoever, youll have to do it yourself

			local chars = MACRO_INPUT:Split("")
			for i=1, #chars do
				chars[i] = ("<translate=0,%d>%s"):format(i, chars[i])
			end

			-- returning here "applies" your changes
			return table.concat(chars)
		
