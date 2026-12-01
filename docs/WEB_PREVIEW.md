# BIBIVERSE — Prévia Web

## Objetivo

Disponibilizar uma build experimental do BIBIVERSE no navegador, sem substituir a versão Android nem alterar a branch principal.

## Tecnologia

- Godot 4.7.2.
- Renderer Compatibility / WebGL 2.
- Exportação WebAssembly e JavaScript oficial do Godot.
- GitHub Actions para exportação automatizada.
- GitHub Pages para hospedagem estática gratuita.

## Publicação

O workflow `.github/workflows/web-preview.yml` exporta e publica a build quando há push na branch `feature/web-preview`, ou quando executado manualmente.

A URL publicada é informada pelo ambiente `github-pages` na execução do workflow. A primeira publicação depende de o GitHub Pages estar habilitado para o repositório e de a conta permitir deployments via GitHub Actions.

## Limitações esperadas

- Esta é uma prévia experimental; não substitui a versão Android.
- Recursos de rede/multiplayer ainda não estão implementados.
- A versão Web depende de navegador com WebAssembly e WebGL 2.
- Desempenho e compatibilidade devem ser verificados em navegadores e dispositivos reais.
- O teste de exportação não comprova validação visual ou jogabilidade em navegador.

## Como validar

1. Confirmar que o workflow concluiu a exportação.
2. Confirmar que o deployment do Pages foi concluído.
3. Abrir a URL fornecida pelo deployment.
4. Testar inicialização, movimento, câmera, interação com blocos e HUD.
5. Registrar problemas específicos de navegador antes de declarar a prévia validada.

## Segurança de publicação

Somente artefatos estáticos gerados pelo Godot são publicados. Não há backend, API paga ou serviço externo obrigatório.
