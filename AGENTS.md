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
- **A peça precisa fazer falta:** a fase que apresenta um componente não pode ser vencida sem ele, nem só comprando mais servidores. O teste da fase confere isso, e também a solução e os erros mais prováveis.
- **Dona Lúcia e a loja continuam:** cada capítulo parte da loja como o anterior a deixou.

O que uma fase pode usar, além de tráfego, metas e peças, está comentado em `scripts/fase.gd`: `falhas` (queda de servidor, pagamento instável ou lento), `trafego_robos`, `usa_pagamento`, `min_vitrine` (parte das leituras que precisa ter resposta) e `orientacao`. Procure ali antes de criar uma regra nova.

Um componente novo entra em `scripts/catalogo.gd`, com o ícone em `scripts/icones.gd` e o comportamento em `scripts/simulacao.gd`. Se a pessoa escolhe como ele funciona, use `ajuste`: a escolha já aparece na coluna da direita e entra no save. Os números do texto técnico vêm de constantes, em `numeros`, para a explicação nunca divergir da simulação.

## Navegação

O jogo abre no menu inicial, passa pelo diagrama de capítulos e chega à fase. O diagrama parece um quadro de desenho de System Design: cada capítulo é uma figura geométrica, ligada à seguinte. Capítulo sem fases aparece tracejado e "Em construção". Voltar de uma fase não apaga o que a pessoa montou.

O jogo salva sozinho. Cada mudança no quadro e cada vitória vão para `user://progresso.cfg`, e ao reabrir o jogo a pessoa continua de onde parou. Fase vencida ganha um ✓ na tela de capítulos. "Recomeçar a fase" apaga a montagem guardada, mas não a vitória.

## Design aprovado

O visual da primeira fase, "Dia de promoção", foi aprovado e é o padrão para as próximas telas e fases. Não mude esse padrão sem pedido.

**Leia `GUIA-VISUAL.md` antes de criar ou mudar qualquer coisa que aparece na tela.** Ele diz qual cor, tamanho e peça usar em cada caso, e como criar um componente ou capítulo novo. O resumo:

- **Três colunas:** à esquerda, história, movimento previsto, metas e dicas. No centro, a frase de orientação, o quadro quadriculado e, embaixo, os componentes com preço, a velocidade e o botão de rodar. À direita, a explicação do componente selecionado.
- **Explicação em duas camadas:** primeiro em linguagem simples, com uma comparação do dia a dia. Depois, "Para quem quer detalhes", com os termos técnicos.
- **Cores:** fundo creme, texto azul-escuro e uma cor fixa por componente, com ícone branco. As cores dos componentes ficam em `scripts/catalogo.gd`; as outras, as fontes, os tamanhos de texto e as medidas comuns, em `scripts/estilo.gd`. Não escreva cor nem tamanho de texto direto na tela: `testes/teste_visual.gd` acusa.
- **Pedidos:** leitura é bolinha azul, escrita é quadrado laranja e robô é triângulo escuro. Cheio está indo, vazado está voltando, e um X marca a falha. Nunca diferencie algo só pela cor.
- **Fonte:** Inter, em `fontes/`.

## Textos e idiomas

A pessoa escolhe o idioma no menu inicial, e o jogo lembra a escolha. Na primeira abertura vale o idioma do sistema, ou inglês se não for nenhum dos três.

- **Escreva em português no código e traduza em `traducoes/en.po` e `traducoes/es.po`.** O `msgid` é o texto em português, idêntico ao do código. Texto novo ou alterado só está pronto com as duas traduções. `testes/teste_idiomas.gd` acusa o que faltar ou sobrar.
- **Texto fixo** em rótulo ou botão é traduzido sozinho pelo Godot. Não use `tr()` nele.
- **Texto com valor no meio** usa `tr("Capítulo %d") % n`. Traduza a frase inteira, sem juntar pedaços, e mantenha os valores na mesma ordem. Se ele dura tanto quanto a tela, use `_compor()`, de `scripts/tela.gd`, para acompanhar a troca de idioma.
- **Texto desenhado** em `_draw()` precisa de `tr()`. Fora das telas, use `Idiomas.traduzir()`.
- **Espaço:** confira as telas nos três idiomas, porque o comprimento muda.
- **Sem tradução:** o nome It Scales! O preço aparece como R$ em português e $ nos outros, com o mesmo número.
- **Tom:** inglês americano e espanhol neutro, com "tú". Use sempre os mesmos termos: pedido é *request* e *petición*, fio é *wire* e *cable*, fila de um componente é *queue* e *cola*, vaga é *slot* e *lugar*, fase é *level* e *nivel*. Os componentes têm o nome que está nos arquivos de tradução, como Vigia, *Watcher* e *Vigía*.

## Regras de trabalho

1. **Toda funcionalidade tem teste automatizado.** Ela só está pronta quando o teste existe e passa.
2. **Toda funcionalidade que o jogador vê ou usa também tem teste end-to-end,** em `testes/teste_ponta_a_ponta.gd`: a partir da abertura do jogo, só com mouse e teclado simulados, até o resultado. Toda fase nova tem a sua partida completa. A partir do capítulo 2, as partidas ficam em `testes/teste_ponta_a_ponta_capitulo_N.gd`.
3. **Todo bug apontado é corrigido e ganha um teste automatizado.** O teste deve falhar sem a correção e passar com ela.
4. Rode o lint e todos os testes antes de dar uma tarefa por concluída. Não apague nem enfraqueça um teste para fazê-lo passar.
5. **Não faça commits por conta própria.** Deixe as alterações na pasta e diga o que mudou. Só faça um commit quando a pessoa responsável pelo projeto pedir, e siga a seção "Commits".

## Commits

Valem para agentes e para pessoas. Os hooks do Git em `.githooks/` barram o que fugir das duas primeiras regras.

- **Sempre em uma branch à parte, nunca na `main`.** Se estiver na `main`, crie a branch antes: `git switch -c feat/save-automatico`. As alterações da pasta vão junto. O nome é o tipo do commit, uma barra e um resumo curto. A `main` só recebe merges e pulls.
- **Mensagem no padrão Conventional Commits:** `tipo: descrição` ou `tipo(escopo): descrição`, com a descrição em português. Os tipos são `feat` (funcionalidade), `fix` (correção), `docs`, `style` (formatação), `refactor`, `perf`, `test`, `build`, `ci`, `chore` (manutenção) e `revert`. Um `!` antes dos dois-pontos avisa que algo deixa de ser compatível, como o save.
- **Um pedido de commit não inclui push nem pull request.** Faça isso só se a pessoa pedir.
- **Não contorne os hooks,** com `--no-verify` ou mudando `core.hooksPath`. Se um deles barrar, corrija a branch ou a mensagem.

O Git não ativa hooks sozinho em uma cópia nova do repositório. Rode uma vez, na raiz:

```bash
git config core.hooksPath .githooks
```

## Pull requests

- **Toda descrição segue `.github/pull_request_template.md`.** O GitHub já abre o pull request com esse modelo. Quem abre por outro caminho, como o `gh` ou a API, copia o modelo e preenche.
- **Conte o que foi implementado** a partir das mudanças da branch inteira, e não só do último commit. Apague os comentários do modelo e escreva "Não se aplica" na seção que não servir.
- **Marque na conferência só o que foi feito.** O que ficou por fazer fica desmarcado, com o motivo em "Pontos de atenção".
- **O título segue o padrão dos commits,** como `feat: save automático do progresso`.
- **Merge é decisão da pessoa responsável pelo projeto.**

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
godot --path . res://guia/guia_visual.tscn                                 # abre a página do guia visual
godot --headless --path . --script res://testes/rodar.gd                   # roda todos os testes, inclusive os end-to-end
godot --headless --path . --script res://testes/rodar.gd -- teste_quadro   # roda um arquivo só
```

O lint é o `gdlint`, com as regras em `gdlintrc`. Instale uma vez, em um ambiente do Python só para ele:

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-lint.txt
.venv/bin/gdlint scripts testes guia publicacao                            # roda o lint
```

## Esteira

`.github/workflows/verificar.yml` roda o lint e os testes no GitHub Actions, em todo pull request para a `main` e, chamado por `publicar.yml`, em cada atualização dela. Os testes rodam com `--headless`, sem tela. Se o lint apontar um problema, corrija o código em vez de desligar a regra.

O bloqueio do merge fica nas configurações do repositório no GitHub, que exigem as verificações `Lint` e `Testes`. Ao mudar esses nomes, mude lá também.

## Versões

Cada merge na `main` que passa no lint e nos testes vira uma versão em Releases, com AppImage para Linux, `.exe` para Windows e um aplicativo para Mac. Quem faz isso é `.github/workflows/publicar.yml`, com os programas de `publicacao/`.

- **O número sai dos commits desde a última versão.** Um `feat` muda o número do meio (0.1.0 vira 0.2.0) e os outros tipos mudam o último (0.1.0 vira 0.1.1). Um `!` muda o primeiro, mas antes da 1.0.0 muda o do meio. A primeira versão é a 0.1.0. A 1.0.0 sai quando a pessoa responsável criar a tag `v1.0.0`, à mão.
- **O jogo exportado não leva testes nem ferramentas.** Pasta nova só para desenvolvimento entra em `exclude_filter`, nos três sistemas de `export_presets.cfg`, e em `testes/teste_publicacao.gd`.
- **Os arquivos têm sempre o mesmo nome,** porque os links do `README.md` e do `LEIA-ME.md` apontam para a versão mais recente.
- **Não há assinatura paga.** Windows e Mac mostram um aviso na primeira vez, e `publicacao/notas.md` explica como abrir.
- **Ao trocar a versão do Godot,** mude `.github/actions/instalar-godot/action.yml`, com os SHA-256.

Para montar no próprio computador, com os modelos de exportação do Godot instalados:

```bash
publicacao/montar.sh 0.0.0 /tmp/it-scales
```

## Testador especialista

`.claude/agents/testador-especialista.md` é um subagente do Claude Code que joga as fases, confere se o conceito de cada uma está certo e tenta quebrar o jogo. **Chame-o em dois casos:** quando algo novo foi implementado (“use o testador-especialista na fase 3.1”) ou quando um teste automatizado falhou. Um agente que não seja o Claude Code pode ler o arquivo e seguir as mesmas instruções.

- **Ele não testa o jogo inteiro.** Testa só o que é novo, ou os pontos ligados ao teste que falhou. Diga a ele o que mudou ou o que falhou.
- **Ele só relata.** Quem o chamou confere cada bug, corrige e cria o teste. Mudança de conceito ou de dificuldade vai antes para a pessoa responsável pelo projeto.
- **O livro fica fora do repositório,** em `~/.local/share/it-scales/livros/`, porque tem direitos autorais e este repositório é público. Nunca copie o livro nem trechos dele para cá. Em outro computador, ponha o PDF nessa pasta com o nome `designing-data-intensive-applications.pdf` e gere o texto: `pdftotext -layout designing-data-intensive-applications.pdf ddia.txt`.
- **O save de quem joga não é tocado.** Rode as ferramentas com `XDG_DATA_HOME` em uma pasta temporária. Script novo que abre o jogo chama `SaveDeTeste.usar()`.

As ferramentas dele servem para qualquer um:

```bash
godot --headless --path . --script res://testes/explorar.gd -- 2.8 600 1    # desenhos ao acaso em uma fase: defeitos e soluções imprevistas
godot --headless --path . --script res://testes/macaco.gd -- 1800 1         # mouse e teclado ao acaso no jogo inteiro
godot --path . --script res://testes/fotografar.gd -- 2.8 /tmp/fase.png 700 # imagem de uma fase aos 700 ms; abre uma janela
```

## Como escrever um teste

Crie uma função que começa com `teste_` em um arquivo `testes/teste_*.gd` que estende `Teste` (`testes/base.gd`). Se o teste usa a tela, estenda `TesteTela` (`testes/tela.gd`), que abre o jogo e simula mouse e teclado. Para jogar uma partida inteira, estenda `TestePartida` (`testes/partida.gd`), que já sabe chegar à fase, montar, vencer e perder. Para conferir um desenho sem abrir a tela, use `simular_desenho()` e `cumpre_metas()`, de `testes/base.gd`. `testes/rodar.gd` encontra os testes sozinho, e um erro do Godot durante o teste também conta como falha.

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
- `GUIA-VISUAL.md`: o design system, com as regras visuais e quando usar cada cor, tamanho e peça.
- `guia/guia_visual.tscn` e `guia/guia_visual.gd`: página para quem desenvolve, que mostra o design system com as peças de verdade. Quem joga não chega nela, então fica só em português.
- `scripts/estilo.gd`: cores, fontes, tamanhos de texto e medidas comuns.
- `scripts/figuras.gd`: fundo quadriculado, figuras geométricas, pedidos e texto centralizado.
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
- `.claude/agents/testador-especialista.md`: as instruções do testador especialista.
- `testes/eventos.gd`: cliques simulados.
- `testes/save_de_teste.gd` e `testes/erros_do_godot.gd`: separam os testes do save de quem joga e guardam os erros do Godot.
- `testes/explorador.gd` e `testes/explorar.gd`: montam desenhos ao acaso em uma fase, atrás de defeitos e de soluções imprevistas.
- `testes/macaco.gd`: usa o jogo inteiro ao acaso.
- `testes/fotografar.gd`: guarda a imagem de uma fase.
- `testes/partida.gd`: as ações de uma partida inteira, para os testes end-to-end.
- `testes/git.gd`: base dos testes que usam um repositório temporário.
- `testes/teste_publicacao.gd`: número da versão e o que vai no jogo exportado.
- `testes/teste_falhas.gd`: regras das falhas e das peças do capítulo 2, em uma fase de laboratório. As do capítulo 1 estão em `testes/teste_simulacao.gd`.
- `testes/teste_fases_capitulo_2.gd`: soluções e erros prováveis das fases do capítulo 2. Cada capítulo novo ganha o seu.
- `.github/workflows/verificar.yml`: esteira com lint e testes.
- `.github/workflows/publicar.yml`: publica uma versão a cada merge na `main`.
- `.github/actions/instalar-godot/action.yml`: instala o Godot nas duas esteiras.
- `export_presets.cfg`: como o Godot exporta para cada sistema.
- `publicacao/`: número da versão, montagem dos três arquivos, licenças e o texto de cada versão.
- `.github/pull_request_template.md`: modelo da descrição de todo pull request.
- `.githooks/prepare-commit-msg` e `.githooks/commit-msg`: barram commit direto na `main` e mensagem fora do padrão. `testes/teste_hooks.gd` confere os dois em repositórios temporários.
- `gdlintrc` e `requirements-lint.txt`: regras e versão do lint.
