-- Capitulo 14 - A auditoria final do banco e_letrica
-- Como usar: no cliente do MySQL:   source 01_auditoria.sql   (barras normais no Windows)
-- So faz CONSULTAS (nao altera nada). A Parte 6 (mysql.user) exige entrar como administrador (root).
-- Resultados vazios nas partes 2, 4c e 4d sao BOA noticia.

USE e_letrica;                                                    -- o banco da oficina

SELECT table_name AS tabela,                                      -- o nome de cada tabela...
       table_rows AS linhas_aproximadas                           -- ...e uma estimativa do número de linhas
FROM information_schema.tables                                    -- o catálogo de tabelas do sistema
WHERE table_schema = 'e_letrica'                                  -- só as do nosso banco
ORDER BY table_name;

SELECT t.table_name AS tabela_sem_chave_primaria                  -- queremos os nomes das tabelas...
FROM information_schema.tables t
LEFT JOIN information_schema.table_constraints c                  -- ...sem correspondência na lista de restrições
  ON c.table_schema = t.table_schema
 AND c.table_name = t.table_name
 AND c.constraint_type = 'PRIMARY KEY'                            -- do tipo chave primária
WHERE t.table_schema = 'e_letrica'
  AND t.table_type = 'BASE TABLE'                                 -- só tabelas de verdade (sem as visões)
  AND c.constraint_name IS NULL;                                  -- "não achou": é a que não tem

SELECT table_name AS tabela,                                      -- a tabela que tem a chave estrangeira
       column_name AS coluna,                                     -- a coluna que guarda a referência
       referenced_table_name AS aponta_para                       -- a tabela referenciada
FROM information_schema.key_column_usage
WHERE table_schema = 'e_letrica'
  AND referenced_table_name IS NOT NULL                           -- só as colunas que são chaves estrangeiras
ORDER BY table_name, column_name;

-- 4a) Ordens de serviço que não têm nenhuma peça lançada (normal para serviços de mão de obra, mas vale olhar)
SELECT o.id AS ordem, o.descricao, o.status
FROM ordens_servico o
LEFT JOIN itens_ordem i ON i.ordem_id = o.id                      -- tenta achar itens da ordem
WHERE i.ordem_id IS NULL;                                         -- "não achou nenhum"

-- 4b) Peças que nunca foram usadas em nenhuma ordem (estoque parado?)
SELECT p.nome AS peca_sem_nenhum_uso
FROM pecas p
LEFT JOIN itens_ordem i ON i.peca_id = p.id
WHERE i.peca_id IS NULL;

-- 4c) Estoques com valor impossível (negativo)
SELECT p.id, p.nome, p.estoque_atual FROM pecas p WHERE p.estoque_atual < 0;

-- 4d) Ordens com data de saída ANTES da data de entrada (impossível no mundo real)
SELECT o.id, o.status, o.data_entrada, o.data_saida
FROM ordens_servico o
WHERE o.data_saida IS NOT NULL AND o.data_saida < o.data_entrada;

SELECT c.nome AS cliente,                                         -- cada cliente...
       COUNT(o.id) AS ordens,                                     -- ...quantas ordens de serviço teve...
       COALESCE(SUM(o.valor), 0) AS total                         -- ...e quanto pagou (0 se não tiver nenhuma com valor)
FROM clientes c
LEFT JOIN veiculos v ON v.cliente_id = c.id                       -- LEFT JOIN: inclui também quem nunca fez ordem
LEFT JOIN ordens_servico o ON o.veiculo_id = v.id
GROUP BY c.id, c.nome
ORDER BY total DESC;

SELECT user AS usuario, host FROM mysql.user ORDER BY user;       -- lista as contas existentes no servidor
