# combinatoria.awk — núcleo do ARA 357 (combinatória enumerativa).
# Tudo é inteiro exato: rode com gawk --bignum (o lançador faz isso).
# Nenhuma divisão é usada nas sequências — só somas e produtos —,
# para o resultado ser exato em qualquer tamanho.

# ---------- partições inteiras p(n) ----------

# DP clássica: p[n] = nº de partições de n (ordem não importa).
# moeda de 1..n, troco sem ordem: dp[s] += dp[s - moeda].
function particoes_dp(n,    dp, moeda, s) {
    dp[0] = 1
    for (moeda = 1; moeda <= n; moeda++)
        for (s = moeda; s <= n; s++)
            dp[s] += dp[s - moeda]
    return dp[n]
}

# Tabela p(0..n) de uma vez (para demo, web e gráfico).
function tabela_particoes(n, p,    moeda, s) {
    p[0] = 1
    for (s = 1; s <= n; s++) p[s] = 0
    for (moeda = 1; moeda <= n; moeda++)
        for (s = moeda; s <= n; s++)
            p[s] += p[s - moeda]
}

# Teorema pentagonal de Euler:
# p(n) = p(n-1) + p(n-2) - p(n-5) - p(n-7) + p(n-12) + ...
# com os números pentagonais generalizados k(3k-1)/2 e k(3k+1)/2.
function particoes_pentagonal(n,    p, i, k, g1, g2, sinal) {
    p[0] = 1
    for (i = 1; i <= n; i++) {
        p[i] = 0
        sinal = 1
        for (k = 1; ; k++) {
            g1 = k * (3 * k - 1) / 2
            g2 = k * (3 * k + 1) / 2
            if (g1 > i && g2 > i) break
            if (g1 <= i) p[i] += sinal * p[i - g1]
            if (g2 <= i) p[i] += sinal * p[i - g2]
            sinal = -sinal
        }
    }
    return p[n]
}

# Partições de n com partes <= k (equivalem a partições com <= k partes).
function particoes_limitadas(n, k,    dp, moeda, s) {
    dp[0] = 1
    for (moeda = 1; moeda <= k; moeda++)
        for (s = moeda; s <= n; s++)
            dp[s] += dp[s - moeda]
    return dp[n]
}

# ---------- Catalan ----------

# C(n) pela recorrência de convolução C(n+1) = soma C(i) C(n-i).
function catalan(n,    c, i, j) {
    c[0] = 1
    for (i = 1; i <= n; i++) {
        c[i] = 0
        for (j = 0; j < i; j++)
            c[i] += c[j] * c[i - 1 - j]
    }
    return c[n]
}

# C(n) pela fórmula fechada binom(2n,n) - binom(2n,n+1) (sem divisão).
function catalan_fechado(n) {
    return binomial(2 * n, n) - binomial(2 * n, n + 1)
}

# ---------- binomiais (triângulo de Pascal, só somas) ----------

function binomial(n, k,    linha, i, j) {
    if (k < 0 || k > n) return 0
    if (k > n - k) k = n - k
    linha[0] = 1
    for (i = 1; i <= n; i++) {
        linha[i] = 1
        for (j = i - 1; j >= 1; j--)
            linha[j] += linha[j - 1]
    }
    return linha[k]
}

# Linha n do triângulo de Pascal em linha[0..n].
function pascal_linha(n, linha,    i, j) {
    linha[0] = 1
    for (i = 1; i <= n; i++) {
        linha[i] = 1
        for (j = i - 1; j >= 1; j--)
            linha[j] += linha[j - 1]
    }
}

# ---------- Stirling e Bell ----------

# S(n,k): partições de n elementos em k blocos não vazios.
# S(n,k) = k S(n-1,k) + S(n-1,k-1).
function stirling2(n, k,    s, i, j) {
    if (k < 0 || k > n) return 0
    s[0, 0] = 1
    for (i = 1; i <= n; i++) {
        s[i, 0] = 0
        for (j = 1; j <= i && j <= k; j++)
            s[i, j] = j * s[i - 1, j] + s[i - 1, j - 1]
    }
    return s[n, k]
}

# c(n,k) sem sinal (1ª espécie): permutações de n com k ciclos.
# c(n,k) = (n-1) c(n-1,k) + c(n-1,k-1).
function stirling1(n, k,    s, i, j) {
    if (k < 0 || k > n) return 0
    s[0, 0] = 1
    for (i = 1; i <= n; i++) {
        s[i, 0] = 0
        for (j = 1; j <= i && j <= k; j++)
            s[i, j] = (i - 1) * s[i - 1, j] + s[i - 1, j - 1]
    }
    return s[n, k]
}

# Bell B(n) = soma_k S(n,k): todas as partições de um conjunto.
function bell(n,    soma, k) {
    soma = 0
    for (k = 0; k <= n; k++) soma += stirling2(n, k)
    return soma
}

# Triângulo de Bell (Aitken): cada linha começa com o fim da anterior
# e cada termo é a soma do vizinho de cima com o da esquerda.
# Devolve B(n) e, se triangulo for dado, preenche as linhas em texto.
function bell_triangulo(n, triangulo,    linha, anterior, i, j, texto) {
    anterior[0] = 1
    triangulo[0] = "1"
    for (i = 1; i <= n; i++) {
        linha[0] = anterior[i - 1]
        for (j = 1; j <= i; j++)
            linha[j] = linha[j - 1] + anterior[j - 1]
        texto = linha[0]
        for (j = 1; j <= i; j++) texto = texto " " linha[j]
        triangulo[i] = texto
        for (j = 0; j <= i; j++) anterior[j] = linha[j]
    }
    return anterior[0]
}

# ---------- desarranjos (derangements) ----------

# !n por inclusão-exclusão: soma_{i=0}^n (-1)^i n! / i!
# calculado como soma alternada de binom(n,i) (n-i)! — sem divisão.
function desarranjos(n,    soma, i, sinal) {
    soma = 0
    sinal = 1
    for (i = 0; i <= n; i++) {
        soma += sinal * binomial(n, i) * fatorial(n - i)
        sinal = -sinal
    }
    return soma
}

# !n pela recorrência !n = (n-1)(!(n-1) + !(n-2)).
function desarranjos_recorrencia(n,    a, b, i, t) {
    if (n == 0) return 1
    if (n == 1) return 0
    a = 1; b = 0
    for (i = 2; i <= n; i++) {
        t = (i - 1) * (b + a)
        a = b; b = t
    }
    return b
}

function fatorial(n,    f, i) {
    f = 1
    for (i = 2; i <= n; i++) f *= i
    return f
}

# ---------- Euler zigzag (secante/tangente) ----------

# E(n): permutações alternadas (sobe-desce) de 1..n, via
# triângulo de Entringer (só somas, linhas alternando o sentido).
function euler_zigzag(n,    e, i, j) {
    # e[i, j] com 0 <= j <= i; linha i da direita para a esquerda
    e[0, 0] = 1
    for (i = 1; i <= n; i++) {
        e[i, i] = 0
        for (j = i - 1; j >= 0; j--)
            e[i, j] = e[i, j + 1] + e[i - 1, i - 1 - j]
    }
    return e[n, 0]
}

# ---------- Fibonacci ----------

# Fast doubling: devolve F(n) com F(0)=0, F(1)=1, em O(log n) produtos.
function fibonacci(n,    a, b, bit, c, d, t) {
    a = 0; b = 1
    # maior potência de 2 <= n (n pequeno o bastante para o laço)
    bit = 1
    while (bit * 2 <= n) bit *= 2
    while (bit >= 1) {
        c = a * (2 * b - a)       # F(2k)
        d = a * a + b * b         # F(2k+1)
        if (int(n / bit) % 2 == 1) {
            a = d
            b = c + d
        } else {
            a = c
            b = d
        }
        bit = int(bit / 2)
    }
    return a
}

# ---------- funções geratrizes (séries truncadas) ----------

# Coeficientes de 1/(1-x-x²) até x^n: são F(1), F(2), ... por
# convolução com o denominador (recorrência linear de ordem 2).
function serie_fibonacci(n, coef,    i) {
    coef[0] = 1
    if (n >= 1) coef[1] = 1
    for (i = 2; i <= n; i++)
        coef[i] = coef[i - 1] + coef[i - 2]
}

# Coeficientes de prod_{k>=1} 1/(1-x^k) até x^n: são p(0..n).
# É a função geratriz das partições — o DP de moedas é a expansão.
function serie_particoes(n, coef) {
    tabela_particoes(n, coef)
}

# ---------- Erdős–Szekeres (casa dos pombos) ----------

# Maior subsequência crescente (estrita) — DP O(n²), n pequeno.
function maior_crescente(seq, n,    dp, i, j, melhor) {
    melhor = 0
    for (i = 1; i <= n; i++) {
        dp[i] = 1
        for (j = 1; j < i; j++)
            if (seq[j] < seq[i] && dp[j] + 1 > dp[i]) dp[i] = dp[j] + 1
        if (dp[i] > melhor) melhor = dp[i]
    }
    return melhor
}

function maior_decrescente(seq, n,    dp, i, j, melhor) {
    melhor = 0
    for (i = 1; i <= n; i++) {
        dp[i] = 1
        for (j = 1; j < i; j++)
            if (seq[j] > seq[i] && dp[j] + 1 > dp[i]) dp[i] = dp[j] + 1
        if (dp[i] > melhor) melhor = dp[i]
    }
    return melhor
}

# Confere Erdős–Szekeres para r=s=3 por força bruta: toda permutação
# de 1..5 tem subsequência monótona de tamanho 3, e existe permutação
# de 1..4 sem (o limite (r-1)(s-1)+1 = 5 é exato).
# Devolve "ok5 contraexemplo4" como texto.
function erdos_szekeres_3(    perm, usados, total, ruins, exemplo) {
    es_total = 0; es_ruins = 0
    es_gera(perm, usados, 1, 5)
    exemplo = es_exemplo4()
    return (es_ruins == 0 ? "ok" : "falhou") " " exemplo
}

function es_gera(perm, usados, pos, n,    v) {
    if (pos > n) {
        es_total++
        if (maior_crescente(perm, n) < 3 && maior_decrescente(perm, n) < 3)
            es_ruins++
        return
    }
    for (v = 1; v <= n; v++) {
        if (usados[v]) continue
        usados[v] = 1
        perm[pos] = v
        es_gera(perm, usados, pos + 1, n)
        usados[v] = 0
    }
}

# Um contraexemplo para n=4: 2 4 1 3 (monótonas de tamanho no máx. 2).
function es_exemplo4(    seq) {
    seq[1] = 2; seq[2] = 4; seq[3] = 1; seq[4] = 3
    if (maior_crescente(seq, 4) <= 2 && maior_decrescente(seq, 4) <= 2)
        return "2,4,1,3"
    return "nenhum"
}
