# AGENTS.md

Instruções para qualquer agente de IA que trabalhe neste repositório.

## O jogo

Um jogo que ensina System Design por construção, no estilo do Turing Complete, que faz isso com computação de baixo nível. O jogador monta um sistema ligando componentes, roda uma simulação de tráfego e vê se ele aguenta.

- **Público:** quem tem pouca noção de programação e também quem já entende mais. O jogo precisa acolher o iniciante e ainda desafiar o experiente.
- **Distribuição:** gratuito e open source.
- **Licença:** MIT, em `LICENSE`. A fonte Inter continua com a licença dela (OFL), em `fontes/LICENCA-Inter.txt`.
- **Idioma:** português do Brasil, nos textos e no código.
- **Referências:** o jogo *Turing Complete* (estilo) e o livro *Designing Data-Intensive Applications* (conceitos). Use-os como inspiração, sem copiar textos, fases ou arte.

O jogador deve descobrir a solução. Quando algo falhar, explique o que aconteceu sem entregar a resposta.

## Capítulos e fases

O jogo é dividido em capítulos, e cada capítulo em fases.

- **Um conceito por capítulo:** cada capítulo ensina um conceito-chave de System Design.
- **Um tutorial por componente:** todo componente novo é apresentado em uma fase própria, que mostra o que ele é e como funciona, antes de ser exigido em outras fases.
- **Dificuldade crescente:** os problemas do capítulo começam simples e ficam cada vez mais complexos.
- **Fase final:** a última fase é a mais difícil do capítulo e exercita ao máximo o conceito dele.

## Design aprovado

O visual da primeira fase, "Dia de promoção", foi aprovado e é o padrão para as próximas telas e fases. Não mude esse padrão sem pedido.

- **Três colunas:** à esquerda, história, movimento previsto, metas e dicas. No centro, a frase de orientação, o quadro quadriculado e, embaixo, os componentes com preço, a velocidade e o botão de rodar. À direita, a explicação do componente selecionado.
- **Explicação em duas camadas:** primeiro em linguagem simples, com uma comparação do dia a dia. Depois, "Para quem quer detalhes", com os termos técnicos.
- **Cores:** fundo creme, texto azul-escuro e uma cor fixa por componente, com ícone branco. As cores dos componentes ficam em `scripts/catalogo.gd`; as outras, em `scripts/quadro.gd` e `scripts/jogo.gd`. Reaproveite essas constantes.
- **Pedidos:** leitura é bolinha azul e escrita é quadrado laranja. Cheio está indo, vazado está voltando. Nunca diferencie algo só pela cor.
- **Fonte:** Inter, em `fontes/`.

## Regras de trabalho

1. **Toda funcionalidade tem teste automatizado.** Ela só está pronta quando o teste existe e passa.
2. **Toda funcionalidade que o jogador vê ou usa também tem teste end-to-end,** em `testes/teste_ponta_a_ponta.gd`: a partir da abertura do jogo, só com mouse e teclado simulados, até o resultado. Toda fase nova tem a sua partida completa.
3. **Todo bug apontado é corrigido e ganha um teste automatizado.** O teste deve falhar sem a correção e passar com ela.
4. Rode todos os testes antes de dar uma tarefa por concluída. Não apague nem enfraqueça um teste para fazê-lo passar.
5. **Não faça commits.** Quem faz os commits é a pessoa responsável pelo projeto. Deixe as alterações na pasta e diga o que mudou.

## Comandos

Use o Godot 4.8 estável. Rode na raiz do projeto.

```bash
godot --headless --path . --import                                         # só na primeira vez, ou com arquivos novos
godot --path .                                                             # abre o jogo
godot --path . --editor                                                    # abre o editor
godot --headless --path . --script res://testes/rodar.gd                   # roda todos os testes, inclusive os end-to-end
godot --headless --path . --script res://testes/rodar.gd -- teste_quadro   # roda um arquivo só
```

## Como escrever um teste

Crie uma função que começa com `teste_` em um arquivo `testes/teste_*.gd` que estende `Teste` (`testes/base.gd`). Se o teste usa a tela, estenda `TesteTela` (`testes/tela.gd`), que abre o jogo e simula mouse e teclado. `testes/rodar.gd` encontra os testes sozinho, e um erro do Godot durante o teste também conta como falha.

## Organização

- `cenas/jogo.tscn`: cena inicial.
- `scripts/simulacao.gd`: regras da simulação. Não depende da tela e dá sempre o mesmo resultado para o mesmo desenho.
- `scripts/catalogo.gd`: custo, capacidade, cor e textos dos componentes.
- `scripts/fase_01.gd`: história, tráfego, metas e dicas da fase.
- `scripts/quadro.gd`: montar, ligar e apagar componentes.
- `scripts/jogo.gd`: painéis, botões e resultado.
