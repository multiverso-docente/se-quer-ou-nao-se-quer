-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 4: Sem medo
-- Praticódigo, parte 3: mudar e apagar, com cuidado
-- Pré-requisito: rodar antes 01_refazer_banco.sql
-- ============================================================
-- Se você usa o MySQL Workbench, ele vem com a trava "safe update mode"
-- ligada (erro 1175). Os comandos abaixo passam, porque usam WHERE id = ...
-- Se algum dia a trava atrapalhar, desligue só por um momento:
--   SET SQL_SAFE_UPDATES = 0;   (desliga, vale só para esta janela)
--   ...o UPDATE ou DELETE que o Workbench recusava...
--   SET SQL_SAFE_UPDATES = 1;   (religue sempre, assim que terminar)
-- ============================================================

USE e_letrica;

-- A Sandra buscou a bicicleta dela (ordem 3).
-- O hábito: PRIMEIRO o SELECT com a mesma condição, DEPOIS o UPDATE.
SELECT * FROM ordens_servico WHERE id = 3;        -- ANTES: confira que a condição pega só a linha certa

UPDATE ordens_servico                              -- muda dados que já existem na tabela...
SET status = 'entregue'                            -- ...trocando a situação para 'entregue'...
WHERE id = 3;                                      -- ...apenas na ordem de número 3

SELECT * FROM ordens_servico WHERE id = 3;        -- DEPOIS: confira o resultado

-- A Iara cadastrou por engano uma ordem repetida (a de número 9):
INSERT INTO ordens_servico (id, veiculo_id, data_entrada, descricao, status)   -- o cadastro feito por engano
VALUES (9, 1, '2026-10-17', 'Repetida por engano', 'em andamento');

SELECT * FROM ordens_servico WHERE id = 9;        -- ANTES de apagar: é esta a linha?

DELETE FROM ordens_servico                         -- apaga linhas da tabela...
WHERE id = 9;                                      -- ...somente a ordem de número 9

-- Pergunta, SEM executar: o que aconteceria se, no UPDATE acima,
-- você esquecesse o WHERE?
