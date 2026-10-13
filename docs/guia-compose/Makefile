# Orquestrador: cada alvo chama um script em .make/
.PHONY: all help h clean code legenda

all:
	@bash .make/build.sh

# make help         lista os topicos
# make help code    tabela dos blocos de codigo
help h:
	@bash .make/help.sh $(filter-out help h,$(MAKECMDGOALS))

# topicos de ajuda, so existem para "make help <topico>" nao falhar
code legenda:
	@:

clean:
	@rm -rf build main.pdf
