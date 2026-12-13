# testes.awk — harness próprio do ARA 357 (sem framework externo).
# Rode com `make test`. Sai com 0 se tudo passar, 1 se algo falhar.
# Valores esperados conferidos contra tabelas clássicas (OEIS).

function verifica(descricao, condicao) {
    total++
    if (!condicao) {
        falhas++
        print "FALHOU: " descricao
    }
}

function igual(descricao, obtido, esperado) {
    verifica(descricao " (obtido=" obtido ", esperado=" esperado ")", \
        (obtido "") == (esperado ""))
}

BEGIN {
    total = 0; falhas = 0

    # partições: tabela e âncoras
    tabela_particoes(20, p)
    igual("p(0)", p[0], 1)
    igual("p(1)", p[1], 1)
    igual("p(5)", p[5], 7)
    igual("p(10)", p[10], 42)
    igual("p(20)", p[20], 627)
    igual("p(50)", particoes_dp(50), 204226)
    igual("p(100) âncora", particoes_dp(100), 190569292)
    igual("p(200)", particoes_dp(200), "3972999029388")
    # pentagonal confere com DP
    for (n = 0; n <= 60; n += 7)
        igual("pentagonal = DP em n=" n, particoes_pentagonal(n), particoes_dp(n))
    igual("pentagonal p(100)", particoes_pentagonal(100), 190569292)
    # partições limitadas: partes <= k  ==  no máximo k partes
    igual("p<=3 partes de 10", particoes_limitadas(10, 3), 14)
    igual("p<=1 de 10", particoes_limitadas(10, 1), 1)
    igual("p<=10 de 10 = p(10)", particoes_limitadas(10, 10), 42)

    # Catalan
    igual("C(0)", catalan(0), 1)
    igual("C(5)", catalan(5), 42)
    igual("C(10) âncora", catalan(10), 16796)
    igual("C(15)", catalan(15), 9694845)
    for (n = 0; n <= 20; n += 4)
        igual("Catalan convolução = fechado n=" n, catalan(n), catalan_fechado(n))

    # binomiais / Pascal
    igual("binom(10,3)", binomial(10, 3), 120)
    igual("binom(52,5) pôquer", binomial(52, 5), 2598960)
    igual("binom(100,50)", binomial(100, 50), "100891344545564193334812497256")
    igual("binom fora do intervalo", binomial(5, 9), 0)
    pascal_linha(6, linha)
    igual("Pascal linha 6 soma 64", linha[0]+linha[1]+linha[2]+linha[3]+linha[4]+linha[5]+linha[6], 64)
    igual("Pascal linha 6 meio", linha[3], 20)

    # Stirling e Bell
    igual("S(5,2)", stirling2(5, 2), 15)
    igual("S(10,3)", stirling2(10, 3), 9330)
    igual("S(10,5)", stirling2(10, 5), 42525)
    igual("S(n,1) = 1", stirling2(9, 1), 1)
    igual("S(n,n) = 1", stirling2(9, 9), 1)
    igual("c(5,2)", stirling1(5, 2), 50)
    igual("c(10,3)", stirling1(10, 3), 1172700)
    igual("c(n,1) = (n-1)!", stirling1(8, 1), 5040)
    # soma_k c(n,k) = n!
    soma = 0
    for (k = 0; k <= 8; k++) soma += stirling1(8, k)
    igual("soma c(8,k) = 8!", soma, 40320)
    igual("B(0)", bell(0), 1)
    igual("B(5)", bell(5), 52)
    igual("B(10) âncora", bell(10), 115975)
    igual("B(15)", bell(15), 1382958545)
    igual("Bell triângulo = Bell soma", bell_triangulo(10, tri10), bell(10))
    bell_triangulo(4, tri)
    igual("triângulo de Bell linha 4", tri[4], "15 20 27 37 52")

    # desarranjos
    igual("!0", desarranjos(0), 1)
    igual("!1", desarranjos(1), 0)
    igual("!5", desarranjos(5), 44)
    igual("!10 âncora", desarranjos(10), 1334961)
    for (n = 0; n <= 12; n++)
        igual("desarranjos dois métodos n=" n, \
            desarranjos(n), desarranjos_recorrencia(n))

    # Euler zigzag
    igual("E(0)", euler_zigzag(0), 1)
    igual("E(4)", euler_zigzag(4), 5)
    igual("E(6)", euler_zigzag(6), 61)
    igual("E(8)", euler_zigzag(8), 1385)
    igual("E(10)", euler_zigzag(10), 50521)

    # Fibonacci e geratrizes
    igual("F(10)", fibonacci(10), 55)
    igual("F(50)", fibonacci(50), 12586269025)
    igual("F(100)", fibonacci(100), "354224848179261915075")
    serie_fibonacci(10, coef)
    igual("série 1/(1-x-x²) coef x^10 = F(11)", coef[10], 89)
    serie_particoes(10, coefp)
    igual("geratriz partições coef x^10", coefp[10], 42)

    # Erdős–Szekeres
    seq[1] = 2; seq[2] = 4; seq[3] = 1; seq[4] = 3
    igual("maior crescente de 2,4,1,3", maior_crescente(seq, 4), 2)
    igual("maior decrescente de 2,4,1,3", maior_decrescente(seq, 4), 2)
    es = erdos_szekeres_3()
    split(es, partes, " ")
    igual("Erdős–Szekeres r=s=3 força bruta", partes[1], "ok")
    igual("contraexemplo n=4", partes[2], "2,4,1,3")

    # web: handler puro (sem socket)
    r = processa_requisicao("GET", "/")
    verifica("GET / é 200", r ~ /^HTTP\/1.1 200/)
    verifica("página menciona ARA 357", index(r, "ARA 357") > 0)
    verifica("página tem formulário", index(r, "id=\"calcular\"") > 0)
    r = processa_requisicao("GET", "/api/valor?seq=particoes&n=100")
    verifica("API p(100)", index(r, "\"valor\":\"190569292\"") > 0)
    r = processa_requisicao("GET", "/api/tabela?seq=catalan&ate=5")
    verifica("API tabela Catalan", index(r, "\"1\",\"1\",\"2\",\"5\",\"14\",\"42\"") > 0)
    r = processa_requisicao("GET", "/api/stirling?n=10&k=3&especie=2")
    verifica("API Stirling", index(r, "\"valor\":\"9330\"") > 0)
    r = processa_requisicao("GET", "/api/valor?seq=particoes&n=9999")
    verifica("API n fora do limite é 400", r ~ /^HTTP\/1.1 400/)
    r = processa_requisicao("GET", "/api/valor?seq=xadrez&n=3")
    verifica("API seq inválida é 400", r ~ /^HTTP\/1.1 400/)
    r = processa_requisicao("GET", "/nao-existe")
    verifica("rota desconhecida é 404", r ~ /^HTTP\/1.1 404/)
    r = processa_requisicao("POST", "/")
    verifica("POST é 405", r ~ /^HTTP\/1.1 405/)
    r = processa_requisicao("GET", "/api/grafico.svg")
    verifica("grafico via API é SVG", index(r, "<svg") > 0)

    # grafico e demo determinísticos
    g = grafico_svg()
    verifica("grafico começa com <svg", substr(g, 1, 4) == "<svg")
    verifica("grafico determinístico", g == grafico_svg())
    commitado = ""
    while ((getline linha_arq < "assets/grafico.svg") > 0)
        commitado = commitado linha_arq "\n"
    close("assets/grafico.svg")
    verifica("assets/grafico.svg é byte a byte o gerador", commitado == g)
    d = demo_texto()
    verifica("demo menciona ARA 357", index(d, "ARA 357") > 0)
    verifica("demo menciona p(100)", index(d, "190569292") > 0)
    verifica("demo determinístico", d == demo_texto())

    printf "%d/%d testes passaram\n", total - falhas, total
    if (falhas > 0) {
        printf "%d falha(s)!\n", falhas
        exit 1
    }
    exit 0
}
