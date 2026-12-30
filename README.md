# Nossa Aventura

Jogo de plataforma 2D offline para Vitor e Lari, feito em Godot 4.3. O projeto usa os sprites fornecidos, física `CharacterBody2D`, controles de teclado e controles virtuais, e exporta para Android em orientação horizontal.

## Jogar e desenvolver

1. Instale Godot 4.3 (editor/standard) e abra `project.godot`.
2. Pressione **F6/F5** para executar. No computador: setas ou A/D para mover, Espaço/↑ para pular, Tab para alternar personagens, E para interagir e Esc para pausar.
3. No Android, os botões na tela substituem o teclado. Lari pode dar pulo duplo; Vitor empurra caixas segurando **E**. Pule sobre os inimigos para derrotá-los; encostar neles tira uma vida e retorna ao checkpoint.
4. A meta aparece na HUD: na primeira fase, alcance a saída; na segunda e na terceira, empurre a caixa até a placa brilhante para liberar a porta. Na fase final, leve os dois personagens até o portal. As placas não ativam com os personagens, então a caixa é necessária. Corações são opcionais.
5. O melhor avanço de fase fica em `user://progress.cfg`. A carta final pode ser editada em `assets/letter_template.txt`.

## Android

O workflow `.github/workflows/android.yml` configura Godot 4.3, Android SDK e uma chave de depuração temporária, importa o projeto e exporta `NossaAventura.apk`. O APK fica disponível em **Actions → Android APK → Artifacts**. Para exportar localmente, instale os templates de exportação da mesma versão do Godot e o Android SDK, configure a chave de depuração nas opções do preset Android e exporte pelo editor.

## Estrutura

- `scenes/main.tscn` — cena inicial.
- `scripts/main.gd` — estados de menu, pausa, progressão e salvamento.
- `scripts/level_world.gd` — dados e construção das três fases, câmera, colisões, inimigos, itens, checkpoints e saídas.
- `scripts/enemy.gd` — inimigos patrulheiros derrotados ao pular sobre eles.
- `scripts/player.gd` — movimentação, pulo, física e animação dos sprites dos personagens.
- `scripts/props.gd` — caixa, placa e saídas com indicação visual de bloqueio.
- `scripts/hud.gd` — HUD e controles de toque.
- `scripts/audio_manager.gd` — trilha e efeitos sintetizados localmente, sem arquivos ou downloads externos.
- `assets/letter_template.txt` — texto romântico editável da conclusão.
- `assets/sprites/` — sprites originais enviados para Vitor, Lari, cenários, itens, interface e cena final.

Não há dependências de rede nem pacotes de terceiros em tempo de jogo.
