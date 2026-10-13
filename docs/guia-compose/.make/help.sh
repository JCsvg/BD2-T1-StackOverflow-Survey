#!/usr/bin/env bash
# Uso: help.sh [topico]. Sem topico, lista os topicos em .make/help/
cd "$(dirname "$0")"
if [ -z "$1" ]; then
  echo "Topicos de ajuda (make help <topico>):"
  for f in help/*.sh; do echo "  $(basename "$f" .sh)"; done
elif [ -f "help/$1.sh" ]; then
  bash "help/$1.sh"
else
  echo "Topico '$1' nao existe. Rode: make help" >&2
  exit 1
fi
