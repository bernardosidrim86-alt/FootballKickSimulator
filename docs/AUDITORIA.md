# Auditoria técnica

## Base recebida

O projeto usa Rojo com módulos compartilhados, scripts de servidor e um LocalScript. A configuração `default.project.json` aponta para diretórios existentes. A arena anterior era gerada por código e o HUD já oferecia treino e chute.

## Diagnóstico funcional

- O treino dependia da tecla E ou do botão e parava em 100 pontos. O feedback era limitado a texto e havia espera pelo carregamento dos dados. Não foi possível reproduzir uma falha específica de entrada sem executar a versão original em Play.
- A bola era posicionada em relação ao centro do personagem, com altura fixa relativa e possibilidade de interseção com o piso. O retorno ocorria apenas em uma única verificação após cinco segundos. Uma bola ainda em movimento podia continuar longe indefinidamente.
- A distância era lida 0,7 segundo após o impulso. Isso encerrava a medição antes do fim do percurso e não oferecia um resultado consistente.
- A versão anterior não possuía coleção equipada, viagem entre estádios nem melhorias persistentes.

## Alterações

A bola permanece associada ao jogador e retorna à estação ao terminar cada tentativa. A trajetória usa integração em passos curtos com gravidade, quique, atrito e limites laterais. A distância é obtida da posição integrada da bola. O treino usa uma faixa de timing e atualiza atributos e moedas. A coleção inclui raridades, evolução por duplicatas e equipamento. Os estádios usam arquitetura e marcas fictícias.

## Validação

O mapeamento Rojo e a geração do arquivo de teste foram verificados localmente. Os testes Luau de configuração e trajetória são executados pelo servidor em Studio. A inspeção local do código incluiu balanceamento de delimitadores.

O teste interativo do projeto atualizado permanece pendente. O Studio local apresentou um aviso de recuperação automática ao abrir uma nova janela, que foi preservado. Não foram confirmados em execução o visual final, o comportamento em dispositivos móveis, a latência multiplayer ou a persistência em uma experiência publicada.

## Antes de publicar

- Executar Play e conferir o Output, os controles e o retorno da bola.
- Verificar todos os marcos, compras, cards e a recuperação após respawn.
- Testar toque no emulador e com múltiplos clientes.
- Validar o DataStore em uma experiência privada publicada.
- Publicar áudio licenciado e preencher os IDs em `C.Audio`.
- Ajustar a economia e o tempo de voo com sessões reais de jogadores.

