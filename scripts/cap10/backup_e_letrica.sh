#!/bin/bash
# ============================================================
# Capítulo 10, Parte 8 (Linux): roteiro de backup automático
# Guarda um arquivo por dia, comprimido, e apaga os com mais de 14 dias.
# Instale em /usr/local/bin/backup_e_letrica.sh, torne executável e agende:
#   sudo chmod +x /usr/local/bin/backup_e_letrica.sh
#   sudo crontab -e
#   (acrescente a linha)   0 2 * * * /usr/local/bin/backup_e_letrica.sh
# ANTES de agendar, rode uma vez à mão e confira o arquivo na pasta.
# O roteiro NÃO tem senha: como a agenda do "sudo crontab" roda como
# administrador do sistema, o mysqldump entra no MySQL sem pedir uma
# (é assim no Ubuntu, nas versões testadas para este livro).
# Este roteiro melhora a detecção de falhas, mas NÃO substitui a cópia em outro
# lugar, o monitoramento e o teste de restauração. E "-mtime +14" conta
# períodos completos de 24 horas: não significa "guardar exatamente os últimos 14".
# ============================================================
set -euo pipefail                                # para na primeira falha, inclusive no meio do "|"
umask 077                                        # arquivos criados só para o dono (o backup tem dados pessoais)

DESTINO="${DESTINO:-/var/backups/e_letrica}"     # pasta onde os backups ficam
mkdir -p "$DESTINO"                              # cria a pasta, se não existir
TEMPORARIO=$(mktemp "$DESTINO/.tmp_XXXXXX")      # arquivo provisório: o backup só vira "oficial" se der certo
FINAL="$DESTINO/e_letrica_$(date +%F_%H%M%S).sql.gz"   # nome definitivo, com a data e a hora
trap 'rm -f -- "$TEMPORARIO"' EXIT               # se algo falhar, apaga o provisório

mysqldump --databases e_letrica --single-transaction --routines | gzip > "$TEMPORARIO"   # faz o backup e comprime
gzip -t "$TEMPORARIO"                            # confere se o arquivo comprimido está íntegro
mv -- "$TEMPORARIO" "$FINAL"                     # só agora ele recebe o nome definitivo
trap - EXIT                                      # deu certo: não apague mais nada

find "$DESTINO" -type f -name 'e_letrica_*.sql.gz' -mtime +14 -delete   # só após o sucesso, apaga os com mais de 14 dias
echo "Backup criado: $FINAL"                     # mensagem final
