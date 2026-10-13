#!/usr/bin/env bash
# Compila main/main.tex. Auxiliares em build/, PDF final em ./main.pdf
set -e
cd "$(dirname "$0")/.."
mkdir -p build
for _ in 1 2; do
  pdflatex -interaction=nonstopmode -output-directory=build main/main.tex >build/log.txt || { grep -A5 '^!' build/log.txt; exit 1; }
done
cp build/main.pdf main.pdf
