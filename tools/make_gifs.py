#!/usr/bin/env python3
"""Gera assets/demo.gif e assets/print.png do ARA 357.

O texto exibido é a saída REAL de `./bin/ara357 demo`, capturada na
hora. A moldura segue a identidade do projeto: folha de caderno
quadriculado clara, tinta azul-escura, títulos a lápis vermelho.
820x460, padrão da família ARA.
"""

import os
import subprocess
import sys

from PIL import Image, ImageDraw, ImageFont

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LARGURA, ALTURA = 820, 460
MARGEM_ESQ = 64
MARGEM = 20
FONTE = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
FONTE_NEGRITO = "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf"

PAPEL = (251, 248, 239)
GRADE = (201, 216, 232)
MARGEM_COR = (217, 140, 140)
TINTA = (29, 53, 87)
LAPIS = (178, 58, 46)
CINZA = (90, 107, 125)


def capturar_demo():
    resultado = subprocess.run(
        [os.path.join(RAIZ, "bin", "ara357"), "demo"],
        cwd=RAIZ,
        env=os.environ.copy(),
        capture_output=True,
        text=True,
        encoding="utf-8",
    )
    if resultado.returncode != 0:
        sys.stderr.write(resultado.stderr)
        raise SystemExit("Erro ao executar ./bin/ara357 demo")
    return resultado.stdout.rstrip("\n").split("\n")


def desenhar(linhas, fonte, fonte_negrito, altura_linha, visiveis):
    imagem = Image.new("RGB", (LARGURA, ALTURA), PAPEL)
    desenho = ImageDraw.Draw(imagem)
    for x in range(19, LARGURA, 19):
        desenho.line([(x, 0), (x, ALTURA)], fill=GRADE)
    for y in range(19, ALTURA, 19):
        desenho.line([(0, y), (LARGURA, y)], fill=GRADE)
    desenho.line([(48, 0), (48, ALTURA)], fill=MARGEM_COR, width=2)
    y = 18
    for linha in linhas[:visiveis]:
        if linha.startswith("$"):
            cor, usada = LAPIS, fonte_negrito
        elif linha.startswith("=="):
            cor, usada = LAPIS, fonte_negrito
        elif linha.startswith("ARA 357"):
            cor, usada = TINTA, fonte_negrito
        else:
            cor, usada = TINTA, fonte
        desenho.text((MARGEM_ESQ, y), linha, font=usada, fill=cor)
        y += altura_linha
    return imagem


def main():
    linhas_demo = capturar_demo()
    todas = ["$ ./bin/ara357 demo"] + linhas_demo

    tamanho = 14
    fonte = ImageFont.truetype(FONTE, tamanho)
    while tamanho > 10 and max(
        fonte.getlength(linha) for linha in todas
    ) > LARGURA - MARGEM_ESQ - MARGEM:
        tamanho -= 1
        fonte = ImageFont.truetype(FONTE, tamanho)
    fonte_negrito = ImageFont.truetype(FONTE_NEGRITO, tamanho)
    altura_linha = tamanho + 5
    visiveis = (ALTURA - 30) // altura_linha

    print_png = desenhar(todas, fonte, fonte_negrito, altura_linha, visiveis)
    caminho_print = os.path.join(RAIZ, "assets", "print.png")
    print_png.save(caminho_print)

    quadros = []
    total = len(todas)
    passo = 5
    for fim in range(min(visiveis, 10), total + passo, passo):
        fim = min(fim, total)
        inicio = max(0, fim - visiveis)
        quadros.append(
            desenhar(
                todas[inicio:fim], fonte, fonte_negrito, altura_linha, visiveis
            )
        )
        if fim == total:
            break
    caminho_gif = os.path.join(RAIZ, "assets", "demo.gif")
    duracoes = [160] * len(quadros)
    duracoes[-1] = 2400
    quadros = [
        quadro.quantize(colors=16, method=Image.MEDIANCUT, dither=Image.NONE)
        for quadro in quadros
    ]
    quadros[0].save(
        caminho_gif,
        save_all=True,
        append_images=quadros[1:],
        duration=duracoes,
        loop=0,
        optimize=True,
    )
    print(f"assets/print.png e assets/demo.gif gerados ({len(quadros)} quadros).")


if __name__ == "__main__":
    main()
