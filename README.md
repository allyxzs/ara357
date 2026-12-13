<p align="center">
  <img src="assets/logo.svg" alt="Logo do ARA 357: triângulo de Pascal numa folha quadriculada" width="180">
</p>

<h1 align="center">ARA 357 — Combinatória enumerativa em Awk</h1>

<p align="center"><em>"Contar sem enumerar."</em></p>

<p align="center">
  <img src="assets/print.png" alt="Demo do ARA 357 escrito numa folha de caderno quadriculado" width="820">
</p>

<p align="center">
  <img src="assets/demo.gif" alt="Animação do demo do ARA 357" width="820">
</p>

Agente de **combinatória enumerativa** da família ARA, de **allyxzs**,
escrito em **Awk** (GNU Awk, `gawk --bignum`) — sem bibliotecas,
com harness de testes próprio.

Contar sem enumerar é o truque central da combinatória: em vez de
listar os objetos, acha-se uma recorrência, uma função geratriz ou
um argumento de casa dos pombos — e o número sai exato, mesmo
quando listar seria impossível. Aqui tudo é **inteiro exato** de
precisão arbitrária, e nenhuma divisão entra nas contas das
sequências: só somas e produtos, do jeito que se confere no papel.

## O que ele calcula

- **Partições inteiras p(n)** por dois caminhos independentes: DP de
  moedas e o teorema pentagonal de Euler
  `p(n) = p(n-1) + p(n-2) - p(n-5) - p(n-7) + ...`. Os dois
  concordam, inclusive em **p(100) = 190569292** e
  p(200) = 3972999029388. Também partições com partes limitadas
  (que equivalem, por conjugação do diagrama de Ferrers, a
  partições com número de partes limitado).
- **Catalan** pela recorrência de convolução e pela fórmula fechada
  `binom(2n,n) - binom(2n,n+1)`: **C(10) = 16796**, C(20) = 6564120420.
- **Stirling de 1ª e 2ª espécie** (ciclos de permutações; partições
  de conjuntos em blocos) e **Bell** pela soma e pelo triângulo de
  Aitken: **B(10) = 115975**, S(10,5) = 42525, c(10,3) = 1172700.
- **Desarranjos !n** por inclusão-exclusão e pela recorrência
  `!n = (n-1)(!(n-1) + !(n-2))`: **!10 = 1334961** — nenhuma carta
  no envelope certo.
- **Euler zigzag E(n)**, as permutações alternadas, pelo triângulo
  de Entringer: E(10) = 50521.
- **Binomiais exatos** pelo triângulo de Pascal (só somas):
  binom(100,50) = 100891344545564193334812497256.
- **Fibonacci por fast doubling**: F(100) = 354224848179261915075.
- **Funções geratrizes** como séries truncadas: os coeficientes de
  `1/(1-x-x²)` e de `prod 1/(1-x^k)` (a geratriz das partições).
- **Erdős–Szekeres** no caso r = s = 3, conferido por força bruta:
  toda permutação de 1..5 tem subsequência monótona de tamanho 3
  (120 permutações), e 2,4,1,3 mostra que 1..4 não basta — o
  limite `(r-1)(s-1)+1` é exato.

<p align="center">
  <img src="assets/grafico.svg" alt="Curva de log p(n) desenhada à tinta na folha quadriculada" width="760">
</p>

## Demonstração

```
$ ./bin/ara357 demo
ARA 357 — Combinatória enumerativa em Awk
"Contar sem enumerar."

== Partições inteiras p(n) ==
  p(0..10) = 1 1 2 3 5 7 11 15 22 30 42
  p(20) = 627, p(50) = 204226
  p(100) = 190569292 (DP) = 190569292 (pentágonos de Euler)
  partições de 10 com partes <= 3: 14 (= com <= 3 partes)

== Catalan, Stirling, Bell ==
  Catalan C(0..8) = 1 1 2 5 14 42 132 429 1430
  C(10) = 16796, C(20) = 6564120420
  S(10,3) = 9330, S(10,5) = 42525 (Stirling 2ª espécie)
  c(10,3) = 1172700 (Stirling 1ª espécie, sem sinal)
  Bell B(10) = 115975, B(15) = 1382958545

== Desarranjos e Euler zigzag ==
  !10 = 1334961 (inclusão-exclusão) = 1334961 (recorrência)
  Euler zigzag E(0..8) = 1 1 1 2 5 16 61 272 1385
  E(10) = 50521 permutações alternadas

== Pascal, Fibonacci, geratrizes ==
  linha 8 de Pascal: 1 8 28 56 70 56 28 8 1
  binom(100,50) = 100891344545564193334812497256
  F(100) = 354224848179261915075 (fast doubling)
  1/(1-x-x²) = 1 + 1 + 2 + 3 + 5 + 8 + 13 + 21 + 34 + ...

== Triângulo de Bell (Aitken) ==
  1
  1 2
  2 3 5
  5 7 10 15
  15 20 27 37 52
  52 67 87 114 151 203

== Erdős–Szekeres (casa dos pombos) ==
  toda permutação de 1..5 tem subsequência monótona de tamanho 3: sim (120 permutações conferidas)
  e 1..4 não basta: 2,4,1,3 evita monótona de tamanho 3
```

## Comandos

```
./bin/ara357 --version        # ARA 357 1.0.0
./bin/ara357 demo             # demonstração completa
./bin/ara357 particoes 100    # p(100)
./bin/ara357 catalan 20       # C(20)
./bin/ara357 stirling 10 3    # S(10,3); com 1 no fim, 1ª espécie
./bin/ara357 bell 15          # B(15)
./bin/ara357 desarranjos 10   # !10
./bin/ara357 euler 10         # E(10) zigzag
./bin/ara357 binomial 100 50  # binom(100,50)
./bin/ara357 fibonacci 100    # F(100)
./bin/ara357 tabela catalan 12
./bin/ara357 serve            # web local em http://127.0.0.1:3570/
```

## Interface web

`./bin/ara357 serve [--port 3570]` sobe a página do caderno em
**127.0.0.1**: folha quadriculada clara, margem vermelha, tinta
azul-escura e anotações a lápis vermelho — papel e tinta, sem
efeito nenhum. Tem formulário (sequência + n) que consulta a API e
mostra o valor e a tabela dos primeiros termos, o gráfico de
log p(n) e as anotações com as recorrências.

- `/` — a folha, com o formulário;
- `/api/valor?seq=particoes&n=100` — um valor
  (`seq`: particoes, catalan, bell, desarranjos, euler, fibonacci);
- `/api/tabela?seq=catalan&ate=15` — os valores de 0 até `ate`;
- `/api/stirling?n=10&k=3&especie=2` — Stirling de 1ª ou 2ª espécie;
- `/api/grafico.svg` — o gráfico acima.

Inteiros grandes voltam como texto no JSON, para não perder dígito
nenhum. Parâmetros inválidos respondem **400**, rotas desconhecidas
**404** e métodos diferentes de GET **405**.

Uma nota honesta sobre o servidor: o socket do gawk (`/inet/tcp`)
só escuta em `0.0.0.0` e não permite restringir ao loopback
(verificado). Para a página ficar só em 127.0.0.1, quem escuta a
porta é um ouvinte Perl mínimo (`tools/ouvinte.pl`, só módulos
core), que entrega cada conexão ao handler HTTP — esse sim,
100% Awk (`src/web.awk`).

## Como rodar

Requer o **gawk** (GNU Awk) e, para a interface web, o **perl**:

```
sudo apt-get install -y gawk perl
./bin/ara357 demo
make test      # roda os testes
make grafico   # regenera assets/grafico.svg
```

O lançador chama `gawk --bignum` (inteiros de precisão arbitrária
via MPFR/MP) com `LC_ALL=C`, para os bytes saírem determinísticos
em qualquer locale.

## Estrutura

```
bin/ara357              lançador (gawk --bignum; serve via ouvinte)
src/combinatoria.awk    núcleo: partições, Catalan, Stirling, Bell...
src/demo.awk            demonstração determinística
src/web.awk             página do caderno e API JSON (handler HTTP)
src/svg.awk             grafico.svg desenhado pelo código
src/main.awk            ponto de entrada e CLI
tests/testes.awk        harness próprio de testes
tools/ouvinte.pl        ouvinte TCP mínimo preso ao 127.0.0.1
tools/make_gifs.py      gera assets/demo.gif e assets/print.png
assets/                 logo.svg, grafico.svg, demo.gif, print.png
```

## Licença

MIT — veja [LICENSE](LICENSE). Projeto de **allyxzs**, família ARA.
