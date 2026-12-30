# Football Kick Simulator

Projeto Roblox de futebol simulator, desenvolvido com **Luau + Rojo**.

## Direção do jogo

- Visual bright e premium: interface clara, cores verde/azul/laranja e hierarquia visual forte.
- Loop principal: treinar força, acertar o timing do chute, acompanhar a bola e desbloquear progressão.
- Coleção: cartas de jogadores + personagens 3D equipáveis.
- Estádios planejados: arenas inspiradas em grandes palcos do futebol, com identidade arquitetônica própria.

> Os estádios finais serão construídos com modelos 3D próprios ou assets com licença adequada. O projeto não tenta substituir arte 3D por uma arena de blocos gerada por script.

## Estrutura

```
default.project.json
src/
  ReplicatedStorage/Shared/
    Config/GameConfig.lua
  ServerScriptService/Server/
    Bootstrap.server.lua
    Services/PlayerDataService.lua
    Services/KickService.lua
  StarterPlayer/StarterPlayerScripts/Client/
    GameController.client.lua
```

## Abrir no Roblox Studio

1. Instale o **Rojo** (CLI) e o plugin Rojo para Roblox Studio.
2. Clone este repositório no computador.
3. Na pasta do projeto, execute `rojo serve`.
4. No Roblox Studio, abra uma experiência Baseplate e conecte o plugin Rojo ao servidor local.
5. Faça o sync do projeto para o Studio.

O GitHub pelo navegador não sincroniza o Roblox Studio sozinho: para sync automático é necessário Rojo instalado localmente.

## Controles iniciais

- **E**: treinar força.
- **Espaço**: chutar quando a barra de timing estiver no ponto ideal.
- A interface também terá botões para toque/celular.

## Estado atual

Esta é a fundação técnica inicial. O ciclo de treino/chute será validado no Studio antes de avançar para inventário, DataStore, estádios e monetização. Não considerar a experiência pronta até testar multiplayer, física e salvamento dentro do Roblox.

## Segurança e publicação

- O servidor valida cooldown, distância e força.
- Não inserir tokens, chaves privadas ou credenciais no repositório.
- Nomes, escudos e likeness de clubes/jogadores reais podem exigir licenciamento para publicação comercial.
