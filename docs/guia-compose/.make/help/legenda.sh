#!/usr/bin/env bash
# Legendas e marcas de linha dos blocos de codigo (style/code/code-base.sty)
cat <<'TXT'
Legenda (etiqueta no topo do bloco)
  \begin{yamlcode}[legenda=compose.yaml]      opcao colada no \begin
  ...
  \end{yamlcode}
  \yamlcodefile[legenda=compose.yaml]{caminho}

Marcas de linha (no comeco da linha, dentro do bloco)
  <@\novo@>       faixa verde     linha nova
  <@\erro@>       faixa vermelha  linha com erro
  <@\destaque@>   faixa amarela   destaque

Legenda das cores, no texto
  \legendablocos

Terminal (comando e saida)
  \usepackage{style/code/term-code}
  \begin{termcode}            ja vem com a legenda TERMINAL
  $ comando                   linha com "$ " sai na cor de comando
  saida
  \end{termcode}

Exemplos prontos em pages/exemplo-legendas.tex
TXT
