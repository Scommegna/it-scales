# AGENTS.md

Instruções para qualquer agente de IA que trabalhe no **It Scales!**.

## O jogo

**It Scales!** é um jogo que ensina System Design por construção, no estilo do Turing Complete, que faz isso com computação de baixo nível. O jogador monta um sistema ligando componentes, roda uma simulação de tráfego e vê se ele aguenta.

- **Público:** quem tem pouca noção de programação e também quem já entende mais. O jogo precisa acolher o iniciante e ainda desafiar o experiente.
- **Distribuição:** gratuito e open source.
- **Licença:** MIT, em `LICENSE`. A fonte Inter continua com a licença dela (OFL), em `fontes/LICENCA-Inter.txt`.
- **Idiomas:** o jogo sai em português do Brasil, inglês e espanhol. O código, os testes e a documentação ficam em português. Veja "Textos e idiomas".
- **Referências:** o jogo *Turing Complete* (estilo) e o livro *Designing Data-Intensive Applications* (conceitos). Use-os como inspiração, sem copiar textos, fases ou arte.

O jogador deve descobrir a solução. Quando algo falhar, explique o que aconteceu sem entregar a resposta.

## Capítulos e fases

O jogo é dividido em capítulos, e cada capítulo em fases.

- **Um conceito por capítulo:** cada capítulo ensina um conceito-chave de System Design.
- **Um tutorial por componente:** todo componente novo é apresentado em uma fase própria, que mostra o que ele é e como funciona, antes de ser exigido em outras fases.
- **Dificuldade crescente:** os problemas do capítulo começam simples e ficam cada vez mais complexos.
- **Fase final:** a última fase é a mais difícil do capítulo e exercita ao máximo o conceito dele.

## Navegação

O jogo abre no menu inicial, passa pelo diagrama de capítulos e chega à fase. O diagrama parece um quadro de desenho de System Design: cada capítulo é uma figura geométrica, ligada à seguinte. Capítulo sem fases aparece tracejado e "Em construção". Voltar de uma fase não apaga o que a pessoa montou.

O jogo salva sozinho. Cada mudança no quadro e cada vitória vão para `user://progresso.cfg`, e ao reabrir o jogo a pessoa continua de onde parou. Fase vencida ganha um ✓ na tela de capítulos. "Recomeçar a fase" apaga a montagem guardada, mas não a vitória.

## Design aprovado

O visual da primeira fase, "Dia de promoção", foi aprovado e é o padrão para as próximas telas e fases. Não mude esse padrão sem pedido.

- **Três colunas:** à esquerda, história, movimento previsto, metas e dicas. No centro, a frase de orientação, o quadro quadriculado e, embaixo, os componentes com preço, a velocidade e o botão de rodar. À direita, a explicação do componente selecionado.
- **Explicação em duas camadas:** primeiro em linguagem simples, com uma comparação do dia a dia. Depois, "Para quem quer detalhes", com os termos técnicos.
- **Cores:** fundo creme, texto azul-escuro e uma cor fixa por componente, com ícone branco. As cores dos componentes ficam em `scripts/catalogo.gd`; as outras e as fontes, em `scripts/estilo.gd`. Reaproveite essas constantes.
- **Pedidos:** leitura é bolinha azul e escrita é quadrado laranja. Cheio está indo, vazado está voltando. Nunca diferencie algo só pela cor.
- **Fonte:** Inter, em `fontes/`.

## Textos e idiomas

A pessoa escolhe o idioma no menu inicial, e o jogo lembra a escolha. Na primeira abertura vale o idioma do sistema, ou inglês se não for nenhum dos três.

- **Escreva em português no código e traduza em `traducoes/en.po` e `traducoes/es.po`.** O `msgid` é o texto em português, idêntico ao do código. Texto novo ou alterado só está pronto com as duas traduções. `testes/teste_idiomas.gd` acusa o que faltar ou sobrar.
- **Texto fixo** em rótulo ou botão é traduzido sozinho pelo Godot. Não use `tr()` nele.
- **Texto com valor no meio** usa `tr("Capítulo %d") % n`. Traduza a frase inteira, sem juntar pedaços, e mantenha os valores na mesma ordem. Se ele dura tanto quanto a tela, use `_compor()`, de `scripts/tela.gd`, para acompanhar a troca de idioma.
- **Texto desenhado** em `_draw()` precisa de `tr()`. Fora das telas, use `Idiomas.traduzir()`.
- **Espaço:** confira as telas nos três idiomas, porque o comprimento muda.
- **Sem tradução:** o nome It Scales! O preço aparece como R$ em português e $ nos outros, com o mesmo número.
- **Tom:** inglês americano e espanhol neutro, com "tú". Use sempre os mesmos termos: pedido é *request* e *petición*, fio é *wire* e *cable*, fila de um componente é *queue* e *cola*, fase é *level* e *nivel*.

## Regras de trabalho

1. **Toda funcionalidade tem teste automatizado.** Ela só está pronta quando o teste existe e passa.
2. **Toda funcionalidade que o jogador vê ou usa também tem teste end-to-end,** em `testes/teste_ponta_a_ponta.gd`: a partir da abertura do jogo, só com mouse e teclado simulados, até o resultado. Toda fase nova tem a sua partida completa.
3. **Todo bug apontado é corrigido e ganha um teste automatizado.** O teste deve falhar sem a correção e passar com ela.
4. Rode o lint e todos os testes antes de dar uma tarefa por concluída. Não apague nem enfraqueça um teste para fazê-lo passar.
5. **Não faça commits.** Quem faz os commits é a pessoa responsável pelo projeto. Deixe as alterações na pasta e diga o que mudou.

## Boas práticas de código

Valem para código novo e para o que você alterar, inclusive nos testes.

**Antes de escrever**

- Leia os arquivos que vai tocar e procure se o que você precisa já existe. As peças de interface estão em `scripts/tela.gd`, os desenhos em `scripts/figuras.gd`, as perguntas sobre componentes em `scripts/catalogo.gd` e as ações de teste em `testes/base.gd` e `testes/tela.gd`.
- Faça a solução mais simples que atende ao pedido. Não crie opção, camada ou parâmetro para um uso que ainda não existe.

**Não se repita (DRY)**

- Cada regra, número, cor ou texto tem um lugar só. As metas são julgadas em `scripts/fase.gd`, e o jogo e os testes perguntam a ela.
- Ao copiar um trecho, extraia uma função. Se dois trechos só se parecem, mas mudariam por motivos diferentes, deixe separados.
- O que varia entre fases, capítulos ou componentes é dado, em `scripts/fases/`, `scripts/capitulos.gd` e `scripts/catalogo.gd`. Não escreva `if` para uma fase específica no código das telas.

**Cada parte com uma responsabilidade**

- `simulacao.gd`, `fase.gd`, `catalogo.gd`, `capitulos.gd` e `orientacao.gd` não conhecem a tela. Regra de jogo não entra em `_draw()` nem em código de botão.
- Um componente avisa o que aconteceu por sinal, e quem o criou decide o que fazer.
- Uma função faz uma coisa e cabe na tela, com cerca de 30 linhas. Passou disso, ou pede um comentário para separar as partes, divida. Saia cedo com `return` em vez de aninhar condições.

**Código que se explica**

- Nomes em português dizem a intenção: `metas_perdidas`, não `lista2`. Uma letra só serve em trechos curtos, como `b` para o botão criado três linhas acima.
- Declare os tipos de variáveis, parâmetros e retornos.
- Número ou texto com significado, ou usado mais de uma vez, vira constante com nome. Medidas de layout e de desenho usadas uma vez podem ficar no lugar.
- Comente o porquê, a unidade ou o que surpreende. Não narre o que a linha já diz.
- Siga o estilo do GDScript: tabulação, duas linhas em branco entre funções, `_` no começo do que é interno, `snake_case` para funções e variáveis, `PascalCase` para classes e `MAIUSCULAS` para constantes. Em cada arquivo: sinais, enums, constantes, variáveis e funções. O lint confere boa parte disso.

**Ao terminar**

- Apague código sem uso, variáveis esquecidas, `print` de investigação e comentários com código antigo.
- Refatorar não muda o que o jogador vê nem o resultado das simulações. Compare antes e depois.
- Melhore o trecho em que está mexendo. Se achar um problema grande fora do pedido, avise em vez de misturar as mudanças.
- Não esconda erros para o teste passar. Corrija a causa.
- Atualize a seção "Organização" quando criar, mover ou remover um arquivo.

## Comandos

Use o Godot 4.8 estável. Rode na raiz do projeto.

```bash
godot --headless --path . --import                                         # só na primeira vez, ou com arquivos novos
godot --path .                                                             # abre o jogo
godot --path . --editor                                                    # abre o editor
godot --headless --path . --script res://testes/rodar.gd                   # roda todos os testes, inclusive os end-to-end
godot --headless --path . --script res://testes/rodar.gd -- teste_quadro   # roda um arquivo só
```

O lint é o `gdlint`, com as regras em `gdlintrc`. Instale uma vez, em um ambiente do Python só para ele:

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-lint.txt
.venv/bin/gdlint scripts testes                                            # roda o lint
```

## Esteira

`.github/workflows/verificar.yml` roda o lint e os testes no GitHub Actions, em todo pull request para a `main` e em cada atualização dela. Os testes rodam com `--headless`, sem tela. Se o lint apontar um problema, corrija o código em vez de desligar a regra.

O bloqueio do merge fica nas configurações do repositório no GitHub, que exigem as verificações `Lint` e `Testes`. Ao mudar esses nomes, mude lá também.

## Como escrever um teste

Crie uma função que começa com `teste_` em um arquivo `testes/teste_*.gd` que estende `Teste` (`testes/base.gd`). Se o teste usa a tela, estenda `TesteTela` (`testes/tela.gd`), que abre o jogo e simula mouse e teclado. Para conferir um desenho sem abrir a tela, use `simular_desenho()` e `cumpre_metas()`, de `testes/base.gd`. `testes/rodar.gd` encontra os testes sozinho, e um erro do Godot durante o teste também conta como falha.

## Organização

- `README.md` e `LEIA-ME.md`: apresentação do jogo, em inglês e em português. Mude os dois juntos.
- `imagens/`: telas do jogo usadas nos dois, com o idioma no fim do nome. O `.gdignore` impede o Godot de importá-las. Não mostre a solução de uma fase difícil.
- `cenas/principal.tscn` e `scripts/principal.gd`: cena inicial, que abre o menu e troca de tela.
- `scripts/menu.gd` e `scripts/arte_menu.gd`: menu inicial e o desenho animado dele.
- `scripts/capitulos.gd`: nome, conceito, figura e fases de cada capítulo.
- `scripts/mapa.gd` e `scripts/quadro_capitulos.gd`: tela de capítulos e o diagrama dela.
- `scripts/idiomas.gd`: idiomas do jogo, escolha lembrada e tradução fora das telas.
- `traducoes/en.po` e `traducoes/es.po`: os textos em inglês e espanhol.
- `scripts/progresso.gd`: save automático, com as fases vencidas e a montagem de cada uma.
- `scripts/estilo.gd`: cores e fontes.
- `scripts/figuras.gd`: fundo quadriculado, figuras geométricas e texto centralizado.
- `scripts/icones.gd`: o ícone de cada componente.
- `scripts/tela.gd`: base das telas, com tema, botões e textos.
- `cenas/jogo.tscn`: tela de qualquer fase. A variável `arquivo` diz qual abrir.
- `scripts/simulacao.gd`: regras da simulação. Não depende da tela e dá sempre o mesmo resultado para o mesmo desenho.
- `scripts/catalogo.gd`: custo, capacidade, cor e textos dos componentes.
- `scripts/fase.gd`: o que toda fase tem (história, tráfego, metas, peças iniciais, dicas e resultado) e se as metas foram cumpridas.
- `scripts/orientacao.gd`: frase de orientação e explicação da derrota.
- `scripts/fases/fase_C_F.gd`: os dados de cada fase. `fase_1_3.gd` é a terceira do capítulo 1. Para criar uma, copie um desses arquivos e inclua o caminho em `scripts/capitulos.gd`.
- `scripts/quadro.gd`: montar, ligar e apagar componentes.
- `scripts/jogo.gd`: tela da fase, com painéis, botões e resultado.
- `testes/eventos.gd`: cliques simulados.
- `.github/workflows/verificar.yml`: esteira com lint e testes.
- `gdlintrc` e `requirements-lint.txt`: regras e versão do lint.
