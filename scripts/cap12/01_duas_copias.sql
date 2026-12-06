-- Capitulo 12 - Duas copias, duas verdades (CAP, BASE, consistencia eventual)
-- Como usar: no cliente do MySQL:   source 01_duas_copias.sql   (barras normais no Windows)
-- Cria o banco e_letrica_copias, roda as partes 1 a 7 e APAGA o banco no final.
-- Se quiser ficar com os dados para estudar, tire o DROP DATABASE da ultima linha (ou comente com --).

CREATE DATABASE IF NOT EXISTS e_letrica_copias;               -- um banco só para esta atividade
USE e_letrica_copias;                                         -- vamos trabalhar nele

CREATE TABLE central_cargas (                                 -- a "central": a máquina da oficina
  bateria VARCHAR(10) PRIMARY KEY,                            -- código da bateria
  carga INT NOT NULL,                                         -- carga em porcentagem
  atualizado_em DATETIME NOT NULL                             -- quando esta informação foi gravada
);

CREATE TABLE painel_cargas LIKE central_cargas;               -- o "painel": uma tabela com a mesma estrutura

INSERT INTO central_cargas VALUES                             -- a situação inicial na central
  ('B-0101', 12, '2026-10-20 08:00:00'),
  ('B-0102', 96, '2026-10-20 08:00:00');

INSERT INTO painel_cargas SELECT * FROM central_cargas;       -- o painel recebe uma cópia idêntica

SELECT 'central' AS copia, c.* FROM central_cargas c          -- vamos ver as duas lado a lado
UNION ALL
SELECT 'painel', p.* FROM painel_cargas p
ORDER BY bateria, copia;

UPDATE central_cargas                                         -- a bateria B-0101 chegou a 100%...
SET carga = 100, atualizado_em = '2026-10-20 08:05:00'        -- ...às 8h05
WHERE bateria = 'B-0101';                                     -- (só na central!)

SELECT c.bateria,
       c.carga AS na_central,
       p.carga AS no_painel,
       IF(c.carga = p.carga, 'iguais', 'DIFERENTES') AS situacao   -- compara as duas cópias
FROM central_cargas c
JOIN painel_cargas p ON p.bateria = c.bateria;

INSERT INTO painel_cargas (bateria, carga, atualizado_em)     -- "a rede voltou": a central manda seus dados ao painel
SELECT bateria, carga, atualizado_em FROM central_cargas
ON DUPLICATE KEY UPDATE                                       -- se a bateria já existe no painel, atualize-a
  carga = VALUES(carga),
  atualizado_em = VALUES(atualizado_em);

SELECT c.bateria,                                             -- repita a comparação
       c.carga AS na_central,
       p.carga AS no_painel,
       IF(c.carga = p.carga, 'iguais', 'DIFERENTES') AS situacao
FROM central_cargas c
JOIN painel_cargas p ON p.bateria = c.bateria;

SET @agora = '2026-10-20 08:30:00';                           -- "que horas são" (fixamos para o exemplo dar sempre o mesmo resultado)

UPDATE painel_cargas                                          -- chegou uma leitura recente da B-0102 direto ao painel
SET atualizado_em = '2026-10-20 08:25:00'
WHERE bateria = 'B-0102';

SELECT bateria, carga, atualizado_em,
       TIMESTAMPDIFF(MINUTE, atualizado_em, @agora) AS minutos_sem_atualizar,    -- há quantos minutos?
       CASE WHEN TIMESTAMPDIFF(MINUTE, atualizado_em, @agora) > 10
            THEN 'DESATUALIZADO' ELSE 'ok' END AS aviso      -- passou de 10 minutos? avise
FROM painel_cargas;

CREATE TABLE estoque_loja_a (peca VARCHAR(20) PRIMARY KEY, quantidade INT NOT NULL, atualizado_em DATETIME NOT NULL);
CREATE TABLE estoque_loja_b LIKE estoque_loja_a;

INSERT INTO estoque_loja_a VALUES ('Bateria 60Ah', 5, '2026-10-20 09:00:00');   -- ambas começam com 5 unidades
INSERT INTO estoque_loja_b SELECT * FROM estoque_loja_a;

UPDATE estoque_loja_a                                          -- às 10h00, a loja A vende UMA bateria
SET quantidade = quantidade - 1, atualizado_em = '2026-10-20 10:00:00'
WHERE peca = 'Bateria 60Ah';

UPDATE estoque_loja_b                                          -- às 10h02, a loja B também vende UMA (sem saber da A)
SET quantidade = quantidade - 1, atualizado_em = '2026-10-20 10:02:00'
WHERE peca = 'Bateria 60Ah';

SELECT 'loja A' AS copia, a.* FROM estoque_loja_a a
UNION ALL
SELECT 'loja B', b.* FROM estoque_loja_b b;

UPDATE estoque_loja_a a                                        -- a loja A adota a versão da B, se a B for mais recente
JOIN estoque_loja_b b ON b.peca = a.peca
SET a.quantidade = b.quantidade, a.atualizado_em = b.atualizado_em
WHERE b.atualizado_em > a.atualizado_em;

SELECT 'loja A' AS copia, a.* FROM estoque_loja_a a
UNION ALL
SELECT 'loja B', b.* FROM estoque_loja_b b;

CREATE TABLE vendas_loja_a (id VARCHAR(20) PRIMARY KEY, peca VARCHAR(20) NOT NULL, delta INT NOT NULL);
CREATE TABLE vendas_loja_b LIKE vendas_loja_a;

INSERT INTO vendas_loja_a VALUES ('A-001', 'Bateria 60Ah', -1);   -- a venda da loja A
INSERT INTO vendas_loja_b VALUES ('B-001', 'Bateria 60Ah', -1);   -- a venda da loja B

INSERT IGNORE INTO vendas_loja_a SELECT * FROM vendas_loja_b;     -- troca de movimentos (IGNORE pula os repetidos)
INSERT IGNORE INTO vendas_loja_b SELECT * FROM vendas_loja_a;

SELECT 5 + SUM(delta) AS estoque_loja_a FROM vendas_loja_a WHERE peca = 'Bateria 60Ah';   -- 5 iniciais, mais os movimentos
SELECT 5 + SUM(delta) AS estoque_loja_b FROM vendas_loja_b WHERE peca = 'Bateria 60Ah';

DROP DATABASE e_letrica_copias;                                -- apaga o banco da atividade
