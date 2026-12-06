-- ============================================================
-- Capítulo 10, Parte 5: restaurar
-- FERRAMENTA: cliente do MySQL. Troque SEU-USUARIO pelo seu nome de usuário.
-- Se o seu caminho tem espaços, coloque-o entre aspas no comando source.
-- ============================================================

-- Linux: troque SEU-USUARIO pelo seu nome de usuário.
-- (O comando source é do cliente, não do SQL: não escreva comentário na mesma linha dele.)
source /home/SEU-USUARIO/backups/e_letrica_backup.sql
-- Windows: use a linha abaixo, tirando o "-- " do começo (barras normais).
-- source C:/backups/e_letrica_backup.sql

SHOW DATABASES;                                              -- o e_letrica voltou?
USE e_letrica;
SELECT COUNT(*) AS clientes FROM clientes;                   -- compare com a fotografia da Parte 1
SELECT COUNT(*) AS pecas FROM pecas;
SELECT COUNT(*) AS itens FROM itens_ordem;

-- As contagens são iguais às da fotografia? Se sim, você acaba de
-- sobreviver ao seu primeiro desastre. Anote quanto TEMPO levou a restauração.
