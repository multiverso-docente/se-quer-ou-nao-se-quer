#!/bin/bash
# ============================================================
# Se quer ou não se quer? SQL ou NoSQL (vol. 1)
# Capítulo 10: O pendrive de março
# Praticódigo, Partes 2, 3 e 6 (Linux): fazer o backup e a cópia para teste
# FERRAMENTA: terminal do sistema (não é o cliente do MySQL).
# Windows: veja os comandos equivalentes nos comentários, no Prompt de Comando,
# dentro da pasta bin do MySQL.
# ============================================================

# Parte 2: o backup completo
mkdir -p ~/backups                                           # cria a pasta de backups
sudo mysqldump --databases e_letrica --single-transaction --routines --result-file="$HOME/backups/e_letrica_backup.sql"
# mysqldump: o programa de backup; --databases e_letrica: qual banco;
# --single-transaction: cópia consistente sem travar o sistema;
# --routines: inclui rotinas guardadas; --result-file: onde gravar o arquivo
#
# Windows (Prompt de Comando, dentro da pasta bin do MySQL):
#   mkdir C:\backups
#   mysqldump -u root -p --databases e_letrica --single-transaction --routines --result-file=C:\backups\e_letrica_backup.sql
# (Use --result-file e NÃO o sinal ">": em alguns terminais, o ">" grava o
# arquivo com um tipo de texto que estraga os acentos.)

# Parte 3: olhar dentro do backup (é só um arquivo de texto com comandos SQL)
head -n 60 ~/backups/e_letrica_backup.sql
# Windows: abra C:\backups\e_letrica_backup.sql no Bloco de Notas.
# Procure por CREATE TABLE e INSERT INTO. Quantas tabelas aparecem?

# Parte 6 (preparação): uma cópia SEM o comando de criar o banco,
# para poder escolher o destino da restauração
sudo mysqldump e_letrica --single-transaction --result-file="$HOME/backups/e_letrica_para_teste.sql"
# Windows: mysqldump -u root -p e_letrica --single-transaction --result-file=C:\backups\e_letrica_para_teste.sql
