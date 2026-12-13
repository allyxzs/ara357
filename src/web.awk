# web.awk — página e API do ARA 357.
# O handler HTTP é 100% Awk: recebe método e alvo, devolve a resposta
# inteira como texto. Quem escuta o socket é tools/ouvinte.pl, preso
# ao 127.0.0.1, porque o socket do gawk (/inet/tcp) só escuta em
# 0.0.0.0 e não aceita restringir ao loopback (verificado).
#
# A página imita uma folha de caderno quadriculado: papel claro,
# grade azul-clara, margem vermelha, tinta azul-escura, lápis
# vermelho nas anotações, serifada nos títulos e mono nos números.
# Sem gradiente decorativo, sem sombra, sem vidro: papel e tinta.

function sequencia_valor(seq, n) {
    if (seq == "particoes") return particoes_dp(n)
    if (seq == "catalan") return catalan(n)
    if (seq == "bell") return bell(n)
    if (seq == "desarranjos") return desarranjos_recorrencia(n)
    if (seq == "euler") return euler_zigzag(n)
    if (seq == "fibonacci") return fibonacci(n)
    return ""
}

function sequencia_limite(seq) {
    if (seq == "particoes") return 500
    if (seq == "catalan") return 200
    if (seq == "bell") return 60
    if (seq == "desarranjos") return 200
    if (seq == "euler") return 60
    if (seq == "fibonacci") return 1000
    return -1
}

function sequencia_nome(seq) {
    if (seq == "particoes") return "partições p(n)"
    if (seq == "catalan") return "Catalan C(n)"
    if (seq == "bell") return "Bell B(n)"
    if (seq == "desarranjos") return "desarranjos !n"
    if (seq == "euler") return "Euler zigzag E(n)"
    if (seq == "fibonacci") return "Fibonacci F(n)"
    return seq
}

function parametro(query, nome,    partes, i, kv) {
    split(query, partes, "&")
    for (i in partes) {
        split(partes[i], kv, "=")
        if (kv[1] == nome) return kv[2]
    }
    return ""
}

function inteiro_valido(texto) {
    return texto ~ /^-?[0-9]+$/
}

function resposta(codigo, tipo, corpo,    status) {
    status = "OK"
    if (codigo == 400) status = "Bad Request"
    else if (codigo == 404) status = "Not Found"
    else if (codigo == 405) status = "Method Not Allowed"
    return sprintf("HTTP/1.1 %d %s\r\nContent-Type: %s\r\nContent-Length: %d\r\nConnection: close\r\n\r\n%s", \
        codigo, status, tipo, length(corpo), corpo)
}

function json_erro(codigo, mensagem) {
    return resposta(codigo, "application/json; charset=utf-8", \
        "{\"erro\":\"" mensagem "\"}\n")
}

# Núcleo do servidor: método + alvo -> resposta HTTP completa.
function processa_requisicao(metodo, alvo,    q, caminho, query, seq, n, k, esp, limite, i, valores, corpo) {
    if (metodo != "GET")
        return json_erro(405, "método não permitido")
    q = index(alvo, "?")
    if (q > 0) {
        caminho = substr(alvo, 1, q - 1)
        query = substr(alvo, q + 1)
    } else {
        caminho = alvo
        query = ""
    }
    if (caminho == "/")
        return resposta(200, "text/html; charset=utf-8", pagina_inicial())
    if (caminho == "/api/grafico.svg")
        return resposta(200, "image/svg+xml; charset=utf-8", grafico_svg())
    if (caminho == "/api/valor" || caminho == "/api/tabela") {
        seq = parametro(query, "seq")
        limite = sequencia_limite(seq)
        if (limite < 0)
            return json_erro(400, "seq deve ser particoes|catalan|bell|desarranjos|euler|fibonacci")
        if (caminho == "/api/valor") {
            n = parametro(query, "n")
            if (!inteiro_valido(n) || n + 0 < 0 || n + 0 > limite)
                return json_erro(400, "n deve ser inteiro entre 0 e " limite)
            corpo = sprintf("{\"seq\":\"%s\",\"nome\":\"%s\",\"n\":%d,\"valor\":\"%s\"}\n", \
                seq, sequencia_nome(seq), n, sequencia_valor(seq, n + 0))
            return resposta(200, "application/json; charset=utf-8", corpo)
        }
        n = parametro(query, "ate")
        if (!inteiro_valido(n) || n + 0 < 0 || n + 0 > 60)
            return json_erro(400, "ate deve ser inteiro entre 0 e 60")
        valores = ""
        for (i = 0; i <= n + 0; i++)
            valores = valores (i ? "," : "") "\"" sequencia_valor(seq, i) "\""
        corpo = sprintf("{\"seq\":\"%s\",\"nome\":\"%s\",\"valores\":[%s]}\n", \
            seq, sequencia_nome(seq), valores)
        return resposta(200, "application/json; charset=utf-8", corpo)
    }
    if (caminho == "/api/stirling") {
        n = parametro(query, "n")
        k = parametro(query, "k")
        esp = parametro(query, "especie")
        if (esp == "") esp = "2"
        if (!inteiro_valido(n) || !inteiro_valido(k) \
            || n + 0 < 0 || n + 0 > 100 || k + 0 < 0 || k + 0 > n + 0 \
            || (esp != "1" && esp != "2"))
            return json_erro(400, "use ?n=<0..100>&k=<0..n>&especie=<1|2>")
        corpo = sprintf("{\"especie\":%d,\"n\":%d,\"k\":%d,\"valor\":\"%s\"}\n", \
            esp, n, k, (esp == "1" ? stirling1(n + 0, k + 0) : stirling2(n + 0, k + 0)))
        return resposta(200, "application/json; charset=utf-8", corpo)
    }
    return json_erro(404, "rota não encontrada: " caminho)
}

function pagina_inicial(    s) {
    s = "<!DOCTYPE html>\n"
    s = s "<html lang=\"pt-BR\">\n<head><meta charset=\"utf-8\">\n"
    s = s "<title>ARA 357 — Combinatória enumerativa</title>\n"
    s = s "<style>\n"
    s = s "body{margin:0;background:#f3eedd;color:#1d3557;font-family:Georgia,'Times New Roman',serif}\n"
    s = s ".folha{max-width:880px;margin:28px auto 48px;background:#fbf8ef;border:1px solid #d8cfb4;padding:34px 44px 40px 76px;position:relative;background-image:linear-gradient(#c9d8e8 1px,transparent 1px),linear-gradient(90deg,#c9d8e8 1px,transparent 1px);background-size:19px 19px}\n"
    s = s ".folha:before{content:'';position:absolute;top:0;bottom:0;left:56px;border-left:1.5px solid #d98c8c}\n"
    s = s "h1{font-size:30px;margin:0 0 2px;font-weight:normal}\n"
    s = s ".slogan{font-style:italic;color:#b23a2e;margin:0 0 18px;font-size:17px}\n"
    s = s "h2{font-size:19px;margin:30px 0 8px;font-weight:normal;border-bottom:1px solid #1d3557;padding-bottom:3px}\n"
    s = s "p{line-height:1.55;margin:8px 0}\n"
    s = s ".mono,td,th,input,select,button{font-family:'DejaVu Sans Mono',monospace}\n"
    s = s "table{border-collapse:collapse;margin:10px 0;background:rgba(251,248,239,.85)}\n"
    s = s "th,td{border-top:1px solid #9db4cc;border-bottom:1px solid #9db4cc;padding:4px 12px;text-align:right;font-size:14px}\n"
    s = s "th{font-weight:normal;color:#5a6b7d}\n"
    s = s "label{font-size:15px;margin-right:8px}\n"
    s = s "input,select{font-size:15px;padding:4px 6px;border:1px solid #1d3557;background:#fffdf6;color:#1d3557}\n"
    s = s "input{width:90px}\n"
    s = s "button{font-size:15px;padding:5px 16px;border:1.5px solid #1d3557;background:#1d3557;color:#fbf8ef;cursor:pointer}\n"
    s = s "button:active{background:#b23a2e;border-color:#b23a2e}\n"
    s = s ".resultado{font-size:17px;margin:14px 0;min-height:26px}\n"
    s = s ".resultado b{color:#b23a2e;font-weight:normal}\n"
    s = s ".nota{color:#5a6b7d;font-size:14.5px}\n"
    s = s ".formula{font-family:'DejaVu Sans Mono',monospace;font-size:14px;margin:6px 0 6px 18px}\n"
    s = s "img.grafico{max-width:100%;border:1px solid #d8cfb4}\n"
    s = s ".rodape{margin-top:36px;color:#5a6b7d;font-size:13.5px;border-top:1px solid #9db4cc;padding-top:8px}\n"
    s = s "</style></head>\n<body>\n<div class=\"folha\">\n"
    s = s "<h1>ARA 357 — Combinatória enumerativa</h1>\n"
    s = s "<p class=\"slogan\">\"Contar sem enumerar.\"</p>\n"
    s = s "<p>Partições, Catalan, Stirling, Bell, desarranjos e Euler zigzag, "
    s = s "calculados em <b>Awk</b> com inteiros exatos de precisão arbitrária "
    s = s "(gawk --bignum). Nenhuma divisão entra nas contas: só somas e "
    s = s "produtos, do jeito que se confere no papel.</p>\n"

    s = s "<h2>Calcular um valor</h2>\n"
    s = s "<p><label for=\"seq\">sequência</label>"
    s = s "<select id=\"seq\">"
    s = s "<option value=\"particoes\">partições p(n)</option>"
    s = s "<option value=\"catalan\">Catalan C(n)</option>"
    s = s "<option value=\"bell\">Bell B(n)</option>"
    s = s "<option value=\"desarranjos\">desarranjos !n</option>"
    s = s "<option value=\"euler\">Euler zigzag E(n)</option>"
    s = s "<option value=\"fibonacci\">Fibonacci F(n)</option>"
    s = s "</select> "
    s = s "<label for=\"n\">n =</label><input id=\"n\" type=\"number\" value=\"100\" min=\"0\"> "
    s = s "<button id=\"calcular\" type=\"button\">calcular</button></p>\n"
    s = s "<p class=\"resultado\" id=\"resultado\">p(100) = <b>190569292</b> — tente outro n.</p>\n"
    s = s "<div id=\"tabela\"></div>\n"

    s = s "<h2>O gráfico da folha</h2>\n"
    s = s "<p><img class=\"grafico\" src=\"/api/grafico.svg\" alt=\"Curva de log p(n) desenhada na folha quadriculada\"></p>\n"
    s = s "<p class=\"nota\">p(n) cresce depressa demais para escala linear; "
    s = s "em log<sub>10</sub> a curva quase vira reta — é o crescimento "
    s = s "subexponencial que Hardy e Ramanujan descreveram.</p>\n"

    s = s "<h2>Anotações</h2>\n"
    s = s "<p class=\"formula\">p(n) = p(n-1) + p(n-2) - p(n-5) - p(n-7) + ... (pentágonos de Euler)</p>\n"
    s = s "<p class=\"formula\">C(n+1) = C(0)C(n) + C(1)C(n-1) + ... + C(n)C(0)</p>\n"
    s = s "<p class=\"formula\">S(n,k) = k·S(n-1,k) + S(n-1,k-1);&nbsp; B(n) = soma de S(n,k)</p>\n"
    s = s "<p class=\"formula\">!n = (n-1)(!(n-1) + !(n-2))&nbsp; (nenhuma carta no envelope certo)</p>\n"
    s = s "<p>Valores para conferir de cabeça: C(10) = 16796, B(10) = 115975, "
    s = s "!10 = 1334961, E(10) = 50521.</p>\n"

    s = s "<h2>API</h2>\n"
    s = s "<p class=\"formula\">/api/valor?seq=particoes&amp;n=100</p>\n"
    s = s "<p class=\"formula\">/api/tabela?seq=catalan&amp;ate=15</p>\n"
    s = s "<p class=\"formula\">/api/stirling?n=10&amp;k=3&amp;especie=2</p>\n"
    s = s "<p class=\"formula\">/api/grafico.svg</p>\n"
    s = s "<p class=\"nota\">Inteiros grandes voltam como texto no JSON, "
    s = s "para não perder dígito nenhum no caminho.</p>\n"

    s = s "<p class=\"rodape\">ARA 357, da família ARA de allyxzs. "
    s = s "Servidor local em 127.0.0.1, handler HTTP em Awk.</p>\n"
    s = s "</div>\n<script>\n"
    s = s "var seq=document.getElementById('seq'),n=document.getElementById('n');\n"
    s = s "var resultado=document.getElementById('resultado'),tabela=document.getElementById('tabela');\n"
    s = s "function desenhaTabela(dados){\n"
    s = s "  var html='<table><tr><th>n</th>';\n"
    s = s "  for(var i=0;i<dados.valores.length;i++)html+='<th>'+i+'</th>';\n"
    s = s "  html+='</tr><tr><td>'+dados.nome+'</td>';\n"
    s = s "  for(var i=0;i<dados.valores.length;i++)html+='<td>'+dados.valores[i]+'</td>';\n"
    s = s "  tabela.innerHTML=html+'</tr></table>';\n"
    s = s "}\n"
    s = s "function atualiza(){\n"
    s = s "  fetch('/api/valor?seq='+seq.value+'&n='+n.value).then(function(r){return r.json()}).then(function(d){\n"
    s = s "    if(d.erro){resultado.innerHTML='anotação a lápis: '+d.erro;return;}\n"
    s = s "    resultado.innerHTML=d.nome.split(' ')[0]+'('+d.n+') = <b>'+d.valor+'</b>';\n"
    s = s "  });\n"
    s = s "  fetch('/api/tabela?seq='+seq.value+'&ate=12').then(function(r){return r.json()}).then(desenhaTabela);\n"
    s = s "}\n"
    s = s "document.getElementById('calcular').addEventListener('click',atualiza);\n"
    s = s "seq.addEventListener('change',atualiza);\n"
    s = s "atualiza();\n"
    s = s "</script>\n</body></html>\n"
    return s
}
