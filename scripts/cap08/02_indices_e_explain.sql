-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 8: As etiquetas do armário
-- Praticódigo, Partes 2 a 6: sentir a lentidão, colocar etiquetas, medir o custo
-- Pré-requisito: 01_gerar_historico.sql já rodado.
-- ============================================================
-- Rode um bloco de cada vez e ANOTE os tempos e as colunas type, key, rows
-- e Extra do EXPLAIN. A saída do EXPLAIN varia um pouco entre versões
-- (e entre MySQL e MariaDB); o que importa é a proporção.
-- ============================================================

USE e_letrica;

-- ------------------------------------------------------------
-- Parte 2: sentir a lentidão
-- ------------------------------------------------------------
-- Execute DUAS vezes e anote o tempo da segunda:
SELECT * FROM historico_ordens WHERE cliente_id = 1234;      -- procura as ordens do cliente 1234

EXPLAIN SELECT * FROM historico_ordens WHERE cliente_id = 1234;   -- mostra o plano de busca, sem executar
-- Olhe type (deve ser ALL), key (vazia) e rows (perto do total de linhas).

-- ------------------------------------------------------------
-- Parte 3: colocar etiquetas
-- ------------------------------------------------------------
CREATE INDEX idx_hist_cliente                    -- cria um índice chamado idx_hist_cliente...
ON historico_ordens (cliente_id);                -- ...sobre a coluna cliente_id

SELECT * FROM historico_ordens WHERE cliente_id = 1234;      -- a MESMA consulta de antes. Anote o novo tempo!

EXPLAIN SELECT * FROM historico_ordens WHERE cliente_id = 1234;   -- e o novo plano (type ref, key idx_hist_cliente)

-- ------------------------------------------------------------
-- Parte 4: quando a etiqueta não ajuda
-- ------------------------------------------------------------
CREATE INDEX idx_hist_data ON historico_ordens (data_entrada);   -- índice sobre a data de entrada

EXPLAIN SELECT COUNT(*) FROM historico_ordens
WHERE YEAR(data_entrada) = 2025;                                  -- JEITO 1: aplica uma função (YEAR) sobre a coluna

EXPLAIN SELECT COUNT(*) FROM historico_ordens
WHERE data_entrada BETWEEN '2025-01-01' AND '2025-12-31';         -- JEITO 2: pergunta por um intervalo da coluna "pura"
-- Compare a coluna rows dos dois.

EXPLAIN SELECT * FROM historico_ordens WHERE status = 'pronta';              -- coluna com só 4 valores diferentes (e sem índice)

EXPLAIN SELECT * FROM historico_ordens WHERE descricao LIKE '%bateria';       -- texto que COMEÇA com "qualquer coisa"
-- Se houvesse índice em status, ajudaria? E em descricao, para essa busca?

-- ------------------------------------------------------------
-- Parte 5: o índice composto
-- ------------------------------------------------------------
EXPLAIN SELECT * FROM historico_ordens
WHERE cliente_id = 1234
ORDER BY data_entrada DESC                       -- da mais recente para a mais antiga
LIMIT 5;                                         -- só as cinco primeiras
-- Repare no Extra (provavelmente "Using filesort": o banco precisa ordenar à parte).

CREATE INDEX idx_hist_cliente_data               -- índice composto...
ON historico_ordens (cliente_id, data_entrada);  -- ...primeiro por cliente, depois por data dentro de cada cliente

EXPLAIN SELECT * FROM historico_ordens
WHERE cliente_id = 1234
ORDER BY data_entrada DESC
LIMIT 5;                                         -- a mesma consulta: o que mudou no Extra?
-- No MySQL 8, em vez de "Using filesort", é provável "Backward index scan".

-- ------------------------------------------------------------
-- Parte 6: a conta chega
-- ------------------------------------------------------------
-- Atualiza as estatísticas (sem isto, o MySQL 8 pode mostrar 0.0 no espaço dos índices):
ANALYZE TABLE historico_ordens;

SELECT table_name,                                                        -- mostra, para a tabela do histórico...
       ROUND(data_length / 1024 / 1024, 1)  AS dados_mb,                  -- ...o espaço dos dados, em megabytes...
       ROUND(index_length / 1024 / 1024, 1) AS indices_mb                 -- ...e o espaço dos índices
FROM information_schema.tables
WHERE table_schema = 'e_letrica' AND table_name = 'historico_ordens';

SHOW INDEX FROM historico_ordens;                -- lista os índices da tabela

-- Agora REPITA a carga da Parte 1 (o mesmo INSERT ... SELECT, copie e cole)
-- e anote o tempo. Compare com o da primeira vez. Por que ficou diferente?
--
-- Se a conexão cair ("Lost connection to MySQL server"), não é erro seu:
-- a carga com índices é bem mais pesada. Volte aos cem mil e use o cliente
-- de linha de comando. Confira com SELECT COUNT(*) FROM historico_ordens;
-- quantas linhas chegaram a ser gravadas.
