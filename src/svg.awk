# svg.awk — grafico.svg desenhado à mão pelo código (determinístico).
# Folha de caderno quadriculado: papel claro, grade azul-clara, margem
# vermelha, curva a tinta azul-escura e anotações a lápis vermelho.
# Curva: log10 de p(n) para n = 0..60 (p cresce rápido demais para
# escala linear; no papel, a gente usa log e anota os valores).

function grafico_svg(    p, n, maxn, x0, x1, y0, y1, i, x, y, pts, s, grade) {
    maxn = 60
    tabela_particoes(maxn, p)
    # área do desenho
    x0 = 84; x1 = 712; y0 = 352; y1 = 84
    s = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"760\" height=\"420\" viewBox=\"0 0 760 420\">\n"
    s = s "  <rect width=\"760\" height=\"420\" fill=\"#fbf8ef\"/>\n"
    # grade do caderno (quadrados de 19px)
    grade = ""
    for (i = 19; i < 760; i += 19)
        grade = grade sprintf("M%d 0V420", i)
    for (i = 19; i < 420; i += 19)
        grade = grade sprintf("M0 %dH760", i)
    s = s "  <path d=\"" grade "\" stroke=\"#c9d8e8\" stroke-width=\"1\"/>\n"
    # margem vermelha do caderno
    s = s "  <line x1=\"56\" y1=\"0\" x2=\"56\" y2=\"420\" stroke=\"#d98c8c\" stroke-width=\"1.5\"/>\n"
    # título como escrito à mão no topo da folha
    s = s "  <text x=\"76\" y=\"40\" fill=\"#1d3557\" font-family=\"Georgia, serif\" font-size=\"21\" font-style=\"italic\">Contar sem enumerar — p(n), as partições de n</text>\n"
    s = s "  <text x=\"76\" y=\"62\" fill=\"#5a6b7d\" font-family=\"Georgia, serif\" font-size=\"13\">escala logarítmica (base 10); cada ponto é um n de 0 a 60</text>\n"
    # eixos a tinta
    s = s sprintf("  <line x1=\"%d\" y1=\"%d\" x2=\"%d\" y2=\"%d\" stroke=\"#1d3557\" stroke-width=\"1.6\"/>\n", x0, y0, x1, y0)
    s = s sprintf("  <line x1=\"%d\" y1=\"%d\" x2=\"%d\" y2=\"%d\" stroke=\"#1d3557\" stroke-width=\"1.6\"/>\n", x0, y0, x0, y1)
    # marcas do eixo y: 10^0 .. 10^6 (p(60) = 966467)
    for (i = 0; i <= 6; i++) {
        y = y0 - (y0 - y1) * i / 7
        s = s sprintf("  <line x1=\"%d\" y1=\"%.1f\" x2=\"%d\" y2=\"%.1f\" stroke=\"#1d3557\" stroke-width=\"1\"/>\n", x0 - 5, y, x0, y)
        s = s sprintf("  <text x=\"%d\" y=\"%.1f\" fill=\"#1d3557\" font-family=\"monospace\" font-size=\"11\" text-anchor=\"end\">10^%d</text>\n", x0 - 9, y + 4, i)
    }
    # marcas do eixo x a cada 10
    for (i = 0; i <= 60; i += 10) {
        x = x0 + (x1 - x0) * i / maxn
        s = s sprintf("  <line x1=\"%.1f\" y1=\"%d\" x2=\"%.1f\" y2=\"%d\" stroke=\"#1d3557\" stroke-width=\"1\"/>\n", x, y0, x, y0 + 5)
        s = s sprintf("  <text x=\"%.1f\" y=\"%d\" fill=\"#1d3557\" font-family=\"monospace\" font-size=\"11\" text-anchor=\"middle\">%d</text>\n", x, y0 + 20, i)
    }
    s = s sprintf("  <text x=\"%d\" y=\"%d\" fill=\"#1d3557\" font-family=\"Georgia, serif\" font-size=\"13\" font-style=\"italic\">n</text>\n", x1 + 8, y0 + 4)
    # a curva
    pts = ""
    for (n = 0; n <= maxn; n++) {
        x = x0 + (x1 - x0) * n / maxn
        y = y0 - (y0 - y1) * (log(p[n]) / log(10)) / 7
        pts = pts sprintf("%.1f,%.1f ", x, y)
    }
    s = s "  <polyline points=\"" pts "\" fill=\"none\" stroke=\"#1d3557\" stroke-width=\"2.2\"/>\n"
    # pontos a lápis vermelho em n = 10, 20, ..., 60, com o valor anotado
    for (n = 10; n <= 60; n += 10) {
        x = x0 + (x1 - x0) * n / maxn
        y = y0 - (y0 - y1) * (log(p[n]) / log(10)) / 7
        s = s sprintf("  <circle cx=\"%.1f\" cy=\"%.1f\" r=\"3.5\" fill=\"#b23a2e\"/>\n", x, y)
        s = s sprintf("  <text x=\"%.1f\" y=\"%.1f\" fill=\"#b23a2e\" font-family=\"monospace\" font-size=\"11.5\">p(%d)=%s</text>\n", \
            x - 18, y - 10, n, p[n])
    }
    # anotação no canto, como quem confere a conta
    s = s "  <text x=\"470\" y=\"120\" fill=\"#b23a2e\" font-family=\"Georgia, serif\" font-size=\"13.5\" font-style=\"italic\">conferido: p(100) = 190569292</text>\n"
    s = s "  <text x=\"470\" y=\"140\" fill=\"#5a6b7d\" font-family=\"Georgia, serif\" font-size=\"12.5\">(DP e pentágonos de Euler concordam)</text>\n"
    s = s "  <text x=\"76\" y=\"404\" fill=\"#5a6b7d\" font-family=\"Georgia, serif\" font-size=\"12\">ARA 357 — Combinatória enumerativa em Awk</text>\n"
    s = s "</svg>\n"
    return s
}
