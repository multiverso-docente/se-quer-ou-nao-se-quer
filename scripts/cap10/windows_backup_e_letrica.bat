@echo off
rem ============================================================
rem Capitulo 10, Parte 8 (Windows): roteiro de backup para o Agendador de Tarefas
rem Salve como C:\backups\backup_e_letrica.bat
rem Antes, crie C:\backups\opcoes.cnf com estas tres linhas (a sua senha no lugar
rem de SENHA) e restrinja o acesso a ele ao administrador:
rem     [client]
rem     user=root
rem     password=SENHA
rem A senha NAO vai escrita neste arquivo.
rem Ajuste o caminho do mysqldump de acordo com a versao do MySQL que voce instalou.
rem Atencao: este roteiro simples SOBRESCREVE o mesmo arquivo todo dia.
rem ============================================================
"C:\Program Files\MySQL\MySQL Server 8.0\bin\mysqldump.exe" --defaults-extra-file="C:\backups\opcoes.cnf" --databases e_letrica --single-transaction --routines --result-file="C:\backups\e_letrica_backup.sql"
