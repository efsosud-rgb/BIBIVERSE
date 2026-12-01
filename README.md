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
- Raycast de seleção, marcador visual e ações iniciais de quebrar/colocar blocos.
- Controlador com movimento, salto e alternância de câmera.
- Controles touch iniciais para movimentação, pulo, câmera, quebrar e colocar.
- CI headless Godot 4.7.2: importação, 13 testes de chunk, 15 testes de integração do mundo e smoke test aprovados na execução #16.

**Ainda não é uma versão jogável completa.** Persistência/salvamento, inventário, crafting, regras completas Survival/Creative, multiplayer funcional, modelo 3D da BiBi e exportação/testes Android continuam pendentes.

## Executar
1. Instale gratuitamente o Godot Engine 4.x: https://godotengine.org/download/
2. Clone ou baixe este repositório.
3. No Godot Project Manager, importe `project.godot`.
4. Execute a cena principal.

### Controles provisórios
- **WASD:** movimentação no desktop.
- **Espaço:** pular.
- **V:** alternar câmera.
- **Q:** quebrar bloco apontado.
- **E:** colocar bloco de pedra na face apontada.
- **Botão direito + movimento do mouse:** olhar ao redor.
- **Tela touch:** controles direcionais, pulo, câmera, quebrar e colocar.

## Roadmap e validação
Consulte [docs/ROADMAP.md](docs/ROADMAP.md). Cada fase deve registrar implementação, testes executados, evidências e pendências. Não declarar builds ou testes Android sem execução real.

## Licença
MIT. Consulte [LICENSE](LICENSE).
