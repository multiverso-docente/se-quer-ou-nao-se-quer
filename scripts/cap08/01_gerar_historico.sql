-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 8: As etiquetas do armário
-- Praticódigo, Parte 1: fabricar uma oficina grande (100 mil ordens)
-- Pré-requisito: o banco e_letrica (qualquer estado dos capítulos anteriores).
-- Todos os dados são inventados (sorteados na hora, com RAND()).
-- ============================================================
-- ANOTE OS TEMPOS: o cliente do MySQL escreve o tempo logo abaixo de cada
-- resultado, algo como "17 rows in set (0.20 sec)". No Workbench, ele aparece
-- na janela inferior, na coluna Duration.
--
-- QUER CHEGAR AO MILHÃO? Acrescente uma sexta tabelinha na última linha da carga:
--   FROM digitos a, digitos b, digitos c, digitos d, digitos e, digitos f;
-- e espere 1.000.000 no COUNT. Cuidado com o relógio: nos testes do livro, a
-- carga de um milhão levou cerca de 17 segundos num notebook com SSD e quase
-- quatro horas (cerca de 14.000 s) numa máquina de 2012 com disco comum.
-- Use o cliente de linha de comando, e não o Workbench: em comandos muito
-- longos, o Workbench pode desistir e mostrar "Lost connection to MySQL server".
-- Se a máquina não aguentar, fique com os cem mil: o fenômeno é o mesmo.
-- ============================================================

USE e_letrica;                                   -- vamos trabalhar no banco e_letrica

CREATE TABLE digitos (n INT PRIMARY KEY);        -- cria uma tabelinha auxiliar, só para multiplicar
INSERT INTO digitos (n) VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9);   -- grava os dez dígitos

CREATE TABLE historico_ordens (                  -- cria a tabela do histórico (a "oficina grande")
  id INT AUTO_INCREMENT PRIMARY KEY,             -- número único de cada ordem
  cliente_id INT NOT NULL,                       -- de qual cliente é a ordem
  data_entrada DATE NOT NULL,                    -- data de entrada
  descricao VARCHAR(60) NOT NULL,                -- o serviço
  valor DECIMAL(8,2) NOT NULL,                   -- o valor
  status VARCHAR(20) NOT NULL                    -- a situação
);

-- A carga. ANOTE O TEMPO que o MySQL mostrar:
INSERT INTO historico_ordens (cliente_id, data_entrada, descricao, valor, status)   -- grava cem mil ordens inventadas...
SELECT 1 + FLOOR(RAND() * 50000),                                                    -- ...de clientes de 1 a 50.000...
       DATE_ADD('2024-01-01', INTERVAL FLOOR(RAND() * 1000) DAY),                   -- ...com datas sorteadas em mil dias...
       ELT(1 + FLOOR(RAND() * 4), 'Troca de bateria', 'Revisão geral', 'Freio com ruído', 'Pneu furado'),   -- ...serviço sorteado...
       ROUND(50 + RAND() * 600, 2),                                                  -- ...valor sorteado entre 50 e 650...
       ELT(1 + FLOOR(RAND() * 4), 'entregue', 'pronta', 'em andamento', 'aguardando peça')   -- ...e situação sorteada
FROM digitos a, digitos b, digitos c, digitos d, digitos e;                           -- cinco tabelinhas multiplicadas = 100.000 linhas

SELECT COUNT(*) FROM historico_ordens;           -- conta as linhas: devem ser 100.000
