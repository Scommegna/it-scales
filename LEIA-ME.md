# Jogo System Design

Primeira fase jogável. Feito em Godot 4.8 (versão padrão, sem .NET).

## Abrir no Ubuntu

1. Baixe o Godot 4.8 em https://godotengine.org/download/linux e extraia o zip.
2. Abra o Godot, clique em **Importar** e escolha o arquivo `project.godot` desta pasta.
3. Aperte **F5** para jogar.

## Onde mexer

- `scripts/fase_01.gd`: história, tráfego, metas e dicas da fase.
- `scripts/catalogo.gd`: custo, capacidade e textos de cada componente.
- `scripts/simulacao.gd`: regras da simulação, sem nada de tela.
- `scripts/quadro.gd`: o quadro de montar e ligar.
- `scripts/jogo.gd`: painéis, botões e resultado.

Para rodar os testes automatizados, depois de abrir o projeto no Godot ao menos uma vez:

    godot --headless --path . --script res://testes/rodar.gd

## Simplificações da simulação

- Escritas não apagam o que está no cache.
- O servidor não fica ocupado enquanto espera o banco.
- Custos e capacidades são números de jogo, não preços reais.

A fonte Inter usa a licença OFL, em `fontes/LICENCA-Inter.txt`.
