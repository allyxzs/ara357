# demo.awk — demonstração determinística do ARA 357.

function demo_texto(    s, p, i, linha, coef, tri, es) {
    s = "ARA 357 — Combinatória enumerativa em Awk\n"
    s = s "\"Contar sem enumerar.\"\n\n"

    tabela_particoes(20, p)
    s = s "== Partições inteiras p(n) ==\n"
    s = s "  p(0..10) ="
    for (i = 0; i <= 10; i++) s = s " " p[i]
    s = s "\n"
    s = s sprintf("  p(20) = %s, p(50) = %s\n", p[20], particoes_dp(50))
    s = s sprintf("  p(100) = %s (DP) = %s (pentágonos de Euler)\n", \
        particoes_dp(100), particoes_pentagonal(100))
    s = s sprintf("  partições de 10 com partes <= 3: %s (= com <= 3 partes)\n\n", \
        particoes_limitadas(10, 3))

    s = s "== Catalan, Stirling, Bell ==\n"
    s = s "  Catalan C(0..8) ="
    for (i = 0; i <= 8; i++) s = s " " catalan(i)
    s = s sprintf("\n  C(10) = %s, C(20) = %s\n", catalan(10), catalan_fechado(20))
    s = s sprintf("  S(10,3) = %s, S(10,5) = %s (Stirling 2ª espécie)\n", \
        stirling2(10, 3), stirling2(10, 5))
    s = s sprintf("  c(10,3) = %s (Stirling 1ª espécie, sem sinal)\n", stirling1(10, 3))
    s = s sprintf("  Bell B(10) = %s, B(15) = %s\n\n", bell(10), bell(15))

    s = s "== Desarranjos e Euler zigzag ==\n"
    s = s sprintf("  !10 = %s (inclusão-exclusão) = %s (recorrência)\n", \
        desarranjos(10), desarranjos_recorrencia(10))
    s = s "  Euler zigzag E(0..8) ="
    for (i = 0; i <= 8; i++) s = s " " euler_zigzag(i)
    s = s sprintf("\n  E(10) = %s permutações alternadas\n\n", euler_zigzag(10))

    s = s "== Pascal, Fibonacci, geratrizes ==\n"
    pascal_linha(8, linha)
    s = s "  linha 8 de Pascal:"
    for (i = 0; i <= 8; i++) s = s " " linha[i]
    s = s sprintf("\n  binom(100,50) = %s\n", binomial(100, 50))
    s = s sprintf("  F(100) = %s (fast doubling)\n", fibonacci(100))
    serie_fibonacci(8, coef)
    s = s "  1/(1-x-x²) ="
    for (i = 0; i <= 8; i++) s = s " " coef[i] (i < 8 ? " +" : " + ...")
    s = s "\n\n"

    s = s "== Triângulo de Bell (Aitken) ==\n"
    bell_triangulo(5, tri)
    for (i = 0; i <= 5; i++) s = s "  " tri[i] "\n"
    s = s "\n"

    es = erdos_szekeres_3()
    split(es, partes, " ")
    s = s "== Erdős–Szekeres (casa dos pombos) ==\n"
    s = s "  toda permutação de 1..5 tem subsequência monótona de tamanho 3: " \
        (partes[1] == "ok" ? "sim (120 permutações conferidas)" : "NÃO") "\n"
    s = s "  e 1..4 não basta: " partes[2] " evita monótona de tamanho 3\n"
    return s
}
