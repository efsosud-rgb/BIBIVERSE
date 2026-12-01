# BIBIVERSE

**Sandbox voxel original para Android**, com exploração, construção e sobrevivência.

A protagonista é **BiBi, uma menina aventureira de 5 anos**. BIBIVERSE busca uma apresentação visual realista dentro da estética voxel, com os modos **Survival** e **Creative**, câmera em **primeira e terceira pessoa** e arquitetura preparada para **multiplayer desde as primeiras fases**.

O projeto utiliza exclusivamente ferramentas e recursos gratuitos. Não utiliza código, marcas ou assets proprietários de Minecraft.

## Escopo do produto
- **Plataforma:** Android.
- **Modos:** Survival e Creative.
- **Câmera:** primeira e terceira pessoa.
- **Multiplayer:** desenvolvimento antecipado da arquitetura de rede; LAN primeiro, sem serviço pago obrigatório.
- **Tecnologia:** Godot 4, GDScript e Blender.
- **Renderização:** Compatibility como base mobile, com qualidade escalável.

## Personagem principal

BiBi é a protagonista jogável: uma pequena aventureira curiosa, corajosa e criativa. Sua direção de personagem, equipamento, animações e critérios de integração estão documentados em [docs/CHARACTER_BIBI.md](docs/CHARACTER_BIBI.md).

## Estado atual
A fundação técnica no branch de desenvolvimento inclui:
- Projeto Godot 4 com renderizador Compatibility.
- Terreno voxel procedural inicial de 24 × 24 colunas.
- Terreno armazenado em quatro chunks 16³, com malha de faces expostas e colisão por chunk.
- Leitura e edição de blocos, reconstrução de malha e atualização do chunk vizinho nas bordas.
- Catálogo inicial de blocos e hotbar selecionável com teclado e interface.
- Raycast de seleção, marcador visual e ações iniciais de quebrar/colocar blocos.
- Salvamento/carregamento local em JSON versionado, com validação antes de substituir o mundo.
- Atributos iniciais de vida e fome, dano por inanição e estado persistido; API de dano preparada para futuras ameaças.
- Voo vertical no Creative com comandos de subida e descida.
- Crafting inicial: cataplasma (3 blocos de grama) para recuperar vida e ração de trilha (2 gramas + 1 terra) para recuperar fome; itens empilháveis e persistidos no inventário.
- Interface inicial para criar e consumir os dois itens, com bloqueio de crafting/consumo no Creative e validação de materiais/limite de pilha.
- Controles touch para movimentação, pulo, câmera, edição de blocos e seleção da hotbar.
- Fundação de expansão de conteúdo: sistema de clima determinístico (sol, chuva, tempestade, neblina e onda de calor), com serialização validável.
- Catálogo de conteúdo inicial: seis espécies de animais, ferramentas, roupas equipáveis, peças de construção, recompensas, tesouros por raridade e definição do Vulcão Rubro.
- Testes headless para clima e catálogo adicionados ao workflow; a execução CI desta atualização está pendente.

**Ainda não é uma versão jogável completa.** Os novos sistemas de clima e conteúdo são, por enquanto, fundações de lógica/dados: ainda faltam integração visual e efeitos no mundo, erupções e lava funcionais, IA e modelos de animais, ferramentas com durabilidade, roupas equipáveis na BiBi, construção avançada, recompensas acionadas por objetivos e tesouros gerados/exploráveis. Também faltam coleta de recursos naturais, multiplayer funcional, modelo 3D da BiBi e exportação/testes Android.

## Executar
1. Instale gratuitamente o Godot Engine 4.x: https://godotengine.org/download/
2. Clone ou baixe este repositório.
3. No Godot Project Manager, importe `project.godot`.
4. Execute a cena principal.

### Controles provisórios
- **WASD:** movimentação no desktop.
- **Espaço:** pular no Survival; subir no Creative.
- **Shift:** descer no Creative.
- **V:** alternar câmera.
- **Q:** quebrar bloco apontado.
- **E:** colocar o bloco selecionado na hotbar.
- **1 / 2 / 3:** selecionar grama, terra ou pedra.
- **F5 / F9:** salvar / carregar mundo, inventário e modo.
- **M:** alternar Survival / Creative.
- **Botão direito + movimento do mouse:** olhar ao redor.
- **Tela touch:** controles direcionais, pulo, câmera, quebrar, colocar, hotbar, modo e botões de salvar/carregar.

## Roadmap e validação
Consulte [docs/ROADMAP.md](docs/ROADMAP.md). Cada fase deve registrar implementação, testes executados, evidências e pendências. Não declarar builds ou testes Android sem execução real.

## Licença
MIT. Consulte [LICENSE](LICENSE).
