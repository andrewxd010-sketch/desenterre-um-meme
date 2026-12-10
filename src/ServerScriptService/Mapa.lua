-- Monta o mapa por código, no layout do vale comprido: praça com lojas perto do spawn, raia central
-- de grama indo para longe (-z) com os montes, quintais cercados à esquerda, paredão de terra à direita,
-- linha de alcance máximo, areia e água no fim. As medidas batem com o modelo do Blender (mapa/).
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage:WaitForChild("MemeConfig"))

local Mapa = {}

local BRANCO_GRADE = Color3.fromRGB(250, 250, 250)
local CORES = {
	grama1 = Color3.fromRGB(120, 220, 60),
	grama2 = Color3.fromRGB(100, 200, 50),
	terra = Color3.fromRGB(150, 100, 60),
	terraEscura = Color3.fromRGB(110, 70, 40),
	creme = Color3.fromRGB(245, 236, 220),
	argila = Color3.fromRGB(204, 120, 92),
	pessego = Color3.fromRGB(255, 190, 150),
	visor = Color3.fromRGB(35, 30, 32),
	amarelo = Color3.fromRGB(255, 220, 0),
	azul = Color3.fromRGB(0, 120, 255),
	verde = Color3.fromRGB(0, 170, 70),
}
Mapa.CORES = CORES

-- Medidas do mapa (1 unidade = 1 stud)
Mapa.RAIA = { xMin = -40, xMax = 40, zIni = 80, zFim = -300 }
Mapa.ZONA_Z = {                -- cada zona: z inicial (mais perto) e final (mais longe)
	{ z0 = 0, z1 = -100 },
	{ z0 = -100, z1 = -200 },
	{ z0 = -200, z1 = -300 },
}
Mapa.QUINTAIS = 8
Mapa.QUINTAL_X = -87
Mapa.SPAWN = Vector3.new(-10, 0, 52)

local function part(props)
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = Enum.Material.SmoothPlastic
	-- bola achatada: Ball força tamanho uniforme, então usa bloco + malha de esfera
	local esferaMesh = false
	if props.Shape == Enum.PartType.Ball and props.Size and not (props.Size.X == props.Size.Y and props.Size.Y == props.Size.Z) then
		esferaMesh = true
	end
	for k, v in props do
		if k ~= "Parent" and k ~= "Shape" and k ~= "Size" then p[k] = v end
	end
	if props.Shape and not esferaMesh then p.Shape = props.Shape end
	if props.Size then p.Size = props.Size end
	if props.CFrame then p.CFrame = props.CFrame end
	if esferaMesh then
		local m = Instance.new("SpecialMesh")
		m.MeshType = Enum.MeshType.Sphere
		m.Parent = p
	end
	p.Parent = props.Parent
	return p
end
Mapa.part = part

local function texto(parent, txt, tamanho, cor, face)
	local sg = Instance.new("SurfaceGui")
	sg.Face = face or Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 30
	sg.LightInfluence = 0
	sg.Parent = parent
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromScale(1, 1)
	l.BackgroundTransparency = 1
	l.Text = txt
	l.TextScaled = true
	l.Font = Enum.Font.FredokaOne
	l.TextColor3 = cor or Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0
	l.TextStrokeColor3 = Color3.new(0, 0, 0)
	l.Parent = sg
	return l
end
Mapa.texto = texto

local function placa(parent, pos, tamanho, txt, corFundo, corTexto)
	local p = part({ Parent = parent, Size = tamanho, CFrame = pos, Color = corFundo, Material = Enum.Material.SmoothPlastic })
	texto(p, txt, nil, corTexto, Enum.NormalId.Front)
	texto(p, txt, nil, corTexto, Enum.NormalId.Back)
	-- poste
	part({ Parent = parent, Size = Vector3.new(1, pos.Position.Y, 1), CFrame = CFrame.new(pos.Position.X, pos.Position.Y / 2, pos.Position.Z), Color = Color3.fromRGB(90, 60, 40) })
	return p
end
Mapa.placa = placa

----------------------------------------------------------------------
-- Bitu: robozinho creme com detalhes de argila e olhos pêssego (versão em peças do mascote v2)
----------------------------------------------------------------------
function Mapa.criarBitu(parent, cf: CFrame, escala: number?)
	local s = escala or 1
	local m = Instance.new("Model")
	m.Name = "Bitu"
	local function p(props)
		props.Parent = m
		props.CanCollide = false
		return part(props)
	end
	local corpo = p({ Name = "Corpo", Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4, 4) * s, CFrame = cf * CFrame.new(0, 3 * s, 0), Color = CORES.creme })
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Scale = Vector3.new(1, 1.2, 1)
	mesh.Parent = corpo
	m.PrimaryPart = corpo
	p({ Name = "Visor", Shape = Enum.PartType.Ball, Size = Vector3.new(3, 1.9, 1.2) * s, CFrame = cf * CFrame.new(0, 3.5 * s, -1.65 * s), Color = CORES.visor })
	for _, x in { -0.6, 0.6 } do
		p({ Name = "Olho", Shape = Enum.PartType.Ball, Size = Vector3.new(0.55, 0.7, 0.3) * s, CFrame = cf * CFrame.new(x * s, 3.65 * s, -2.2 * s), Color = CORES.pessego, Material = Enum.Material.Neon })
	end
	p({ Name = "Sorriso", Size = Vector3.new(0.9, 0.18, 0.2) * s, CFrame = cf * CFrame.new(0, 3.05 * s, -2.22 * s), Color = CORES.pessego, Material = Enum.Material.Neon })
	-- faixa de argila na barriga
	p({ Name = "Faixa", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.5, 4.3, 4.3) * s, CFrame = cf * CFrame.new(0, 2.1 * s, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = CORES.argila })
	-- bracinhos
	for _, x in { -2.2, 2.2 } do
		p({ Name = "Braco", Shape = Enum.PartType.Ball, Size = Vector3.new(1.1, 1.1, 1.1) * s, CFrame = cf * CFrame.new(x * s, 2.6 * s, 0), Color = CORES.argila })
	end
	-- antena com brilho de 4 pontas
	p({ Name = "Antena", Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 0.2, 0.2) * s, CFrame = cf * CFrame.new(0, 5.9 * s, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = CORES.argila })
	for i = 0, 1 do
		p({ Name = "Brilho", Size = Vector3.new(0.25, 1.1, 0.25) * s, CFrame = cf * CFrame.new(0, 6.7 * s, 0) * CFrame.Angles(0, 0, math.rad(i * 90)), Color = CORES.argila, Material = Enum.Material.Neon })
	end
	-- propulsor
	p({ Name = "Propulsor", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, 1.6, 1.6) * s, CFrame = cf * CFrame.new(0, 0.55 * s, 0) * CFrame.Angles(0, 0, math.rad(90)), Color = CORES.visor })
	local fogo = p({ Name = "Fogo", Size = Vector3.new(0.5, 0.2, 0.5) * s, CFrame = cf * CFrame.new(0, 0.2 * s, 0), Transparency = 1 })
	local pe = Instance.new("ParticleEmitter")
	pe.Color = ColorSequence.new(CORES.pessego, CORES.argila)
	pe.Size = NumberSequence.new(0.5 * s, 0)
	pe.Lifetime = NumberRange.new(0.3, 0.5)
	pe.Rate = 25
	pe.Speed = NumberRange.new(4)
	pe.EmissionDirection = Enum.NormalId.Bottom
	pe.LightEmission = 1
	pe.Parent = fogo
	m.Parent = parent

	-- flutua devagar
	local base = m:GetPivot()
	local t0 = math.random() * 10
	RunService.Heartbeat:Connect(function()
		if not m.Parent then return end
		local t = os.clock() + t0
		m:PivotTo(base * CFrame.new(0, math.sin(t * 2) * 0.4 * s, 0) * CFrame.Angles(0, math.sin(t * 0.7) * 0.25, 0))
	end)
	return m
end

local function balao(parent, adornee, txt, altura)
	local bb = Instance.new("BillboardGui")
	bb.Size = UDim2.fromOffset(260, 70)
	bb.StudsOffset = Vector3.new(0, altura or 4, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 120
	bb.Adornee = adornee
	bb.Parent = parent
	local f = Instance.new("TextLabel")
	f.Size = UDim2.fromScale(1, 1)
	f.BackgroundColor3 = Color3.new(1, 1, 1)
	f.TextColor3 = Color3.fromRGB(40, 30, 30)
	f.Font = Enum.Font.FredokaOne
	f.TextScaled = true
	f.Text = txt
	f.Parent = bb
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 14)
	c.Parent = f
	local st = Instance.new("UIStroke")
	st.Thickness = 3
	st.Color = CORES.argila
	st.Parent = f
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.Parent = f
	return f
end
Mapa.balao = balao

----------------------------------------------------------------------
local function iluminacao()
	Lighting.ClockTime = 14
	Lighting.Brightness = 3
	Lighting.Ambient = Color3.fromRGB(120, 120, 130)
	Lighting.OutdoorAmbient = Color3.fromRGB(150, 150, 160)
	Lighting.GlobalShadows = true
	Lighting.EnvironmentDiffuseScale = 0.5
	local cc = Instance.new("ColorCorrectionEffect")
	cc.Saturation = 0.25
	cc.Contrast = 0.08
	cc.Parent = Lighting
	local atm = Instance.new("Atmosphere")
	atm.Density = 0.25
	atm.Haze = 0.5
	atm.Color = Color3.fromRGB(200, 230, 255)
	atm.Parent = Lighting
	local bloom = Instance.new("BloomEffect")
	bloom.Intensity = 0.4
	bloom.Threshold = 1.5
	bloom.Parent = Lighting
end

local function bandeirinhas(pasta, a: Vector3, b: Vector3)
	local cores = { Color3.fromRGB(255, 60, 60), CORES.amarelo, CORES.azul, CORES.verde, Color3.fromRGB(255, 120, 200) }
	part({ Parent = pasta, Name = "Poste", Size = Vector3.new(0.8, a.Y, 0.8), CFrame = CFrame.new(a.X, a.Y / 2, a.Z), Color = Color3.fromRGB(120, 80, 50) })
	part({ Parent = pasta, Name = "Poste", Size = Vector3.new(0.8, b.Y, 0.8), CFrame = CFrame.new(b.X, b.Y / 2, b.Z), Color = Color3.fromRGB(120, 80, 50) })
	local n = math.floor((b - a).Magnitude / 2.5)
	for i = 1, n - 1 do
		local t = i / n
		local pos = a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * 2.5, 0)
		local w = Instance.new("WedgePart")
		w.Anchored = true
		w.CanCollide = false
		w.Size = Vector3.new(0.1, 1.4, 1.4)
		w.Color = cores[(i % #cores) + 1]
		w.CFrame = CFrame.lookAt(pos, pos + (b - a).Unit) * CFrame.new(0, -0.8, 0) * CFrame.Angles(math.rad(180), math.rad(90), 0)
		w.Parent = pasta
	end
end

local function orelhao(pasta, pos: Vector3)
	part({ Parent = pasta, Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)), Color = Color3.fromRGB(80, 80, 80) })
	local casca = part({ Parent = pasta, Shape = Enum.PartType.Ball, Size = Vector3.new(4, 4.5, 4), CFrame = CFrame.new(pos + Vector3.new(0, 6.5, 0)), Color = Color3.fromRGB(255, 140, 0) })
	casca.CanCollide = false
end

local function barraca(pasta, cf: CFrame, cor: Color3, nome: string)
	local balcao = part({ Parent = pasta, Size = Vector3.new(10, 3, 5), CFrame = cf * CFrame.new(0, 1.5, 0), Color = Color3.fromRGB(180, 130, 80), Material = Enum.Material.WoodPlanks })
	for _, x in { -4.6, 4.6 } do
		part({ Parent = pasta, Size = Vector3.new(0.5, 7, 0.5), CFrame = cf * CFrame.new(x, 3.5, 2), Color = Color3.fromRGB(120, 90, 60) })
	end
	local toldo = part({ Parent = pasta, Size = Vector3.new(11, 0.5, 6), CFrame = cf * CFrame.new(0, 7, 0.5) * CFrame.Angles(math.rad(-10), 0, 0), Color = cor, Material = Enum.Material.Fabric })
	texto(toldo, nome, nil, Color3.new(1, 1, 1), Enum.NormalId.Top)
	local placa = part({ Parent = pasta, Size = Vector3.new(9, 2.2, 0.4), CFrame = cf * CFrame.new(0, 8.6, -2.4), Color = Color3.fromRGB(250, 250, 250) })
	texto(placa, nome, nil, cor, Enum.NormalId.Front)
	return balcao
end

local function prompt(parent, nome, acao, objeto)
	local p = Instance.new("ProximityPrompt")
	p.Name = nome
	p.ActionText = acao
	p.ObjectText = objeto or ""
	p.HoldDuration = 0
	p.MaxActivationDistance = 14
	p.RequiresLineOfSight = false
	p.Parent = parent
	return p
end


----------------------------------------------------------------------
-- Chão: praça, raia central em xadrez (com a cor de cada zona), areia, água
----------------------------------------------------------------------
local function chao(pasta)
	local R = Mapa.RAIA
	local tile = 10
	-- raia + praça (x -40..48, z 80..-300)
	for x = R.xMin, R.xMax - tile, tile do
		for z = R.zFim, R.zIni - tile, tile do
			local cz = z + tile / 2
			local par = ((x - R.xMin) / tile + (z - R.zFim) / tile) % 2 == 0
			local cor = if par then CORES.grama1 else CORES.grama2
			local mat = Enum.Material.Grass
			for zi, zr in Mapa.ZONA_Z do
				if zi > 1 and cz <= zr.z0 and cz >= zr.z1 then
					cor = (if par then CORES.terra else CORES.terraEscura):Lerp(Config.Temas[zi].cor, 0.15)
					mat = Enum.Material.Ground
				end
			end
			part({ Parent = pasta, Name = "Chao", Size = Vector3.new(tile, 4, tile), CFrame = CFrame.new(x + tile / 2, -2, cz), Color = cor, Material = mat })
		end
	end
	-- faixa colorida no começo de cada zona
	for zi, zr in Mapa.ZONA_Z do
		part({ Parent = pasta, Name = "FaixaZona", Size = Vector3.new(R.xMax - R.xMin, 0.2, 2), CFrame = CFrame.new(0, 0.1, zr.z0), Color = Config.Temas[zi].cor, Material = Enum.Material.Neon, CanCollide = false })
	end
	-- linha vermelha de alcance máximo
	local linha = part({ Parent = pasta, Name = "AlcanceMaximo", Size = Vector3.new(R.xMax - R.xMin, 0.3, 2), CFrame = CFrame.new(0, 0.15, R.zFim), Color = Color3.fromRGB(255, 40, 40), Material = Enum.Material.Neon, CanCollide = false })
	local pl = part({ Parent = pasta, Size = Vector3.new(30, 5, 0.6), CFrame = CFrame.new(0, 10, R.zFim - 2), Color = Color3.fromRGB(255, 40, 40) })
	texto(pl, "ALCANCE MÁXIMO", nil, Color3.new(1, 1, 1), Enum.NormalId.Front)
	texto(pl, "ALCANCE MÁXIMO", nil, Color3.new(1, 1, 1), Enum.NormalId.Back)
	local _ = linha
	-- areia e água
	part({ Parent = pasta, Name = "Areia", Size = Vector3.new(220, 4, 60), CFrame = CFrame.new(-20, -2, -330), Color = Color3.fromRGB(240, 215, 150), Material = Enum.Material.Sand })
	part({ Parent = pasta, Name = "Agua", Size = Vector3.new(400, 2, 120), CFrame = CFrame.new(0, -1.5, -420), Color = Color3.fromRGB(40, 150, 255), Material = Enum.Material.Glass, Transparency = 0.3, CanCollide = false })
	part({ Parent = pasta, Name = "FundoAgua", Size = Vector3.new(400, 1, 120), CFrame = CFrame.new(0, -4, -420), Color = Color3.fromRGB(20, 90, 160) })
	-- praça e lado dos quintais (grama), caminho laranja
	part({ Parent = pasta, Name = "LadoQuintais", Size = Vector3.new(90, 4, 400), CFrame = CFrame.new(-85, -2, -120), Color = CORES.grama2, Material = Enum.Material.Grass })
	part({ Parent = pasta, Name = "Caminho", Size = Vector3.new(8, 4, 380), CFrame = CFrame.new(44, -1.9, -110), Color = Color3.fromRGB(230, 150, 60), Material = Enum.Material.Sand })
	part({ Parent = pasta, Name = "FundoPraca", Size = Vector3.new(220, 4, 30), CFrame = CFrame.new(-20, -2, 95), Color = CORES.grama1, Material = Enum.Material.Grass })
	-- muros de borda (invisíveis) para ninguém sair do mapa
	local function muro(cf, size)
		part({ Parent = pasta, Name = "Borda", Size = size, CFrame = cf, Transparency = 1 })
	end
	muro(CFrame.new(-131, 20, -120), Vector3.new(2, 40, 460))
	muro(CFrame.new(-20, 20, 111), Vector3.new(240, 40, 2))
	muro(CFrame.new(-20, 20, -362), Vector3.new(240, 40, 2))
	muro(CFrame.new(73, 20, -120), Vector3.new(2, 40, 460))
	part({ Parent = pasta, Name = "FundoLeste", Size = Vector3.new(32, 4, 70), CFrame = CFrame.new(56, -2, 75), Color = CORES.grama2, Material = Enum.Material.Grass })
end

----------------------------------------------------------------------
-- Paredão de terra à direita (x 48..72, altura 30) com portas escuras
----------------------------------------------------------------------
local function paredao(pasta)
	local zIni, zFim = 40, -320
	local altura = 30
	local bloco = 10
	for z = zFim, zIni - bloco, bloco do
		for y = 0, altura - bloco, bloco do
			local par = ((z - zFim) / bloco + y / bloco) % 2 == 0
			part({ Parent = pasta, Name = "Paredao", Size = Vector3.new(24, bloco, bloco), CFrame = CFrame.new(60, y + bloco / 2, z + bloco / 2), Color = if par then Color3.fromRGB(140, 95, 55) else Color3.fromRGB(120, 80, 45), Material = Enum.Material.Ground })
		end
		part({ Parent = pasta, Name = "GramaTopo", Size = Vector3.new(24, 1, bloco), CFrame = CFrame.new(60, altura + 0.5, z + bloco / 2), Color = CORES.grama1, Material = Enum.Material.Grass })
	end
	for z = zIni - 13, zFim + 13, -26 do
		part({ Parent = pasta, Name = "Porta", Size = Vector3.new(0.4, 9, 6), CFrame = CFrame.new(47.9, 4.5, z), Color = Color3.fromRGB(30, 30, 40), CanCollide = false })
	end
	-- árvores de bloquinho no alto
	for z = zIni - 20, zFim, -45 do
		part({ Parent = pasta, Name = "Tronco", Size = Vector3.new(2, 6, 2), CFrame = CFrame.new(64, altura + 4, z), Color = Color3.fromRGB(110, 70, 40) })
		part({ Parent = pasta, Name = "Copa", Size = Vector3.new(9, 6, 9), CFrame = CFrame.new(64, altura + 9, z), Color = if (z // 45) % 2 == 0 then Color3.fromRGB(255, 220, 40) else Color3.fromRGB(60, 170, 60) })
	end
end

----------------------------------------------------------------------
-- Quintais: 8 em fila à esquerda (centro x=-87, z = 52 - i*46), portão virado para a raia (+x)
----------------------------------------------------------------------
local function quintais(pasta)
	local q = Instance.new("Folder")
	q.Name = "Quintais"
	q.Parent = pasta
	for i = 1, Mapa.QUINTAIS do
		local zc = 52 - (i - 1) * 46
		-- origem virada para +x: o "frente" local (-Z) aponta para a raia
		local origem = CFrame.new(Mapa.QUINTAL_X, 0, zc) * CFrame.Angles(0, math.rad(-90), 0)
		local m = Instance.new("Model")
		m.Name = "Quintal" .. i
		m:SetAttribute("Indice", i)
		m.Parent = q
		local piso = part({ Parent = m, Name = "Piso", Size = Vector3.new(40, 0.6, 40), CFrame = origem * CFrame.new(0, 0.3, 0), Color = Color3.fromRGB(235, 215, 160), Material = Enum.Material.Sand })
		m.PrimaryPart = piso
		-- cerca azul (fundo e laterais) e frente com portão aberto no meio
		local azul = Color3.fromRGB(40, 120, 255)
		part({ Parent = m, Name = "Cerca", Size = Vector3.new(40, 2.5, 0.6), CFrame = origem * CFrame.new(0, 1.25, 20), Color = azul })
		part({ Parent = m, Name = "Cerca", Size = Vector3.new(0.6, 2.5, 40), CFrame = origem * CFrame.new(-20, 1.25, 0), Color = azul })
		part({ Parent = m, Name = "Cerca", Size = Vector3.new(0.6, 2.5, 40), CFrame = origem * CFrame.new(20, 1.25, 0), Color = azul })
		part({ Parent = m, Name = "Cerca", Size = Vector3.new(14, 2.5, 0.6), CFrame = origem * CFrame.new(-13, 1.25, -20), Color = azul })
		part({ Parent = m, Name = "Cerca", Size = Vector3.new(14, 2.5, 0.6), CFrame = origem * CFrame.new(13, 1.25, -20), Color = azul })
		-- placa do dono no portão
		local pl = part({ Parent = m, Name = "PlacaDono", Size = Vector3.new(14, 3.5, 0.6), CFrame = origem * CFrame.new(0, 7, -21), Color = Color3.fromRGB(250, 240, 220) })
		local lbl = texto(pl, "Quintal livre", nil, CORES.argila, Enum.NormalId.Front)
		lbl.Name = "Dono"
		part({ Parent = m, Size = Vector3.new(0.8, 9, 0.8), CFrame = origem * CFrame.new(-6, 4.5, -21), Color = Color3.fromRGB(90, 60, 40) })
		part({ Parent = m, Size = Vector3.new(0.8, 9, 0.8), CFrame = origem * CFrame.new(6, 4.5, -21), Color = Color3.fromRGB(90, 60, 40) })
		-- pedestais 4x4 (os 8 do fundo são os extras do gamepass)
		local peds = Instance.new("Folder")
		peds.Name = "Pedestais"
		peds.Parent = m
		local n = 0
		for linha = 0, 3 do
			for col = 0, 3 do
				n += 1
				local extra = n > Config.PedestaisBase
				local ped = part({
					Parent = peds, Name = "P" .. n,
					Size = Vector3.new(5, 1.6, 5),
					CFrame = origem * CFrame.new(-13.5 + col * 9, 1.4, -10 + linha * 8.5),
					Color = if extra then Color3.fromRGB(170, 170, 170) else Color3.fromRGB(150, 100, 60),
					Material = Enum.Material.WoodPlanks,
				})
				ped:SetAttribute("Extra", extra)
			end
		end
		local sp = part({ Parent = m, Name = "Entrada", Size = Vector3.new(4, 0.2, 4), CFrame = origem * CFrame.new(0, 0.7, -16), Transparency = 1, CanCollide = false })
		sp:SetAttribute("Entrada", true)
	end
	-- cerca branca separando quintais da raia, com passagem em frente a cada portão
	local xC = -42
	local zTopo, zBase = 80, -300
	local aberturas = {}
	for i = 1, Mapa.QUINTAIS do
		table.insert(aberturas, 52 - (i - 1) * 46)
	end
	local z = zTopo
	for _, za in aberturas do
		local fimSeg = za + 7
		if z > fimSeg then
			part({ Parent = pasta, Name = "CercaBranca", Size = Vector3.new(0.8, 3, z - fimSeg), CFrame = CFrame.new(xC, 1.5, (z + fimSeg) / 2), Color = Color3.fromRGB(250, 250, 250) })
		end
		z = za - 7
	end
	part({ Parent = pasta, Name = "CercaBranca", Size = Vector3.new(0.8, 3, z - zBase), CFrame = CFrame.new(xC, 1.5, (z + zBase) / 2), Color = Color3.fromRGB(250, 250, 250) })
	return q
end

----------------------------------------------------------------------
-- Praça: loja de pás no terraço, venda, máquina, Robux, baú e telão
----------------------------------------------------------------------
local function praca(pasta)
	-- terraço da loja (x 8..48, z 26..70, altura 5) com rampa
	part({ Parent = pasta, Name = "Terraco", Size = Vector3.new(40, 5, 44), CFrame = CFrame.new(28, 2.5, 48), Color = CORES.grama1, Material = Enum.Material.Grass })
	local rampa = Instance.new("WedgePart")
	rampa.Anchored = true
	rampa.Size = Vector3.new(12, 5, 10)
	rampa.CFrame = CFrame.new(20, 2.5, 21)
	rampa.Color = Color3.fromRGB(180, 130, 80)
	rampa.Material = Enum.Material.WoodPlanks
	rampa.Parent = pasta

	local loja = Instance.new("Model")
	loja.Name = "Loja"
	loja.Parent = pasta
	local balcao = barraca(loja, CFrame.new(30, 5, 50), CORES.verde, "PÁS DO BITU")
	balcao.Name = "Balcao"
	local bitu = Mapa.criarBitu(loja, CFrame.new(30, 5, 54) * CFrame.Angles(0, 0, 0), 0.8)
	balao(loja, bitu.PrimaryPart, "Bora trocar essa pá? 🛠️", 5)
	prompt(balcao, "AbrirLoja", "Abrir loja", "Pás")

	-- venda (vender memes), virada para -x
	local venda = barraca(pasta, CFrame.new(30, 0, 8) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(230, 50, 50), "VENDA")
	venda.Name = "BalcaoVenda"
	prompt(venda, "AbrirVenda", "Vender memes", "Venda")

	-- máquina de mutação
	local maq = part({ Parent = pasta, Name = "Maquina", Size = Vector3.new(6, 9, 5), CFrame = CFrame.new(40, 4.5, -14), Color = Color3.fromRGB(40, 60, 200) })
	part({ Parent = pasta, Name = "MaquinaTopo", Size = Vector3.new(4, 3, 4), CFrame = CFrame.new(40, 10.5, -14), Color = Color3.fromRGB(0, 200, 255), Material = Enum.Material.Neon })
	texto(maq, "🎲 MUTAÇÃO", nil, CORES.amarelo, Enum.NormalId.Left)
	prompt(maq, "AbrirMaquina", "Dados de mutação", "Máquina")

	-- barraca de Robux
	local robux = barraca(pasta, CFrame.new(-30, 0, 30) * CFrame.Angles(0, math.rad(-90), 0), Color3.fromRGB(170, 80, 220), "SORTE")
	robux.Name = "BalcaoRobux"
	prompt(robux, "AbrirRobux", "Pás da Sorte", "Loja")

	-- baú grátis do Bitu
	local bau = Instance.new("Model")
	bau.Name = "BauGratis"
	bau.Parent = pasta
	local caixa = part({ Parent = bau, Name = "Caixa", Size = Vector3.new(5, 3.5, 3.5), CFrame = CFrame.new(44, 1.75, -2), Color = Color3.fromRGB(160, 100, 50), Material = Enum.Material.WoodPlanks })
	part({ Parent = bau, Name = "Tampa", Size = Vector3.new(5.2, 1, 3.7), CFrame = CFrame.new(44, 4, -2), Color = CORES.argila })
	part({ Parent = bau, Name = "Fecho", Size = Vector3.new(0.3, 1, 1), CFrame = CFrame.new(41.4, 3.3, -2), Color = CORES.amarelo, Material = Enum.Material.Neon })
	bau.PrimaryPart = caixa
	local bp = prompt(caixa, "PegarBau", "Pegar presente", "Baú grátis")
	bp.HoldDuration = 0.4
	local bb = Instance.new("BillboardGui")
	bb.Name = "Contador"
	bb.Size = UDim2.fromOffset(200, 60)
	bb.StudsOffset = Vector3.new(0, 4.5, 0)
	bb.MaxDistance = 90
	bb.Parent = caixa
	local bl = Instance.new("TextLabel")
	bl.Name = "Texto"
	bl.Size = UDim2.fromScale(1, 1)
	bl.BackgroundTransparency = 1
	bl.Font = Enum.Font.FredokaOne
	bl.TextScaled = true
	bl.TextColor3 = CORES.amarelo
	bl.TextStrokeTransparency = 0
	bl.Text = "GRÁTIS!"
	bl.Parent = bb

	-- telão (placar) no paredão, de frente para a praça
	local telao = part({ Parent = pasta, Name = "Placar", Size = Vector3.new(1, 16, 26), CFrame = CFrame.new(47, 18, 52), Color = Color3.fromRGB(30, 30, 50) })
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Tela"
	sg.Face = Enum.NormalId.Left
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 25
	sg.LightInfluence = 0
	sg.Parent = telao
	local lista = Instance.new("TextLabel")
	lista.Name = "Lista"
	lista.Size = UDim2.fromScale(1, 1)
	lista.BackgroundTransparency = 1
	lista.Font = Enum.Font.FredokaOne
	lista.TextColor3 = Color3.new(1, 1, 1)
	lista.TextSize = 34
	lista.TextYAlignment = Enum.TextYAlignment.Top
	lista.Text = "🏆 MAIS RENDA\n..."
	lista.Parent = sg
end

----------------------------------------------------------------------
-- Zonas na raia: arcos com nome e faixa de profundidade, setas amarelas no meio
----------------------------------------------------------------------
local function zonas(pasta)
	for i, zr in Mapa.ZONA_Z do
		local tema = Config.Temas[i]
		local txt = string.format("%s  •  %d a %dm", string.upper(tema.nome), tema.profMin, tema.profMax)
		local p = part({ Parent = pasta, Name = "PlacaZona", Size = Vector3.new(30, 5, 1), CFrame = CFrame.new(-22, 12, zr.z0 - 1), Color = tema.cor })
		texto(p, txt, nil, Color3.new(1, 1, 1), Enum.NormalId.Front)
		texto(p, txt, nil, Color3.new(1, 1, 1), Enum.NormalId.Back)
		part({ Parent = pasta, Size = Vector3.new(1, 14, 1), CFrame = CFrame.new(-22, 7, zr.z0 - 1), Color = Color3.fromRGB(90, 60, 40) })
	end
	-- setas amarelas no chão, do spawn até o fim da raia
	for z = 30, -290, -14 do
		for _, lado in { -1, 1 } do
			part({ Parent = pasta, Name = "Seta", Size = Vector3.new(0.6, 0.15, 3), CFrame = CFrame.new(lado * 1, 0.08, z) * CFrame.Angles(0, math.rad(35 * lado), 0), Color = CORES.amarelo, Material = Enum.Material.Neon, CanCollide = false })
		end
	end
	local montes = Instance.new("Folder")
	montes.Name = "Montes"
	montes.Parent = workspace
end

----------------------------------------------------------------------
function Mapa.construir()
	iluminacao()
	local pasta = Instance.new("Folder")
	pasta.Name = "Mapa"
	pasta.Parent = workspace

	for _, c in workspace:GetChildren() do
		if c.Name == "Baseplate" then c:Destroy() end
	end

	chao(pasta)
	paredao(pasta)

	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if not spawn then
		spawn = Instance.new("SpawnLocation")
		spawn.Parent = workspace
	end
	spawn.Anchored = true
	spawn.Size = Vector3.new(12, 1, 12)
	spawn.CFrame = CFrame.new(Mapa.SPAWN + Vector3.new(0, 0.5, 0))
	spawn.Color = CORES.amarelo
	spawn.Material = Enum.Material.Neon
	spawn.Duration = 0
	spawn.Neutral = true
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then decal:Destroy() end

	-- Bitu guia na frente do spawn, olhando para o jogador
	local bitu = Mapa.criarBitu(pasta, CFrame.new(-2, 1, 38) * CFrame.Angles(0, math.rad(160), 0), 1.2)
	bitu.Name = "BituGuia"
	balao(pasta, bitu.PrimaryPart, "Oi! Eu sou o Bitu 🤖 Joga a pá nos montes!", 6)

	quintais(pasta)
	praca(pasta)
	zonas(pasta)

	-- decoração brasileira
	bandeirinhas(pasta, Vector3.new(-38, 13, 72), Vector3.new(6, 13, 72))
	bandeirinhas(pasta, Vector3.new(-38, 13, 72), Vector3.new(-38, 13, 4))
	orelhao(pasta, Vector3.new(-36, 0, -4))
	for _, pos in { Vector3.new(-36, 0, -60), Vector3.new(36, 0, -130), Vector3.new(-36, 0, -230), Vector3.new(-60, 0, -330), Vector3.new(30, 0, -340) } do
		part({ Parent = pasta, Name = "Coqueiro", Size = Vector3.new(1.4, 14, 1.4), CFrame = CFrame.new(pos + Vector3.new(0, 7, 0)) * CFrame.Angles(0, 0, math.rad(8)), Color = Color3.fromRGB(140, 100, 60) })
		for k = 0, 3 do
			part({ Parent = pasta, Name = "Folha", Size = Vector3.new(8, 0.4, 2), CFrame = CFrame.new(pos + Vector3.new(0, 14, 0)) * CFrame.Angles(0, math.rad(k * 90), math.rad(-20)) * CFrame.new(3.5, 0, 0), Color = Color3.fromRGB(40, 170, 60), CanCollide = false })
		end
	end

	return pasta
end

return Mapa
