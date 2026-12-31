# Guia visual do It Scales!

O design system do jogo: o que mantém a mesma cara em toda tela, fase e capítulo. Ele registra o visual aprovado na fase "Dia de promoção" e o que o menu e o mapa de capítulos acrescentaram.

![Página do guia, com as cores, os componentes, os pedidos, os botões, os tamanhos de texto e as figuras](imagens/guia_visual.png)

Para ver a página ao vivo, com os valores que estão no código agora:

```bash
godot --path . res://guia/guia_visual.tscn
```

Os números ficam só no código, em `scripts/estilo.gd` e `scripts/catalogo.gd`. Este guia diz quando usar cada um.

## A ideia

O jogo parece um **quadro de desenho de System Design feito em papel**: fundo creme, papel quadriculado, figuras simples e chapadas, ligadas por fios. Antes de criar algo, confira se segue estes princípios.

1. **O quadro é o centro.** As cores fortes ficam nas peças, nos pedidos e na ação principal. O resto é creme e azul-escuro.
2. **Cor tem significado.** Uma cor forte sempre quer dizer alguma coisa. Não use cor só para enfeitar.
3. **Nunca só pela cor.** O que a cor diz, a forma, o ícone, a borda ou o texto também diz.
4. **Simples primeiro.** Linguagem do dia a dia em cima, detalhe técnico embaixo e mais discreto.
5. **Chapado.** Sem sombra, degradê, textura, brilho ou contorno decorativo.

## Cores

### Base

| Nome | Quando usar |
| --- | --- |
| `FUNDO` | Fundo de toda tela |
| `PAPEL` | Quadros, painéis sobre a tela e o miolo do que é vazado |
| `LINHA` | Quadriculado do papel |
| `TINTA` | Texto comum, bordas de seleção, portas das peças e faixa de aviso |
| `SUAVE` | Texto secundário e capítulos em construção |
| `fio` | Fios e setas |
| `trilho` | Parte vazia de uma barra de medida |
| `veu` | Escurece a tela atrás de um painel |

### Significado

| Nome | Quando usar |
| --- | --- |
| `LEITURA` | Pedido de leitura e o gráfico de movimento |
| `ESCRITA` | Pedido de escrita |
| `ROBO` | Pedido de robô, no fio, no gráfico e na legenda |
| `BOM` | Vitória e desafio vencido |
| `ERRO` | Derrota, meta não cumprida, fila quase cheia e alerta de falha |
| `DESTAQUE` | O que pede atenção no quadro: porta sem fio, fio selecionado e instante atual |
| `texto_leitura` e `texto_escrita` | As cores dos pedidos quando viram texto |

### Botões e textos sobre cor

| Nome | Quando usar |
| --- | --- |
| `acao` | Botão da ação principal e capítulo que dá para jogar |
| `BOTAO`, `BOTAO_SOBRE`, `BOTAO_APERTADO` e `BOTAO_DESLIGADO` | Os quatro estados do botão comum. Já vêm no tema |
| `TEXTO_DESLIGADO` | Texto do botão desligado |
| `SOBRE_COR` | Texto e ícone sobre uma cor forte |
| `VAGA_LIVRE` | Quadradinho de vaga desocupada, sobre a cor da peça |

### Componentes

Cada componente tem uma cor fixa, em `scripts/catalogo.gd`, igual em toda fase. A mesma cor aparece mais escura em dois lugares: no nome dele, na coluna da direita, com `Estilo.cor_de_titulo()`, e no botão dele, embaixo do quadro, com `Estilo.cor_de_botao()`.

## Textos

A fonte é sempre a Inter: `NORMAL` para ler e `NEGRITO` para títulos, nomes e valores. Use `_rotulo()` e `_titulo()`, com um destes tamanhos de `Estilo.Tamanho`:

| Nome | Quando usar |
| --- | --- |
| `MARCA` | Nome do jogo no menu |
| `NUMERO` | Número dentro da figura do capítulo |
| `TITULO` | Título da fase e do resultado |
| `CAPITULO` | Nome do capítulo, na coluna da direita |
| `COMPONENTE` | Nome do componente selecionado |
| `PAINEL` | Título de um painel, como "Como jogar", e a frase do menu |
| `ORIENTACAO` | Frase acima do quadro, valor das metas e botões grandes do menu |
| `SECAO` | Título de seção, nome no mapa e frase principal do resultado |
| `CORPO` | História da fase e explicação simples |
| `TEXTO` | Texto comum, botões, nome na peça e "Para quem quer detalhes" |
| `DETALHE` | Explicação técnica, com a cor `SUAVE` |
| `LEGENDA` | Limite das metas e textos pequenos na peça |
| `GRAFICO` | Números do gráfico. Nada menor que isso |

## Layout

- **Tela:** desenhada em 1600 × 900. Comece com `_criar_base()`, que põe o fundo e a margem. `MARGEM` também separa as colunas.
- **Fase:** três colunas. À esquerda, o problema: história, movimento, metas e dicas. No centro, a orientação, o quadro, as peças e o botão de rodar. À direita, a explicação do que está selecionado.
- **Navegação:** o quadro grande à esquerda e a explicação do que está selecionado à direita.
- **Sair e voltar:** no fim da coluna da direita.
- **Cantos:** `RAIO_BOTAO`, `RAIO_PECA` e `RAIO_PAINEL`. A faixa de aviso e os quadros têm canto reto.

## Peças de interface

Todas estão em `scripts/tela.gd`. Procure aqui antes de criar outra.

| Peça | Função | Regra |
| --- | --- | --- |
| Botão comum | `_botao()` | Para tudo que não é a ação principal |
| Botão principal | `_botao_destaque()` | Um por tela ou painel. A lista de fases é a exceção, porque cada linha abre uma fase |
| Escolha de um entre vários | `_opcoes()` | Velocidade, idioma e ajuste de uma peça |
| Texto e título | `_rotulo()` e `_titulo()` | Com um tamanho de `Estilo.Tamanho` |
| Caixa | `_caixa()` | Painéis e faixas |

O resultado aparece em um painel de `PAPEL` sobre o `veu`. O título é `BOM` ou `ERRO`, e o texto sempre diz em palavras o que aconteceu.

## No quadro

- **Fundo:** `Figuras.quadriculado()`.
- **Peça:** retângulo na cor do componente, com ícone branco em cima e nome embaixo. Selecionada, ganha borda `TINTA`.
- **Portas:** a entrada fica à esquerda e é vazada. A saída fica à direita e é cheia. Laranja quer dizer que falta ligar.
- **Fio:** curva na fase e reta no menu e no mapa, com `LARGURA_FIO`.
- **Pedido:** `Figuras.pedido()`. Leitura é bolinha, escrita é quadrado e robô é triângulo. Cheio está indo, vazado está voltando, e com um X está voltando com falha.
- **Teste do vigia:** losango pequeno, com `Figuras.teste()`. Não é um pedido, então não usa as formas deles.
- **Vagas e fila:** quadradinhos na peça e barra embaixo dela, para os componentes que podem virar gargalo. Vaga vazada está ocupada só esperando a resposta de outra peça.
- **Situação da peça:** uma linha em `LEGENDA` embaixo do nome, como "aberto" ou "191 barrados". Use palavras curtas, porque a linha precisa caber nos três idiomas.
- **Peça fora do ar:** fica cinza e diz isso na linha de situação.
- **Fio fora de uso:** tracejado, como o do balanceador até um servidor fora do rodízio.
- **Ajuste de uma peça:** fica na coluna da direita, entre o preço e os detalhes, e não no quadro. A escolha aparece na linha de situação.
- **Muitas peças para escolher:** os botões embaixo do quadro passam para uma segunda linha. Não diminua o texto.
- **Ainda não disponível:** contorno tracejado, nunca só uma cor apagada.

**Gráfico do movimento:** clientes são a linha cheia, robôs são a tracejada, e a faixa em `ERRO` marca quando algo falha. Tracejado e faixa têm legenda, e só aparecem na fase que usa.

**Movimento:** só anima o que ensina, como pedidos andando, fila enchendo e alerta de falha. Não anime painéis nem botões.

## Como criar

### Um componente

1. Em `scripts/catalogo.gd`, escolha uma cor forte que ninguém usa, afastada das outras e de `ERRO`, para não parecer falha. O nome branco precisa ficar legível sobre ela.
2. Em `scripts/icones.gd`, desenhe o ícone: branco, chapado, de formas simples, com cerca de 40 pixels e reconhecível sem o nome.
3. Escreva a explicação simples, com uma comparação do dia a dia, e a técnica.
4. Abra a página do guia. A peça nova aparece lá sozinha: compare com as outras.

### Um capítulo

1. Use a figura que já está reservada para ele em `scripts/capitulos.gd`. Um capítulo além desses precisa de uma figura nova em `Figuras.contorno()`, diferente das outras só pelo contorno.
2. Não dê uma cor ao capítulo. Quem tem cor é o componente.

### Uma cor, um tamanho ou uma tela

1. Procure primeiro o que já existe com o mesmo papel.
2. Se faltar mesmo, crie o nome em `scripts/estilo.gd` e explique aqui quando usar. O nome diz o papel, não a aparência: `ERRO`, não `VERMELHO`.
3. Atualize a imagem deste guia e confira a tela nos três idiomas.

## O que os testes conferem

`testes/teste_visual.gd` falha quando:

- uma cor, uma fonte ou um tamanho de texto é escrito direto em uma tela;
- um texto na tela usa um tamanho fora da escala ou outra fonte;
- um texto colorido, ou o nome de um componente novo, tem contraste menor que 4,5 para 1;
- um componente não tem ícone ou repete a cor de outro;
- uma cor ou um tamanho novo não está explicado neste guia.

O resto depende de olhar: hierarquia, espaço e se a cor tem significado.

## Diferenças conhecidas

Já existiam quando o guia foi escrito e continuam como estavam. Não as copie em telas novas nem as corrija sem pedido.

- **Contraste do cache:** o nome branco sobre o amarelo tem contraste de 2,4 para 1, abaixo do recomendado. Servidor e banco ficam pouco abaixo, com 4,3 e 4,2.
- **Título da coluna:** o nome da fase usa `TITULO` e o do capítulo usa `CAPITULO`, um pouco menor.
- **Coluna da direita:** 280 na fase e 320 no mapa.
- **Pedido no menu e no mapa:** é maior que na fase e não usa `Figuras.pedido()`.
