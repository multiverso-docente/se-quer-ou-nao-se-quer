-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 4: Sem medo
-- Praticódigo, parte 2: as consultas do capítulo
-- Pré-requisito: rodar antes 01_refazer_banco.sql
-- Rode uma de cada vez e, ANTES de apertar Enter, tente adivinhar
-- o que vai aparecer.
-- ============================================================

USE e_letrica;

-- ERRO PROPOSITAL (descomente para ver o erro de sintaxe):
-- repare na vírgula sobrando antes do FROM.
-- SELECT id, nome, FROM clientes;

SELECT id, nome FROM clientes;       -- mostra o número e o nome de cada cliente
SELECT * FROM ordens_servico;        -- mostra todas as colunas (*) de todas as ordens

-- A pergunta da Dalva, em três partes (o que, de onde, com que condição):
SELECT clientes.nome, veiculos.modelo, ordens_servico.status      -- O QUE: nome, modelo e situação...
FROM ordens_servico                                               -- DE ONDE: das ordens de serviço...
JOIN veiculos ON veiculos.id = ordens_servico.veiculo_id          -- ...juntando com os veículos...
JOIN clientes ON clientes.id = veiculos.cliente_id                -- ...e com os clientes...
WHERE ordens_servico.status = 'pronta';                           -- CONDIÇÃO: só as que estão prontas

-- Variações:
SELECT * FROM ordens_servico
WHERE status = 'em andamento' AND data_entrada >= '2026-10-15';   -- em andamento E entradas a partir de 15/10

SELECT * FROM ordens_servico
WHERE status IN ('pronta', 'entregue');                           -- situação 'pronta' OU 'entregue'

SELECT * FROM veiculos
WHERE modelo LIKE 'Bike%';                                        -- modelos que COMEÇAM com "Bike"

SELECT * FROM ordens_servico
ORDER BY data_entrada DESC                                        -- ordena da data mais recente para a mais antiga
LIMIT 3;                                                          -- e mostra só as três primeiras

-- Contar e somar:
SELECT status, COUNT(*) AS quantidade       -- para cada situação, conta quantas ordens há
FROM ordens_servico
GROUP BY status;                            -- agrupa as ordens pela situação

SELECT SUM(valor) AS total_servicos         -- soma os valores...
FROM ordens_servico
WHERE status IN ('pronta', 'entregue');     -- ...das ordens prontas e entregues

SELECT COUNT(*) AS ordens, COUNT(valor) AS com_valor   -- conta todas as linhas e só as que têm valor
FROM ordens_servico;
-- Compare "ordens" e "com_valor". Por que os números são diferentes? (O NULL!)
