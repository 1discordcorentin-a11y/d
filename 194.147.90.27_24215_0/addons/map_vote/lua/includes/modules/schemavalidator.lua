-- oink.industries
-- lua source: addons/map_vote/lua/includes/modules/schemavalidator.lua








SchemaValidator={}



function SchemaValidator.Optional(valueType)
return{
type=valueType,
name="optional",
Validate=function(self,value)
if value==nil then
 return true,""
end

 return self.type:Validate(value)
end
}
end


function SchemaValidator.Bool()
return{
name="bool",
Optional=function(self)
return SchemaValidator.Optional(self)
end,
Validate=function(_,value)
if type(value)~="boolean"then
 return false,"value must be a boolean but was ".. type(value)
end

 return true,""
end
}
end







function SchemaValidator.Int(opts)
return{
name="int",
min=opts.min,
max=opts.max,
Optional=function(self)
return SchemaValidator.Optional(self)
end,
Validate=function(self,value)
if type(value)~="number"then
 return false,"value must be a number but was ".. type(value)
end

 if math.floor(value)~=value then
 return false,"value must be an integer"
end

 if self.min&&value<self.min then
 return false,"value must be greater than or equal to ".. self.min
 end

 if self.max&&value>self.max then
 return false,"value must be less than or equal to ".. self.max
 end

 return true,""
end
}
end








function SchemaValidator.Object(tbl)
return{
fields=tbl,
name="table",
Optional=function(self)
return SchemaValidator.Optional(self)
end,
HasField=function(self,key)
return self.fields[key]~=nil
 end,
ValidateField=function(self,key,value)
local fieldType=self.fields[key]
if!fieldType then
 return false,"key ".. key .. " is not in in object"
end

 local ok,err=fieldType:Validate(value)
if!ok then
 return false,"key ".. key .. " ".. err
 end

 return true,""
end,
Validate=function(self,value)
if type(value)~="table"then
 return false,"value must be a table but was ".. type(value)
end

 for key,fieldType in pairs(self.fields)do
 local ok,err=fieldType:Validate(value[key])
if!ok then
 return false,"key ".. key .. " ".. err
 end
 end

 return true,""
end
}
end



function SchemaValidator.List(t)
return{
type=t,
name="list",
Optional=function(self)
return SchemaValidator.Optional(self)
end,
Validate=function(self,value)
if type(value)~="table"then
 return false,"value must be a table but was ".. type(value)
end

 for i,val in ipairs(value)do
 local ok,err=self.type:Validate(val)
if!ok then
 return false,"index ".. i .. " ".. err
 end
 end

 return true,""
end
}
end




function SchemaValidator.Map(keyType,valueType)
return{
keyType=keyType,
type=valueType,
name="map",
Optional=function(self)
return SchemaValidator.Optional(self)
end,
Validate=function(self,value)
if type(value)~="table"then
 return false,"value must be a table but was ".. type(value)
end

 for key,val in pairs(value)do
 local keyOk,keyErr=self.keyType:Validate(key)
if!keyOk then
 return false,"key ".. key .. " ".. keyErr
 end

 local valueOk,valueErr=self.type:Validate(val)
if!valueOk then
 return false,"key ".. key .. " ".. valueErr
 end
 end

 return true,""
end
}
end



function SchemaValidator.Number(opts)
opts=opts||{}
return{
name="number",
min=opts.min,
max=opts.max,
Optional=function(self)
return SchemaValidator.Optional(self)
end,
Validate=function(self,value)
if type(value)~="number"then
 return false,"value must be a number but was ".. type(value)
end
 if self.min&&value<opts.min then
 return false,"value must be greater than or equal to ".. self.min
 end

 if self.max&&value>opts.max then
 return false,"value must be less than or equal to ".. self.max
 end


 return true,""
end
}
end


function SchemaValidator.String()
return{
name="string",
Optional=function(self)
return SchemaValidator.Optional(self)
end,
Validate=function(_,value)
if type(value)~="string"then
 return false,"value must be a string but was ".. type(value)
end

 return true,""
end
}
end
