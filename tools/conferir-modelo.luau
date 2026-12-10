-- lune run tools/conferir-modelo.luau <arquivo.rbxm>: resume a estrutura de um modelo baixado do Roblox
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local inst = roblox.deserializeModel(fs.readFile(process.args[1]))
local n, comTex, comSA, partes = 0, 0, 0, 0
local minV, maxV = nil, nil
local exemplos = {}
local function ver(i, nivel)
	if i:IsA("BasePart") then
		partes += 1
		local p = i.CFrame.Position
		local h = i.Size / 2
		local a, b = p - h, p + h
		minV = if minV then minV:Min(a) else a
		maxV = if maxV then maxV:Max(b) else b
	end
	if i.ClassName == "MeshPart" then
		n += 1
		if i.TextureID ~= "" then comTex += 1 end
		if #exemplos < 4 then table.insert(exemplos, i.Name .. " tex=" .. tostring(i.TextureID) .. " pos=" .. tostring(i.CFrame.Position)) end
	end
	if i.ClassName == "SurfaceAppearance" then comSA += 1 end
	for _, c in i:GetChildren() do ver(c, nivel + 1) end
end
local topo = {}
for _, i in inst do
	table.insert(topo, i.ClassName .. " " .. i.Name)
	ver(i, 0)
end
print(("::notice::topo=%s | partes=%d meshparts=%d comTextura=%d surfaceAppearance=%d"):format(table.concat(topo, ","), partes, n, comTex, comSA))
print(("::notice::caixa min=%s max=%s"):format(tostring(minV), tostring(maxV)))
print("::notice::exemplos: " .. table.concat(exemplos, " | "))
