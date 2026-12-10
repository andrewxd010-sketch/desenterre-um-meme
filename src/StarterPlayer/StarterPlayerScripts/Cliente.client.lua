-- Cliente do Desenterre um Meme: HUD, botão CAVAR, revelação em escada, loja, Memedex, quintal e guia do Bitu.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local MarketplaceService = game:GetService("MarketplaceService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local Config = require(ReplicatedStorage:WaitForChild("MemeConfig"))
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local pastaMontes = workspace:WaitForChild("Montes")
local mapa = workspace:WaitForChild("Mapa")

local estado = nil
local cavando = false
local janelaAberta = nil

local FONTE = Enum.Font.FredokaOne
local BRANCO = Color3.new(1, 1, 1)
local PRETO = Color3.new(0, 0, 0)

----------------------------------------------------------------------
-- helpers de UI
----------------------------------------------------------------------
local function novo(classe, props, filhos)
	local i = Instance.new(classe)
	for k, v in props or {} do
		if k ~= "Parent" then i[k] = v end
	end
	for _, f in filhos or {} do
		f.Parent = i
	end
	if props and props.Parent then i.Parent = props.Parent end
	return i
end

local function canto(r) return novo("UICorner", { CornerRadius = UDim.new(0, r or 14) }) end
local function borda(cor, esp) return novo("UIStroke", { Color = cor or PRETO, Thickness = esp or 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end

local function rotulo(props)
	local base = {
		BackgroundTransparency = 1,
		Font = FONTE,
		TextColor3 = BRANCO,
		TextScaled = true,
		TextStrokeTransparency = 0,
		TextStrokeColor3 = PRETO,
	}
	for k, v in props do base[k] = v end
	return novo("TextLabel", base)
end

local function botao(props, aoClicar)
	local base = {
		Font = FONTE,
		TextColor3 = BRANCO,
		TextScaled = true,
		TextStrokeTransparency = 0,
		AutoButtonColor = true,
	}
	for k, v in props do base[k] = v end
	local b = novo("TextButton", base, { canto(12), borda(PRETO, 3), novo("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }) })
	if aoClicar then b.Activated:Connect(aoClicar) end
	return b
end

local gui = novo("ScreenGui", { Name = "HUD", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = player:WaitForChild("PlayerGui") })
local menor = math.min(workspace.CurrentCamera.ViewportSize.X, workspace.CurrentCamera.ViewportSize.Y)
local escalaUI = novo("UIScale", { Scale = math.clamp(menor / 800, 0.6, 1.2), Parent = gui })
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
	local v = workspace.CurrentCamera.ViewportSize
	escalaUI.Scale = math.clamp(math.min(v.X, v.Y) / 800, 0.6, 1.2)
end)

----------------------------------------------------------------------
-- avisos (toast)
----------------------------------------------------------------------
local avisos = novo("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 520, 0, 200), Position = UDim2.new(0.5, -260, 0, 90), Parent = gui }, {
	novo("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6) }),
})
local function aviso(txt, cor)
	local l = rotulo({ Text = txt, Size = UDim2.new(1, 0, 0, 40), TextColor3 = cor or BRANCO, Parent = avisos })
	task.delay(2.6, function()
		TweenService:Create(l, TweenInfo.new(0.4), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
		task.wait(0.45)
		l:Destroy()
	end)
end
Remotes.Aviso.OnClientEvent:Connect(aviso)

----------------------------------------------------------------------
-- HUD: dinheiro, renda, pá
----------------------------------------------------------------------
local painel = novo("Frame", { Size = UDim2.new(0, 300, 0, 120), Position = UDim2.new(0, 14, 1, -134), BackgroundColor3 = Color3.fromRGB(30, 30, 40), BackgroundTransparency = 0.25, Parent = gui }, { canto(16), borda(PRETO, 3) })
local lblDinheiro = rotulo({ Text = "$0", Size = UDim2.new(1, -20, 0, 48), Position = UDim2.new(0, 10, 0, 6), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(120, 255, 120), Parent = painel })
local lblRenda = rotulo({ Text = "+$0/s", Size = UDim2.new(1, -20, 0, 28), Position = UDim2.new(0, 10, 0, 52), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(200, 255, 200), Parent = painel })
local lblPa = rotulo({ Text = "⛏️ Pá de Plástico • 6m", Size = UDim2.new(1, -20, 0, 28), Position = UDim2.new(0, 10, 0, 84), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 220, 120), Parent = painel })

local lblBoost = rotulo({ Text = "", Size = UDim2.new(0, 300, 0, 28), Position = UDim2.new(0, 14, 1, -166), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(150, 255, 150), Parent = gui })

-- evento
local lblEvento = rotulo({ Text = "", Size = UDim2.new(0, 330, 0, 34), Position = UDim2.new(1, -344, 0, 10), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(120, 210, 255), Parent = gui })

-- dica do Bitu
local dica = novo("Frame", { Size = UDim2.new(0, 560, 0, 54), Position = UDim2.new(0.5, -280, 0, 30), BackgroundColor3 = Color3.fromRGB(245, 236, 220), Parent = gui }, { canto(18), borda(Color3.fromRGB(204, 120, 92), 4) })
rotulo({ Text = "🤖", Size = UDim2.new(0, 50, 1, -6), Position = UDim2.new(0, 6, 0, 3), TextStrokeTransparency = 1, Parent = dica })
local lblDica = rotulo({ Text = "", Size = UDim2.new(1, -66, 1, -10), Position = UDim2.new(0, 58, 0, 5), TextColor3 = Color3.fromRGB(60, 40, 35), TextStrokeTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Parent = dica })

----------------------------------------------------------------------
-- Janelas
----------------------------------------------------------------------
local function janela(titulo, cor)
	local j = novo("Frame", { Visible = false, Size = UDim2.new(0, 640, 0, 470), Position = UDim2.new(0.5, -320, 0.5, -235), BackgroundColor3 = Color3.fromRGB(40, 40, 55), ZIndex = 5, Parent = gui }, { canto(20), borda(PRETO, 4) })
	local topo = novo("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = cor, ZIndex = 5, Parent = j }, { canto(20), borda(PRETO, 3) })
	rotulo({ Text = titulo, Size = UDim2.new(1, -80, 1, -10), Position = UDim2.new(0, 16, 0, 5), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, Parent = topo })
	botao({ Text = "X", Size = UDim2.new(0, 48, 0, 44), Position = UDim2.new(1, -54, 0, 6), BackgroundColor3 = Color3.fromRGB(230, 50, 50), ZIndex = 7, Parent = topo }, function()
		j.Visible = false
		janelaAberta = nil
	end)
	local corpo = novo("ScrollingFrame", { Size = UDim2.new(1, -20, 1, -70), Position = UDim2.new(0, 10, 0, 62), BackgroundTransparency = 1, ScrollBarThickness = 8, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ZIndex = 5, Parent = j }, {
		novo("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})
	return j, corpo
end

local jLoja, corpoLoja = janela("🛠️ CASA DE MATERIAL DO BITU", Color3.fromRGB(230, 60, 50))
local jDex, corpoDex = janela("📖 MEMEDEX", Color3.fromRGB(40, 120, 255))
local jQuintal, corpoQuintal = janela("🏡 MEUS MEMES", Color3.fromRGB(40, 170, 70))

local renderLoja, renderDex, renderQuintal
local abaLoja = "Pas"

local function abrir(j)
	for _, x in { jLoja, jDex, jQuintal } do x.Visible = false end
	j.Visible = true
	janelaAberta = j
	if j == jLoja then renderLoja() elseif j == jDex then renderDex() else renderQuintal() end
end

local function limpar(c)
	for _, f in c:GetChildren() do
		if not f:IsA("UIListLayout") then f:Destroy() end
	end
end

local function linha(parent, altura, ordem)
	return novo("Frame", { Size = UDim2.new(1, -10, 0, altura), BackgroundColor3 = Color3.fromRGB(60, 60, 80), LayoutOrder = ordem or 0, ZIndex = 5, Parent = parent }, { canto(12) })
end

local function titulo(parent, txt, ordem)
	return rotulo({ Text = txt, Size = UDim2.new(1, -10, 0, 34), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 220, 0), LayoutOrder = ordem, ZIndex = 5, Parent = parent })
end

local function comprarRobux(tipo, id)
	if not id or id == 0 then
		aviso("Em breve! 🤖", Color3.fromRGB(255, 220, 0))
		return
	end
	if tipo == "passe" then
		MarketplaceService:PromptGamePassPurchase(player, id)
	else
		MarketplaceService:PromptProductPurchase(player, id)
	end
end

renderLoja = function()
	limpar(corpoLoja)
	if not estado then return end
	local abas = novo("Frame", { Size = UDim2.new(1, -10, 0, 46), BackgroundTransparency = 1, LayoutOrder = 0, ZIndex = 5, Parent = corpoLoja })
	botao({ Text = "⛏️ Pás", Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = if abaLoja == "Pas" then Color3.fromRGB(255, 170, 0) else Color3.fromRGB(90, 90, 110), ZIndex = 6, Parent = abas }, function()
		abaLoja = "Pas"
		renderLoja()
	end)
	botao({ Text = "💎 Robux e Códigos", Size = UDim2.new(0.5, -5, 1, 0), Position = UDim2.new(0.5, 5, 0, 0), BackgroundColor3 = if abaLoja == "Robux" then Color3.fromRGB(0, 170, 90) else Color3.fromRGB(90, 90, 110), ZIndex = 6, Parent = abas }, function()
		abaLoja = "Robux"
		renderLoja()
	end)

	if abaLoja == "Pas" then
		for i, pa in Config.Pas do
			local l = linha(corpoLoja, 64, i)
			novo("Frame", { Size = UDim2.new(0, 44, 0, 44), Position = UDim2.new(0, 10, 0, 10), BackgroundColor3 = pa.cor, ZIndex = 6, Parent = l }, { canto(10), borda(PRETO, 2) })
			rotulo({ Text = pa.nome, Size = UDim2.new(0.45, 0, 0, 30), Position = UDim2.new(0, 64, 0, 4), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, Parent = l })
			rotulo({ Text = "Cava até " .. pa.prof .. "m", Size = UDim2.new(0.45, 0, 0, 24), Position = UDim2.new(0, 64, 0, 34), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 220, 120), ZIndex = 6, Parent = l })
			local txt, cor
			if i <= estado.pa then
				txt, cor = (if i == estado.pa then "EQUIPADA" else "✔"), Color3.fromRGB(90, 90, 110)
			elseif i == estado.pa + 1 then
				txt = "$" .. Config.Formatar(pa.preco)
				cor = if estado.dinheiro >= pa.preco then Color3.fromRGB(40, 190, 70) else Color3.fromRGB(200, 60, 60)
			else
				txt, cor = "🔒 $" .. Config.Formatar(pa.preco), Color3.fromRGB(70, 70, 85)
			end
			botao({ Text = txt, Size = UDim2.new(0, 170, 0, 46), Position = UDim2.new(1, -180, 0, 9), BackgroundColor3 = cor, ZIndex = 6, Parent = l }, function()
				local ok, msg = Remotes.ComprarPa:InvokeServer(i)
				if msg then aviso(msg, if ok then Color3.fromRGB(120, 255, 120) else Color3.fromRGB(255, 100, 100)) end
				task.wait(0.1)
				renderLoja()
			end)
		end
	else
		local ordem = 1
		titulo(corpoLoja, "🍀 Pás da Sorte (1 cavada com sorte x" .. Config.SorteDaPa .. " cada)", ordem)
		ordem += 1
		local grade = novo("Frame", { Size = UDim2.new(1, -10, 0, 120), BackgroundTransparency = 1, LayoutOrder = ordem, ZIndex = 5, Parent = corpoLoja }, {
			novo("UIGridLayout", { CellSize = UDim2.new(0.25, -8, 1, 0), CellPadding = UDim2.new(0, 8, 0, 8) }),
		})
		for _, p in Config.ProdutosSorte do
			local c = botao({ Text = "", BackgroundColor3 = Color3.fromRGB(40, 150, 70), ZIndex = 6, Parent = grade }, function()
				comprarRobux("produto", p.id)
			end)
			rotulo({ Text = "x" .. p.qtd, Size = UDim2.new(1, 0, 0.4, 0), ZIndex = 7, Parent = c })
			rotulo({ Text = "R$ " .. p.preco, Size = UDim2.new(1, 0, 0.28, 0), Position = UDim2.new(0, 0, 0.42, 0), TextColor3 = Color3.fromRGB(255, 255, 150), ZIndex = 7, Parent = c })
			if p.etiqueta ~= "" then
				rotulo({ Text = p.etiqueta, Size = UDim2.new(1, 0, 0.25, 0), Position = UDim2.new(0, 0, 0.72, 0), TextColor3 = Color3.fromRGB(255, 220, 0), ZIndex = 7, Parent = c })
			end
		end
		ordem += 1
		titulo(corpoLoja, "🎲 Dados de Mutação (Dourado, Arco-íris, Bugado)", ordem)
		ordem += 1
		local grade2 = novo("Frame", { Size = UDim2.new(1, -10, 0, 100), BackgroundTransparency = 1, LayoutOrder = ordem, ZIndex = 5, Parent = corpoLoja }, {
			novo("UIGridLayout", { CellSize = UDim2.new(0.333, -8, 1, 0), CellPadding = UDim2.new(0, 8, 0, 8) }),
		})
		for _, p in Config.ProdutosMutacao do
			local c = botao({ Text = "", BackgroundColor3 = Color3.fromRGB(150, 60, 200), ZIndex = 6, Parent = grade2 }, function()
				comprarRobux("produto", p.id)
			end)
			rotulo({ Text = p.qtd .. " cavadas • mutação x" .. p.mult, Size = UDim2.new(1, 0, 0.5, 0), ZIndex = 7, Parent = c })
			rotulo({ Text = "R$ " .. p.preco, Size = UDim2.new(1, 0, 0.4, 0), Position = UDim2.new(0, 0, 0.55, 0), TextColor3 = Color3.fromRGB(255, 255, 150), ZIndex = 7, Parent = c })
		end
		ordem += 1
		titulo(corpoLoja, "⭐ Passes (para sempre)", ordem)
		for _, nome in { "DinheiroX2", "ProfundidadeX2", "CavarAuto", "MaisPedestais" } do
			local gp = Config.Gamepasses[nome]
			ordem += 1
			local l = linha(corpoLoja, 60, ordem)
			rotulo({ Text = gp.nome, Size = UDim2.new(0.6, 0, 0, 30), Position = UDim2.new(0, 12, 0, 3), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, Parent = l })
			rotulo({ Text = gp.desc, Size = UDim2.new(0.6, 0, 0, 22), Position = UDim2.new(0, 12, 0, 34), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(200, 200, 220), ZIndex = 6, Parent = l })
			local tem = estado.passes and estado.passes[nome]
			botao({ Text = if tem then "✔ ATIVO" else "R$ " .. gp.preco, Size = UDim2.new(0, 150, 0, 44), Position = UDim2.new(1, -160, 0, 8), BackgroundColor3 = if tem then Color3.fromRGB(90, 90, 110) else Color3.fromRGB(0, 170, 90), ZIndex = 6, Parent = l }, function()
				if not tem then comprarRobux("passe", gp.id) end
			end)
		end
		ordem += 1
		titulo(corpoLoja, "🎟️ Códigos", ordem)
		ordem += 1
		local l = linha(corpoLoja, 60, ordem)
		local caixa = novo("TextBox", { PlaceholderText = "Digite um código", Text = "", Size = UDim2.new(1, -190, 0, 44), Position = UDim2.new(0, 10, 0, 8), Font = FONTE, TextScaled = true, BackgroundColor3 = BRANCO, TextColor3 = PRETO, ClearTextOnFocus = false, ZIndex = 6, Parent = l }, { canto(10) })
		botao({ Text = "Resgatar", Size = UDim2.new(0, 160, 0, 44), Position = UDim2.new(1, -170, 0, 8), BackgroundColor3 = Color3.fromRGB(255, 170, 0), ZIndex = 6, Parent = l }, function()
			local ok, msg = Remotes.Codigo:InvokeServer(caixa.Text)
			aviso(msg or "...", if ok then Color3.fromRGB(120, 255, 120) else Color3.fromRGB(255, 100, 100))
		end)
	end
end

renderDex = function()
	limpar(corpoDex)
	if not estado then return end
	local ordem = 0
	local function secao(nome, memes, bonusTxt)
		local tem = 0
		for _, m in memes do if estado.dex[m.id] then tem += 1 end end
		ordem += 1
		titulo(corpoDex, string.format("%s  %d/%d %s", nome, tem, #memes, bonusTxt or ""), ordem)
		ordem += 1
		local linhas = math.ceil(#memes / 4)
		local grade = novo("Frame", { Size = UDim2.new(1, -10, 0, linhas * 118), BackgroundTransparency = 1, LayoutOrder = ordem, ZIndex = 5, Parent = corpoDex }, {
			novo("UIGridLayout", { CellSize = UDim2.new(0.25, -8, 0, 110), CellPadding = UDim2.new(0, 8, 0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		})
		for i, m in memes do
			local rar = Config.RaridadePorId[m.raridade]
			local achou = estado.dex[m.id]
			local c = novo("Frame", { BackgroundColor3 = if achou then rar.cor:Lerp(PRETO, 0.55) else Color3.fromRGB(25, 25, 30), LayoutOrder = i, ZIndex = 6, Parent = grade }, { canto(12), borda(if achou then rar.cor else Color3.fromRGB(70, 70, 80), 3) })
			rotulo({ Text = if achou then m.emoji else "❓", Size = UDim2.new(1, 0, 0.55, 0), TextStrokeTransparency = 1, ZIndex = 7, Parent = c })
			rotulo({ Text = if achou then m.nome else "???", Size = UDim2.new(1, -8, 0.25, 0), Position = UDim2.new(0, 4, 0.55, 0), ZIndex = 7, Parent = c })
			rotulo({ Text = rar.nome, Size = UDim2.new(1, -8, 0.18, 0), Position = UDim2.new(0, 4, 0.8, 0), TextColor3 = rar.cor, ZIndex = 7, Parent = c })
		end
	end
	for _, tema in Config.Temas do
		local completo = table.find(estado.completos or {}, tema.id) ~= nil
		secao(tema.nome .. " (" .. tema.profMin .. "-" .. tema.profMax .. "m)", tema.memes, if completo then "✅ +10% $" else "• completo = +10% $")
	end
	secao("Secretos", Config.Secretos)
end

renderQuintal = function()
	limpar(corpoQuintal)
	if not estado then return end
	local topo = novo("Frame", { Size = UDim2.new(1, -10, 0, 50), BackgroundTransparency = 1, LayoutOrder = 0, ZIndex = 5, Parent = corpoQuintal })
	rotulo({ Text = string.format("%d memes • %d no quintal", #estado.memes, math.min(#estado.memes, estado.pedestais)), Size = UDim2.new(0.5, 0, 1, -8), TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 6, Parent = topo })
	botao({ Text = "Vender comuns fora do quintal", Size = UDim2.new(0.5, -6, 1, -6), Position = UDim2.new(0.5, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(220, 60, 60), ZIndex = 6, Parent = topo }, function()
		local ok, msg = Remotes.VenderComuns:InvokeServer()
		aviso(msg or "", if ok then Color3.fromRGB(120, 255, 120) else Color3.fromRGB(255, 200, 100))
	end)
	for i, item in estado.memes do
		local meme = Config.MemePorId[item.m]
		if meme then
			local rar = Config.RaridadePorId[meme.raridade]
			local mod = Config.ModPorId[item.mod or "Normal"]
			local mut = Config.MutPorId[item.mut or "Nenhuma"]
			local l = linha(corpoQuintal, 58, i)
			rotulo({ Text = meme.emoji, Size = UDim2.new(0, 50, 0, 50), Position = UDim2.new(0, 6, 0, 4), TextStrokeTransparency = 1, ZIndex = 6, Parent = l })
			local extras = {}
			if mod.id ~= "Normal" then table.insert(extras, mod.nome) end
			if mut.id ~= "Nenhuma" then table.insert(extras, mut.nome) end
			rotulo({ Text = meme.nome .. (if #extras > 0 then " • " .. table.concat(extras, " • ") else ""), Size = UDim2.new(0.55, 0, 0, 28), Position = UDim2.new(0, 62, 0, 3), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = rar.cor, ZIndex = 6, Parent = l })
			local renda = Config.RendaDoMeme(item) * (estado.multDinheiro or 1)
			rotulo({ Text = "$" .. Config.Formatar(renda) .. "/s" .. (if i <= estado.pedestais then "  🏡 no quintal" else "  📦 guardado"), Size = UDim2.new(0.55, 0, 0, 22), Position = UDim2.new(0, 62, 0, 32), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(150, 255, 150), ZIndex = 6, Parent = l })
			botao({ Text = "Vender $" .. Config.Formatar(renda * Config.VendaMult), Size = UDim2.new(0, 170, 0, 42), Position = UDim2.new(1, -180, 0, 8), BackgroundColor3 = Color3.fromRGB(220, 60, 60), ZIndex = 6, Parent = l }, function()
				local ok, msg = Remotes.Vender:InvokeServer(item.u)
				if ok then aviso(msg, Color3.fromRGB(120, 255, 120)) end
			end)
		end
	end
end

-- botões da esquerda
local colEsq = novo("Frame", { Size = UDim2.new(0, 120, 0, 300), Position = UDim2.new(0, 14, 0.5, -170), BackgroundTransparency = 1, Parent = gui }, {
	novo("UIListLayout", { Padding = UDim.new(0, 10) }),
})
botao({ Text = "🛠️\nLOJA", Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = Color3.fromRGB(230, 60, 50), Parent = colEsq }, function() abrir(jLoja) end)
botao({ Text = "📖\nMEMEDEX", Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = Color3.fromRGB(40, 120, 255), Parent = colEsq }, function() abrir(jDex) end)
botao({ Text = "🏡\nMEMES", Size = UDim2.new(1, 0, 0, 80), BackgroundColor3 = Color3.fromRGB(40, 170, 70), Parent = colEsq }, function() abrir(jQuintal) end)
botao({ Text = "Ir pro quintal", Size = UDim2.new(1, 0, 0, 40), BackgroundColor3 = Color3.fromRGB(204, 120, 92), Parent = colEsq }, function()
	Remotes.IrQuintal:FireServer()
end)

Remotes.AbrirLoja.OnClientEvent:Connect(function(aba)
	if aba == "Memes" then
		abrir(jQuintal)
		return
	end
	abaLoja = aba or "Pas"
	abrir(jLoja)
end)

----------------------------------------------------------------------
-- Revelação em escada
----------------------------------------------------------------------
local overlay = novo("Frame", { Visible = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = PRETO, BackgroundTransparency = 0.35, ZIndex = 20, Parent = gui })
local cartao = novo("Frame", { Size = UDim2.new(0, 460, 0, 460), Position = UDim2.new(0.5, -230, 0.5, -250), BackgroundColor3 = Color3.fromRGB(60, 60, 70), ZIndex = 21, Parent = overlay }, { canto(28), borda(BRANCO, 5) })
local rSorte = rotulo({ Text = "🎲 Sorte x1", Size = UDim2.new(1, -20, 0, 44), Position = UDim2.new(0, 10, 0, 10), TextColor3 = Color3.fromRGB(150, 255, 150), ZIndex = 22, Parent = cartao })
local rEmoji = rotulo({ Text = "❓", Size = UDim2.new(1, 0, 0, 170), Position = UDim2.new(0, 0, 0, 58), TextStrokeTransparency = 1, ZIndex = 22, Parent = cartao })
local escEmoji = novo("UIScale", { Parent = rEmoji })
local rNome = rotulo({ Text = "", Size = UDim2.new(1, -20, 0, 46), Position = UDim2.new(0, 10, 0, 232), ZIndex = 22, Parent = cartao })
local rFrase = rotulo({ Text = "", Size = UDim2.new(1, -20, 0, 54), Position = UDim2.new(0, 10, 0, 282), ZIndex = 22, Parent = cartao })
local rChance = rotulo({ Text = "", Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 10, 0, 338), TextColor3 = Color3.fromRGB(255, 255, 180), ZIndex = 22, Parent = cartao })
local rRenda = rotulo({ Text = "", Size = UDim2.new(1, -20, 0, 34), Position = UDim2.new(0, 10, 0, 384), TextColor3 = Color3.fromRGB(150, 255, 150), ZIndex = 22, Parent = cartao })
local rapido = false
local btPular = botao({ Text = "Pular animação: NÃO", Size = UDim2.new(0, 260, 0, 44), Position = UDim2.new(0.5, -130, 1, -70), BackgroundColor3 = Color3.fromRGB(90, 90, 110), ZIndex = 22, Visible = false, Parent = overlay })
btPular.Activated:Connect(function()
	rapido = not rapido
	btPular.Text = "Pular animação: " .. (if rapido then "SIM" else "NÃO")
end)
local fecharJa = false
overlay.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		fecharJa = true
	end
end)

local function som(id, vol)
	local s = Instance.new("Sound")
	s.SoundId = id
	s.Volume = vol or 0.6
	s.Parent = gui
	s:Play()
	s.Ended:Connect(function() s:Destroy() end)
	task.delay(4, function() if s.Parent then s:Destroy() end end)
end
local SOM_PING = "rbxasset://sounds/electronicpingshort.wav"

local function pulso(cor)
	cartao.BackgroundColor3 = cor:Lerp(PRETO, 0.45)
	escEmoji.Scale = escEmoji.Scale * 1.25
	TweenService:Create(escEmoji, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = escEmoji.Scale / 1.25 }):Play()
	som(SOM_PING, 0.5)
end

local function esperar(t)
	local fim = os.clock() + (if rapido then t * 0.15 else t)
	while os.clock() < fim do
		RunService.RenderStepped:Wait()
	end
end

local function revelar(res)
	local item = res.item
	local meme = Config.MemePorId[item.m]
	local rar = Config.RaridadePorId[meme.raridade]
	fecharJa = false
	overlay.Visible = true
	btPular.Visible = (estado and estado.cavadas or 0) >= 3
	escEmoji.Scale = 1
	cartao.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	rEmoji.Text = "❓"
	rNome.Text, rFrase.Text, rChance.Text, rRenda.Text = "", "", "", ""
	rSorte.Text = "🎲 Sorte x1"

	-- 1) dado de sorte girando
	local dados = { "🎲", "🍀", "✨", "🎲" }
	local passos = 10
	for i = 1, passos do
		rEmoji.Text = dados[(i % #dados) + 1]
		local s = 1 + (res.sorte - 1) * (i / passos)
		rSorte.Text = string.format("🎲 Sorte x%s", if s == math.floor(s) then tostring(s) else string.format("%.1f", s))
		esperar(0.07)
	end
	if #res.fontes > 0 then
		rSorte.Text = string.format("🎲 Sorte x%s (%s)", tostring(res.sorte), table.concat(res.fontes, " + "))
	end

	-- 2) o meme
	rEmoji.Text = meme.emoji
	rNome.Text = meme.nome
	rNome.TextColor3 = rar.cor
	rFrase.Text = string.upper(rar.nome) .. (if res.novo then "  • NOVO!" else "")
	rFrase.TextColor3 = rar.cor
	rChance.Text = "[1 em " .. Config.Formatar(res.chanceMeme) .. "]"
	pulso(rar.cor)
	esperar(1.0)

	-- 3) escada de modificadores
	if item.mod ~= "Normal" then
		for _, mo in Config.Modificadores do
			if mo.id ~= "Normal" then
				rFrase.Text = mo.frase
				rFrase.TextColor3 = mo.cor
				rChance.Text = "[1 em " .. mo.chance .. "]  " .. mo.nome
				escEmoji.Scale = mo.escala
				pulso(mo.cor)
				esperar(0.9)
				if mo.id == item.mod then break end
			end
		end
	end

	-- 4) mutação
	if item.mut ~= "Nenhuma" then
		local mu = Config.MutPorId[item.mut]
		rFrase.Text = "✨ " .. string.upper(mu.nome) .. "! ✨"
		rFrase.TextColor3 = mu.cor
		rChance.Text = "[1 em " .. mu.chance .. "]  x" .. mu.mult .. " $"
		pulso(mu.cor)
		esperar(1.0)
	end

	-- 5) final
	if res.vendidoAuto then
		rRenda.Text = "Inventário cheio: vendido automaticamente"
	else
		rRenda.Text = "+$" .. Config.Formatar(res.renda) .. "/s • foi pro seu quintal!"
	end
	local fim = os.clock() + (if rapido then 0.8 else 2.2)
	while os.clock() < fim and not fecharJa do
		RunService.RenderStepped:Wait()
	end
	overlay.Visible = false
end

----------------------------------------------------------------------
-- Lançar a pá da sacada nas covas lá embaixo
----------------------------------------------------------------------

local function raiz()
	local c = player.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function naSacada()
	local r = raiz()
	if not r then return false end
	local p = r.Position
	local S = Config.Sacada
	return p.Y >= S.yMin and p.X >= S.xMin and p.X <= S.xMax and p.Z >= S.zMin and p.Z <= S.zMax
end

local function minhaProf()
	return player:GetAttribute("Profundidade") or Config.Pas[1].prof
end

local function raioMira()
	local cam = workspace.CurrentCamera
	local ponto
	if UserInputService.MouseEnabled and not UserInputService.TouchEnabled then
		ponto = UserInputService:GetMouseLocation()
		return cam:ViewportPointToRay(ponto.X, ponto.Y)
	end
	ponto = cam.ViewportSize / 2
	return cam:ViewportPointToRay(ponto.X, ponto.Y)
end

-- ponto do chão do corredor (y=0) para onde a mira aponta
local function pontoMira(): Vector3?
	local raio = raioMira()
	local dir = raio.Direction
	if dir.Y >= -0.01 then return nil end
	local t = -raio.Origin.Y / dir.Y
	local p = raio.Origin + dir * t
	local C = Config.Corredor
	if p.Z > C.zIni then return nil end
	return Vector3.new(math.clamp(p.X, C.xMin + 2, C.xMax - 2), 0, math.max(p.Z, C.zFim - 20))
end

-- monte que a pá alcança, mais perto do centro da mira (para o arremesso automático)
local function alvoMira(soAlcance)
	local raio = raioMira()
	local melhor, menor = nil, math.huge
	local prof = minhaProf()
	for _, m in pastaMontes:GetChildren() do
		if not m:GetAttribute("Ocupado") and (not soAlcance or (m:GetAttribute("Prof") or 999) <= prof) then
			local dir = (m.Position - raio.Origin).Unit
			local ang = math.deg(math.acos(math.clamp(dir:Dot(raio.Direction.Unit), -1, 1)))
			if ang < menor then melhor, menor = m, ang end
		end
	end
	return melhor
end

-- os montes andam: cada cliente move os seus pelo relógio do servidor
RunService.RenderStepped:Connect(function()
	local tempo = workspace:GetServerTimeNow()
	for _, m in pastaMontes:GetChildren() do
		if m:GetAttribute("Ocupado") then
			local px, pz = m:GetAttribute("ParadoX"), m:GetAttribute("ParadoZ")
			if px and pz then m.CFrame = CFrame.new(px, -1.2, pz) end
		elseif m:GetAttribute("Vel") then
			m.CFrame = CFrame.new(Config.PosMonte(m, tempo))
		end
	end
end)

-- mira no meio da tela (celular), alvo no chão e destaque do monte perto do alvo
local mira = rotulo({ Text = "+", Size = UDim2.new(0, 40, 0, 40), Position = UDim2.new(0.5, -20, 0.5, -20), TextColor3 = Color3.fromRGB(255, 240, 0), Visible = false, Parent = gui })
local lblMira = rotulo({ Text = "", Size = UDim2.new(0, 360, 0, 30), Position = UDim2.new(0.5, -180, 0.5, 26), Visible = false, Parent = gui })
local destaque = novo("Highlight", { FillTransparency = 0.6, OutlineTransparency = 0, DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false, Parent = workspace })
local marcador = novo("Part", { Name = "AlvoMira", Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Size = Vector3.new(0.3, Config.RaioAcerto * 2, Config.RaioAcerto * 2), Material = Enum.Material.Neon, Transparency = 0.45, Color = Color3.fromRGB(80, 255, 80), Parent = workspace })
local pontoAtual = nil
local alvoAtual = nil

----------------------------------------------------------------------
-- Cutscene: a pá voa como lança e a câmera vai atrás até ela cravar no ponto mirado
----------------------------------------------------------------------
local camera = workspace.CurrentCamera
local cutscene = nil -- { conexao, pa }

local function esconderPaDoServidor(m)
	if m.Name == "PaVoando" and m:GetAttribute("Dono") == player.UserId then
		for _, p in m:GetDescendants() do
			if p:IsA("BasePart") then p.LocalTransparencyModifier = 1 end
			if p:IsA("Trail") then p.Enabled = false end
		end
	end
end
workspace.ChildAdded:Connect(function(c)
	task.defer(esconderPaDoServidor, c)
end)

local function pararCutscene()
	if cutscene then
		if cutscene.conexao then cutscene.conexao:Disconnect() end
		if cutscene.pa then cutscene.pa:Destroy() end
		cutscene = nil
	end
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70
end

local function criarLanca()
	local pa = Config.Pas[(estado and estado.pa) or 1] or Config.Pas[1]
	local m = Instance.new("Model")
	m.Name = "MinhaLanca"
	local cabo = novo("Part", { Name = "Cabo", Anchored = true, CanCollide = false, CanQuery = false, Size = Vector3.new(0.4, 0.4, 6), Color = Color3.fromRGB(140, 95, 55), Material = Enum.Material.Wood, Parent = m })
	local lamina = novo("Part", { Name = "Lamina", Anchored = true, CanCollide = false, CanQuery = false, Size = Vector3.new(1.8, 0.25, 2.2), Color = pa.cor, Material = Enum.Material.Metal, Parent = m })
	local a0 = novo("Attachment", { Position = Vector3.new(0.9, 0, 0), Parent = lamina })
	local a1 = novo("Attachment", { Position = Vector3.new(-0.9, 0, 0), Parent = lamina })
	novo("Trail", { Attachment0 = a0, Attachment1 = a1, Lifetime = 0.4, LightEmission = 1, Color = ColorSequence.new(Color3.fromRGB(255, 240, 150)), Transparency = NumberSequence.new(0.1, 1), Parent = lamina })
	m.Parent = workspace
	return m, cabo, lamina
end

Remotes.Voo.OnClientEvent:Connect(function(inicio: Vector3, fim: Vector3, dur: number, altura: number)
	pararCutscene()
	local m, cabo, lamina = criarLanca()
	cutscene = { pa = m }
	camera.CameraType = Enum.CameraType.Scriptable
	local alvo = fim - Vector3.new(0, 3, 0)
	local t0 = os.clock()
	local vinda = ((fim - inicio) * Vector3.new(1, 0, 1))
	vinda = if vinda.Magnitude > 1e-3 then vinda.Unit else Vector3.new(0, 0, -1)
	local camFinal = CFrame.lookAt(alvo - vinda * 16 + Vector3.new(0, 9, 0), alvo)
	cutscene.conexao = RunService.RenderStepped:Connect(function()
		local t = math.min(1, (os.clock() - t0) / dur)
		local pos = Config.PosicaoVoo(inicio, fim, altura, t)
		local prox = Config.PosicaoVoo(inicio, fim, altura, math.min(1, t + 0.02))
		local dir = prox - pos
		if dir.Magnitude < 1e-3 then dir = vinda end
		dir = dir.Unit
		local cf = CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, 0, t * math.pi * 4)
		if t < 1 then
			cabo.CFrame = cf
			lamina.CFrame = cf * CFrame.new(0, 0, -4)
			-- câmera atrás e um pouco acima da lança, abrindo o FOV no começo
			local atras = CFrame.lookAt(pos - dir * 10 + Vector3.new(0, 3.5, 0), pos + dir * 8)
			camera.FieldOfView = 70 + 18 * math.sin(math.min(1, t * 2) * math.pi / 2) - 10 * math.max(0, t - 0.8) / 0.2
			camera.CFrame = camera.CFrame:Lerp(atras, if t < 0.05 then 1 else 0.35)
		else
			-- cravou: lança de ponta no chão, câmera mostra o buraco com um tremidinho
			local cravada = CFrame.lookAt(alvo + Vector3.new(0, 4, 0), alvo + Vector3.new(0, 4, 0) + vinda + Vector3.new(0, -1.6, 0))
			cabo.CFrame = cravada
			lamina.CFrame = cravada * CFrame.new(0, 0, -4)
			local dt = os.clock() - t0 - dur
			local tremor = if dt < 0.35 then Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * (0.35 - dt) * 3 else Vector3.zero
			camera.FieldOfView = 62
			camera.CFrame = camera.CFrame:Lerp(camFinal, 0.12) + tremor
		end
	end)
end)

local btCavar
local function cavar(alvoForcado)
	if cavando or overlay.Visible then return end
	if typeof(alvoForcado) ~= "Vector3" then alvoForcado = nil end
	if not naSacada() then
		aviso("Pise na faixa amarela (siga as setas) para lançar a pá! ⛏️", Color3.fromRGB(255, 220, 0))
		return
	end
	local ponto = alvoForcado or pontoMira()
	if not ponto then
		aviso("Mire no corredor lá embaixo!", Color3.fromRGB(255, 220, 0))
		return
	end
	local prof = Config.ProfEm(ponto.Z)
	if prof > minhaProf() then
		aviso(string.format("LONGE DEMAIS! Ali tem %dm, sua pá alcança %dm", prof, minhaProf()), Color3.fromRGB(255, 70, 70))
		return
	end
	cavando = true
	btCavar.Text = "VOANDO..."
	local ok, res = pcall(function()
		return Remotes.Cavar:InvokeServer(ponto)
	end)
	btCavar.Text = "ARREMESSAR"
	if ok and res and res.ok then
		revelar(res)
	elseif ok and res and res.erro then
		aviso(res.erro, Color3.fromRGB(255, 90, 90))
		if res.errou then task.wait(0.8) end
	end
	pararCutscene()
	cavando = false
end

btCavar = botao({ Text = "ARREMESSAR", Size = UDim2.new(0, 170, 0, 170), Position = UDim2.new(1, -200, 1, -390), BackgroundColor3 = Color3.fromRGB(255, 140, 0), Parent = gui }, cavar)
btCavar:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)

UserInputService.InputBegan:Connect(function(input, processado)
	if processado then return end
	if input.KeyCode == Enum.KeyCode.E or input.KeyCode == Enum.KeyCode.ButtonR2 then
		cavar()
	elseif input.UserInputType == Enum.UserInputType.MouseButton1 and naSacada() and pontoAtual then
		cavar()
	end
end)

RunService.RenderStepped:Connect(function()
	local em = naSacada()
	btCavar.Visible = em and not cavando
	mira.Visible = em and not cavando
	lblMira.Visible = em
	if not em then
		destaque.Enabled = false
		marcador.Transparency = 1
		alvoAtual = nil
		pontoAtual = nil
		return
	end
	local p = pontoMira()
	pontoAtual = p
	if p and not cavando then
		local prof = Config.ProfEm(p.Z)
		local alcanca = prof <= minhaProf()
		local cor = if alcanca then Color3.fromRGB(80, 255, 80) else Color3.fromRGB(255, 60, 60)
		marcador.Transparency = 0.45
		marcador.Color = cor
		marcador.CFrame = CFrame.new(p + Vector3.new(0, 0.2, 0)) * CFrame.Angles(0, 0, math.rad(90))
		-- monte perto do alvo ganha destaque
		local tempo = workspace:GetServerTimeNow()
		local perto = nil
		for _, m in pastaMontes:GetChildren() do
			if not m:GetAttribute("Ocupado") then
				local q = Config.PosMonte(m, tempo)
				if (Vector3.new(q.X, 0, q.Z) - p).Magnitude <= Config.RaioAcerto then perto = m break end
			end
		end
		alvoAtual = perto
		destaque.Adornee = perto
		destaque.Enabled = perto ~= nil
		destaque.FillColor = cor
		destaque.OutlineColor = cor
		lblMira.Text = if not alcanca then string.format("%dm • LONGE DEMAIS!", prof) elseif perto then string.format("%dm • NA MIRA! ARREMESSE!", prof) else string.format("%dm • espere a terra passar...", prof)
		lblMira.TextColor3 = cor
	else
		marcador.Transparency = 1
		destaque.Enabled = false
		alvoAtual = nil
		lblMira.Text = if cavando then "" else "Mire no corredor lá embaixo"
		lblMira.TextColor3 = BRANCO
	end
end)

----------------------------------------------------------------------
-- Guia (linha amarela até o objetivo) e dica do Bitu
----------------------------------------------------------------------
local alvoPart = novo("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.new(1, 1, 1), Parent = workspace })
local attAlvo = novo("Attachment", { Parent = alvoPart })
local beam = novo("Beam", {
	Attachment1 = attAlvo,
	Color = ColorSequence.new(Color3.fromRGB(255, 230, 0)),
	Width0 = 1.2, Width1 = 1.2,
	FaceCamera = true,
	LightEmission = 1,
	Transparency = NumberSequence.new(0.2),
	Segments = 1,
	Parent = alvoPart,
})
local attJogador = nil

local balcao = mapa:WaitForChild("Loja"):WaitForChild("Balcao")
local pontoRaia = Vector3.new(0, 41, 0)

local function atualizarGuia()
	local r = raiz()
	if not r then beam.Enabled = false return end
	if not attJogador or attJogador.Parent ~= r then
		attJogador = novo("Attachment", { Position = Vector3.new(0, -2.5, 0), Parent = r })
		beam.Attachment0 = attJogador
	end
	local alvoPos, txt = nil, ""
	local proxPa = estado and Config.Pas[estado.pa + 1]
	local dinheiro = player:GetAttribute("Dinheiro") or 0
	local em = naSacada()
	if proxPa and dinheiro >= proxPa.preco and estado and #estado.memes > 0 then
		alvoPos = balcao.Position
		txt = "Você já pode comprar a " .. proxPa.nome .. "! Corre na Casa de Material 🛠️"
	elseif not em then
		alvoPos = pontoRaia
		txt = "Pise na faixa amarela na beira e lance a pá nas covas lá embaixo!"
	elseif not estado or #estado.memes == 0 then
		txt = "A terra anda! Mire no caminho dela e aperte ARREMESSAR na hora certa!"
	elseif estado.cavadas < 4 then
		txt = "Cada meme vai pro seu quintal e rende $ por segundo. Mais longe = mais raro!"
	else
		local zonaTravada = nil
		for _, t in Config.Temas do
			if t.profMin > minhaProf() then zonaTravada = t break end
		end
		if zonaTravada then
			txt = string.format("Pá com %dm alcança a área %s, com memes mais raros!", zonaTravada.profMin, zonaTravada.nome)
		else
			txt = "Mais longe = mais raro. Ache o Bitu Fossilizado! 🤖"
		end
	end
	lblDica.Text = txt
	if alvoPos then
		alvoPart.Position = alvoPos + Vector3.new(0, 2, 0)
		beam.Enabled = (alvoPos - r.Position).Magnitude > 12
	else
		beam.Enabled = false
	end
end

----------------------------------------------------------------------
-- Cor da profundidade nos montes (verde = sua pá alcança)
----------------------------------------------------------------------
local function atualizarMundo()
	local prof = minhaProf()
	for _, m in pastaMontes:GetChildren() do
		local l = m:FindFirstChild("Prof", true)
		if l then
			l.TextColor3 = if (m:GetAttribute("Prof") or 0) <= prof then Color3.fromRGB(150, 255, 150) else Color3.fromRGB(255, 80, 80)
		end
	end
end

----------------------------------------------------------------------
-- Estado
----------------------------------------------------------------------
local function atualizarHUD()
	if not estado then return end
	local pa = Config.Pas[estado.pa]
	lblPa.Text = string.format("⛏️ %s • %dm", pa.nome, estado.prof)
	local b = {}
	if estado.sorteCavadas > 0 then table.insert(b, "🍀 Sorte x" .. Config.SorteDaPa .. " (" .. estado.sorteCavadas .. ")") end
	if estado.mutCavadas > 0 then table.insert(b, "🎲 Mutação x" .. estado.mutMult .. " (" .. estado.mutCavadas .. ")") end
	lblBoost.Text = table.concat(b, "   ")
	if janelaAberta == jLoja then renderLoja()
	elseif janelaAberta == jDex then renderDex()
	elseif janelaAberta == jQuintal then renderQuintal() end
end

Remotes.Estado.OnClientEvent:Connect(function(e)
	estado = e
	atualizarHUD()
	atualizarMundo()
end)

local function atualizarDinheiro()
	lblDinheiro.Text = "$" .. Config.Formatar(player:GetAttribute("Dinheiro") or 0)
	lblRenda.Text = "+$" .. Config.Formatar(player:GetAttribute("Renda") or 0) .. "/s"
end
player:GetAttributeChangedSignal("Dinheiro"):Connect(atualizarDinheiro)
player:GetAttributeChangedSignal("Renda"):Connect(atualizarDinheiro)
atualizarDinheiro()

-- baú e evento
local bau = mapa:WaitForChild("BauGratis")
local lblBau = bau:FindFirstChild("Texto", true)

local function mmss(s)
	s = math.max(0, s)
	return string.format("%d:%02d", s // 60, s % 60)
end

local auto = false
task.spawn(function()
	while true do
		local agora = os.time()
		local fim = ReplicatedStorage:GetAttribute("ChuvaFim") or 0
		if fim > agora then
			lblEvento.Text = "🌧️ CHUVA DE MEMES! " .. mmss(fim - agora)
			lblEvento.TextColor3 = Color3.fromRGB(255, 220, 0)
		else
			lblEvento.Text = "🌧️ Chuva de Memes em " .. mmss((ReplicatedStorage:GetAttribute("ChuvaProx") or agora) - agora)
			lblEvento.TextColor3 = Color3.fromRGB(120, 210, 255)
		end
		if lblBau then
			local prox = player:GetAttribute("BauProx") or 0
			lblBau.Text = if prox <= agora then "🎁 GRÁTIS!" else "🎁 " .. mmss(prox - agora)
		end
		pcall(atualizarGuia)
		pcall(atualizarMundo)
		-- Cavar Automático (gamepass)
		auto = player:GetAttribute("Passe_CavarAuto") == true
		if auto and not cavando and not overlay.Visible and naSacada() then
			local m = alvoMira(true)
			local r = raiz()
			if m and r then
				-- mira onde o monte vai estar quando a pá chegar
				local agora = Config.PosMonte(m, workspace:GetServerTimeNow())
				local dur = Config.VooPa(r.Position + Vector3.new(0, 3, 0), agora + Vector3.new(0, 3, 0))
				local futuro = Config.PosMonte(m, workspace:GetServerTimeNow() + dur + 0.15)
				task.spawn(cavar, Vector3.new(futuro.X, 0, futuro.Z))
			end
		end
		task.wait(0.5)
	end
end)
