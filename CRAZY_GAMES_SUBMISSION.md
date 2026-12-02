# Moraes Driving — preparação para CrazyGames

## Dados para o cadastro

- **Título:** Moraes Driving
- **Gênero:** Racing / Driving
- **Plataforma:** HTML5 (WebGL / Three.js)
- **Orientação recomendada:** Landscape
- **Idioma:** Português do Brasil e inglês
- **URL de teste atual:** https://drimorais031-cyber.github.io/Moraes-Driving/

### Short description (English)
Race around a 3D circuit, overtake rival drivers and complete three laps to take the podium. Choose from four cars and master the corners!

### Full description (English)
Moraes Driving is a 3D circuit racing game. Pick your car, line up against AI rivals and race through a winding circuit with barriers, a tunnel and a lakeside landscape. Complete three laps, beat the rivals and claim the podium.

### Short description (Português)
Corra em um autódromo 3D, ultrapasse rivais e complete três voltas para conquistar o pódio. Escolha seu carro e domine as curvas!

### Full description (Português)
Moraes Driving é um jogo de corrida 3D em circuito fechado. Escolha seu carro, dispute com adversários controlados pelo jogo e percorra um autódromo com curvas, barreiras, túnel e paisagem com lago. Complete três voltas e conquiste o pódio.

## Controles

- **Mobile:** use os botões na tela. Segure Acelerar e use as setas para virar. Freio e freio de mão reduzem a velocidade.
- **Desktop:** W ou seta para cima acelera; S ou seta para baixo freia; A/D ou setas esquerda/direita viram; espaço usa o freio de mão; Esc pausa.

## Preparação técnica já incluída no repositório

- SDK HTML5 v3 da CrazyGames carregado sem bloquear a inicialização normal do jogo.
- Inicialização do SDK com fallback quando o jogo é aberto fora da CrazyGames.
- Eventos `gameplayStart` e `gameplayStop` nos momentos de corrida, pausa e retorno ao menu.
- Evento de conclusão e celebração quando o jogador vence.
- Solicitação de anúncio midgame ao sair da tela de resultado; se o SDK não estiver disponível ou o anúncio falhar/não estiver preenchido, o jogo volta ao menu normalmente.
- Leitura da configuração `muteAudio` da plataforma. O jogo atualmente não possui trilha/efeitos de áudio.
- Interface com alternância Português / English.
- Controles touch, teclado e layout responsivo.
- Sem redes de anúncios externas ou links promocionais dentro do jogo.

## Itens que ainda precisam ser concluídos antes do envio

- [ ] Testar o jogo no Preview/QA da CrazyGames e corrigir todos os erros encontrados.
- [ ] Confirmar desempenho e carregamento em celular e computador. Para a página mobile, a plataforma recomenda download inicial de até 20 MB; o limite geral inicial é 50 MB.
- [ ] Produzir e enviar três capas consistentes: 1920×1080 (16:9), 800×1200 (2:3) e 800×800 (1:1).
- [ ] Produzir dois vídeos de prévia sem áudio: paisagem 16:9 e retrato 2:3, com até 20 segundos e até 50 MB cada.
- [ ] Conferir os direitos de uso de todos os modelos, texturas, marcas e músicas/sons eventualmente adicionados.
- [ ] Criar conta gratuita no portal de desenvolvedores, preencher os metadados e enviar o build.

## Observação sobre monetização

A integração do SDK não ativa pagamentos automaticamente. A CrazyGames primeiro avalia o jogo e pode colocá-lo em Basic Launch, fase de teste em que anúncios e receita ficam desativados. A monetização por participação na receita só começa após seleção e aprovação para Full Launch, com a implementação completa e os anúncios veiculados pelo SDK.

## Links oficiais

- Portal de desenvolvedores: https://developer.crazygames.com/
- Documentação: https://docs.crazygames.com/
- Requisitos: https://docs.crazygames.com/requirements/intro/
- SDK de anúncios: https://docs.crazygames.com/sdk/video-ads/
- Requisitos de capas e vídeos: https://docs.crazygames.com/requirements/game-covers/
