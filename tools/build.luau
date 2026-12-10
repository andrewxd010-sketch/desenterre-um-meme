-- Monta o place do zero a partir de src/ (o mapa é gerado por código quando o servidor liga).
-- Uso: lune run tools/build.luau build/DesenterreUmMeme.rbxl
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")

local out = process.args[1]
assert(out, "uso: lune run tools/build.luau <saida .rbxl>")

local game = roblox.Instance.new("DataModel")
local Instance = roblox.Instance

-- serviços que o jogo usa
local services = {}
for _, nome in { "Workspace", "ReplicatedStorage", "ServerScriptService", "StarterPlayer", "StarterGui", "Lighting", "Players", "SoundService", "ServerStorage", "ReplicatedFirst", "StarterPack" } do
	services[nome] = game:GetService(nome)
end

local sps = Instance.new("StarterPlayerScripts")
sps.Name = "StarterPlayerScripts"
sps.Parent = services.StarterPlayer
local scs = Instance.new("StarterCharacterScripts")
scs.Name = "StarterCharacterScripts"
scs.Parent = services.StarterPlayer

-- chão e spawn mínimos (o servidor refaz o resto)
local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnLocation"
spawn.Anchored = true
spawn.Size = roblox.Vector3.new(14, 1, 14)
spawn.CFrame = roblox.CFrame.new(0, 0.5, 30)
spawn.Parent = services.Workspace

local chao = Instance.new("Part")
chao.Name = "Baseplate"
chao.Anchored = true
chao.Size = roblox.Vector3.new(400, 2, 400)
chao.CFrame = roblox.CFrame.new(0, -1, 0)
chao.Parent = services.Workspace

local EXT = { { ".server.lua", "Script" }, { ".client.lua", "LocalScript" }, { ".lua", "ModuleScript" } }
local function classOf(file)
	for _, e in EXT do
		if file:sub(-#e[1]) == e[1] then return e[2], file:sub(1, -#e[1] - 1) end
	end
	return nil
end

local n = 0
local function aplicar(parent, dir)
	for _, entry in fs.readDir(dir) do
		local path = dir .. "/" .. entry
		if fs.isDir(path) then
			local inst = parent:FindFirstChild(entry)
			if not inst then
				inst = Instance.new("Folder")
				inst.Name = entry
				inst.Parent = parent
			end
			aplicar(inst, path)
		else
			local cls, name = classOf(entry)
			if cls then
				local s = Instance.new(cls)
				s.Name = name
				s.Source = fs.readFile(path)
				s.Parent = parent
				n += 1
				print("  + " .. cls .. " " .. name)
			end
		end
	end
end

for nome, svc in services do
	local dir = "src/" .. nome
	if fs.isDir(dir) then aplicar(svc, dir) end
end

fs.writeFile(out, roblox.serializePlace(game))
print(("Place montado: %s (%d scripts)"):format(out, n))
