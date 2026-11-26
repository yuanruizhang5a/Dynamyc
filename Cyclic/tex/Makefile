# SPDX-License-Identifier: LGPL-2.1-only
# Licensed under GNU LGPL version 2.1 only; https://www.gnu.org/licenses/old-licenses/lgpl-2.1.html . See LICENSE at repository root.
.DEFAULT_GOAL := all
PDFLATEX ?= pdflatex
PYTHON ?= python3
ROCQ ?= rocq
SOURCES := $(wildcard *.tex *.sty)
FLAGS := -interaction=nonstopmode -halt-on-error -file-line-error -no-shell-escape

.PHONY: all check refresh check-rocq loop
all: check cyclic.pdf

check:
	$(PYTHON) check_manual.py

# Refresh only after reviewing source changes against the exposition.
refresh:
	$(PYTHON) check_manual.py --refresh

cyclic.pdf: $(SOURCES) sources.json
	mkdir -p build
	$(PDFLATEX) $(FLAGS) -output-directory=build cyclic.tex > build/compile.log 2>&1 || { tail -60 build/compile.log; exit 1; }
	$(PDFLATEX) $(FLAGS) -output-directory=build cyclic.tex >> build/compile.log 2>&1 || { tail -60 build/compile.log; exit 1; }
	$(PDFLATEX) $(FLAGS) -output-directory=build cyclic.tex >> build/compile.log 2>&1 || { tail -60 build/compile.log; exit 1; }
	cp build/cyclic.pdf cyclic.pdf
	@echo "Built cyclic.pdf; compiler output is in build/compile.log"

check-rocq:
	$(MAKE) -C ../.. Cyclic/Relations.vo Cyclic/Framework.vo
	mkdir -p build
	$(ROCQ) compile -Q ../.. CyclistRocq -o build/quickstart.vo quickstart.v > build/quickstart.log 2>&1 || { cat build/quickstart.log; exit 1; }
	@echo "Quickstart compiled; Rocq output is in build/quickstart.log"

loop: check
	latexmk -pdf -pvc -outdir=build -pdflatex='$(PDFLATEX) $(FLAGS) %O %S' cyclic.tex

# Deliberately no deleting clean target: project policy preserves files.
