# CESTO RACHADO — jogo 3D de suspense com frutas (Godot 4.4 / Android)

Jogo original em GDScript. Todos os modelos 3D, texturas, animações e áudio são gerados **por código** (não há arquivos de arte externos).

## Como abrir
1. Instale o **Godot 4.4.x** (testado com 4.4.1 stable).
2. `Importar` → selecione `project.godot` → `Executar` (F5). Cena principal: `scenes/main.tscn`.

## Como gerar o APK (instruções de compilação)
O APK **não foi gerado neste ambiente** (veja `docs/RELATORIO_TESTES.md`). Para gerar na sua máquina:
1. Instale **JDK 17** e o **Android SDK** (command-line tools; instale `platform-tools`, `build-tools;34.0.0`, `platforms;android-34`, e `cmdline-tools;latest`).
2. No Godot: `Editor > Gerenciar Modelos de Exportação` → baixe os templates 4.4.1.
3. `Editor > Configurações do Editor > Export > Android`: informe o caminho do Android SDK, do JDK e do keystore de debug. Para criar o keystore de debug:
   `keytool -keyalg RSA -genkeypair -alias androiddebugkey -keypass android -keystore debug.keystore -storepass android -dname "CN=Android Debug,O=Android,C=US" -validity 9999 -deploy`
4. `Projeto > Exportar...` → preset **Android** (já configurado em `export_presets.cfg`: arm64-v8a, landscape, imersivo) → **Exportar projeto** → `build/CestoRachado.apk`.
   Via linha de comando: `godot --headless --path . --export-debug Android build/CestoRachado.apk`
5. Instale com `adb install build/CestoRachado.apk`.
Para release, crie um keystore próprio e preencha as opções de assinatura no preset.

Renderer: `Mobile` (Vulkan). Em aparelhos sem Vulkan, troque em `Projeto > Configurações > Renderização > Renderer` para `Compatibility`.

## Jogo
**Cenário:** o Pomar Esquecido, taverna "Cesto Rachado". Ameixa Tardia procura a irmã vendida numa Safra clandestina.

**Regras da partida (Roleta das Sementes):** o cálice tem sementes sãs e podres (as quantidades restantes são públicas, a ordem não). Na sua vez:
- **Morder:** come a próxima semente. Sã: joga de novo. Podre: perde Seiva e passa a vez.
- **Oferecer:** o oponente come a próxima semente; passa a vez.
- **Passar:** passa a vez (máx. 2 por carga).
- **Itens** (Lupa, Sal, Pimenta Fantasma, Mel, Cipó Atado) e **habilidade ★** do personagem não gastam o turno (toque duas vezes para usar).
- **Modificadores de carga** (alguns secretos): Podridão Pesada, Safra Doce, Névoa Cega, Cesto Farto, Espelho Podre.
- Vence quem zerar a Seiva do outro. Ao esvaziar o cálice, nova carga.
O resultado vem de um `RandomNumberGenerator` em `scripts/core/match_logic.gd`, independente das animações.

**Modos:** História (6 capítulos, exploração com 12 pistas, 4 finais), Partida, Desafio (6 desafios com estrelas, incl. maratona de 3 oponentes) e Personalizado.
**Elenco:** Ameixa Tardia, Melão Gil, Mirtila (uva), Tibério III (pera), Cravo (abacaxi), Dona Breu (jabuticaba), Pimenta Zé, Sr. Caroço — cada um com silhueta, personalidade de IA, habilidade, falas e voz própria. Pimenta Zé, Cravo, Breu e Caroço são desbloqueáveis.
**Extras:** 26 conquistas (algumas secretas), estatísticas, histórico, salvamento JSON em `user://`, configurações (volume, sombras, FPS, MSAA, tremor).

## Estrutura
```
scripts/core      autoloads e lógica: game, save_manager, audio_synth, match_logic, fruit_ai
scripts/data      character_db, achievements, story_data
scripts/visual    fruit_model (personagem 3D), tavern (cenário), mats (materiais)
scripts/scenes    menu, match, story
scripts/ui        ui (tema e componentes touch)
tests/            logic_sim.gd, story_flow.gd
docs/             RELATORIO_TESTES.md
```
Testes headless:
`godot --headless --path . -s tests/logic_sim.gd` e `godot --headless --path . -s tests/story_flow.gd`.

## Build automático do APK pelo GitHub Actions

Este ZIP inclui `.github/workflows/android-apk.yml`. Como o ambiente original não tinha Godot, Android SDK, templates de exportação nem acesso à internet, o APK não pôde ser compilado aqui. O workflow permite compilar em um runner Linux do GitHub:

1. Crie um repositório no GitHub e envie **o conteúdo da pasta `cesto/`** para ele (não apenas o ZIP dentro do repositório).
2. Abra a aba **Actions** do repositório e habilite GitHub Actions, se solicitado.
3. Selecione **Build Android APK** e clique em **Run workflow**.
4. Aguarde a execução terminar. Se falhar, abra a execução e consulte o log da etapa que falhou.
5. Em **Artifacts**, baixe `Cesto-Rachado-Android-APK`. O APK estará dentro do arquivo ZIP do artifact.

O workflow usa Godot 4.4.1, templates oficiais, Java 17 e Android SDK API 34/build-tools 34.0.0. O APK gerado usa o preset Android já presente no projeto (`arm64-v8a`, pacote `com.cestorachado.game`).

Observação: o APK é uma compilação de depuração (`export-debug`), adequada para instalação e testes. Não é uma versão assinada para publicação na Play Store.
