# Moraes Driving

Projeto inicial de jogo de direção 3D para Godot 4, com foco em Android.

## O que já está no repositório
- Projeto Godot 4 e cena principal.
- Pista procedural com retas e curvas de diferentes raios.
- Asfalto segmentado, zebras vermelhas e brancas e barreiras laterais com colisão.
- Iluminação de pista com postes e luzes espaçadas para reduzir o custo de renderização.
- Carro 3D controlável com aceleração, frenagem, ré e direção arcade.
- Câmera de perseguição.
- HUD com velocidade, cronômetro, volta, checkpoint e créditos.
- Oito checkpoints em sequência e corrida de três voltas.
- Recompensa de créditos por checkpoint, por volta e pela conclusão da corrida.
- Controles por teclado e botões touch na tela.

## Como abrir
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

## Estado do projeto
Os arquivos foram enviados ao GitHub, mas ainda precisam ser abertos e executados no editor Godot para validar a sintaxe, colisões, desempenho e controles no aparelho. Não há APK compilado nesta etapa.

Próximas etapas: testar no Godot, melhorar o modelo e a física do carro, criar garagem e seleção de veículos, upgrades persistentes, áudio, menu principal e exportação Android.
