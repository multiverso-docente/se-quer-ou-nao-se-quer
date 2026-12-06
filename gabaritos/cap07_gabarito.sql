-- ============================================================
-- Gabarito comentado: Capítulo 7 (Ou tudo, ou nada)
-- Tente o desafio ANTES de ler. O gabarito só ajuda se você já pensou.
-- Pré-requisito: o banco como ficou no fim do Capítulo 7
-- (a ordem 6 existe e ainda não tem peças; a peça 2 é a pastilha de freio).
-- ============================================================

USE e_letrica;

-- 1. A transação completa: baixar o estoque, registrar a peça, somar o valor.
START TRANSACTION;                                          -- abre o pacote

-- (a) Tranca a linha da peça e confere o estoque ANTES de vender.
--     Se a vendedora do outro lado do balcão fizer o mesmo, ela espera aqui.
SELECT estoque_atual FROM pecas WHERE id = 2 FOR UPDATE;
--     A aplicação olha o resultado: se for 0, dá ROLLBACK e avisa "sem estoque".

UPDATE pecas                                                -- baixa uma unidade do estoque...
SET estoque_atual = estoque_atual - 1
WHERE id = 2 AND estoque_atual >= 1;                        -- ...só se houver (cinto e suspensório)
SELECT ROW_COUNT() AS linhas_afetadas;                      -- 1 = baixou; 0 = não havia estoque: ROLLBACK!

INSERT INTO itens_ordem (ordem_id, peca_id, quantidade)     -- (b) registra a peça na ordem 6
VALUES (6, 2, 1);                                           -- (falha se a ordem 6 não existir: ROLLBACK!)

UPDATE ordens_servico                                       -- (c) soma o valor da peça (R$ 35,00)...
SET valor = COALESCE(valor, 0) + 35.00                      -- COALESCE troca NULL por 0; NULL + 35 continuaria NULL
WHERE id = 6;

COMMIT;                                                     -- confirma tudo, ou nada

SELECT estoque_atual FROM pecas WHERE id = 2;               -- 19 (eram 20)
SELECT * FROM itens_ordem WHERE ordem_id = 6;               -- a pastilha na ordem 6
SELECT id, valor FROM ordens_servico WHERE id = 6;          -- 35.00

-- 2. Em que ponto dar ROLLBACK (duas situações, entre várias):
--    a) O estoque da peça é 0: o UPDATE com "estoque_atual >= 1" afeta 0 linhas
--       (ROW_COUNT() = 0). Não há o que vender: desfaz e avisa a vendedora.
--    b) A ordem não existe (ou já está entregue/fechada): o INSERT falha por chave
--       estrangeira (ou a aplicação confere o status antes). Sem a ordem, a baixa do
--       estoque não pode ficar: desfaz tudo.
--    (Também vale: erro de conexão no meio, impasse detectado pelo banco, queda de luz.)

-- 3. Duas vendedoras, a última pastilha: SELECT ... FOR UPDATE na linha da peça,
--    logo no início da transação (a primeira linha de dentro do pacote),
--    como na Cena 2 do Capítulo 7. A segunda espera a primeira terminar e,
--    ao ler, já vê o estoque depois da venda.

-- 4. Classificação pelo ACID:
--    a) a luz cai e o estoque diminui sem a ordem registrar a peça  -> ATOMICIDADE
--    b) dois vendedores vendem a mesma unidade                      -> ISOLAMENTO
--    c) a venda foi confirmada, o computador desligou, e a venda sumiu -> DURABILIDADE
--    d) uma venda deixa o estoque em -1                             -> CONSISTÊNCIA
--       (o CHECK do Capítulo 5 impede isso)

-- 5. SEM RODAR no banco do livro: DROP TABLE dentro de um pacote.
--    DROP TABLE pecas_compativeis;  ROLLBACK;
--    -> A tabela NÃO volta. Comandos que mudam a ESTRUTURA (CREATE, DROP, ALTER)
--       confirmam o pacote sozinhos (commit implícito), e o ROLLBACK não os alcança.
--    DELETE FROM pecas_compativeis;  ROLLBACK;
--    -> As linhas VOLTAM: DELETE mexe nos DADOS, e dados dentro de um pacote
--       ainda aberto se desfazem.
--    Se quiser comprovar, faça num banco de teste (veja o bloco abaixo), nunca no da e-létrica.

-- ---------------- COMPROVAÇÃO (num banco de teste descartável) ----------------
-- CREATE DATABASE IF NOT EXISTS teste_descartavel;
-- USE teste_descartavel;
-- CREATE TABLE t (id INT PRIMARY KEY);
-- INSERT INTO t VALUES (1), (2), (3);
--
-- START TRANSACTION; DELETE FROM t; ROLLBACK;
-- SELECT COUNT(*) FROM t;                  -- 3: o DELETE foi desfeito
--
-- START TRANSACTION; DROP TABLE t; ROLLBACK;
-- SELECT COUNT(*) FROM t;                  -- ERRO: a tabela não existe mais
--
-- DROP DATABASE teste_descartavel;
-- ------------------------------------------------------------------------------
