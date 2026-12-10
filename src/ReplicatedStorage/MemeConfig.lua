-- Tudo que é número de balanceamento, lista de memes, pás e produtos fica aqui.
-- Servidor e cliente leem o mesmo módulo.
local Config = {}

----------------------------------------------------------------------
-- Raridades (cor igual em todo o jogo)
----------------------------------------------------------------------
Config.Raridades = {
	{ id = "Comum",    nome = "Comum",    cor = Color3.fromRGB(190, 190, 190), peso = 60,  renda = 1 },
	{ id = "Incomum",  nome = "Incomum",  cor = Color3.fromRGB(85, 220, 90),   peso = 25,  renda = 3 },
	{ id = "Raro",     nome = "Raro",     cor = Color3.fromRGB(60, 150, 255),  peso = 10,  renda = 8 },
	{ id = "Epico",    nome = "Épico",    cor = Color3.fromRGB(175, 80, 255),  peso = 4,   renda = 25 },
	{ id = "Lendario", nome = "Lendário", cor = Color3.fromRGB(255, 200, 40),  peso = 1,   renda = 100 },
	{ id = "Secreto",  nome = "Secreto",  cor = Color3.fromRGB(255, 60, 90),   peso = 0.08, renda = 600 },
}
Config.RaridadePorId = {}
for i, r in Config.Raridades do
	r.ordem = i
	Config.RaridadePorId[r.id] = r
end

----------------------------------------------------------------------
-- Temas / zonas. Cada zona fica mais longe do spawn e exige mais profundidade.
-- Memes são arquétipos desenhados (emoji + nome), sem foto/rosto de gente real.
----------------------------------------------------------------------
Config.Temas = {
	{
		id = "Zap", nome = "Grupo da Família", cor = Color3.fromRGB(37, 211, 102),
		profMin = 1, profMax = 12, rendaBase = 1,
		memes = {
			{ id = "BomDiaFlor",    nome = "Bom Dia com Flores",   emoji = "🌻", raridade = "Comum" },
			{ id = "Joinha",        nome = "Joinha do Tio",        emoji = "👍", raridade = "Comum" },
			{ id = "CafeDaManha",   nome = "Foto do Café",         emoji = "☕", raridade = "Comum" },
			{ id = "Audio7Min",     nome = "Áudio de 7 Minutos",   emoji = "🎙️", raridade = "Incomum" },
			{ id = "Repassa",       nome = "Corrente Repassa",     emoji = "🔗", raridade = "Incomum" },
			{ id = "TioDoPave",     nome = "Tio do Pavê",          emoji = "🍮", raridade = "Raro" },
			{ id = "FigDistorcida", nome = "Figurinha Distorcida", emoji = "🤪", raridade = "Epico" },
			{ id = "GifBrilhante",  nome = "GIF Brilhante 2009",   emoji = "✨", raridade = "Lendario" },
		},
	},
	{
		id = "Varzea", nome = "Futebol de Várzea", cor = Color3.fromRGB(255, 220, 0),
		profMin = 13, profMax = 35, rendaBase = 25,
		memes = {
			{ id = "BolaMurcha",    nome = "Bola Murcha",          emoji = "⚽", raridade = "Comum" },
			{ id = "ChuteiraFurada",nome = "Chuteira Furada",      emoji = "👟", raridade = "Comum" },
			{ id = "TraveChinelo",  nome = "Trave de Chinelo",     emoji = "🩴", raridade = "Comum" },
			{ id = "JuizLadrao",    nome = "Juiz Ladrão",          emoji = "🟥", raridade = "Incomum" },
			{ id = "GolDeCanela",   nome = "Gol de Canela",        emoji = "🦵", raridade = "Incomum" },
			{ id = "NarradorGol",   nome = "Narrador do GOOOL",    emoji = "📢", raridade = "Raro" },
			{ id = "TacaIsopor",    nome = "Taça de Isopor",       emoji = "🏆", raridade = "Epico" },
			{ id = "Bicicleta",     nome = "Bicicleta na Lama",    emoji = "🚲", raridade = "Lendario" },
		},
	},
	{
		id = "Raiz", nome = "Internet Raiz", cor = Color3.fromRGB(0, 160, 255),
		profMin = 36, profMax = 140, rendaBase = 600,
		memes = {
			{ id = "Discada",       nome = "Internet Discada",     emoji = "📞", raridade = "Comum" },
			{ id = "LanHouse",      nome = "Lan House",            emoji = "🖥️", raridade = "Comum" },
			{ id = "Pendrive",      nome = "Pendrive de 128MB",    emoji = "💾", raridade = "Comum" },
			{ id = "Recado",        nome = "Recado no Mural",      emoji = "📝", raridade = "Incomum" },
			{ id = "Tremida",       nome = "Chamar Atenção",       emoji = "📳", raridade = "Incomum" },
			{ id = "Polifonico",    nome = "Toque Polifônico",     emoji = "🎶", raridade = "Raro" },
			{ id = "StatusEmo",     nome = "Status Emo",           emoji = "🖤", raridade = "Epico" },
			{ id = "EmConstrucao",  nome = "Página em Construção", emoji = "🚧", raridade = "Lendario" },
		},
	},
}

-- Meme secreto: pode sair em qualquer zona, bem raro.
Config.Secretos = {
	{ id = "BituDourado", nome = "Bitu Fossilizado", emoji = "🤖", raridade = "Secreto" },
}

Config.MemePorId = {}
for _, tema in Config.Temas do
	for _, m in tema.memes do
		m.tema = tema.id
		Config.MemePorId[m.id] = m
	end
end
for _, m in Config.Secretos do
	m.tema = "Secreto"
	Config.MemePorId[m.id] = m
end
Config.TemaPorId = {}
for i, t in Config.Temas do
	t.ordem = i
	Config.TemaPorId[t.id] = t
end

----------------------------------------------------------------------
-- Pás: preço exponencial. "prof" = profundidade máxima em metros.
----------------------------------------------------------------------
Config.Pas = {
	{ nome = "Pá de Plástico",   preco = 0,               prof = 6,   cor = Color3.fromRGB(255, 90, 90) },
	{ nome = "Pá de Pedreiro",   preco = 30,              prof = 12,  cor = Color3.fromRGB(150, 150, 160) },
	{ nome = "Enxada da Vó",     preco = 600,             prof = 20,  cor = Color3.fromRGB(140, 90, 40) },
	{ nome = "Picareta",         preco = 12000,           prof = 35,  cor = Color3.fromRGB(110, 110, 130) },
	{ nome = "Britadeira",       preco = 250000,          prof = 55,  cor = Color3.fromRGB(255, 170, 0) },
	{ nome = "Retroescavadeira", preco = 6000000,         prof = 80,  cor = Color3.fromRGB(255, 210, 0) },
	{ nome = "Broca Turbo",      preco = 150000000,       prof = 110, cor = Color3.fromRGB(0, 200, 255) },
	{ nome = "Broca Quântica",   preco = 5000000000,      prof = 140, cor = Color3.fromRGB(200, 80, 255) },
}

----------------------------------------------------------------------
-- Modificadores (a "escada" da revelação) e mutações
----------------------------------------------------------------------
Config.Modificadores = {
	{ id = "Normal",        nome = "Normal",        chance = 1,  mult = 1, frase = "" },
	{ id = "Remasterizado", nome = "Remasterizado", chance = 12, mult = 2, frase = "VIRALIZOU!", escala = 1.35, cor = Color3.fromRGB(60, 150, 255) },
	{ id = "HD4K",          nome = "HD 4K",         chance = 30, mult = 5, frase = "LENDA DA INTERNET!", escala = 1.75, cor = Color3.fromRGB(175, 80, 255) },
}
Config.ModPorId = {}
for _, m in Config.Modificadores do Config.ModPorId[m.id] = m end

Config.Mutacoes = {
	{ id = "Nenhuma",   nome = "",           chance = 1,   mult = 1 },
	{ id = "Dourado",   nome = "Dourado",    chance = 40,  mult = 3,  cor = Color3.fromRGB(255, 200, 40) },
	{ id = "ArcoIris",  nome = "Arco-íris",  chance = 150, mult = 6,  cor = Color3.fromRGB(255, 100, 200) },
	{ id = "Bugado",    nome = "Bugado",     chance = 400, mult = 10, cor = Color3.fromRGB(0, 255, 160) },
}
Config.MutPorId = {}
for _, m in Config.Mutacoes do Config.MutPorId[m.id] = m end

----------------------------------------------------------------------
-- Economia
----------------------------------------------------------------------
Config.DinheiroInicial = 0
Config.PedestaisBase = 8
Config.PedestaisExtra = 8          -- gamepass +Pedestais
Config.InventarioMax = 60
Config.VendaMult = 20              -- vender = renda/s * 20
Config.BonusTemaCompleto = 0.10    -- +10% de dinheiro por tema completo na Memedex
Config.TempoCavar = 0.9            -- segundos de animação antes de revelar
Config.DistanciaCavar = 14         -- (não usado no arremesso)

-- Visual do mapa feito no Blender (subido pelo workflow "Subir modelo"). 0 = só as peças simples.
Config.MapaModeloId = 132573357080460
Config.MapaModeloEscala = 0.4791   -- metros→studs (0,28) e o importador ainda encolhe o mapa p/ caber em 2048 (x0,584); se o FBX mudar de tamanho, recalcular
Config.MapaModeloGiro = 180      -- e o modelo chega virado 180° em Y

-- Zona de lançar: faixa amarela na beira da base (piso em y=40)
Config.Sacada = { xMin = -31, xMax = 31, zMin = -7, zMax = 7, yMin = 38 }
Config.MontesPorZona = 16
Config.RespawnMonte = 6            -- segundos

Config.BauIntervalo = 10 * 60      -- baú grátis do Bitu
Config.ChuvaIntervalo = 15 * 60    -- evento "Chuva de Memes"
Config.ChuvaDuracao = 2 * 60
Config.ChuvaSorte = 3

Config.Codigos = {
	BITU = { dinheiro = 500 },
	MEMEBR = { sorteCavadas = 5, sorte = 5 },
	DESENTERRA = { dinheiro = 2500 },
}

----------------------------------------------------------------------
-- Robux. Cole aqui os IDs criados em create.roblox.com (Monetização).
-- Enquanto o ID for 0, o botão aparece como "em breve".
----------------------------------------------------------------------
Config.Gamepasses = {
	DinheiroX2    = { id = 0, nome = "x2 Dinheiro",       preco = 199, desc = "Todo $/s em dobro, para sempre." },
	ProfundidadeX2 = { id = 0, nome = "x2 Profundidade",  preco = 249, desc = "Sua pá cava o dobro de fundo." },
	CavarAuto     = { id = 0, nome = "Arremesso Automático", preco = 149, desc = "A pá vai sozinha no melhor monte que você alcança." },
	MaisPedestais = { id = 0, nome = "+8 Pedestais",      preco = 99,  desc = "Mais 8 memes rendendo no quintal." },
}

-- Pás da Sorte: cada uma = 1 cavada com sorte x5 (mais chance de raro).
Config.ProdutosSorte = {
	{ id = 0, qtd = 1,  preco = 8,   etiqueta = "" },
	{ id = 0, qtd = 3,  preco = 23,  etiqueta = "Bom valor" },
	{ id = 0, qtd = 10, preco = 63,  etiqueta = "Ótimo valor" },
	{ id = 0, qtd = 25, preco = 140, etiqueta = "Mais valor!" },
}
-- Dados de Mutação: as próximas N cavadas têm chance de mutação multiplicada.
Config.ProdutosMutacao = {
	{ id = 0, qtd = 3,  mult = 5,  preco = 36 },
	{ id = 0, qtd = 10, mult = 5,  preco = 99 },
	{ id = 0, qtd = 30, mult = 8,  preco = 252 },
}
Config.SorteDaPa = 5

----------------------------------------------------------------------
-- Utilidades
----------------------------------------------------------------------
local SUFIXOS = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc" }
function Config.Formatar(n: number): string
	n = math.floor(n + 0.5)
	if n < 1000 then return tostring(n) end
	local i = 1
	local v = n
	while v >= 1000 and i < #SUFIXOS do
		v /= 1000
		i += 1
	end
	local s = if v >= 100 then string.format("%d", math.floor(v)) elseif v >= 10 then string.format("%.1f", v) else string.format("%.2f", v)
	if string.find(s, ".", 1, true) then
		s = string.gsub(s, "0+$", "")
		s = string.gsub(s, "%.$", "")
	end
	return s .. SUFIXOS[i]
end

-- Corredor e zonas (z cresce para trás; o corredor vai para -z)
-- os montes só começam em z=-60 (trecho liso perto da sacada); cada zona tem 220 studs
Config.Corredor = { xMin = -30, xMax = 30, zIni = 0, zFim = -720 }
Config.Zonas = {
	{ z0 = -60, z1 = -280 },
	{ z0 = -280, z1 = -500 },
	{ z0 = -500, z1 = -720 },
}
Config.RaioAcerto = 6.5          -- distância (studs) do ponto onde a pá cai até o centro do monte

-- profundidade de um ponto do corredor (mais longe = mais fundo). Devolve prof, zona.
function Config.ProfEm(z: number): (number, number?)
	if z > Config.Zonas[1].z0 then return 1, 1 end
	for i, zr in Config.Zonas do
		if z <= zr.z0 and z >= zr.z1 then
			local tema = Config.Temas[i]
			local t = (zr.z0 - z) / (zr.z0 - zr.z1)
			return math.max(1, math.floor(tema.profMin + (tema.profMax - tema.profMin) * t + 0.5)), i
		end
	end
	return math.huge, nil
end

-- posição de um monte que anda (mesma conta no servidor e no cliente, pelo relógio do servidor)
function Config.PosMonte(m: Instance, tempo: number): Vector3
	local bx, bz = m:GetAttribute("BaseX") or 0, m:GetAttribute("BaseZ") or 0
	local ax, az = m:GetAttribute("AmpX") or 0, m:GetAttribute("AmpZ") or 0
	local w, f = m:GetAttribute("Vel") or 0, m:GetAttribute("Fase") or 0
	local x = math.clamp(bx + ax * math.sin(w * tempo + f), Config.Corredor.xMin + 5, Config.Corredor.xMax - 5)
	local z = bz + az * math.sin(w * 0.55 * tempo + f * 1.7)
	return Vector3.new(x, -1.2, z)
end

-- Voo da pá (igual no servidor e na câmera do cliente): arco de lança
function Config.VooPa(inicio: Vector3, fim: Vector3)
	local dist = (fim - inicio).Magnitude
	local dur = math.clamp(dist / 140, 1.0, 3.6)
	local altura = math.clamp(dist * 0.1, 4, 40)
	return dur, altura
end

function Config.PosicaoVoo(inicio: Vector3, fim: Vector3, altura: number, t: number): Vector3
	-- acelera um pouco no fim (a lança "mergulha")
	local u = t * t * (3 - 2 * t) * 0.35 + t * 0.65
	return inicio:Lerp(fim, u) + Vector3.new(0, math.sin(u * math.pi) * altura, 0)
end

function Config.RendaDoMeme(item): number
	local meme = Config.MemePorId[item.m]
	if not meme then return 0 end
	local rar = Config.RaridadePorId[meme.raridade]
	local tema = Config.TemaPorId[meme.tema]
	local base = (tema and tema.rendaBase) or 200
	local mod = Config.ModPorId[item.mod or "Normal"] or Config.ModPorId.Normal
	local mut = Config.MutPorId[item.mut or "Nenhuma"] or Config.MutPorId.Nenhuma
	return base * rar.renda * mod.mult * mut.mult
end

return Config
