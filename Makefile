.PHONY: test demo grafico clean

test:
	LC_ALL=C gawk --bignum -f src/combinatoria.awk -f src/svg.awk -f src/demo.awk -f src/web.awk -f tests/testes.awk

demo:
	./bin/ara357 demo

grafico:
	./bin/ara357 grafico > assets/grafico.svg

clean:
	rm -rf build
