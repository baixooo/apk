# Relatório de testes

Ambiente: Godot 4.4.1 headless (Linux) + renderização por software (Vulkan/lavapipe, Xvfb) para capturas.

## O que foi executado e passou
- **Simulação de lógica** (`tests/logic_sim.gd`): 3000 partidas IA x IA com os 7 oponentes, seeds distintas. 0 jogadas ilegais, 0 travamentos, todas terminaram com vencedor. Duração média ≈ 6,8 turnos.
- **Fluxo da campanha** (`tests/story_flow.gd`): 6 capítulos, diálogos, exploração, coleta das 12 pistas, desbloqueio de personagens, 4 finais, conquistas relacionadas, abertura das 9 telas do menu e recarga do salvamento. 30/30 verificações OK.
- **Partidas completas com animação** (autoplay, headless, tempo 15–20x): modo Partida, 6 desafios (incl. maratona encadeada) e Personalizado terminam e registram histórico/estatísticas/conquistas sem erros de script.
- **Renderização**: capturas do menu, partida, HUD touch, tela de resultado conferidas visualmente.
- **Estatística de render (cena da partida, 1280x720)**: ~124 draw calls, ~255 objetos, ~64 mil primitivas, ~62 MB de memória de textura.

## O que NÃO foi feito / limites honestos
- **APK não foi gerado nem testado**: o ambiente não tem Android SDK nem export templates e não consegue baixá-los. O projeto, o preset de exportação e as instruções estão prontos.
- **Sem teste em aparelho real**: FPS (30/60) e tempo de carregamento em celular intermediário **não foram medidos**. Os números de draw calls/primitivas sugerem cena leve, mas é preciso validar no aparelho.
- Toque real (multi-touch, gestos) não foi testado; o jogo usa toques simples (emulados como mouse).
- Otimizações aplicadas: instancing (MultiMesh) para frascos/barris/caixas/frutas, `visibility_range_end` nos meshes dos personagens, 1 occluder, uma única luz com sombra (opcional/desligável), cache de materiais compartilhados, áudio sintetizado em thread, limite de FPS e MSAA configuráveis. **Não há LODs de malha nem texturas importadas/compactadas** (tudo procedural), então "compressão de texturas" e "LOD" não se aplicam como pedido.
- Arte: personagens são montados com primitivas (esferas, cápsulas, cones) e materiais procedurais; têm rosto expressivo e animação por código, mas não são modelos esculpidos. Música/efeitos são sintetizados (simples).
- Narrativa ambiental: 12 pistas em 4 pontos de um único cenário; não há mapa explorável amplo.
