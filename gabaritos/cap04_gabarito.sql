-- ============================================================
-- Gabarito comentado: Capítulo 4 (Sem medo)
-- Tente o desafio ANTES de ler. O gabarito só ajuda se você já pensou.
-- Pré-requisito: o banco refeito com scripts/cap04/01_refazer_banco.sql
-- ============================================================

USE e_letrica;

-- 1. Nome e telefone de todos os clientes, em ordem alfabética.
--    O quê: nome e telefone | De onde: clientes | Condição: nenhuma | Ordem: nome
SELECT nome, telefone
FROM clientes
ORDER BY nome;

-- 2. Veículos do tipo moto: modelo e placa.
SELECT modelo, placa
FROM veiculos
WHERE tipo = 'moto';

-- 3. Ordens ainda sem data de saída: descrição e status.
--    Para o vazio, usa-se IS NULL (e nunca = NULL).
SELECT descricao, status
FROM ordens_servico
WHERE data_saida IS NULL;

-- 4. Valor total das ordens de outubro de 2026 (pela data de entrada).
--    Resultado esperado: 1060.00 (90 + 150 + 620 + 200).
--    As ordens sem valor (NULL) são ignoradas pelo SUM, e a de setembro fica de fora.
SELECT SUM(valor) AS total_outubro
FROM ordens_servico
WHERE data_entrada BETWEEN '2026-10-01' AND '2026-10-31';

-- 5. Quantos veículos cada cliente tem.
--    JOIN liga as tabelas; GROUP BY faz uma contagem para cada cliente.
SELECT clientes.nome, COUNT(veiculos.id) AS quantidade_veiculos
FROM clientes
JOIN veiculos ON veiculos.cliente_id = clientes.id
GROUP BY clientes.id, clientes.nome;

-- 6. Data de saída de hoje na ordem 5, e status 'pronta'.
--    PRIMEIRO o SELECT de verificação, DEPOIS o UPDATE, e de novo o SELECT.
SELECT * FROM ordens_servico WHERE id = 5;

UPDATE ordens_servico
SET data_saida = CURDATE(),
    status = 'pronta'
WHERE id = 5;

SELECT * FROM ordens_servico WHERE id = 5;

-- 7. SEM RODAR (por isso está comentado):
--    DELETE FROM clientes WHERE id = 3;
--    O MySQL RECUSA. A Sandra (cliente 3) tem veículos que apontam para ela
--    (chave estrangeira em veiculos.cliente_id). Apagar o cliente deixaria
--    veículos sem dono, e a integridade referencial não deixa: nenhuma
--    ligação pode apontar para o vazio. Seria preciso apagar antes (ou
--    reorganizar) as ordens e os veículos dela, nessa ordem.
