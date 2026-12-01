# BIBIVERSE

**Um sandbox voxel para Android**, com exploração, construção e sobrevivência, desenvolvido com Godot 4 e ferramentas gratuitas.

BIBIVERSE é um projeto independente inspirado no gênero sandbox voxel. Não utiliza código, marcas ou assets proprietários de Minecraft.

## Estado atual

A primeira fundação técnica inclui:
- Projeto Godot 4 com renderizador Compatibility, ponto de partida para dispositivos móveis.
- Terreno voxel procedural em uma área inicial de 24 × 24 colunas.
- Malha construída apenas com faces expostas, com colisão estática.
- Controlador em primeira pessoa com movimento, salto e rotação de câmera.
- Botões touch iniciais para movimento e salto.
- Estrutura para evoluir para os modos Criativo e Sobrevivência.

> Este é um protótipo técnico inicial, não uma versão completa. Chunks, edição de blocos, inventário, salvamento e exportação Android ainda serão implementados.

## Executar

1. Instale gratuitamente o Godot Engine 4.x: https://godotengine.org/download/
2. Clone ou baixe este repositório.
3. No Godot Project Manager, importe o arquivo project.godot.
4. Execute a cena principal com F6/F5 ou o botão Play.

### Controles atuais
- **WASD:** movimentação.
- **Espaço:** pular.
- **Botão direito + movimento do mouse:** olhar ao redor.
- **Tela touch:** botões direcionais e botão PULAR.

## Tecnologia
- Godot Engine 4 / GDScript
- Renderizador Compatibility
- Geração procedural de geometria
- Sem dependências pagas ou serviços online obrigatórios

## Planejamento
Consulte docs/ROADMAP.md para acompanhar as próximas etapas.

## Licença
MIT. Consulte LICENSE.
