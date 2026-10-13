#!/usr/bin/env bash
# Tabela dos blocos de codigo, lida de style/code/*.sty
cd "$(dirname "$0")/../.."
fmt='%-6s %-13s %-10s %-18s %-12s %s\n'
printf "$fmt" EXT PACOTE AMBIENTE "ARQUIVO EXTERNO" "EM LINHA" LINGUAGEM
for f in style/code/*-code.sty; do
  p=$(sed -n 's/^\\DeclareCodeLang{\([a-z]*\)}.*/\1/p' "$f")
  [ -z "$p" ] && continue
  nome=$(basename "$f" .sty)
  lang=$(sed -n 's/^\\ProvidesPackage.*Bloco de codigo \([^]]*\)]*$/\1/p' "$f")
  printf "$fmt" ".$p" "$nome" "$p"code "\\${p}codefile" "\\${p}inline" "$lang"
done
cat <<'TXT'

Onde colocar
  Preambulo (main/main.tex), um por linguagem usada:
    \usepackage{style/code/<pacote>}

Como usar
  Bloco:
    \begin{<ext>code}
    codigo
    \end{<ext>code}

  Arquivo externo:  \<ext>codefile{caminho/arquivo.<ext>}
  Em linha:         \<ext>inline{trecho}

Exemplo (Python)
  \usepackage{style/code/python-code}
  \begin{pycode}
  print("oi")
  \end{pycode}

Exemplos prontos em pages/exemplo-linguagens.tex
TXT
