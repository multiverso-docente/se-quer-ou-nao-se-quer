-- MASSA GRANDE: expande a massa média para 500.000 ordens de serviço e 1.000.000 de leituras.
-- Pré-requisito: 00_estrutura_massa.sql e 01_massa_media.sql já executados.
-- Como usar (no cliente do MySQL):   source 02_massa_grande_gerador.sql
-- Leva de alguns segundos a alguns minutos, conforme a sua máquina. ANOTE O TEMPO.
-- Usa RAND(semente) para que o resultado seja repetível (mesma ideia do Capítulo 8).
-- Se quiser só a parte A (ordens) ou só a parte B (leituras), execute só o bloco correspondente.

USE e_letrica_massa;

-- Tabela auxiliar: os dígitos de 0 a 9 (o truque do Capítulo 8 para fabricar milhões de linhas)
CREATE TABLE IF NOT EXISTS digitos (d INT PRIMARY KEY);
INSERT IGNORE INTO digitos (d) VALUES (0),(1),(2),(3),(4),(5),(6),(7),(8),(9);

-- ===== PARTE A: +488.000 ordens de serviço (total: 500.000) =====
SELECT MAX(id) INTO @max_veiculo FROM veiculos;                 -- guarda o maior id de veículo (para sortear só ids válidos)

INSERT INTO ordens_servico (veiculo_id, data_entrada, descricao, data_saida, valor, status, tecnico_id)
SELECT 1 + FLOOR(RAND(11) * @max_veiculo),                                  -- um veículo sorteado
       DATE_ADD('2024-01-01', INTERVAL FLOOR(RAND(12) * 1018) DAY),         -- uma data de entrada sorteada, de 2024 até out/2026
       ELT(1 + FLOOR(RAND(13) * 5), 'Troca de bateria', 'Revisão geral', 'Freio com ruído', 'Pneu furado', 'Não carrega'),
       NULL,                                                                -- (a data de saída é acertada logo abaixo)
       ROUND(80 + RAND(14) * 2420, 2),                                      -- valor entre 80 e 2500
       'entregue',
       1 + FLOOR(RAND(15) * 8)                                              -- um dos 8 técnicos
FROM digitos a CROSS JOIN digitos b CROSS JOIN digitos c
     CROSS JOIN digitos d CROSS JOIN digitos e CROSS JOIN digitos f
WHERE a.d + 10*b.d + 100*c.d + 1000*d.d + 10000*e.d + 100000*f.d < 488000;  -- cada combinação de dígitos vira UMA linha: 488 mil

UPDATE ordens_servico SET data_saida = DATE_ADD(data_entrada, INTERVAL 1 + MOD(id, 20) DAY)
WHERE id > 12000;                                                           -- saída de 1 a 20 dias depois da entrada

INSERT INTO itens_ordem (ordem_id, peca_id, quantidade)                     -- uma peça em cada ordem nova
SELECT id, 1 + FLOOR(RAND(16) * 200), 1 + FLOOR(RAND(17) * 4)
FROM ordens_servico WHERE id > 12000;

-- ===== PARTE B: +980.000 leituras de sensores (total: 1.000.000) =====
INSERT INTO leituras_sensores (bateria, modelo, temperatura, carga, vibracao, latitude, longitude, momento)
SELECT CONCAT('B-', LPAD(1 + MOD(n, 200), 4, '0')),                        -- baterias B-0001 a B-0200, em rodízio
       IF(MOD(1 + MOD(n, 200), 2) = 0, 'novo', 'antigo'),                  -- as de número par são do modelo novo
       ROUND(18 + RAND(21) * 40, 1),                                        -- temperatura de 18 a 58
       FLOOR(RAND(22) * 101),                                               -- carga de 0 a 100
       IF(MOD(1 + MOD(n, 200), 2) = 0, ROUND(RAND(23) * 1.5, 2), NULL),    -- só o modelo novo manda vibração...
       IF(MOD(1 + MOD(n, 200), 2) = 0, ROUND(-20.55 + RAND(24) * 0.2, 5), NULL),   -- ...e posição
       IF(MOD(1 + MOD(n, 200), 2) = 0, ROUND(-54.75 + RAND(25) * 0.25, 5), NULL),
       DATE_ADD('2026-11-01 00:00:00', INTERVAL n SECOND)                   -- um segundo depois da anterior
FROM (SELECT a.d + 10*b.d + 100*c.d + 1000*d.d + 10000*e.d + 100000*f.d AS n
      FROM digitos a CROSS JOIN digitos b CROSS JOIN digitos c
           CROSS JOIN digitos d CROSS JOIN digitos e CROSS JOIN digitos f) t
WHERE n < 980000;

-- Confira (esperado: 500000 ordens, 1000000 leituras; e 505984 linhas em itens_ordem)
SELECT COUNT(*) AS ordens FROM ordens_servico;
SELECT COUNT(*) AS leituras FROM leituras_sensores;
