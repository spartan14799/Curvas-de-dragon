# ==============================================================================
# Makefile — Curvas del Dragón (ALTENCOA 11, 2026)
# ==============================================================================
# Ejecuta de forma uniforme el paquete DragonCurve (src/) y sus scripts (scripts/).
#
#   make install   instala las dependencias del proyecto (Pkg.instantiate)
#   make test      corre la suite de pruebas (test/runtests.jl)
#   make <script>  ejecuta un script; pasa banderas con ARGS="..."
#   make galeria   regenera las imágenes de ejemplo del README
#   make help      muestra esta ayuda
#
# Ejemplos:
#   make dragon ARGS="-i 12 -p 4"
#   make four-dragons-seed ARGS="-s DD -i 4 -k true -x true"
# ==============================================================================

JULIA ?= julia
PROJECT := --project=.
RUN := $(JULIA) $(PROJECT)

# Banderas opcionales que el usuario pasa a cada script: make dragon ARGS="-i 12"
ARGS ?=

.DEFAULT_GOAL := help

# ------------------------------------------------------------------------------
# Entorno
# ------------------------------------------------------------------------------

.PHONY: install
install: ## Instala las dependencias del proyecto (Pkg.instantiate)
	$(RUN) -e 'using Pkg; Pkg.instantiate()'

.PHONY: test
test: ## Corre la suite de pruebas del paquete
	$(RUN) -e 'using Pkg; Pkg.test()'

# ------------------------------------------------------------------------------
# Scripts (un target por script). Pasa banderas con ARGS="..."
# ------------------------------------------------------------------------------

.PHONY: dragon
dragon: ## Curva del dragón con gradiente (scripts/dragon_curve.jl)
	$(RUN) scripts/dragon_curve.jl $(ARGS)

.PHONY: folding
folding: ## Autosemejanza D = f1(D) ∪ f2(D) (scripts/folding_dragon_curve.jl)
	$(RUN) scripts/folding_dragon_curve.jl $(ARGS)

.PHONY: seed
seed: ## Curva del dragón por semilla (scripts/seed_dragon_curve.jl)
	$(RUN) scripts/seed_dragon_curve.jl $(ARGS)

.PHONY: four-dragons
four-dragons: ## Teselado con 4 dragones (scripts/four_dragons.jl)
	$(RUN) scripts/four_dragons.jl $(ARGS)

.PHONY: four-dragons-seed
four-dragons-seed: ## Teselado con 4 dragones por semilla + diagnóstico (scripts/four_dragons_seed.jl)
	$(RUN) scripts/four_dragons_seed.jl $(ARGS)

.PHONY: folding-product
folding-product: ## Producto de plegado S₁*…*Sₙ de curvas distintas + teselado (scripts/folding_product.jl)
	$(RUN) scripts/folding_product.jl $(ARGS)

# ------------------------------------------------------------------------------
# Galería: regenera las imágenes de ejemplo que muestra el README
# ------------------------------------------------------------------------------

.PHONY: galeria
galeria: ## Regenera las imágenes de ejemplo del README
	$(RUN) scripts/dragon_curve.jl -i 12 -p 1
	$(RUN) scripts/four_dragons.jl -i 8 -e false -p 7
	$(RUN) scripts/seed_dragon_curve.jl -s UDDDU -i 8 -p 8 -l false
	$(RUN) scripts/seed_dragon_curve.jl -s UDU -i 7 -p 4 -l false
	$(RUN) scripts/seed_dragon_curve.jl -s D -i 10 -p 6 -l false
	$(RUN) scripts/seed_dragon_curve.jl -s DUDDU -i 7 -p 7 -l false
	$(RUN) scripts/four_dragons_seed.jl -s D -i 6
	$(RUN) scripts/four_dragons_seed.jl -s DD -i 4 -x true
	$(RUN) scripts/four_dragons_seed.jl -s DD -i 4 -k true
	$(RUN) scripts/four_dragons_seed.jl -s DD -i 4 -k true -x true
	$(RUN) scripts/folding_product.jl -c "DUUD^3" -p 7 -l false -o assets/folding-product/potencia_DUUD3.png
	$(RUN) scripts/folding_product.jl -c "DUUD^3" -t true -p 7 -o assets/folding-product/potencia_DUUD3_teselado.png
	$(RUN) scripts/folding_product.jl -c "DUUD^3, DUDDU" -p 4 -l false -o assets/folding-product/producto_DUUD3_x_DUDDU.png
	$(RUN) scripts/folding_product.jl -c "DUUD^3, DUDDU" -t true -p 7 -o assets/folding-product/producto_DUUD3_x_DUDDU_teselado.png
	$(RUN) scripts/folding_product.jl -c "DDUDDUDU" -t true -p 7 -o assets/folding-product/teselado_DDUDDUDU.png
	$(RUN) scripts/folding_product.jl -c "DDUDDUDU^3" -t true -p 7 -o assets/folding-product/teselado_DDUDDUDU3.png

# ------------------------------------------------------------------------------
# Ayuda (autogenerada a partir de los comentarios `## ...`)
# ------------------------------------------------------------------------------

.PHONY: help
help: ## Muestra esta ayuda (targets + cómo pasar banderas)
	@echo "Curvas del Dragón — targets disponibles:"
	@echo ""
	@grep -E '^[a-zA-Z0-9_-]+:.*?## .*$$' $(MAKEFILE_LIST) \
		| sort \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-20s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "Pasa banderas a un script con ARGS, p. ej.:"
	@echo "  make dragon ARGS=\"-i 12 -p 4\""
	@echo "  make four-dragons-seed ARGS=\"-s DD -i 4 -k true -x true\""
	@echo ""
	@echo "Banderas de los comandos:"
	@echo "  make flags                    todas las banderas de los 5 scripts"
	@echo "  make <target> ARGS=\"--help\"   solo las de ese script (p. ej. make seed ARGS=\"--help\")"

# Lista de scripts, para los targets que recorren todos.
SCRIPTS := dragon_curve folding_dragon_curve seed_dragon_curve four_dragons four_dragons_seed folding_product

.PHONY: flags
flags: ## Muestra TODAS las banderas: vuelca el --help real de cada script
	@for s in $(SCRIPTS); do \
		$(RUN) scripts/$$s.jl --help; \
		echo ""; \
	done
