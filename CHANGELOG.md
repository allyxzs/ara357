# Changelog

## 1.0.0 — 2026-12-13

- Lançamento inicial do ARA 357, agente de combinatória enumerativa
  em Awk (gawk --bignum, inteiros exatos de precisão arbitrária).
- Partições inteiras por DP e pelo teorema pentagonal de Euler,
  conferidos um contra o outro; p(100) = 190569292.
- Catalan (convolução e fórmula fechada), Stirling de 1ª e 2ª
  espécie, Bell (soma e triângulo de Aitken), desarranjos
  (inclusão-exclusão e recorrência), Euler zigzag (Entringer),
  binomiais exatos, Fibonacci por fast doubling e séries de
  funções geratrizes.
- Erdős–Szekeres para r = s = 3 conferido por força bruta nas
  120 permutações de 1..5.
- CLI, demo determinístico e interface web local em folha de
  caderno quadriculado, com formulário que consulta a API JSON.
  O handler HTTP é Awk; o ouvinte TCP é um Perl mínimo preso ao
  127.0.0.1, porque o socket do gawk só escuta em 0.0.0.0.
