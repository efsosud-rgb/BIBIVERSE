# BIBIVERSE — Roadmap de desenvolvimento

## Visão do produto
Sandbox voxel original para Android, com apresentação visual realista dentro da linguagem voxel: materiais PBR quando viáveis, iluminação cuidadosa, água, vegetação, clima e ambientes variados. A direção visual não deve comprometer a taxa de quadros em celulares de entrada.

### Escopo confirmado
- Plataforma principal: Android.
- Câmera: primeira e terceira pessoa, selecionáveis durante a partida.
- Modos: Survival e Creative.
- Multiplayer: arquitetura considerada desde a fundação (identidade de jogador, estado autoritativo, protocolo versionado e sincronização por chunks); protótipo de rede antecipado, sem exigir serviço pago.
- Ferramentas: Godot 4, GDScript e Blender; ferramentas e assets exclusivamente gratuitos.
- Sem código, marcas, texturas ou assets proprietários de Minecraft.

## Personagem principal
- **BiBi:** menina aventureira de 5 anos, protagonista jogável.
- Criar concept art original, modelo 3D, rig e animações no Blender; integrar e validar em primeira e terceira pessoa.
- Manter proporções infantis, identidade visual consistente e conteúdo apropriado para crianças.
- Especificação: [CHARACTER_BIBI.md](CHARACTER_BIBI.md).

## Princípios técnicos
1. **Offline-first:** mundos single-player devem funcionar sem conta ou conexão.
2. **Autoridade de simulação:** preparar a lógica para servidor autoritativo; clientes enviam intenções, não estado arbitrário do mundo.
3. **Dados determinísticos:** seed, versão do mundo e alterações de blocos persistidas separadamente da malha renderizada.
4. **Chunks:** geração, atualização e salvamento por região; nunca reconstruir todo o mundo a cada alteração.
5. **Mobile-first:** renderizador Compatibility, controles touch, limites de memória e qualidade escalável.
6. **Qualidade verificável:** cada fase inclui testes automatizados, testes funcionais e validação em Android real quando aplicável.

## Fases de implementação

### Fase 0 — Fundação e contratos
- [x] Projeto Godot e cena inicial.
- [x] Terreno procedural inicial com colisão.
- [x] Movimento básico e controles touch iniciais.
- [x] Ciclo de câmera estilo Minecraft: primeira pessoa → terceira pessoa por trás → terceira pessoa de frente; terceira pessoa usa SpringArm com colisão para reduzir clipping (teste headless adicionado; validação visual ainda pendente).
- [x] Definir formato versionado de mundo, blocos e chunks (JSON v1, validação antes da carga).
- [x] Criar estrutura de dados voxel por chunk (16³), IDs iniciais e conversão robusta de coordenadas, com testes headless no CI.
- [x] Integrar os dados dos chunks à geração de malha por faces expostas e colisão estática por chunk, com testes headless de integração.
- [x] Implementar raycast para seleção de blocos e ações de quebrar/posicionar (primeira versão; CI aprovado).
- [x] Definir formato de persistência local versionado e validação de carga (JSON v1); abstração de simulação/rede ainda pendente.
- [ ] Concept art, modelo 3D e animações iniciais da BiBi.

### Fase 1 — Loop principal de construção
- [x] Estrutura de dados por chunk e IDs básicos integrada ao terreno renderizado.
- [x] Geração de malha por faces expostas e colisão estática por chunk.
- [x] Raycast de seleção, quebrar e posicionar blocos (primeira versão; CI aprovado).
- [x] Catálogo inicial centralizado de blocos e regras básicas de colocação.
- [x] Hotbar de três blocos com seleção por teclado e interface touch.
- [x] Salvamento/carregamento local JSON v1, roundtrip e rejeição de versão inválida testados no CI.
- [x] Reconstrução apenas dos chunks afetados, incluindo vizinhos nas bordas.
- [x] Testes headless de coordenadas, limites, colisão, reconstrução e atualização de chunk vizinho; testes visuais de faces ainda pendentes.

### Fase 2 — Jogabilidade e modos
- [x] Inventário inicial, coleta de blocos, pilhas de até 99 e consumo ao construir em Survival.
- [x] Creative: voo vertical por controle de subida/descida (inventário visual completo ainda pendente).
- [x] Survival: vida/fome, dano por inanição, crafting inicial de cataplasma e ração, consumo de itens e persistência do inventário.
- [ ] Survival: fontes de dano no mundo, recursos naturais para coleta de ingredientes, crafting expandido, progressão e respawn.
- [x] Salvamento/carregamento local versionado de mundo, inventário, modo e atributos de vida/fome em JSON v1.
- [ ] Migração entre versões de save e recuperação de arquivos corrompidos.
- [x] Testes headless de inventário, regras de modo, crafting, consumo de itens e persistência no CI.

### Fase 3 — Multiplayer antecipado
- [ ] Camada de transporte e protocolo com versão.
- [ ] Sessão LAN local sem serviço externo obrigatório.
- [ ] Servidor autoritativo para jogadores e alterações de blocos.
- [ ] Replicação por chunks, entrada/saída de jogadores e reconexão.
- [ ] Testes de sincronização, conflito de edição, latência simulada e desconexão.
- [ ] Avaliar hospedagem comunitária gratuita apenas como opção; não depender dela.

### Fase 4 — Mundo, clima e exploração
- [x] Integrar ciclo climático à partida: transições automáticas, partículas de chuva, neblina, iluminação variável, HUD, penalidade de movimento em tempestade e persistência no save (validação CI pendente nesta revisão).
- [ ] Expandir efeitos climáticos com áudio, trovões, relâmpagos, poças e impacto da temperatura na sobrevivência.
- [x] Gerar região inicial do Vulcão Rubro com encosta de basalto/cinza, cratera de lava, caverna curta e cristais rubros (erupções e avisos ainda pendentes).
- [x] Colocar seis espécies de fauna provisória no mundo, com movimento errante, surgimento determinístico e limite de população.
- [ ] Implementar habitats por bioma, alimentação, reprodução, animações e interações seguras.
- [ ] Expandir construção com peças estruturais, portas, decoração e ferramentas de construção.
- [ ] Integrar ferramentas com durabilidade, eficiência e progressão por materiais.
- [ ] Criar sistema de roupas cosméticas equipáveis e persistidas para BiBi.
- [ ] Implementar objetivos, recompensas e desbloqueios persistentes.
- [ ] Gerar tesouros escondidos, mapas, baús e tabelas de saque por raridade.
- [x] Criar contratos iniciais de clima e catálogo de conteúdo (fauna, ferramentas, roupas, construção, recompensas, tesouros e vulcão), com testes headless.
- [ ] Geração por seed, biomas e estruturas.
- [ ] Água, vegetação, cavernas, iluminação e ciclo dia/noite.
- [ ] Materiais e modelos originais gratuitos; pipeline Blender.
- [ ] Opções gráficas escaláveis e métricas de desempenho.

### Fase 5 — Android e qualidade
- [ ] Interface touch completa e responsiva.
- [ ] Otimização de CPU, GPU, memória, bateria e tamanho do pacote.
- [ ] Exportação Android debug e release.
- [ ] Testes em dispositivos reais, diferentes proporções e orientação.
- [ ] Testes de regressão e checklist de publicação.

## Critérios de aceite por entrega
- Arquivos e commit identificados no GitHub.
- Testes executados com resultado registrado; testes não executados ficam explicitamente pendentes.
- Sem dependências pagas ou assets sem licença clara.
- Nenhum merge automático; PR permanece sujeito à revisão.
