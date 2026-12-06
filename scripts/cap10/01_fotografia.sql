-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 10: O pendrive de março
-- Praticódigo, Parte 1: uma fotografia do estado atual
-- FERRAMENTA: cliente do MySQL. Parta do banco como ficou no fim do Cap. 9.
-- ============================================================
-- Anote os números: serão comparados depois da restauração.

USE e_letrica;                                              -- vamos trabalhar no banco e_letrica

SELECT COUNT(*) AS clientes FROM clientes;                  -- quantos clientes?
SELECT COUNT(*) AS pecas FROM pecas;                        -- quantas peças?
SELECT COUNT(*) AS itens FROM itens_ordem;                  -- quantos itens de ordem?
