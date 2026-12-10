-- Monta o mapa inteiro por código (chão em xadrez, spawn, quintais, loja, zonas de escavação,
-- portões, decoração brasileira e o Bitu). Assim o place não depende de nada feito à mão.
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

-- Medidas do mapa
Mapa.LARGURA = 360            -- x de -180 a 180
Mapa.ZONA_Z = {                -- cada zona: z inicial (mais perto) e final (mais longe)
	{ z0 = -40, z1 = -125 },
	{ z0 = -135, z1 = -215 },
	{ z0 = -225, z1 = -305 },
}
Mapa.QUINTAL_Z = 95
Mapa.QUINTAIS = 8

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

local function chao(pasta)
	local tile = 24
	local x0, x1 = -192, 192
	local z0, z1 = -312, 144
	local i = 0
	for x = x0, x1 - tile, tile do
		for z = z0, z1 - tile, tile do
			i += 1
			local zona = nil
			for zi, zr in Mapa.ZONA_Z do
				if z + tile / 2 <= zr.z0 and z + tile / 2 >= zr.z1 then zona = zi end
			end
			local par = ((x - x0) / tile + (z - z0) / tile) % 2 == 0
			local cor = if par then CORES.grama1 else CORES.grama2
			if zona then
				local tema = Config.Temas[zona]
				cor = (if par then CORES.terra else CORES.terraEscura):Lerp(tema.cor, 0.18)
			end
			part({ Parent = pasta, Name = "Chao", Size = Vector3.new(tile, 4, tile), CFrame = CFrame.new(x + tile / 2, -2, z + tile / 2), Color = cor, Material = if zona then Enum.Material.Ground else Enum.Material.Grass })
		end
	end
	-- bordas (muro baixo de blocos)
	local function muro(cf, size)
		part({ Parent = pasta, Name = "Muro", Size = size, CFrame = cf, Color = Color3.fromRGB(230, 120, 60), Material = Enum.Material.Brick })
	end
	muro(CFrame.new(x0 - 2, 4, (z0 + z1) / 2), Vector3.new(4, 8, z1 - z0))
	muro(CFrame.new(x1 + 2, 4, (z0 + z1) / 2), Vector3.new(4, 8, z1 - z0))
	muro(CFrame.new(0, 4, z0 - 2), Vector3.new(x1 - x0 + 8, 8, 4))
	muro(CFrame.new(0, 4, z1 + 2), Vector3.new(x1 - x0 + 8, 8, 4))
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
	part({ Parent = pasta, Size = Vector3.new(10, 3, 5), CFrame = cf * CFrame.new(0, 1.5, 0), Color = Color3.fromRGB(180, 130, 80), Material = Enum.Material.WoodPlanks })
	for _, x in { -4.6, 4.6 } do
		part({ Parent = pasta, Size = Vector3.new(0.5, 7, 0.5), CFrame = cf * CFrame.new(x, 3.5, 2), Color = Color3.fromRGB(120, 90, 60) })
	end
	local toldo = part({ Parent = pasta, Size = Vector3.new(11, 0.5, 6), CFrame = cf * CFrame.new(0, 7, 0.5) * CFrame.Angles(math.rad(-10), 0, 0), Color = cor, Material = Enum.Material.Fabric })
	texto(toldo, nome, nil, Color3.new(1, 1, 1), Enum.NormalId.Top)
end

----------------------------------------------------------------------
-- Quintais: 8 terrenos lado a lado, cada um com 16 pedestais (8 + 8 do gamepass)
----------------------------------------------------------------------
local function quintais(pasta)
	local q = Instance.new("Folder")
	q.Name = "Quintais"
	q.Parent = pasta
	local passo = 44
	for i = 1, Mapa.QUINTAIS do
		local x = -((Mapa.QUINTAIS - 1) * passo) / 2 + (i - 1) * passo
		local origem = CFrame.new(x, 0, Mapa.QUINTAL_Z)
		local m = Instance.new("Model")
		m.Name = "Quintal" .. i
		m:SetAttribute("Indice", i)
		m.Parent = q
		local piso = part({ Parent = m, Name = "Piso", Size = Vector3.new(40, 0.6, 40), CFrame = origem * CFrame.new(0, 0.3, 0), Color = Color3.fromRGB(235, 225, 200), Material = Enum.Material.Concrete })
		m.PrimaryPart = piso
		-- cerquinha
		for _, lado in { { 0, -20, 40, 0.6 }, { -20, 0, 0.6, 40 }, { 20, 0, 0.6, 40 } } do
			part({ Parent = m, Name = "Cerca", Size = Vector3.new(lado[3], 2.5, lado[4]), CFrame = origem * CFrame.new(lado[1], 1.25, -lado[2]), Color = Color3.fromRGB(255, 255, 255), Material = Enum.Material.WoodPlanks })
		end
		-- placa do dono (de frente para o spawn)
		local pl = part({ Parent = m, Name = "PlacaDono", Size = Vector3.new(16, 4, 0.6), CFrame = origem * CFrame.new(0, 6, -21), Color = CORES.argila })
		local lbl = texto(pl, "Quintal livre", nil, Color3.new(1, 1, 1), Enum.NormalId.Front)
		lbl.Name = "Dono"
		part({ Parent = m, Size = Vector3.new(0.8, 6, 0.8), CFrame = origem * CFrame.new(-6, 3, -21), Color = Color3.fromRGB(90, 60, 40) })
		part({ Parent = m, Size = Vector3.new(0.8, 6, 0.8), CFrame = origem * CFrame.new(6, 3, -21), Color = Color3.fromRGB(90, 60, 40) })
		-- pedestais 4x4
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
					CFrame = origem * CFrame.new(-13.5 + col * 9, 1.4, -12 + linha * 8.5),
					Color = if extra then Color3.fromRGB(170, 170, 170) else CORES.creme,
					Material = Enum.Material.Marble,
				})
				ped:SetAttribute("Extra", extra)
			end
		end
		-- ponto de spawn do dono dentro do quintal
		local sp = part({ Parent = m, Name = "Entrada", Size = Vector3.new(4, 0.2, 4), CFrame = origem * CFrame.new(0, 0.7, -17), Transparency = 1, CanCollide = false })
		sp:SetAttribute("Entrada", true)
	end
	return q
end

----------------------------------------------------------------------
-- Loja de pás: "Casa de Material de Construção" com o Bitu vendedor
----------------------------------------------------------------------
local function loja(pasta)
	local cf = CFrame.new(-70, 0, 10) * CFrame.Angles(0, math.rad(-90), 0)
	local m = Instance.new("Model")
	m.Name = "Loja"
	m.Parent = pasta
	part({ Parent = m, Size = Vector3.new(30, 0.6, 18), CFrame = cf * CFrame.new(0, 0.3, 0), Color = Color3.fromRGB(200, 200, 200), Material = Enum.Material.Concrete })
	part({ Parent = m, Size = Vector3.new(30, 12, 1), CFrame = cf * CFrame.new(0, 6, 9), Color = CORES.amarelo, Material = Enum.Material.Brick })
	part({ Parent = m, Size = Vector3.new(1, 12, 18), CFrame = cf * CFrame.new(-15, 6, 0), Color = CORES.amarelo, Material = Enum.Material.Brick })
	part({ Parent = m, Size = Vector3.new(1, 12, 18), CFrame = cf * CFrame.new(15, 6, 0), Color = CORES.amarelo, Material = Enum.Material.Brick })
	part({ Parent = m, Size = Vector3.new(32, 1, 20), CFrame = cf * CFrame.new(0, 12.5, 0), Color = Color3.fromRGB(230, 60, 50) })
	local letreiro = part({ Parent = m, Size = Vector3.new(30, 5, 1), CFrame = cf * CFrame.new(0, 15.5, -9), Color = Color3.fromRGB(230, 60, 50) })
	texto(letreiro, "CASA DE MATERIAL DO BITU", nil, CORES.amarelo, Enum.NormalId.Front)
	texto(letreiro, "CASA DE MATERIAL DO BITU", nil, CORES.amarelo, Enum.NormalId.Back)
	-- balcão
	local balcao = part({ Parent = m, Name = "Balcao", Size = Vector3.new(14, 3.5, 3), CFrame = cf * CFrame.new(0, 2.35, 2), Color = Color3.fromRGB(160, 110, 70), Material = Enum.Material.WoodPlanks })
	-- pás expostas na parede
	for i, pa in Config.Pas do
		local x = -12 + (i - 1) * 3.4
		part({ Parent = m, Size = Vector3.new(0.4, 5, 0.4), CFrame = cf * CFrame.new(x, 6.5, 8.2), Color = Color3.fromRGB(140, 100, 60) })
		part({ Parent = m, Size = Vector3.new(1.6, 2, 0.3), CFrame = cf * CFrame.new(x, 3.8, 8.2), Color = pa.cor, Material = Enum.Material.Metal })
	end
	local bitu = Mapa.criarBitu(m, cf * CFrame.new(0, 3.5, 4.5), 0.9)
	balao(m, bitu.PrimaryPart, "Bora trocar essa pá? 🛠️", 5)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Name = "AbrirLoja"
	prompt.ActionText = "Abrir loja"
	prompt.ObjectText = "Pás"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 14
	prompt.RequiresLineOfSight = false
	prompt.Parent = balcao
	return m
end

----------------------------------------------------------------------
-- Zonas e portões
----------------------------------------------------------------------
local function zonas(pasta)
	local portoes = Instance.new("Folder")
	portoes.Name = "Portoes"
	portoes.Parent = pasta
	for i, zr in Mapa.ZONA_Z do
		local tema = Config.Temas[i]
		local cf = CFrame.new(0, 12, zr.z0 + 2) * CFrame.Angles(0, math.rad(180), 0)
		local p = part({ Parent = pasta, Name = "PlacaZona", Size = Vector3.new(36, 6, 1), CFrame = cf, Color = tema.cor })
		local l = texto(p, string.format("%s  •  %d a %dm", string.upper(tema.nome), tema.profMin, tema.profMax), nil, Color3.new(1, 1, 1), Enum.NormalId.Front)
		texto(p, string.format("%s  •  %d a %dm", string.upper(tema.nome), tema.profMin, tema.profMax), nil, Color3.new(1, 1, 1), Enum.NormalId.Back)
		part({ Parent = pasta, Size = Vector3.new(1, 12, 1), CFrame = CFrame.new(-17, 6, zr.z0 + 2), Color = Color3.fromRGB(90, 60, 40) })
		part({ Parent = pasta, Size = Vector3.new(1, 12, 1), CFrame = CFrame.new(17, 6, zr.z0 + 2), Color = Color3.fromRGB(90, 60, 40) })
		if i > 1 then
			local aviso = part({ Parent = pasta, Size = Vector3.new(30, 5, 0.6), CFrame = CFrame.new(0, 4, zr.z0 + 6), Color = Color3.fromRGB(40, 40, 40) })
			texto(aviso, string.format("🔒 Pá com %dm para acertar daqui pra frente", tema.profMin), nil, Color3.fromRGB(255, 90, 90), Enum.NormalId.Front)
			texto(aviso, string.format("🔒 Pá com %dm para acertar daqui pra frente", tema.profMin), nil, Color3.fromRGB(255, 90, 90), Enum.NormalId.Back)
		end
		local _ = l
	end
	local montes = Instance.new("Folder")
	montes.Name = "Montes"
	montes.Parent = workspace
end


----------------------------------------------------------------------
-- Mirante: escada até um lugar alto e uma passarela estreita (a "fila") de onde se arremessa a pá
----------------------------------------------------------------------
Mapa.MIRANTE = Config.Mirante

local function mirante(pasta)
	local M = Mapa.MIRANTE
	local m = Instance.new("Model")
	m.Name = "Mirante"
	m.Parent = pasta
	local madeira = Color3.fromRGB(170, 115, 70)
	local madeiraEsc = Color3.fromRGB(120, 80, 50)
	-- escada: 28 degraus de 1 stud, de z=14 até z=-14
	for i = 0, M.altura - 1 do
		part({ Parent = m, Name = "Degrau", Size = Vector3.new(12, 1, 1.05), CFrame = CFrame.new(0, i + 0.5, 14 - i - 0.5), Color = if i % 2 == 0 then madeira else madeiraEsc, Material = Enum.Material.WoodPlanks })
		-- corrimão
		for _, x in { -6.3, 6.3 } do
			part({ Parent = m, Name = "Corrimao", Size = Vector3.new(0.5, 3, 1.05), CFrame = CFrame.new(x, i + 2, 14 - i - 0.5), Color = CORES.argila })
		end
	end
	-- pilares sob a escada
	for _, z in { 7, 0, -7 } do
		local h = 14 - z
		part({ Parent = m, Name = "Pilar", Size = Vector3.new(1.5, h, 1.5), CFrame = CFrame.new(-5, h / 2, z), Color = madeiraEsc })
		part({ Parent = m, Name = "Pilar", Size = Vector3.new(1.5, h, 1.5), CFrame = CFrame.new(5, h / 2, z), Color = madeiraEsc })
	end
	-- plataforma no topo
	local y = M.altura
	part({ Parent = m, Name = "Plataforma", Size = Vector3.new(20, 1, 10), CFrame = CFrame.new(0, y - 0.5, -19), Color = madeira, Material = Enum.Material.WoodPlanks })
	for _, x in { -9, 9 } do
		for _, z in { -15, -23 } do
			part({ Parent = m, Name = "Pilar", Size = Vector3.new(2, y, 2), CFrame = CFrame.new(x, y / 2, z), Color = madeiraEsc })
		end
	end
	-- passarela estreita (a fila)
	part({ Parent = m, Name = "Passarela", Size = Vector3.new(6, 1, 20), CFrame = CFrame.new(0, y - 0.5, -34), Color = CORES.amarelo, Material = Enum.Material.WoodPlanks })
	for _, z in { -29, -39 } do
		part({ Parent = m, Name = "Pilar", Size = Vector3.new(1.5, y, 1.5), CFrame = CFrame.new(0, y / 2, z), Color = madeiraEsc })
	end
	-- guarda-corpo (com parede invisível alta para ninguém pular no campo)
	local function grade(cf, size)
		part({ Parent = m, Name = "GuardaCorpo", Size = size, CFrame = cf, Color = BRANCO_GRADE, Material = Enum.Material.SmoothPlastic })
		part({ Parent = m, Name = "Invisivel", Size = Vector3.new(size.X, 14, size.Z), CFrame = cf * CFrame.new(0, 7, 0), Transparency = 1 })
	end
	grade(CFrame.new(-3.25, y + 1.5, -34), Vector3.new(0.5, 3, 20))
	grade(CFrame.new(3.25, y + 1.5, -34), Vector3.new(0.5, 3, 20))
	grade(CFrame.new(0, y + 1.5, -44.25), Vector3.new(7, 3, 0.5))
	grade(CFrame.new(-6.5, y + 1.5, -24.25), Vector3.new(7, 3, 0.5))
	grade(CFrame.new(6.5, y + 1.5, -24.25), Vector3.new(7, 3, 0.5))
	grade(CFrame.new(-10.25, y + 1.5, -19), Vector3.new(0.5, 3, 10))
	grade(CFrame.new(10.25, y + 1.5, -19), Vector3.new(0.5, 3, 10))
	-- setas amarelas no chão levando até a escada
	for i = 0, 3 do
		local seta = part({ Parent = m, Name = "Seta", Size = Vector3.new(3, 0.2, 3), CFrame = CFrame.new(0, 0.11, 26 - i * 3) * CFrame.Angles(0, math.rad(45), 0), Color = CORES.amarelo, Material = Enum.Material.Neon, CanCollide = false })
		seta.Transparency = 0.2
	end
	-- placa no topo
	local placa = part({ Parent = m, Name = "PlacaMirante", Size = Vector3.new(14, 3, 0.5), CFrame = CFrame.new(0, y + 6, -14), Color = CORES.argila })
	texto(placa, "⛏️ ARREMESSE A PÁ DAQUI!", nil, Color3.new(1, 1, 1), Enum.NormalId.Front)
	texto(placa, "⛏️ ARREMESSE A PÁ DAQUI!", nil, Color3.new(1, 1, 1), Enum.NormalId.Back)
	part({ Parent = m, Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(-6, y + 3, -14), Color = Color3.fromRGB(90, 60, 40) })
	part({ Parent = m, Size = Vector3.new(0.6, 6, 0.6), CFrame = CFrame.new(6, y + 3, -14), Color = Color3.fromRGB(90, 60, 40) })

	-- cerca no chão: o campo é só para a pá
	part({ Parent = pasta, Name = "CercaCampo", Size = Vector3.new(Mapa.LARGURA + 24, 4, 1), CFrame = CFrame.new(0, 2, M.cercaZ), Color = Color3.fromRGB(255, 255, 255), Material = Enum.Material.WoodPlanks })
	part({ Parent = pasta, Name = "CercaInvisivel", Size = Vector3.new(Mapa.LARGURA + 24, 24, 1), CFrame = CFrame.new(0, 12, M.cercaZ), Transparency = 1 })
end

----------------------------------------------------------------------
function Mapa.construir()
	iluminacao()
	local pasta = Instance.new("Folder")
	pasta.Name = "Mapa"
	pasta.Parent = workspace

	-- some com o baseplate/spawn do place vazio, se existir
	for _, c in workspace:GetChildren() do
		if c.Name == "Baseplate" then c:Destroy() end
	end

	chao(pasta)

	local spawn = workspace:FindFirstChildOfClass("SpawnLocation")
	if not spawn then
		spawn = Instance.new("SpawnLocation")
		spawn.Parent = workspace
	end
	spawn.Anchored = true
	spawn.Size = Vector3.new(14, 1, 14)
	spawn.CFrame = CFrame.new(0, 0.5, 30)
	spawn.Color = CORES.amarelo
	spawn.Material = Enum.Material.Neon
	spawn.Duration = 0
	spawn.Neutral = true
	local decal = spawn:FindFirstChildOfClass("Decal")
	if decal then decal:Destroy() end

	-- Bitu guia no spawn
	local bitu = Mapa.criarBitu(pasta, CFrame.new(10, 1, 22) * CFrame.Angles(0, math.rad(200), 0), 1.2)
	bitu.Name = "BituGuia"
	balao(pasta, bitu.PrimaryPart, "Oi! Eu sou o Bitu 🤖 Bora desenterrar meme!", 6)

	-- baú grátis do Bitu
	local bau = Instance.new("Model")
	bau.Name = "BauGratis"
	bau.Parent = pasta
	local caixa = part({ Parent = bau, Name = "Caixa", Size = Vector3.new(5, 3.5, 3.5), CFrame = CFrame.new(-16, 1.75, 22), Color = Color3.fromRGB(160, 100, 50), Material = Enum.Material.WoodPlanks })
	part({ Parent = bau, Name = "Tampa", Size = Vector3.new(5.2, 1, 3.7), CFrame = CFrame.new(-16, 4, 22), Color = CORES.argila })
	part({ Parent = bau, Name = "Fecho", Size = Vector3.new(1, 1, 0.3), CFrame = CFrame.new(-16, 3.3, 20.2), Color = CORES.amarelo, Material = Enum.Material.Neon })
	bau.PrimaryPart = caixa
	local bp = Instance.new("ProximityPrompt")
	bp.Name = "PegarBau"
	bp.ActionText = "Pegar presente"
	bp.ObjectText = "Baú grátis"
	bp.HoldDuration = 0.4
	bp.MaxActivationDistance = 12
	bp.RequiresLineOfSight = false
	bp.Parent = caixa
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

	-- placar
	local placar = part({ Parent = pasta, Name = "Placar", Size = Vector3.new(22, 16, 1), CFrame = CFrame.new(40, 10, 40) * CFrame.Angles(0, math.rad(20), 0), Color = Color3.fromRGB(30, 30, 50) })
	local sg = Instance.new("SurfaceGui")
	sg.Name = "Tela"
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 25
	sg.LightInfluence = 0
	sg.Parent = placar
	local lista = Instance.new("TextLabel")
	lista.Name = "Lista"
	lista.Size = UDim2.fromScale(1, 1)
	lista.BackgroundTransparency = 1
	lista.Font = Enum.Font.FredokaOne
	lista.TextColor3 = Color3.new(1, 1, 1)
	lista.TextSize = 34
	lista.TextYAlignment = Enum.TextYAlignment.Top
	lista.Text = "🏆 MAIS RICOS\n..."
	lista.Parent = sg
	part({ Parent = pasta, Size = Vector3.new(1, 18, 1), CFrame = CFrame.new(40, 9, 41), Color = Color3.fromRGB(90, 60, 40) })

	quintais(pasta)
	loja(pasta)
	zonas(pasta)
	mirante(pasta)

	-- decoração brasileira
	bandeirinhas(pasta, Vector3.new(-30, 12, 0), Vector3.new(30, 12, 0))
	bandeirinhas(pasta, Vector3.new(-30, 12, 0), Vector3.new(-30, 12, 55))
	bandeirinhas(pasta, Vector3.new(30, 12, 0), Vector3.new(30, 12, 55))
	orelhao(pasta, Vector3.new(24, 0, 12))
	orelhao(pasta, Vector3.new(-110, 0, 40))
	barraca(pasta, CFrame.new(60, 0, 5) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(0, 150, 255), "PASTEL")
	barraca(pasta, CFrame.new(60, 0, 25) * CFrame.Angles(0, math.rad(90), 0), Color3.fromRGB(255, 80, 80), "CALDO DE CANA")
	barraca(pasta, CFrame.new(110, 0, 20) * CFrame.Angles(0, math.rad(90), 0), CORES.verde, "AÇAÍ")

	return pasta
end

return Mapa
