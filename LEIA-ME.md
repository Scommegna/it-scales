# It Scales!

[English](README.md) · **Português**

Um jogo gratuito e de código aberto que ensina System Design por construção. Coloque as peças, ligue uma à outra, solte o tráfego e descubra se o seu sistema aguenta.

![Menu inicial, com o nome do jogo ao lado de um pequeno sistema animado](imagens/menu_pt.png)

It Scales! é inspirado em *Turing Complete*, que ensina como um computador funciona fazendo você montar um. Aqui, você ajuda Dona Lúcia a manter a loja on-line no ar enquanto ela fica cada vez mais conhecida.

Não é preciso saber programar. Cada componente é explicado primeiro em linguagem simples, com uma comparação do dia a dia. Para quem já entende do assunto, os detalhes técnicos vêm logo abaixo, e as fases mais avançadas pedem mais do que ligar tudo.

## Como se joga

1. **Entenda a situação.** Cada fase tem uma história, o movimento previsto e as metas, como erros, tempo de resposta e custo por mês.
2. **Monte o sistema.** Coloque componentes no quadro e ligue um ao outro com fios.
3. **Rode a simulação.** Acompanhe cada pedido pelos fios e veja onde eles se acumulam.
4. **Ajuste e tente de novo.** Quando algo falha, o jogo explica o que aconteceu e deixa a solução com você.

![Simulação da fase Dia de promoção: o movimento sobe, a fila do servidor enche e os pedidos começam a falhar](imagens/simulacao_pt.gif)

*Dia de promoção, com um servidor só. Bolinhas azuis são leituras e quadrados laranja são escritas. Os cheios estão indo e os vazados estão voltando.*

![Tela de resultado explicando que a fila do servidor encheu e perguntando quantos pedidos chegavam nele](imagens/derrota_pt.png)

### Controles

| Ação | Como fazer |
| --- | --- |
| Adicionar um componente | Clique nele embaixo do quadro ou arraste até o lugar |
| Ligar | Arraste da bolinha à direita de um componente até outro componente |
| Mover | Arraste o componente |
| Apagar um componente ou fio | Clique com o botão direito, ou selecione e aperte Delete |
| Saber o que um componente faz | Clique nele |
| Voltar | Esc |

![Primeira fase, com a história e as metas à esquerda, o quadro no centro e a explicação do servidor à direita](imagens/fase1_pt.png)

## O que já tem no jogo

O jogo está em desenvolvimento. Dois capítulos estão completos, e cada um termina com uma fase que pede tudo o que você aprendeu nele:

- **Capítulo 1, escalabilidade, com dez fases.** Apresenta o servidor, o banco de dados, o balanceador e o cache, um de cada vez.
- **Capítulo 2, tolerância a falhas, com nove fases.** Servidores desligam, a empresa do cartão tropeça e robôs aparecem na porta. Apresenta o vigia (health check), as novas tentativas, o disjuntor (circuit breaker) e o limitador (rate limiter).

O mapa também mostra sete capítulos marcados como "Em construção". Eles são o plano atual e ainda podem mudar: processamento assíncrono, latência, replicação, particionamento, consistência, eventos e trade-offs.

![Mapa de capítulos, com os capítulos 1 e 2 disponíveis e os outros sete em construção](imagens/capitulos_pt.png)

O jogo está em português do Brasil, inglês e espanhol. O idioma é escolhido no menu inicial.

O progresso é salvo sozinho: as fases vencidas ganham um ✓, e cada quadro fica como você deixou.

## Como abrir

### Baixar

| Sistema | Arquivo | Como abrir |
| --- | --- | --- |
| Windows | [It-Scales-Windows.exe](https://github.com/Scommegna/it-scales/releases/latest/download/It-Scales-Windows.exe) | Abra o arquivo. Se aparecer "O Windows protegeu o computador", clique em **Mais informações** e depois em **Executar assim mesmo**. |
| Mac | [It-Scales-macOS.zip](https://github.com/Scommegna/it-scales/releases/latest/download/It-Scales-macOS.zip) | Descompacte e abra o aplicativo. O macOS bloqueia na primeira vez: vá em **Ajustes do Sistema > Privacidade e Segurança**, role a página e clique em **Abrir Mesmo Assim**. |
| Linux | [It-Scales-Linux.AppImage](https://github.com/Scommegna/it-scales/releases/latest/download/It-Scales-Linux.AppImage) | Permita a execução como programa nas propriedades do arquivo e abra. |

Os arquivos de Windows e Linux são para processadores Intel e AMD de 64 bits. O de Mac também funciona nos Apple Silicon. Os avisos aparecem porque o jogo não tem um certificado de assinatura, que é pago. Por isso, baixe só pela [página de versões](https://github.com/Scommegna/it-scales/releases), que também guarda as anteriores.

### A partir do código

Você precisa do [Godot 4.8](https://godotengine.org/download) (versão padrão, sem .NET).

1. Copie este repositório para o seu computador.
2. Abra o Godot, clique em **Importar** e escolha o arquivo `project.godot`.
3. Aperte **F5** para jogar.

Se preferir o terminal, rode na pasta do projeto. O primeiro comando só é necessário na primeira vez:

```bash
godot --headless --path . --import
godot --path .
```

## Para quem programa

O jogo é escrito em GDScript. O código, os comentários e os testes estão em português.

| Onde | O quê |
| --- | --- |
| `scripts/simulacao.gd` | Regras da simulação, sem nada de tela |
| `scripts/catalogo.gd` | Custo, capacidade e textos de cada componente |
| `scripts/fases/` | História, tráfego, metas e dicas de cada fase |
| `scripts/capitulos.gd` | Os capítulos e as fases de cada um |
| `traducoes/` | Textos em inglês e espanhol |
| `testes/` | Testes automatizados, com partidas inteiras de mouse e teclado simulados |

Para rodar todos os testes:

```bash
godot --headless --path . --script res://testes/rodar.gd
```

E o lint (com Python 3.11 ou mais novo):

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-lint.txt
.venv/bin/gdlint scripts testes guia publicacao
```

Os dois também rodam no GitHub Actions em todo pull request para a `main`. Cada merge na `main` que passa por eles publica uma versão nova para os três sistemas.

O [AGENTS.md](AGENTS.md) tem o guia completo dos arquivos, as decisões de design e as convenções de código. Leia antes de mudar o jogo. O [guia visual](GUIA-VISUAL.md) é o design system: quando usar cada cor, tamanho de texto e peça de interface.

### O que a simulação simplifica

- Escritas não apagam o que está no cache.
- O servidor não fica ocupado enquanto espera o banco. Enquanto espera o pagamento, fica, porque esse é um dos assuntos do capítulo 2.
- Repetir uma cobrança nunca cobra o cliente duas vezes.
- Em uma queda, desliga o servidor que mais trabalhou, e ele volta sozinho.
- Custos e capacidades são números de jogo, não preços reais.

## Licença

O jogo usa a [licença MIT](LICENSE), © 2026 Lucas Scommegna. A fonte Inter continua com a licença dela, a [OFL](fontes/LICENCA-Inter.txt).
