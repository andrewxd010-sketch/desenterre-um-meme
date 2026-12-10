# Desenterre um Meme (Roblox)

Jogo de cavar memes brasileiros. Você cava montes de terra brilhando com a sua pá; quanto mais fundo,
mais raro o meme. Cada meme vai para o seu **quintal** e rende **$ por segundo**. Com o dinheiro você
compra pás melhores (preço exponencial) e libera áreas novas.

Design: [princípios de arte, economia e monetização](https://claude.ai/artifact/6o8xJKoNGLgMgHKy2ECe62).

## O que já tem

| Sistema | Onde |
|---|---|
| Mapa gerado por código: chão em xadrez, spawn, 8 quintais com 16 pedestais, Casa de Material do Bitu, 3 zonas com portões, bandeirinhas, orelhão, barracas de feira, placar | `src/ServerScriptService/Mapa.lua` |
| Bitu (robô creme com detalhes de argila) como guia no spawn e vendedor na loja | `Mapa.criarBitu` |
| Cavar: botão CAVAR (ou tecla E), "Fundo demais!", montes com a profundidade em verde/vermelho | cliente + servidor |
| Sorteio em 3 camadas: meme (por raridade), modificador (Normal, Remasterizado 1 em 12, HD 4K 1 em 30) e mutação (Dourado, Arco-íris, Bugado) | `Servidor.server.lua > sortear` |
| Revelação em escada com dado de sorte, "[1 em N]", VIRALIZOU! e LENDA DA INTERNET!, botão de pular | `Cliente.client.lua > revelar` |
| Quintal com $/s, vender meme, vender comuns, inventário de 60 | servidor + janela "Memes" |
| Memedex com "???" e +10% de dinheiro por tema completo | janela "Memedex" |
| 8 pás de $0 a $5B | `MemeConfig.Pas` |
| Baú grátis do Bitu a cada 10 min, códigos (`BITU`, `MEMEBR`, `DESENTERRA`), Chuva de Memes a cada 15 min (sorte x3) | servidor |
| Robux: Pás da Sorte (1/3/10/25), Dados de Mutação, passes x2 Dinheiro, x2 Profundidade, Cavar Automático, +8 Pedestais | `MemeConfig` (IDs) |
| Dados salvos no DataStore (`DesenterreUmMeme_v1`) | servidor |

Tudo de balanceamento (memes, raridades, preços, chances) fica em `src/ReplicatedStorage/MemeConfig.lua`.

## Ligar os produtos de Robux

Os botões de Robux aparecem como "Em breve" enquanto o ID for `0`. Para ativar:

1. Em create.roblox.com > seu jogo > **Monetização**, crie os Passes (x2 Dinheiro, x2 Profundidade,
   Cavar Automático, +8 Pedestais) e os Produtos de desenvolvedor (Pás da Sorte x1, x3, x10, x25 e
   Dados de Mutação x3, x10, x30).
2. Cole cada ID no lugar do `0` em `MemeConfig.lua` (`Config.Gamepasses`, `Config.ProdutosSorte`,
   `Config.ProdutosMutacao`) e faça push.

## Publicar

O GitHub é a versão oficial do jogo. Todo push na `main` que mexe em `src/`, `tools/` ou no workflow:

1. confere a sintaxe de todos os scripts (`luau-compile`);
2. monta o place do zero com [Lune](https://github.com/lune-org/lune) (`tools/build.luau`);
3. publica pela Open Cloud (`.github/workflows/publicar.yml`).

Precisa do secret `ROBLOX_API_KEY` (chave Open Cloud com `universe-places` escrita para este jogo) e
dos ID do jogo (`UNIVERSE_ID`, hoje 10780961229) no workflow; o place é descoberto sozinho. Para publicar sem mudar código: aba **Actions > Montar e
publicar > Run workflow** (`Saved` só salva uma versão sem colocar no ar).

**Cuidado:** publicar substitui o place inteiro. O mapa é gerado pelo script, então mude o mapa em
`Mapa.lua`, não no Studio.

## Rodar no Studio

Com [Rojo](https://rojo.space): `rojo serve` e conecte pelo plugin. Ou baixe o `.rbxl` montado na
aba Actions (artefato `DesenterreUmMeme-rbxl`). Para testar o DataStore no Studio, ligue
"Enable Studio Access to API Services" nas configurações do jogo.

Extensões: `.server.lua` = Script, `.client.lua` = LocalScript, `.lua` = ModuleScript.
