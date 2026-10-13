#!/bin/bash

SRC="$(dirname "$0")/src"
SQL_FOLDER="$SRC/sql"

run(){
    echo "Iniciando extração"
    cat "$SQL_FOLDER"/*.sql > "$SRC"/entrega.sql
    echo "Extração completa"
}

comands(){
    echo "===|Lista de Comandos|==="
    echo -e "run\t\t   Extrai os arquivos .sql do repositório sql/ e os transcreve em entrega.sql"
}

case "$1" in
    run)
        run
    ;;
    
    *)
        comands
    ;;
    
esac
