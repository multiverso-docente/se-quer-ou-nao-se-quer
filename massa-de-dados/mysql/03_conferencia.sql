-- CONFERÊNCIA da massa média: compare a sua saída com os valores esperados (comentários).
-- Como usar:   source 03_conferencia.sql
-- Se algum número for diferente, a carga não terminou ou algo foi alterado: rode de novo 00 e 01.

USE e_letrica_massa;

SELECT 'clientes' AS tabela, COUNT(*) AS linhas FROM clientes                       -- esperado: 2000
UNION ALL SELECT 'veiculos', COUNT(*) FROM veiculos                                 -- esperado: 2824
UNION ALL SELECT 'tecnicos', COUNT(*) FROM tecnicos                                 -- esperado: 8
UNION ALL SELECT 'fornecedores', COUNT(*) FROM fornecedores                         -- esperado: 30
UNION ALL SELECT 'pecas', COUNT(*) FROM pecas                                       -- esperado: 200
UNION ALL SELECT 'pecas_compativeis', COUNT(*) FROM pecas_compativeis               -- esperado: 382
UNION ALL SELECT 'ordens_servico', COUNT(*) FROM ordens_servico                     -- esperado: 12000
UNION ALL SELECT 'itens_ordem', COUNT(*) FROM itens_ordem                           -- esperado: 17984
UNION ALL SELECT 'baterias_vendidas', COUNT(*) FROM baterias_vendidas               -- esperado: 1000
UNION ALL SELECT 'leituras_sensores', COUNT(*) FROM leituras_sensores;              -- esperado: 20000

SELECT SUM(valor) AS soma_valor_ordens FROM ordens_servico;                         -- esperado: 15101498.83
SELECT COUNT(*) AS ordens_entregues FROM ordens_servico WHERE status = 'entregue';  -- esperado: 11740
SELECT MAX(temperatura) AS temperatura_maxima FROM leituras_sensores;               -- esperado: 58.0
SELECT COUNT(DISTINCT cliente_id) AS clientes_com_bateria FROM baterias_vendidas;   -- esperado: 685
