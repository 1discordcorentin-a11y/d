-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/libraries/custommesh.lua
local root = (GM or GAMEMODE).FolderName .. "/gamemode/meshes/"

if SERVER then
	AddCSLuaFile()

	for _, name in ipairs(file.Find(root .. "*.lua", "LUA")) do
		AddCSLuaFile(root .. name)
	end

	return
end

DarkRP.CustomMesh = DarkRP.CustomMesh or {}
local customMesh = DarkRP.CustomMesh
local handles = customMesh.handles or {}
customMesh.handles = handles

local handleMeta = {}
handleMeta.__index = handleMeta

function handleMeta:Destroy()
	if self.destroyed then return end
	self.destroyed = true
	handles[self] = nil

	for _, part in ipairs(self.parts) do
		part.mesh:Destroy()
	end

	self.parts = {}
end

-- Draw inside a 3D rendering hook. Reuse the optional model matrix between frames.
function handleMeta:Draw(matrix)
	if self.destroyed then return end
	if matrix then cam.PushModelMatrix(matrix) end

	for _, part in ipairs(self.parts) do
		render.SetMaterial(part.material)
		part.mesh:Draw()
	end

	if matrix then cam.PopModelMatrix() end
end

-- Packed parts: material path, vertices {x, y, z, nx, ny, nz, u, v}, triangle indices.
-- Each call creates independent GPU resources; the owner must call Destroy().
function customMesh.Create(data)
	local handle = setmetatable({parts = {}}, handleMeta)
	local success, message = pcall(function()
		for _, part in ipairs(data) do
			assert(#part.indices % 3 == 0, "Custom mesh indices must describe triangles")
			local triangles = {}

			for index, vertexId in ipairs(part.indices) do
				local vertex = assert(part.vertices[vertexId], "Invalid custom mesh vertex index")
				local normal = Vector(vertex[4], vertex[5], vertex[6])
				normal:Normalize()
				triangles[index] = {
					pos = Vector(vertex[1], vertex[2], vertex[3]),
					normal = normal,
					u = vertex[7], v = vertex[8],
				}
			end

			local material = Material(part.material)
			assert(not material:IsError(), "Missing custom mesh material: " .. part.material)
			local mesh = Mesh(material)
			table.insert(handle.parts, {mesh = mesh, material = material})
			mesh:BuildFromTriangles(triangles)
		end
	end)

	if not success then
		handle:Destroy()
		error(message, 2)
	end

	handles[handle] = true
	return handle
end

function customMesh.Load(name)
	assert(type(name) == "string" and name:match("^[%w_%-]+$"), "Invalid custom mesh name")
	return customMesh.Create(include(root .. name .. ".lua"))
end

hook.Add("ShutDown", "DarkRP.CustomMesh", function()
	for handle in pairs(handles) do
		handle:Destroy()
	end
end)

