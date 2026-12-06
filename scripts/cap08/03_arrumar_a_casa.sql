-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 8: As etiquetas do armário
-- Praticódigo, Parte 7: arrumar a casa
-- ATENÇÃO: apaga a tabela grande e a tabelinha auxiliar. Só rode no laboratório.
-- Se for fazer o desafio do capítulo, deixe para depois e refaça a Parte 1 se precisar.
-- ============================================================

USE e_letrica;

DROP INDEX idx_hist_data ON historico_ordens;    -- remove um índice
DROP TABLE historico_ordens;                     -- apaga a tabela grande
DROP TABLE digitos;                              -- apaga a tabelinha auxiliar

-- Anote: qual foi a razão entre o tempo da consulta SEM e COM índice?
-- E entre a carga SEM e COM índices?
