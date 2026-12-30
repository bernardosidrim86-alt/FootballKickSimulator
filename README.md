# Football Kick Simulator

Jogo Roblox de progressão por chutes. Treine atributos, acerte o timing, percorra a pista, desbloqueie estádios e equipe jogadores colecionáveis.

## Executar

1. Abra a pasta no Rojo e execute `rojo serve`.
2. Conecte o plugin Rojo no Roblox Studio à porta 34872.
3. Inicie o teste com Play. Os estádios são construídos pelo servidor durante a inicialização.

Para testar sem Rojo, execute `./tools/BuildPlace.ps1 -OutputPath ./FootballKickSimulator.rbxlx` no PowerShell e abra o arquivo gerado no Studio. O arquivo é uma cópia para teste. Continue editando os arquivos Luau como fonte principal.

## Controles

- **E** ou botão Treinar inicia e finaliza o treino selecionado. Acerte a faixa verde para dobrar o ganho.
- **R** interage com uma estação de treino próxima. Finalize com E ou pelo botão.
- **Clique ou toque em CHUTAR** para executar imediatamente. **Segure F** e solte no marcador para ajustar o timing. No controle, use R2. O personagem é posicionado automaticamente na estação.
- **Espaço** pula. Os menus permitem trocar o treino, comprar melhorias, visitar estádios e equipar jogadores.
- Durante o voo, use **Voltar câmera** para continuar explorando.

## Progressão

A distância usa o deslocamento horizontal da bola em studs convertido para metros a 0,28 m por stud. A trajetória é integrada no servidor com gravidade, quique, atrito e limites laterais da pista. A tentativa termina quando a bola para, alcança o limite da pista ou atinge o tempo máximo. A bola retorna à estação depois do resultado.

Os marcos e os atributos estão em `GameConfig`. Cada estádio desbloqueado concede um jogador. Em Estádios, abra um estádio disponível para visitar ou adquirir uma recompensa com moedas. As chances aparecem no painel. Cópias evoluem o card até o nível 5 e depois são convertidas em moedas. O nível e os atributos do jogador equipado influenciam o chute.

## Organização

- `src/ReplicatedStorage/Shared/Config` contém marcos, raridades, custos e parâmetros.
- `src/ServerScriptService/Server/Services` contém trajetória, chute, dados e testes de gameplay.
- `WorldBuilder.server.lua` constrói os estádios, pistas e estações.
- `GameController.client.lua` controla HUD, menus, timing, câmera e efeitos locais.
- `default.project.json` mantém o mapeamento Rojo.

Os nomes textuais identificam os clubes e estádios de referência. A geometria e os efeitos são originais e estilizados. O projeto não inclui escudos ou uniformes oficiais. Verifique as licenças de marcas e assets antes da publicação comercial.

## Dados e testes

O serviço de dados migra os campos do protótipo anterior, salva periodicamente e ao sair e evita salvar uma sessão cujo carregamento falhou. Teste a persistência em uma experiência privada publicada com acesso a APIs configurado pelo proprietário. Em Studio, os testes de configuração e trajetória são executados na inicialização e registram `[GameplayTests] Configuration and ballistics passed` no Output.

Verifique também treino, chute completo, retorno da bola, viagem, compra, evolução e equipamento em uma sessão de Play. Use o emulador de dispositivos para conferir toque e dimensões. Teste múltiplos jogadores e reconexão antes de publicar.

## Assets e monetização

Nenhum ID de áudio ou animação externo foi inventado. A sequência local anima várias juntas do personagem e combina câmera, luz, partículas e efeitos de imagem. Animações capturadas e áudio de estúdio podem ser acrescentados com assets publicados. Para áudio, publique sons licenciados e preencha `C.Audio` com strings `rbxassetid://...` nas chaves `Kick`, `Train`, `Unlock` e `Purchase`. Os sons ficam silenciosos enquanto não houver IDs.

`C.Monetization` reserva tabelas para IDs reais de passes e produtos. Não há checkout nem compras com Robux implementados. Defina produtos e valide suas regras comerciais antes de integrar o processamento de compras. Consulte `docs/AUDITORIA.md` para os limites da validação.

