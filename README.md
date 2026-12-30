# Nossa Aventura

Jogo de plataforma 2D offline para Vitor e Lari, feito em Godot 4.3. O projeto usa os sprites fornecidos, física `CharacterBody2D`, controles de teclado e controles virtuais, e exporta para Android em orientação horizontal.

## Jogar e desenvolver

1. Instale Godot 4.3 (editor/standard) e abra `project.godot`.
2. Pressione **F6/F5** para executar. No computador: setas ou A/D para mover, Espaço/↑ para pular, Tab para alternar personagens, E para interagir e Esc para pausar.
3. No Android, os botões na tela substituem o teclado. Lari pode dar pulo duplo; Vitor empurra a caixa da segunda fase até a placa luminosa. Também é possível pisar na placa para abrir a passagem. A HUD mostra o controle de cada fase.
4. Corações são opcionais: explore e alcance a saída para avançar. Na fase final, leve também o outro personagem até o portal. Cair retorna ao checkpoint mais recente.
5. O melhor avanço de fase fica em `user://progress.cfg`. A carta final pode ser editada em `assets/letter_template.txt`.

## Android

O workflow `.github/workflows/android.yml` configura Godot 4.3, Android SDK e uma chave de depuração temporária, importa o projeto e exporta `NossaAventura.apk`. O APK fica disponível em **Actions → Android APK → Artifacts**. Para exportar localmente, instale os templates de exportação da mesma versão do Godot e o Android SDK, configure a chave de depuração nas opções do preset Android e exporte pelo editor.

## Estrutura

- `scenes/main.tscn` — cena inicial.
- `scripts/main.gd` — estados de menu, pausa, progressão e salvamento.
- `scripts/level_world.gd` — dados e construção das três fases, câmera, colisões, itens, checkpoints e portais.
- `scripts/player.gd` — movimentação, pulo, física e animação dos sprites dos personagens.
- `scripts/props.gd` — caixa, placa e portal.
- `scripts/hud.gd` — HUD e controles de toque.
- `scripts/audio_manager.gd` — trilha e efeitos sintetizados localmente, sem arquivos ou downloads externos.
- `assets/letter_template.txt` — texto romântico editável da conclusão.
- `assets/sprites/` — sprites originais enviados para Vitor, Lari, cenários, itens, interface e cena final.

Não há dependências de rede nem pacotes de terceiros em tempo de jogo.
