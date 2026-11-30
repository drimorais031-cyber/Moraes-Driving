# Moraes Driving

Projeto de jogo de direção 3D para Godot 4, com foco em Android.

## Implementado
- Projeto Godot 4 e cena principal.
- Pista procedural com retas e curvas de diferentes raios.
- Asfalto segmentado, zebras vermelhas e brancas e barreiras laterais com colisão.
- Iluminação de pista com postes e luzes espaçadas.
- Carro 3D controlável com aceleração, frenagem, ré e direção arcade.
- Câmera de perseguição.
- HUD com velocidade, cronômetro, volta, checkpoint e créditos.
- Oito checkpoints em sequência e corrida de três voltas.
- Créditos por checkpoint, volta e conclusão da corrida.
- Garagem acessível durante o jogo.
- Três opções visuais de veículo: Street, Sport e Rally.
- Melhorias de motor e freios com cinco níveis cada.
- Salvamento local de créditos, veículo selecionado e níveis de melhorias em `user://moraes_driving.cfg`.
- Controles por teclado e botões touch.

## Como abrir no Godot
1. Instale Godot 4.x.
2. Baixe ou clone este repositório.
3. No Godot, importe a pasta que contém `project.godot`.
4. Execute a cena principal.

## Controles
- W / seta para cima: acelerar
- S / seta para baixo: frear e dar ré
- A / seta para esquerda: virar à esquerda
- D / seta para direita: virar à direita
- Android: botões na tela
- Botão GARAGEM: abrir seleção de veículo e melhorias

## Estado
Os arquivos estão no GitHub, mas ainda precisam ser executados no editor Godot para validar sintaxe, colisões, desempenho e interface no aparelho. Ainda não há APK exportado. O modelo dos veículos nesta fase é geométrico provisório, e as opções Street/Sport/Rally são variações visuais do mesmo carro-base, não modelos 3D distintos.

Próximas etapas: testar e corrigir no Godot, criar modelos 3D próprios para cada veículo, melhorar a física, adicionar áudio, menu principal e preparar exportação Android.
