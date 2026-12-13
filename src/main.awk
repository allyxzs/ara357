# Linguagem principal: Awk.
# ARA 357 — Combinatória enumerativa em Awk.
# "Contar sem enumerar."
# Agente da família ARA, de allyxzs. Só gawk --bignum (inteiros exatos).

function ajuda(    s) {
    s = "ARA 357 — Combinatória enumerativa em Awk\n"
    s = s "Uso: ./bin/ara357 <comando> [argumentos]\n"
    s = s "Comandos:\n"
    s = s "  --version              mostra a versão\n"
    s = s "  demo                   demonstração determinística\n"
    s = s "  particoes [n]          p(n), partições de n (padrão 100)\n"
    s = s "  catalan [n]            C(n) de Catalan (padrão 10)\n"
    s = s "  stirling n k [1|2]     Stirling de 1ª/2ª espécie (padrão 2ª)\n"
    s = s "  bell [n]               B(n) de Bell (padrão 10)\n"
    s = s "  desarranjos [n]        !n, permutações sem ponto fixo (padrão 10)\n"
    s = s "  euler [n]              E(n) zigzag, permutações alternadas (padrão 10)\n"
    s = s "  binomial n k           binom(n,k) exato\n"
    s = s "  fibonacci [n]          F(n) por fast doubling (padrão 100)\n"
    s = s "  tabela <seq> [ate]     valores de 0 até ate (padrão 12)\n"
    s = s "  grafico                imprime o grafico.svg\n"
    s = s "  serve [--port 3570]    interface web em 127.0.0.1\n"
    printf "%s", s > "/dev/stderr"
    return 1
}

function inteiro_ou_padrao(texto, padrao) {
    if (texto == "") return padrao
    if (texto !~ /^[0-9]+$/) return -1
    return texto + 0
}

BEGIN {
    comando = ARGV[1]
    if (comando == "--version") {
        print "ARA 357 1.0.0"
        exit 0
    }
    if (comando == "demo") {
        printf "%s", demo_texto()
        exit 0
    }
    if (comando == "grafico") {
        printf "%s", grafico_svg()
        exit 0
    }
    if (comando == "particoes" || comando == "catalan" || comando == "bell" \
        || comando == "desarranjos" || comando == "euler" || comando == "fibonacci") {
        padrao = (comando == "particoes" || comando == "fibonacci") ? 100 : 10
        n = inteiro_ou_padrao(ARGV[2], padrao)
        if (n < 0 || n > sequencia_limite(comando)) exit ajuda()
        printf "%s com n=%d: %s\n", sequencia_nome(comando), n, sequencia_valor(comando, n)
        exit 0
    }
    if (comando == "stirling") {
        n = inteiro_ou_padrao(ARGV[2], -1)
        k = inteiro_ou_padrao(ARGV[3], -1)
        esp = (ARGV[4] == "") ? 2 : ARGV[4] + 0
        if (n < 0 || k < 0 || k > n || n > 200 || (esp != 1 && esp != 2)) exit ajuda()
        printf "Stirling %s espécie S(%d,%d) = %s\n", \
            (esp == 1 ? "1ª" : "2ª"), n, k, \
            (esp == 1 ? stirling1(n, k) : stirling2(n, k))
        exit 0
    }
    if (comando == "binomial") {
        n = inteiro_ou_padrao(ARGV[2], -1)
        k = inteiro_ou_padrao(ARGV[3], -1)
        if (n < 0 || k < 0 || k > n || n > 1000) exit ajuda()
        printf "binom(%d,%d) = %s\n", n, k, binomial(n, k)
        exit 0
    }
    if (comando == "tabela") {
        seq = ARGV[2]
        ate = inteiro_ou_padrao(ARGV[3], 12)
        if (sequencia_limite(seq) < 0 || ate < 0 || ate > 60) exit ajuda()
        printf "%s:", sequencia_nome(seq)
        for (i = 0; i <= ate; i++) printf " %s", sequencia_valor(seq, i)
        printf "\n"
        exit 0
    }
    if (comando == "web-handler") {
        # Uso interno: tools/ouvinte.pl entrega a conexão no stdin.
        # Lê a linha de requisição e os cabeçalhos, responde e sai.
        if ((getline linha < "/dev/stdin") <= 0) exit 0
        while ((getline cab < "/dev/stdin") > 0 && cab != "\r" && cab != "") { }
        split(linha, partes, " ")
        printf "%s", processa_requisicao(partes[1], partes[2])
        exit 0
    }
    exit ajuda()
}
