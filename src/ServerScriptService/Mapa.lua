-- Monta o mapa por código: BASE no alto (y=40) com spawn, lojas e quintais; na beira, a SACADA de onde
-- se arremessa a pá; lá embaixo (y=0), um CORREDOR estreito entre paredões com as COVAS dos memes.
-- Ninguém desce no corredor, só a pá. As medidas batem com o modelo do Blender (mapa/).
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
Mapa.ALTO = 40                                  -- altura do piso da base
Mapa.BASE = { xMin = -110, xMax = 110, zMin = 0, zMax = 170 }
Mapa.CORREDOR = { xMin = -30, xMax = 30, zIni = 0, zFim = -320 }
Mapa.ZONA_Z = {                                 -- cada zona no corredor: z inicial e final
	{ z0 = 0, z1 = -100 },
	{ z0 = -100, z1 = -200 },
	{ z0 = -200, z1 = -300 },
}
Mapa.QUINTAIS = 5
Mapa.SPAWN = Vector3.new(0, 40, 40)
Mapa.COVAS = {}                                 -- { pos = Vector3, zona = n }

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
	bb.Size = UDim2.new(10, 0, 2.6, 0) -- em studs: diminui com a distância
	bb.StudsOffset = Vector3.new(0, altura or 4, 0)
	bb.AlwaysOnTop = false
	bb.MaxDistance = 70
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

local function bandeirinhas(pasta, a: Vector3, b: Vector3, chaoY: number?)
	local y0 = chaoY or 0
	local cores = { Color3.fromRGB(255, 60, 60), CORES.amarelo, CORES.azul, CORES.verde, Color3.fromRGB(255, 120, 200) }
	part({ Parent = pasta, Name = "Poste", Size = Vector3.new(0.8, a.Y, 0.8), CFrame = CFrame.new(a.X, y0 + a.Y / 2, a.Z), Color = Color3.fromRGB(120, 80, 50) })
	part({ Parent = pasta, Name = "Poste", Size = Vector3.new(0.8, b.Y, 0.8), CFrame = CFrame.new(b.X, y0 + b.Y / 2, b.Z), Color = Color3.fromRGB(120, 80, 50) })
	local n = math.floor((b - a).Magnitude / 2.5)
	for i = 1, n - 1 do
		local t = i / n
		local pos = a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * 2.5 - y0, 0)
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
-- Base no alto: bloco de terra com tampo de grama em xadrez
----------------------------------------------------------------------
local function base(pasta)
	local B, Y = Mapa.BASE, Mapa.ALTO
	local larg, prof = B.xMax - B.xMin, B.zMax - B.zMin
	part({ Parent = pasta, Name = "BaseTerra", Size = Vector3.new(larg, Y - 1, prof), CFrame = CFrame.new((B.xMin + B.xMax) / 2, (Y - 1) / 2, (B.zMin + B.zMax) / 2), Color = Color3.fromRGB(130, 85, 50), Material = Enum.Material.Ground })
	local tile = 20
	for x = B.xMin, B.xMax - tile, tile do
		for z = B.zMin, B.zMax - 1, tile do
			local tz = math.min(tile, B.zMax - z)
			local par = ((x - B.xMin) / tile + (z - B.zMin) / tile) % 2 == 0
			part({ Parent = pasta, Name = "Chao", Size = Vector3.new(tile, 1, tz), CFrame = CFrame.new(x + tile / 2, Y - 0.5, z + tz / 2), Color = if par then CORES.grama1 else CORES.grama2, Material = Enum.Material.Grass })
		end
	end
	-- cerca branca na beira (com abertura para a sacada) + parede invisível alta
	local function cerca(x0, x1)
		part({ Parent = pasta, Name = "CercaBeira", Size = Vector3.new(x1 - x0, 3, 0.8), CFrame = CFrame.new((x0 + x1) / 2, Y + 1.5, B.zMin + 0.4), Color = Color3.fromRGB(250, 250, 250), Material = Enum.Material.WoodPlanks })
		part({ Parent = pasta, Name = "Invisivel", Size = Vector3.new(x1 - x0, 30, 1), CFrame = CFrame.new((x0 + x1) / 2, Y + 15, B.zMin + 0.4), Transparency = 1 })
	end
	cerca(B.xMin, -12)
	cerca(12, B.xMax)
	-- bordas invisíveis da base
	part({ Parent = pasta, Name = "Borda", Size = Vector3.new(2, 60, prof), CFrame = CFrame.new(B.xMin - 1, Y + 30, (B.zMin + B.zMax) / 2), Transparency = 1 })
	part({ Parent = pasta, Name = "Borda", Size = Vector3.new(2, 60, prof), CFrame = CFrame.new(B.xMax + 1, Y + 30, (B.zMin + B.zMax) / 2), Transparency = 1 })
	part({ Parent = pasta, Name = "Borda", Size = Vector3.new(larg, 60, 2), CFrame = CFrame.new((B.xMin + B.xMax) / 2, Y + 30, B.zMax + 1), Transparency = 1 })
end

----------------------------------------------------------------------
-- Sacada: a área de lançar a pá (x -12..12, z 0..-12, piso y=40)
----------------------------------------------------------------------
local function sacada(pasta)
	local Y = Mapa.ALTO
	local m = Instance.new("Model")
	m.Name = "Sacada"
	m.Parent = pasta
	local madeira = Color3.fromRGB(170, 115, 70)
	part({ Parent = m, Name = "Piso", Size = Vector3.new(24, 1, 12), CFrame = CFrame.new(0, Y - 0.5, -6), Color = madeira, Material = Enum.Material.WoodPlanks })
	for _, x in { -11, 11 } do
		part({ Parent = m, Name = "Mao", Size = Vector3.new(1, 2, 12), CFrame = CFrame.new(x, Y - 2, -6) * CFrame.Angles(math.rad(-30), 0, 0), Color = Color3.fromRGB(120, 80, 50) })
	end
	local function grade(cf, size)
		part({ Parent = m, Name = "GuardaCorpo", Size = size, CFrame = cf, Color = Color3.fromRGB(250, 250, 250), Material = Enum.Material.WoodPlanks })
		part({ Parent = m, Name = "Invisivel", Size = Vector3.new(size.X, 30, size.Z), CFrame = cf * CFrame.new(0, 15, 0), Transparency = 1 })
	end
	grade(CFrame.new(0, Y + 1.5, -12), Vector3.new(24, 3, 0.6))
	grade(CFrame.new(-12, Y + 1.5, -6), Vector3.new(0.6, 3, 12))
	grade(CFrame.new(12, Y + 1.5, -6), Vector3.new(0.6, 3, 12))
	-- 3 pontos marcados de lançamento
	for _, x in { -7, 0, 7 } do
		part({ Parent = m, Name = "Ponto", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 4, 4), CFrame = CFrame.new(x, Y + 0.1, -6) * CFrame.Angles(0, 0, math.rad(90)), Color = CORES.amarelo, Material = Enum.Material.Neon, CanCollide = false })
	end
	-- placa
	local placa = part({ Parent = m, Name = "PlacaSacada", Size = Vector3.new(16, 3, 0.5), CFrame = CFrame.new(0, Y + 8, 1), Color = CORES.argila })
	texto(placa, "⛏️ LANCE A PÁ AQUI!", nil, Color3.new(1, 1, 1), Enum.NormalId.Front)
	texto(placa, "⛏️ LANCE A PÁ AQUI!", nil, Color3.new(1, 1, 1), Enum.NormalId.Back)
	part({ Parent = m, Size = Vector3.new(0.6, 8, 0.6), CFrame = CFrame.new(-8, Y + 4, 1), Color = Color3.fromRGB(90, 60, 40) })
	part({ Parent = m, Size = Vector3.new(0.6, 8, 0.6), CFrame = CFrame.new(8, Y + 4, 1), Color = Color3.fromRGB(90, 60, 40) })
	-- setas amarelas do spawn até a sacada
	for z = 32, 4, -7 do
		for _, lado in { -1, 1 } do
			part({ Parent = m, Name = "Seta", Size = Vector3.new(0.6, 0.15, 3), CFrame = CFrame.new(lado * 1, Y + 0.08, z) * CFrame.Angles(0, math.rad(35 * lado), 0), Color = CORES.amarelo, Material = Enum.Material.Neon, CanCollide = false })
		end
	end
end

----------------------------------------------------------------------
-- Corredor lá embaixo: piso por zona, paredões, covas, alcance máximo
----------------------------------------------------------------------
local function corredor(pasta)
	local C, Y = Mapa.CORREDOR, Mapa.ALTO
	local tile = 10
	for x = C.xMin, C.xMax - tile, tile do
		for z = C.zFim, C.zIni - tile, tile do
			local cz = z + tile / 2
			local par = ((x - C.xMin) / tile + (z - C.zFim) / tile) % 2 == 0
			local cor = if par then CORES.grama1 else CORES.grama2
			for zi, zr in Mapa.ZONA_Z do
				if cz <= zr.z0 and cz >= zr.z1 then
					cor = (if par then CORES.terra else CORES.terraEscura):Lerp(Config.Temas[zi].cor, 0.22)
				end
			end
			part({ Parent = pasta, Name = "PisoCorredor", Size = Vector3.new(tile, 4, tile), CFrame = CFrame.new(x + tile / 2, -2, cz), Color = cor, Material = Enum.Material.Ground })
		end
	end
	-- paredões (x ±30 a ±60, topo y=40), em blocos xadrez
	local bloco = 10
	for _, lado in { -1, 1 } do
		for z = C.zFim, C.zIni - bloco, bloco do
			for y = 0, Y - bloco, bloco do
				local par = ((z - C.zFim) / bloco + y / bloco) % 2 == 0
				part({ Parent = pasta, Name = "Paredao", Size = Vector3.new(30, bloco, bloco), CFrame = CFrame.new(lado * 45, y + bloco / 2, z + bloco / 2), Color = if par then Color3.fromRGB(140, 95, 55) else Color3.fromRGB(120, 80, 45), Material = Enum.Material.Ground })
			end
			part({ Parent = pasta, Name = "GramaTopo", Size = Vector3.new(30, 1, bloco), CFrame = CFrame.new(lado * 45, Y + 0.5, z + bloco / 2), Color = CORES.grama1, Material = Enum.Material.Grass })
		end
	end
	-- fundo fechado
	part({ Parent = pasta, Name = "Fundo", Size = Vector3.new(120, Y, 10), CFrame = CFrame.new(0, Y / 2, C.zFim - 5), Color = Color3.fromRGB(120, 80, 45), Material = Enum.Material.Ground })
	-- placas das zonas na parede da esquerda + faixa no chão
	for i, zr in Mapa.ZONA_Z do
		local tema = Config.Temas[i]
		local txt = string.format("%s  •  %d a %dm", string.upper(tema.nome), tema.profMin, tema.profMax)
		local p = part({ Parent = pasta, Name = "PlacaZona", Size = Vector3.new(0.6, 7, 36), CFrame = CFrame.new(C.xMin + 0.3, 26, zr.z0 - 22), Color = tema.cor })
		texto(p, txt, nil, Color3.new(1, 1, 1), Enum.NormalId.Right)
		local p2 = part({ Parent = pasta, Name = "PlacaZona", Size = Vector3.new(0.6, 7, 36), CFrame = CFrame.new(C.xMax - 0.3, 26, zr.z0 - 22), Color = tema.cor })
		texto(p2, txt, nil, Color3.new(1, 1, 1), Enum.NormalId.Left)
		part({ Parent = pasta, Name = "FaixaZona", Size = Vector3.new(C.xMax - C.xMin, 0.2, 2), CFrame = CFrame.new(0, 0.1, zr.z0 - 1), Color = tema.cor, Material = Enum.Material.Neon, CanCollide = false })
	end
	-- linha vermelha de alcance máximo
	part({ Parent = pasta, Name = "AlcanceMaximo", Size = Vector3.new(C.xMax - C.xMin, 0.3, 2), CFrame = CFrame.new(0, 0.15, -300), Color = Color3.fromRGB(255, 40, 40), Material = Enum.Material.Neon, CanCollide = false })
	local pl = part({ Parent = pasta, Size = Vector3.new(30, 5, 0.6), CFrame = CFrame.new(0, 14, -310), Color = Color3.fromRGB(255, 40, 40) })
	texto(pl, "ALCANCE MÁXIMO", nil, Color3.new(1, 1, 1), Enum.NormalId.Front)
	-- covas: 3 colunas (x -17, 0, 17), a cada 18 studs de z=-14 até -300
	local covas = Instance.new("Folder")
	covas.Name = "Covas"
	covas.Parent = pasta
	table.clear(Mapa.COVAS)
	for z = -14, -300, -18 do
		local zona = nil
		for zi, zr in Mapa.ZONA_Z do
			if z <= zr.z0 and z > zr.z1 then zona = zi end
		end
		if zona then
			for _, x in { -17, 0, 17 } do
				part({ Parent = covas, Name = "Cova", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 9, 9), CFrame = CFrame.new(x, 0.15, z) * CFrame.Angles(0, 0, math.rad(90)), Color = Color3.fromRGB(60, 38, 22), CanCollide = false })
				table.insert(Mapa.COVAS, { pos = Vector3.new(x, 0, z), zona = zona })
			end
		end
	end
	local montes = Instance.new("Folder")
	montes.Name = "Montes"
	montes.Parent = workspace
end

----------------------------------------------------------------------
-- Quintais atrás na base: 5 numa linha (x -84,-42,0,42,84; z 138), portão virado para -z
----------------------------------------------------------------------
local function quintais(pasta)
	local q = Instance.new("Folder")
	q.Name = "Quintais"
	q.Parent = pasta
	local Y = Mapa.ALTO
	local i = 0
	for _, zc in { 138 } do
		for _, xc in { -84, -42, 0, 42, 84 } do
			i += 1
			local origem = CFrame.new(xc, Y, zc)
			local m = Instance.new("Model")
			m.Name = "Quintal" .. i
			m:SetAttribute("Indice", i)
			m.Parent = q
			local piso = part({ Parent = m, Name = "Piso", Size = Vector3.new(40, 0.6, 40), CFrame = origem * CFrame.new(0, 0.3, 0), Color = Color3.fromRGB(235, 215, 160), Material = Enum.Material.Sand })
			m.PrimaryPart = piso
			local azul = Color3.fromRGB(40, 120, 255)
			part({ Parent = m, Name = "Cerca", Size = Vector3.new(40, 2.5, 0.6), CFrame = origem * CFrame.new(0, 1.25, 20), Color = azul })
			part({ Parent = m, Name = "Cerca", Size = Vector3.new(0.6, 2.5, 40), CFrame = origem * CFrame.new(-20, 1.25, 0), Color = azul })
			part({ Parent = m, Name = "Cerca", Size = Vector3.new(0.6, 2.5, 40), CFrame = origem * CFrame.new(20, 1.25, 0), Color = azul })
			part({ Parent = m, Name = "Cerca", Size = Vector3.new(14, 2.5, 0.6), CFrame = origem * CFrame.new(-13, 1.25, -20), Color = azul })
			part({ Parent = m, Name = "Cerca", Size = Vector3.new(14, 2.5, 0.6), CFrame = origem * CFrame.new(13, 1.25, -20), Color = azul })
			local pl = part({ Parent = m, Name = "PlacaDono", Size = Vector3.new(14, 3.5, 0.6), CFrame = origem * CFrame.new(0, 7, -21), Color = Color3.fromRGB(250, 240, 220) })
			local lbl = texto(pl, "Quintal livre", nil, CORES.argila, Enum.NormalId.Front)
			lbl.Name = "Dono"
			part({ Parent = m, Size = Vector3.new(0.8, 9, 0.8), CFrame = origem * CFrame.new(-6, 4.5, -21), Color = Color3.fromRGB(90, 60, 40) })
			part({ Parent = m, Size = Vector3.new(0.8, 9, 0.8), CFrame = origem * CFrame.new(6, 4.5, -21), Color = Color3.fromRGB(90, 60, 40) })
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
	end
	return q
end

----------------------------------------------------------------------
-- Lojas e props na base
----------------------------------------------------------------------
local function praca(pasta)
	local Y = Mapa.ALTO
	local loja = Instance.new("Model")
	loja.Name = "Loja"
	loja.Parent = pasta
	local centro = Vector3.new(0, Y, 53) -- todas as lojas olham para o centro da base
	local function olhando(x, z) return CFrame.lookAt(Vector3.new(x, Y, z), centro) end
	local cfLoja = olhando(-90, 18)
	local balcao = barraca(loja, cfLoja, CORES.verde, "PÁS DO BITU")
	balcao.Name = "Balcao"
	local bitu = Mapa.criarBitu(loja, cfLoja * CFrame.new(0, 0, 4), 0.8)
	balao(loja, bitu.PrimaryPart, "Bora trocar essa pá? 🛠️", 5)
	prompt(balcao, "AbrirLoja", "Abrir loja", "Pás")

	local venda = barraca(pasta, olhando(90, 18), Color3.fromRGB(230, 50, 50), "VENDA")
	venda.Name = "BalcaoVenda"
	prompt(venda, "AbrirVenda", "Vender memes", "Venda")

	local robux = barraca(pasta, olhando(-90, 88), Color3.fromRGB(170, 80, 220), "SORTE")
	robux.Name = "BalcaoRobux"
	prompt(robux, "AbrirRobux", "Pás da Sorte", "Loja")

	local maq = part({ Parent = pasta, Name = "Maquina", Size = Vector3.new(6, 9, 5), CFrame = olhando(94, 88) * CFrame.new(0, 4.5, 0), Color = Color3.fromRGB(40, 60, 200) })
	part({ Parent = pasta, Name = "MaquinaTopo", Size = Vector3.new(4, 3, 4), CFrame = CFrame.new(94, Y + 10.5, 88), Color = Color3.fromRGB(0, 200, 255), Material = Enum.Material.Neon })
	texto(maq, "🎲 MUTAÇÃO", nil, CORES.amarelo, Enum.NormalId.Front)
	part({ Parent = pasta, Name = "CirculoMaquina", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.2, 8, 8), CFrame = (olhando(94, 88) * CFrame.new(0, 0.1, -10)) * CFrame.Angles(0, 0, math.rad(90)), Color = CORES.amarelo, Material = Enum.Material.Neon, CanCollide = false, Transparency = 0.4 })
	prompt(maq, "AbrirMaquina", "Dados de mutação", "Máquina")

	local bau = Instance.new("Model")
	bau.Name = "BauGratis"
	bau.Parent = pasta
	local caixa = part({ Parent = bau, Name = "Caixa", Size = Vector3.new(5, 3.5, 3.5), CFrame = CFrame.new(-18, Y + 1.75, 22), Color = Color3.fromRGB(160, 100, 50), Material = Enum.Material.WoodPlanks })
	part({ Parent = bau, Name = "Tampa", Size = Vector3.new(5.2, 1, 3.7), CFrame = CFrame.new(-18, Y + 4, 22), Color = CORES.argila })
	part({ Parent = bau, Name = "Fecho", Size = Vector3.new(1, 1, 0.3), CFrame = CFrame.new(-18, Y + 3.3, 20.2), Color = CORES.amarelo, Material = Enum.Material.Neon })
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

	-- placar (telão) de frente para a sacada
	local telao = part({ Parent = pasta, Name = "Placar", Size = Vector3.new(24, 14, 1), CFrame = CFrame.new(-1, Y + 10, 92), Color = Color3.fromRGB(30, 30, 50) })
	part({ Parent = pasta, Size = Vector3.new(1, 10, 1), CFrame = CFrame.new(-12, Y + 5, 92.5), Color = Color3.fromRGB(90, 60, 40) })
	part({ Parent = pasta, Size = Vector3.new(1, 10, 1), CFrame = CFrame.new(10, Y + 5, 92.5), Color = Color3.fromRGB(90, 60, 40) })
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Tela"
	sg.Face = Enum.NormalId.Front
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
-- Visual do Blender: carrega o modelo, acerta escala/giro e esconde as peças simples
-- (elas continuam invisíveis para dar a colisão e segurar placas, prompts e quintais)
----------------------------------------------------------------------
local MANTER_VISIVEL = { Placar = true, PlacaDono = true, PlacaZona = true }

local function visualBlender(pasta)
	local id = Config.MapaModeloId
	if not id or id == 0 then return false end
	local InsertService = game:GetService("InsertService")
	local ok, pacote = pcall(function() return InsertService:LoadAsset(id) end)
	if not ok or not pacote then
		warn("Não carregou o mapa do Blender:", pacote)
		return false
	end
	local s = Config.MapaModeloEscala or 1
	local giro = CFrame.Angles(0, math.rad(Config.MapaModeloGiro or 0), 0)
	local visual = Instance.new("Model")
	visual.Name = "VisualBlender"
	for _, d in pacote:GetDescendants() do
		if d:IsA("BasePart") then
			local cf = d.CFrame
			local rot = cf - cf.Position
			d.Size = d.Size * s
			d.CFrame = giro * (CFrame.new(cf.Position * s) * rot)
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
			d.Parent = visual
		end
	end
	pacote:Destroy()
	visual.Parent = workspace

	for _, d in pasta:GetDescendants() do
		if d:IsA("BasePart") and not d:FindFirstAncestor("Bitu") and not d:FindFirstAncestor("BituGuia") and not MANTER_VISIVEL[d.Name] then
			d.Transparency = 1
			for _, g in d:GetChildren() do
				if g:IsA("SurfaceGui") then g.Enabled = false end
				if g:IsA("ParticleEmitter") then g.Enabled = false end
			end
		end
	end
	return true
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

	base(pasta)
	sacada(pasta)
	corredor(pasta)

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

	local bitu = Mapa.criarBitu(pasta, CFrame.new(10, Mapa.ALTO + 1, 28) * CFrame.Angles(0, math.rad(200), 0), 1.2)
	bitu.Name = "BituGuia"
	balao(pasta, bitu.PrimaryPart, "Oi! Eu sou o Bitu 🤖 Vai na sacada e lança a pá!", 6)

	quintais(pasta)
	praca(pasta)

	-- decoração brasileira
	local Y = Mapa.ALTO
	bandeirinhas(pasta, Vector3.new(-40, 13, 12), Vector3.new(40, 13, 12), Y)
	bandeirinhas(pasta, Vector3.new(-40, 13, 12), Vector3.new(-40, 13, 85), Y)
	bandeirinhas(pasta, Vector3.new(40, 13, 12), Vector3.new(40, 13, 85), Y)
	orelhao(pasta, Vector3.new(-40, Y, 20))
	for _, pos in { Vector3.new(-100, Y, 55), Vector3.new(100, Y, 55), Vector3.new(-60, Y, 8), Vector3.new(60, Y, 8) } do
		part({ Parent = pasta, Name = "Coqueiro", Size = Vector3.new(1.4, 14, 1.4), CFrame = CFrame.new(pos + Vector3.new(0, 7, 0)) * CFrame.Angles(0, 0, math.rad(8)), Color = Color3.fromRGB(140, 100, 60) })
		for k = 0, 3 do
			part({ Parent = pasta, Name = "Folha", Size = Vector3.new(8, 0.4, 2), CFrame = CFrame.new(pos + Vector3.new(0, 14, 0)) * CFrame.Angles(0, math.rad(k * 90), math.rad(-20)) * CFrame.new(3.5, 0, 0), Color = Color3.fromRGB(40, 170, 60), CanCollide = false })
		end
	end
	visualBlender(pasta)
	return pasta
end

return Mapa
