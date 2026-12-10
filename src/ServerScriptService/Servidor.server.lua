-- Servidor do Desenterre um Meme: dados, cavar, sorteio, quintal, loja, baú, códigos, evento e Robux.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("MemeConfig"))
local Mapa = require(script.Parent:WaitForChild("Mapa"))

local mapa = Mapa.construir()

----------------------------------------------------------------------
-- Remotes
----------------------------------------------------------------------
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
local function remote(classe, nome)
	local r = Instance.new(classe)
	r.Name = nome
	r.Parent = remotes
	return r
end
local evEstado = remote("RemoteEvent", "Estado")
local evAviso = remote("RemoteEvent", "Aviso")
local evAbrirLoja = remote("RemoteEvent", "AbrirLoja")
local evVoo = remote("RemoteEvent", "Voo")
local rfCavar = remote("RemoteFunction", "Cavar")
local rfComprarPa = remote("RemoteFunction", "ComprarPa")
local rfVender = remote("RemoteFunction", "Vender")
local rfVenderComuns = remote("RemoteFunction", "VenderComuns")
local rfCodigo = remote("RemoteFunction", "Codigo")
local evIrQuintal = remote("RemoteEvent", "IrQuintal")
remotes.Parent = ReplicatedStorage

----------------------------------------------------------------------
-- Dados
----------------------------------------------------------------------
local store = nil
pcall(function()
	store = DataStoreService:GetDataStore("DesenterreUmMeme_v1")
end)

local dados = {} -- [player] = tabela salva
local sessao = {} -- [player] = coisas que não salvam (quintal, cooldown, passes)

local function novoPerfil()
	return {
		dinheiro = Config.DinheiroInicial,
		pa = 1,
		memes = {},
		dex = {},
		sorteCavadas = 0,
		mutCavadas = 0,
		mutMult = 1,
		codigos = {},
		bauProx = 0,
		cavadas = 0,
		totalGanho = 0,
	}
end

local function carregar(player)
	local perfil = nil
	if store then
		local ok, res = pcall(function()
			return store:GetAsync("u" .. player.UserId)
		end)
		if ok and type(res) == "table" then perfil = res end
		if not ok then warn("Falha ao carregar dados:", res) end
	end
	local base = novoPerfil()
	perfil = perfil or base
	for k, v in base do
		if perfil[k] == nil then perfil[k] = v end
	end
	return perfil
end

local function salvar(player)
	local d = dados[player]
	if not d or not store then return end
	local ok, err = pcall(function()
		store:SetAsync("u" .. player.UserId, d)
	end)
	if not ok then warn("Falha ao salvar dados:", err) end
end

----------------------------------------------------------------------
-- Cálculos
----------------------------------------------------------------------
local function temPasse(player, nome)
	local s = sessao[player]
	return s and s.passes[nome] == true
end

local function profundidade(player)
	local d = dados[player]
	local pa = Config.Pas[d.pa] or Config.Pas[1]
	local prof = pa.prof
	if temPasse(player, "ProfundidadeX2") then prof *= 2 end
	return prof
end

local function numPedestais(player)
	return Config.PedestaisBase + (if temPasse(player, "MaisPedestais") then Config.PedestaisExtra else 0)
end

local function temasCompletos(d)
	local n = 0
	local lista = {}
	for _, tema in Config.Temas do
		local completo = true
		for _, m in tema.memes do
			if not d.dex[m.id] then completo = false break end
		end
		if completo then
			n += 1
			table.insert(lista, tema.id)
		end
	end
	return n, lista
end

local function ordenarMemes(d)
	table.sort(d.memes, function(a, b)
		return Config.RendaDoMeme(a) > Config.RendaDoMeme(b)
	end)
end

local function multDinheiro(player)
	local d = dados[player]
	local mult = 1 + Config.BonusTemaCompleto * (temasCompletos(d))
	if temPasse(player, "DinheiroX2") then mult *= 2 end
	return mult
end

local function rendaPorSegundo(player)
	local d = dados[player]
	local total = 0
	local n = numPedestais(player)
	for i = 1, math.min(n, #d.memes) do
		total += Config.RendaDoMeme(d.memes[i])
	end
	return total * multDinheiro(player)
end

----------------------------------------------------------------------
-- Evento: Chuva de Memes
----------------------------------------------------------------------
local chuvaAtiva = false
ReplicatedStorage:SetAttribute("ChuvaProx", os.time() + Config.ChuvaIntervalo)
ReplicatedStorage:SetAttribute("ChuvaFim", 0)

----------------------------------------------------------------------
-- Quintal (visual)
----------------------------------------------------------------------
local quintais = mapa:WaitForChild("Quintais")
local donoDoQuintal = {} -- [indice] = player

local function limparVisual(quintal)
	local v = quintal:FindFirstChild("Memes")
	if v then v:Destroy() end
end

local function totem(parent, ped: BasePart, item, renda)
	local meme = Config.MemePorId[item.m]
	if not meme then return end
	local rar = Config.RaridadePorId[meme.raridade]
	local mod = Config.ModPorId[item.mod or "Normal"]
	local mut = Config.MutPorId[item.mut or "Nenhuma"]
	local esc = mod.escala or 1
	local cor = rar.cor
	if mut and mut.cor then cor = mut.cor end
	local cubo = Mapa.part({
		Parent = parent, Name = item.m,
		Size = Vector3.new(3, 3, 3) * esc,
		CFrame = ped.CFrame * CFrame.new(0, 0.8 + 1.5 * esc, 0),
		Color = cor,
		Material = if item.mut == "Dourado" then Enum.Material.Foil elseif item.mut == "Bugado" or item.mut == "ArcoIris" then Enum.Material.Neon else Enum.Material.SmoothPlastic,
		CanCollide = false,
	})
	for _, face in { Enum.NormalId.Front, Enum.NormalId.Back, Enum.NormalId.Left, Enum.NormalId.Right } do
		local sg = Instance.new("SurfaceGui")
		sg.Face = face
		sg.LightInfluence = 0
		sg.Parent = cubo
		local l = Instance.new("TextLabel")
		l.Size = UDim2.fromScale(1, 1)
		l.BackgroundTransparency = 1
		l.TextScaled = true
		l.Text = meme.emoji
		l.Parent = sg
	end
	if item.mut and item.mut ~= "Nenhuma" then
		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new(mut.cor)
		pe.LightEmission = 1
		pe.Size = NumberSequence.new(0.4, 0)
		pe.Rate = 8
		pe.Speed = NumberRange.new(2)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Lifetime = NumberRange.new(0.8)
		pe.Parent = cubo
	end
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(180, 54)
	bb.StudsOffset = Vector3.new(0, 2.6 * esc, 0)
	bb.MaxDistance = 60
	bb.Parent = cubo
	local nome = Instance.new("TextLabel")
	nome.Size = UDim2.fromScale(1, 0.55)
	nome.BackgroundTransparency = 1
	nome.Font = Enum.Font.FredokaOne
	nome.TextScaled = true
	nome.TextColor3 = rar.cor
	nome.TextStrokeTransparency = 0
	local extras = {}
	if mod.id ~= "Normal" then table.insert(extras, mod.nome) end
	if mut.id ~= "Nenhuma" then table.insert(extras, mut.nome) end
	nome.Text = meme.nome .. (if #extras > 0 then " (" .. table.concat(extras, ", ") .. ")" else "")
	nome.Parent = bb
	local din = Instance.new("TextLabel")
	din.Size = UDim2.fromScale(1, 0.45)
	din.Position = UDim2.fromScale(0, 0.55)
	din.BackgroundTransparency = 1
	din.Font = Enum.Font.FredokaOne
	din.TextScaled = true
	din.TextColor3 = Color3.fromRGB(120, 255, 120)
	din.TextStrokeTransparency = 0
	din.Text = "$" .. Config.Formatar(renda) .. "/s"
	din.Parent = bb
end

local function atualizarQuintal(player)
	local s = sessao[player]
	if not s or not s.quintal then return end
	local d = dados[player]
	local q = s.quintal
	limparVisual(q)
	local pasta = Instance.new("Folder")
	pasta.Name = "Memes"
	pasta.Parent = q
	local peds = q:WaitForChild("Pedestais")
	local n = numPedestais(player)
	local mult = multDinheiro(player)
	for i = 1, 16 do
		local ped = peds:FindFirstChild("P" .. i)
		if ped then
			ped.Transparency = if i <= n then 0 else 0.6
		end
		local item = d.memes[i]
		if ped and item and i <= n then
			totem(pasta, ped, item, Config.RendaDoMeme(item) * mult)
		end
	end
end

local function pegarQuintal(player)
	for i = 1, Mapa.QUINTAIS do
		if not donoDoQuintal[i] then
			donoDoQuintal[i] = player
			local q = quintais:FindFirstChild("Quintal" .. i)
			local placa = q:FindFirstChild("PlacaDono")
			local l = placa and placa:FindFirstChild("Dono", true)
			if l then l.Text = "Quintal de " .. player.DisplayName end
			return q, i
		end
	end
	return nil
end

local function soltarQuintal(player)
	for i, p in donoDoQuintal do
		if p == player then
			donoDoQuintal[i] = nil
			local q = quintais:FindFirstChild("Quintal" .. i)
			if q then
				limparVisual(q)
				local l = q:FindFirstChild("Dono", true)
				if l then l.Text = "Quintal livre" end
			end
		end
	end
end

----------------------------------------------------------------------
-- Estado para o cliente
----------------------------------------------------------------------
local function enviarEstado(player)
	local d = dados[player]
	if not d then return end
	ordenarMemes(d)
	local _, completos = temasCompletos(d)
	local renda = rendaPorSegundo(player)
	player:SetAttribute("Renda", renda)
	player:SetAttribute("Profundidade", profundidade(player))
	player:SetAttribute("Dinheiro", d.dinheiro)
	player:SetAttribute("Pa", d.pa)
	player:SetAttribute("SorteCavadas", d.sorteCavadas)
	player:SetAttribute("MutCavadas", d.mutCavadas)
	player:SetAttribute("BauProx", d.bauProx)
	player:SetAttribute("NumMemes", #d.memes)
	local ls = player:FindFirstChild("leaderstats")
	if ls then
		ls.Dinheiro.Value = d.dinheiro
		ls.Memes.Value = #d.memes
	end
	local s = sessao[player]
	evEstado:FireClient(player, {
		dinheiro = d.dinheiro,
		renda = renda,
		pa = d.pa,
		prof = profundidade(player),
		memes = d.memes,
		dex = d.dex,
		pedestais = numPedestais(player),
		multDinheiro = multDinheiro(player),
		completos = completos,
		sorteCavadas = d.sorteCavadas,
		mutCavadas = d.mutCavadas,
		mutMult = d.mutMult,
		cavadas = d.cavadas,
		passes = s and s.passes or {},
		quintal = s and s.indiceQuintal,
	})
	atualizarQuintal(player)
end

local function aviso(player, txt, cor)
	evAviso:FireClient(player, txt, cor)
end

----------------------------------------------------------------------
-- Montes de terra
----------------------------------------------------------------------
local pastaMontes = workspace:WaitForChild("Montes")
local montesPorZona = { 0, 0, 0 }

local covaDoMonte = {} -- [monte] = cova

local function criarMonte(zona: number)
	local tema = Config.Temas[zona]
	local zr = Mapa.ZONA_Z[zona]
	-- o monte anda: tem uma base e balança de um lado para o outro (mais rápido nas zonas longe)
	local baseX = math.random(-15, 15)
	local baseZ = math.random(zr.z1 + 10, zr.z0 - 10)
	local prof = Config.ProfEm(baseZ)
	local x, z = baseX, baseZ
	local monte = Mapa.part({
		Parent = pastaMontes, Name = "Monte",
		Shape = Enum.PartType.Ball,
		Size = Vector3.new(8, 8, 8),
		CFrame = CFrame.new(x, -1.2, z),
		Color = Color3.fromRGB(130, 85, 45):Lerp(tema.cor, 0.15),
		Material = Enum.Material.Ground,
		CanCollide = false,
	})
	monte:SetAttribute("Zona", zona)
	monte:SetAttribute("Prof", prof)
	monte:SetAttribute("BaseX", baseX)
	monte:SetAttribute("BaseZ", baseZ)
	monte:SetAttribute("AmpX", math.random(8, 14) + zona * 2)
	monte:SetAttribute("AmpZ", math.random(2, 6))
	monte:SetAttribute("Vel", (0.35 + 0.15 * zona) * (0.8 + math.random() * 0.4))
	monte:SetAttribute("Fase", math.random() * math.pi * 2)
	monte.CFrame = CFrame.new(Config.PosMonte(monte, workspace:GetServerTimeNow()))
	local brilho = Instance.new("ParticleEmitter")
	brilho.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	brilho.Color = ColorSequence.new(Color3.fromRGB(255, 240, 150))
	brilho.LightEmission = 1
	brilho.Size = NumberSequence.new(0.6, 0)
	brilho.Rate = 6
	brilho.Speed = NumberRange.new(2, 4)
	brilho.Lifetime = NumberRange.new(1)
	brilho.EmissionDirection = Enum.NormalId.Top
	brilho.Parent = monte
	local bb = Instance.new("BillboardGui")
	bb.Name = "Info"
	bb.Size = UDim2.fromOffset(110, 40)
	bb.StudsOffset = Vector3.new(0, 4, 0)
	bb.MaxDistance = 450
	bb.Parent = monte
	local l = Instance.new("TextLabel")
	l.Name = "Prof"
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0
	l.Text = "⛏️ " .. prof .. "m"
	l.Parent = bb
	montesPorZona[zona] += 1
	return monte
end

for zona = 1, #Config.Temas do
	for _ = 1, Config.MontesPorZona do
		criarMonte(zona)
	end
end

local naSacada, arremessarPa

local function removerMonte(monte)
	local zona = monte:GetAttribute("Zona")
	local cova = covaDoMonte[monte]
	covaDoMonte[monte] = nil
	monte:Destroy()
	if cova then
		task.delay(1.5, function() cova.ocupada = false end)
	end
	montesPorZona[zona] -= 1
	task.delay(if chuvaAtiva then 1 else Config.RespawnMonte, function()
		if montesPorZona[zona] < Config.MontesPorZona * (if chuvaAtiva then 2 else 1) then
			criarMonte(zona)
		end
	end)
end

----------------------------------------------------------------------
-- Sorteio (o coração do jogo)
----------------------------------------------------------------------
local rng = Random.new()

local function sortear(player, monte)
	local d = dados[player]
	local zona = monte:GetAttribute("Zona")
	local prof = monte:GetAttribute("Prof")
	local tema = Config.Temas[zona]

	local sorte = 1
	local fontes = {}
	if d.sorteCavadas > 0 then
		sorte *= Config.SorteDaPa
		d.sorteCavadas -= 1
		table.insert(fontes, "Pá da Sorte")
	end
	if chuvaAtiva then
		sorte *= Config.ChuvaSorte
		table.insert(fontes, "Chuva de Memes")
	end
	-- monte mais fundo dentro do tema = um pouco mais de sorte
	local fundo = (prof - tema.profMin) / math.max(1, tema.profMax - tema.profMin)
	sorte *= 1 + fundo * 0.5

	-- 1) qual meme
	local lista = {}
	local total = 0
	for _, m in tema.memes do
		local r = Config.RaridadePorId[m.raridade]
		local w = r.peso * (if r.ordem > 1 then sorte else 1)
		table.insert(lista, { m = m, w = w })
		total += w
	end
	for _, m in Config.Secretos do
		local w = Config.RaridadePorId.Secreto.peso * sorte
		table.insert(lista, { m = m, w = w })
		total += w
	end
	local x = rng:NextNumber() * total
	local escolhido = lista[1]
	for _, e in lista do
		x -= e.w
		if x <= 0 then escolhido = e break end
	end
	local chanceMeme = math.max(1, math.floor(total / escolhido.w + 0.5))

	-- 2) modificador (a escada)
	local mod = "Normal"
	for i = #Config.Modificadores, 2, -1 do
		local mo = Config.Modificadores[i]
		if rng:NextNumber() < math.min(0.9, sorte / mo.chance) then
			mod = mo.id
			break
		end
	end

	-- 3) mutação
	local mutMult = 1
	if d.mutCavadas > 0 then
		mutMult = d.mutMult
		d.mutCavadas -= 1
		table.insert(fontes, "Dado de Mutação")
	end
	if chuvaAtiva then mutMult *= 2 end
	local mut = "Nenhuma"
	for i = #Config.Mutacoes, 2, -1 do
		local mu = Config.Mutacoes[i]
		if rng:NextNumber() < math.min(0.9, mutMult / mu.chance) then
			mut = mu.id
			break
		end
	end

	local item = {
		u = string.sub(HttpService:GenerateGUID(false), 1, 8),
		m = escolhido.m.id,
		mod = mod,
		mut = mut,
	}
	local novo = not d.dex[item.m]
	d.dex[item.m] = true
	d.cavadas += 1

	local vendidoAuto = false
	if #d.memes >= Config.InventarioMax then
		-- inventário cheio: vende o mais fraco entre ele e o novo
		ordenarMemes(d)
		local pior = d.memes[#d.memes]
		if Config.RendaDoMeme(pior) < Config.RendaDoMeme(item) then
			table.remove(d.memes, #d.memes)
			table.insert(d.memes, item)
			d.dinheiro += Config.RendaDoMeme(pior) * Config.VendaMult
		else
			d.dinheiro += Config.RendaDoMeme(item) * Config.VendaMult
			vendidoAuto = true
		end
	else
		table.insert(d.memes, item)
	end

	return {
		item = item,
		sorte = math.floor(sorte * 10 + 0.5) / 10,
		fontes = fontes,
		chanceMeme = chanceMeme,
		chanceMod = if mod ~= "Normal" then Config.ModPorId[mod].chance else nil,
		chanceMut = if mut ~= "Nenhuma" then Config.MutPorId[mut].chance else nil,
		renda = Config.RendaDoMeme(item) * multDinheiro(player),
		novo = novo,
		vendidoAuto = vendidoAuto,
	}
end

naSacada = function(pos: Vector3): boolean
	-- só vale arremessar de cima da sacada (a área de lançar)
	local S = Config.Sacada
	return pos.Y >= S.yMin and pos.X >= S.xMin and pos.X <= S.xMax and pos.Z >= S.zMin and pos.Z <= S.zMax
end

-- a pá sai da mão do jogador, gira no ar em arco e cai no monte (todo mundo vê)
arremessarPa = function(player, origem: Vector3, ponto: Vector3)
	local d = dados[player]
	local pa = Config.Pas[(d and d.pa) or 1] or Config.Pas[1]
	-- a pá vira uma lança: cabo comprido no eixo Z, lâmina na ponta da frente (-Z)
	local modelo = Instance.new("Model")
	modelo.Name = "PaVoando"
	modelo:SetAttribute("Dono", player.UserId)
	local cabo = Mapa.part({ Parent = modelo, Name = "Cabo", Size = Vector3.new(0.4, 0.4, 6), Color = Color3.fromRGB(140, 95, 55), CanCollide = false, CanQuery = false })
	local lamina = Mapa.part({ Parent = modelo, Name = "Lamina", Size = Vector3.new(1.8, 0.25, 2.2), Color = pa.cor, Material = Enum.Material.Metal, CanCollide = false, CanQuery = false })
	modelo.PrimaryPart = cabo
	local rastro = Instance.new("Trail")
	local a0 = Instance.new("Attachment")
	a0.Position = Vector3.new(0.9, 0, 0)
	a0.Parent = lamina
	local a1 = Instance.new("Attachment")
	a1.Position = Vector3.new(-0.9, 0, 0)
	a1.Parent = lamina
	rastro.Attachment0 = a0
	rastro.Attachment1 = a1
	rastro.Lifetime = 0.35
	rastro.Color = ColorSequence.new(Color3.fromRGB(255, 240, 150))
	rastro.Transparency = NumberSequence.new(0.1, 1)
	rastro.LightEmission = 1
	rastro.Parent = lamina
	modelo.Parent = workspace

	local inicio = origem + Vector3.new(0, 3, 0)
	local fim = ponto + Vector3.new(0, 3, 0)
	local dur, altura = Config.VooPa(inicio, fim)
	evVoo:FireClient(player, inicio, fim, dur, altura)
	local function posicionar(t)
		local pos = Config.PosicaoVoo(inicio, fim, altura, t)
		local prox = Config.PosicaoVoo(inicio, fim, altura, math.min(1, t + 0.02))
		local dir = prox - pos
		if dir.Magnitude < 1e-3 then dir = fim - inicio end
		local cf = CFrame.lookAt(pos, pos + dir.Unit) * CFrame.Angles(0, 0, t * math.pi * 4)
		cabo.CFrame = cf
		lamina.CFrame = cf * CFrame.new(0, 0, -4)
	end
	local t0 = os.clock()
	while true do
		local t = math.min(1, (os.clock() - t0) / dur)
		posicionar(t)
		if t >= 1 then break end
		RunService.Heartbeat:Wait()
	end
	-- acertou algum monte? (onde ele está AGORA, que ele anda)
	local agora = workspace:GetServerTimeNow()
	local acerto, menor = nil, Config.RaioAcerto
	for _, m in pastaMontes:GetChildren() do
		if not m:GetAttribute("Ocupado") then
			local p = Config.PosMonte(m, agora)
			local dd = (Vector3.new(p.X, 0, p.Z) - Vector3.new(ponto.X, 0, ponto.Z)).Magnitude
			if dd <= menor then acerto, menor = m, dd end
		end
	end
	if acerto then
		acerto:SetAttribute("Ocupado", true)
		acerto:SetAttribute("ParadoX", Config.PosMonte(acerto, agora).X)
		acerto:SetAttribute("ParadoZ", Config.PosMonte(acerto, agora).Z)
		acerto.CFrame = CFrame.new(Config.PosMonte(acerto, agora))
	end
	-- a pá crava no chão (de ponta, inclinada) e a terra voa
	local vinda = (fim - inicio) * Vector3.new(1, 0, 1)
	if vinda.Magnitude < 1e-3 then vinda = Vector3.new(0, 0, -1) end
	local topo = ponto + Vector3.new(0, 4, 0)
	local cravada = CFrame.lookAt(topo, topo + vinda.Unit + Vector3.new(0, -1.6, 0))
	cabo.CFrame = cravada
	lamina.CFrame = cravada * CFrame.new(0, 0, -4)
	local terra = Instance.new("ParticleEmitter")
	terra.Color = ColorSequence.new(Color3.fromRGB(120, 80, 40))
	terra.Size = NumberSequence.new(1, 0.3)
	terra.Speed = NumberRange.new(18, 30)
	terra.SpreadAngle = Vector2.new(40, 40)
	terra.Acceleration = Vector3.new(0, -60, 0)
	terra.Lifetime = NumberRange.new(0.9)
	terra.EmissionDirection = Enum.NormalId.Top
	terra.Rate = 0
	local poeira = Mapa.part({ Parent = modelo, Name = "Poeira", Size = Vector3.new(1, 1, 1), CFrame = CFrame.new(ponto + Vector3.new(0, 1, 0)), Transparency = 1, CanCollide = false, CanQuery = false })
	terra.Parent = poeira
	terra:Emit(if acerto then 40 else 15)
	task.wait(0.55)
	task.delay(2.5, function() modelo:Destroy() end)
	return acerto
end

rfCavar.OnServerInvoke = function(player, ponto)
	local d = dados[player]
	local s = sessao[player]
	if not d or not s then return { ok = false, erro = "Carregando..." } end
	if typeof(ponto) ~= "Vector3" then return { ok = false } end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return { ok = false } end
	if not naSacada(root.Position) then
		return { ok = false, erro = "Pise na faixa amarela para lançar a pá!" }
	end
	local C = Config.Corredor
	ponto = Vector3.new(math.clamp(ponto.X, C.xMin + 2, C.xMax - 2), 0, math.clamp(ponto.Z, C.zFim, C.zIni - 2))
	local prof = Config.ProfEm(ponto.Z)
	if prof > profundidade(player) then
		return { ok = false, erro = "LONGE DEMAIS! Ali tem " .. prof .. "m, sua pá alcança " .. profundidade(player) .. "m", fundo = true }
	end
	local agora = os.clock()
	if agora - (s.ultimaCavada or 0) < 1 then
		return { ok = false }
	end
	s.ultimaCavada = agora
	local monte = arremessarPa(player, root.Position, ponto)
	if not dados[player] then return { ok = false } end
	if not monte or not monte.Parent then
		return { ok = false, errou = true, erro = "ERROU! A terra fugiu 😅" }
	end
	local resultado = sortear(player, monte)
	removerMonte(monte)
	resultado.ok = true
	enviarEstado(player)
	return resultado
end

----------------------------------------------------------------------
-- Loja, vender, códigos, quintal
----------------------------------------------------------------------
rfComprarPa.OnServerInvoke = function(player, i)
	local d = dados[player]
	if not d or type(i) ~= "number" then return false end
	local pa = Config.Pas[i]
	if not pa then return false end
	if i ~= d.pa + 1 then
		return false, if i <= d.pa then "Você já tem essa pá!" else "Compre a pá anterior primeiro!"
	end
	if d.dinheiro < pa.preco then return false, "Dinheiro insuficiente!" end
	d.dinheiro -= pa.preco
	d.pa = i
	enviarEstado(player)
	return true, "Comprou " .. pa.nome .. "! Agora cava até " .. profundidade(player) .. "m"
end

rfVender.OnServerInvoke = function(player, uid)
	local d = dados[player]
	if not d or type(uid) ~= "string" then return false end
	for i, item in d.memes do
		if item.u == uid then
			local valor = Config.RendaDoMeme(item) * Config.VendaMult * multDinheiro(player)
			table.remove(d.memes, i)
			d.dinheiro += valor
			enviarEstado(player)
			return true, "Vendeu por $" .. Config.Formatar(valor)
		end
	end
	return false
end

rfVenderComuns.OnServerInvoke = function(player)
	local d = dados[player]
	if not d then return false end
	ordenarMemes(d)
	local n = numPedestais(player)
	local total, qtd = 0, 0
	for i = #d.memes, n + 1, -1 do
		local item = d.memes[i]
		local meme = Config.MemePorId[item.m]
		if meme and Config.RaridadePorId[meme.raridade].ordem <= 2 and item.mut == "Nenhuma" then
			total += Config.RendaDoMeme(item) * Config.VendaMult * multDinheiro(player)
			qtd += 1
			table.remove(d.memes, i)
		end
	end
	d.dinheiro += total
	enviarEstado(player)
	if qtd == 0 then return false, "Nada para vender (os memes do quintal ficam)." end
	return true, string.format("Vendeu %d memes por $%s", qtd, Config.Formatar(total))
end

rfCodigo.OnServerInvoke = function(player, txt)
	local d = dados[player]
	if not d or type(txt) ~= "string" then return false end
	local cod = string.upper((string.gsub(txt, "%s", "")))
	local c = Config.Codigos[cod]
	if not c then return false, "Código inválido" end
	if d.codigos[cod] then return false, "Você já usou esse código" end
	d.codigos[cod] = true
	local partes = {}
	if c.dinheiro then
		d.dinheiro += c.dinheiro
		table.insert(partes, "$" .. Config.Formatar(c.dinheiro))
	end
	if c.sorteCavadas then
		d.sorteCavadas += c.sorteCavadas
		table.insert(partes, c.sorteCavadas .. " Pás da Sorte")
	end
	enviarEstado(player)
	return true, "Código resgatado: " .. table.concat(partes, " + ")
end

local function irQuintal(player)
	local s = sessao[player]
	local char = player.Character
	if not s or not s.quintal or not char then return end
	local entrada = s.quintal:FindFirstChild("Entrada")
	if entrada then
		char:PivotTo(entrada.CFrame * CFrame.new(0, 3, 0) * CFrame.Angles(0, math.rad(180), 0))
	end
end
evIrQuintal.OnServerEvent:Connect(irQuintal)

-- abrir a loja pelo balcão
local loja = mapa:WaitForChild("Loja")
local promptLoja = loja:FindFirstChild("AbrirLoja", true)
if promptLoja then
	promptLoja.Triggered:Connect(function(player)
		evAbrirLoja:FireClient(player, "Pas")
	end)
end

-- venda, barraca de sorte e máquina de mutação
for nome, aba in { AbrirVenda = "Memes", AbrirRobux = "Robux", AbrirMaquina = "Robux" } do
	local pr = mapa:FindFirstChild(nome, true)
	if pr then
		pr.Triggered:Connect(function(player)
			evAbrirLoja:FireClient(player, aba)
		end)
	end
end

-- baú grátis
local bau = mapa:WaitForChild("BauGratis")
local promptBau = bau:FindFirstChild("PegarBau", true)
if promptBau then
	promptBau.Triggered:Connect(function(player)
		local d = dados[player]
		if not d then return end
		local agora = os.time()
		if agora < d.bauProx then
			local f = d.bauProx - agora
			aviso(player, string.format("O baú abre de novo em %d:%02d", f // 60, f % 60), Color3.fromRGB(255, 120, 120))
			return
		end
		local premio = math.max(150, math.floor(rendaPorSegundo(player) * 90))
		d.dinheiro += premio
		d.sorteCavadas += 2
		d.bauProx = agora + Config.BauIntervalo
		aviso(player, "🎁 Presente do Bitu: $" .. Config.Formatar(premio) .. " + 2 Pás da Sorte!", Color3.fromRGB(255, 220, 0))
		enviarEstado(player)
	end)
end

----------------------------------------------------------------------
-- Robux
----------------------------------------------------------------------
local produtos = {} -- [productId] = função(player, d)
for _, p in Config.ProdutosSorte do
	if p.id ~= 0 then
		produtos[p.id] = function(player, d)
			d.sorteCavadas += p.qtd
			aviso(player, string.format("🍀 +%d Pás da Sorte! (sorte x%d)", p.qtd, Config.SorteDaPa), Color3.fromRGB(120, 255, 120))
		end
	end
end
for _, p in Config.ProdutosMutacao do
	if p.id ~= 0 then
		produtos[p.id] = function(player, d)
			d.mutCavadas += p.qtd
			d.mutMult = math.max(d.mutMult, p.mult)
			aviso(player, string.format("🎲 Próximas %d cavadas com mutação x%d!", d.mutCavadas, d.mutMult), Color3.fromRGB(255, 120, 255))
		end
	end
end

MarketplaceService.ProcessReceipt = function(info)
	local player = Players:GetPlayerByUserId(info.PlayerId)
	local d = player and dados[player]
	if not d then return Enum.ProductPurchaseDecision.NotProcessedYet end
	local f = produtos[info.ProductId]
	if not f then return Enum.ProductPurchaseDecision.NotProcessedYet end
	d.recibos = d.recibos or {}
	if d.recibos[info.PurchaseId] then return Enum.ProductPurchaseDecision.PurchaseGranted end
	f(player, d)
	d.recibos[info.PurchaseId] = true
	-- guarda só os últimos recibos
	local n = 0
	for _ in d.recibos do n += 1 end
	if n > 50 then d.recibos = { [info.PurchaseId] = true } end
	enviarEstado(player)
	salvar(player)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

local function checarPasses(player)
	local s = sessao[player]
	for nome, gp in Config.Gamepasses do
		if gp.id ~= 0 then
			local ok, tem = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, gp.id)
			end)
			s.passes[nome] = ok and tem or false
			player:SetAttribute("Passe_" .. nome, s.passes[nome])
		end
	end
end

MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, comprou)
	if not comprou or not sessao[player] then return end
	for nome, gp in Config.Gamepasses do
		if gp.id == id then
			sessao[player].passes[nome] = true
			player:SetAttribute("Passe_" .. nome, true)
			aviso(player, "✅ " .. gp.nome .. " ativado!", Color3.fromRGB(120, 255, 120))
		end
	end
	enviarEstado(player)
end)

----------------------------------------------------------------------
-- Entrada e saída
----------------------------------------------------------------------
local function placaCabeca(player, char)
	local head = char:WaitForChild("Head", 10)
	if not head then return end
	local bb = Instance.new("BillboardGui")
	bb.Name = "RendaCabeca"
	bb.Size = UDim2.fromOffset(160, 36)
	bb.StudsOffset = Vector3.new(0, 2.6, 0)
	bb.MaxDistance = 70
	bb.Parent = head
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.TextColor3 = Color3.fromRGB(120, 255, 120)
	l.TextStrokeTransparency = 0
	l.Text = ""
	l.Parent = bb
	local function atualizar()
		l.Text = "$" .. Config.Formatar(player:GetAttribute("Renda") or 0) .. "/s"
	end
	atualizar()
	player:GetAttributeChangedSignal("Renda"):Connect(atualizar)
end

local function aoEntrar(player)
	local ls = Instance.new("Folder")
	ls.Name = "leaderstats"
	local din = Instance.new("NumberValue")
	din.Name = "Dinheiro"
	din.Parent = ls
	local mm = Instance.new("IntValue")
	mm.Name = "Memes"
	mm.Parent = ls
	ls.Parent = player

	dados[player] = carregar(player)
	sessao[player] = { passes = {} }
	local q, idx = pegarQuintal(player)
	sessao[player].quintal = q
	sessao[player].indiceQuintal = idx
	checarPasses(player)

	player.CharacterAdded:Connect(function(char)
		task.spawn(placaCabeca, player, char)
	end)
	if player.Character then task.spawn(placaCabeca, player, player.Character) end
	enviarEstado(player)
end
Players.PlayerAdded:Connect(aoEntrar)
for _, p in Players:GetPlayers() do
	task.spawn(aoEntrar, p)
end

Players.PlayerRemoving:Connect(function(player)
	salvar(player)
	soltarQuintal(player)
	dados[player] = nil
	sessao[player] = nil
end)

game:BindToClose(function()
	if RunService:IsStudio() then return end
	for _, p in Players:GetPlayers() do
		task.spawn(salvar, p)
	end
	task.wait(3)
end)

----------------------------------------------------------------------
-- Laços: renda por segundo, autosave, placar e Chuva de Memes
----------------------------------------------------------------------
task.spawn(function()
	while true do
		task.wait(1)
		for player, d in dados do
			local r = rendaPorSegundo(player)
			if r > 0 then
				d.dinheiro += r
				d.totalGanho += r
				player:SetAttribute("Dinheiro", d.dinheiro)
				local ls = player:FindFirstChild("leaderstats")
				if ls then ls.Dinheiro.Value = d.dinheiro end
			end
		end
	end
end)

task.spawn(function()
	while true do
		task.wait(60)
		for player in dados do
			task.spawn(salvar, player)
		end
	end
end)

local lista = mapa:FindFirstChild("Lista", true)
task.spawn(function()
	while true do
		local top = {}
		for player, d in dados do
			table.insert(top, { nome = player.DisplayName, v = d.dinheiro, r = rendaPorSegundo(player) })
		end
		table.sort(top, function(a, b) return a.r > b.r end)
		local linhas = { "🏆 MAIS RENDA ($/s)" }
		for i = 1, math.min(8, #top) do
			table.insert(linhas, string.format("%d. %s  $%s/s", i, top[i].nome, Config.Formatar(top[i].r)))
		end
		if lista then lista.Text = table.concat(linhas, "\n") end
		task.wait(10)
	end
end)

task.spawn(function()
	while true do
		local prox = ReplicatedStorage:GetAttribute("ChuvaProx")
		if os.time() >= prox and not chuvaAtiva then
			chuvaAtiva = true
			ReplicatedStorage:SetAttribute("ChuvaFim", os.time() + Config.ChuvaDuracao)
			for _, p in Players:GetPlayers() do
				aviso(p, "🌧️ CHUVA DE MEMES! Sorte x" .. Config.ChuvaSorte .. " por 2 minutos!", Color3.fromRGB(0, 200, 255))
			end
			for zona = 1, #Config.Temas do
				for _ = 1, Config.MontesPorZona do
					criarMonte(zona)
				end
			end
		elseif chuvaAtiva and os.time() >= ReplicatedStorage:GetAttribute("ChuvaFim") then
			chuvaAtiva = false
			ReplicatedStorage:SetAttribute("ChuvaFim", 0)
			ReplicatedStorage:SetAttribute("ChuvaProx", os.time() + Config.ChuvaIntervalo)
		end
		task.wait(1)
	end
end)
