-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 7: Ou tudo, ou nada
-- Praticódigo, Partes 1 a 3: o desastre, o pacote e a máquina do tempo
-- Pré-requisito: o banco como ficou no fim do Capítulo 6.
-- A Parte 4 (duas janelas) está em 02_duas_janelas.sql.
-- Todos os dados são fictícios.
-- ============================================================
-- COMO USAR: rode no cliente de linha de comando, UM BLOCO DE CADA VEZ
-- (copie e cole). Os trechos marcados ERRO PROPOSITAL estão comentados:
-- descomente e rode logo em seguida, olhando o resultado de cada passo.
-- Não use "source" no arquivo inteiro, porque o primeiro erro o interrompe
-- e deixaria um pacote aberto.
-- ============================================================

USE e_letrica;                                              -- vamos trabalhar no banco e_letrica

-- ------------------------------------------------------------
-- Parte 1: o desastre, reproduzido (SEM pacote)
-- ------------------------------------------------------------
UPDATE pecas SET estoque_atual = 5 WHERE id = 1;            -- deixa a bateria com 5 no estoque (ponto de partida)

UPDATE pecas                                                -- PASSO 1: tira uma bateria do estoque...
SET estoque_atual = estoque_atual - 1
WHERE id = 1;

-- >>> ERRO PROPOSITAL: o passo 2 falha, porque a ordem 99 não existe
-- INSERT INTO itens_ordem (ordem_id, peca_id, quantidade)     -- PASSO 2: registra a peça na ordem de serviço...
-- VALUES (99, 1, 1);                                          -- ...mas a ordem 99 não existe: o passo 2 falha!
-- <<<

SELECT estoque_atual FROM pecas WHERE id = 1;               -- quantas baterias o banco acha que há?
-- Quantas sobraram? E em qual ordem de serviço aparece a que saiu?
-- Era isso o que o Nando viu na sexta-feira.

-- ------------------------------------------------------------
-- Parte 2: o mesmo gesto, num pacote só
-- ------------------------------------------------------------
UPDATE pecas SET estoque_atual = 5 WHERE id = 1;            -- volta o estoque para 5

START TRANSACTION;                                          -- abre o pacote: tudo o que vier agora só vale se for confirmado

UPDATE pecas                                                -- PASSO 1: tira uma bateria do estoque...
SET estoque_atual = estoque_atual - 1
WHERE id = 1;

-- >>> ERRO PROPOSITAL: o passo 2 continua falhando (ordem 99 não existe)
-- INSERT INTO itens_ordem (ordem_id, peca_id, quantidade)     -- PASSO 2: registra a peça...
-- VALUES (99, 1, 1);
-- <<<

ROLLBACK;                                                   -- desfaz o pacote inteiro, como se nada tivesse acontecido

SELECT estoque_atual FROM pecas WHERE id = 1;               -- e agora, quantas baterias há? Compare com a Parte 1.

-- O caso feliz, com uma ordem que existe (a 5):
START TRANSACTION;                                          -- abre o pacote

UPDATE pecas                                                -- PASSO 1: tira uma bateria do estoque...
SET estoque_atual = estoque_atual - 1
WHERE id = 1;

INSERT INTO itens_ordem (ordem_id, peca_id, quantidade)     -- PASSO 2: registra a peça na ordem 5
VALUES (5, 1, 1);

COMMIT;                                                     -- confirma o pacote: agora vale e é definitivo

SELECT estoque_atual FROM pecas WHERE id = 1;               -- mostra o estoque
SELECT * FROM itens_ordem;                                  -- mostra as peças usadas nas ordens

-- ------------------------------------------------------------
-- Parte 3: a máquina do tempo (um pouco)
-- ------------------------------------------------------------
-- Se você usa o MySQL Workbench: ele vai RECUSAR o DELETE abaixo (erro 1175),
-- por não ter WHERE. Rode SET SQL_SAFE_UPDATES = 0; ANTES do START TRANSACTION
-- e SET SQL_SAFE_UPDATES = 1; quando terminar. No cliente de linha de comando
-- não é preciso.

START TRANSACTION;                                          -- abre o pacote

DELETE FROM pecas_compativeis;                              -- apaga TUDO da tabela (esquecemos o WHERE!)

SELECT COUNT(*) FROM pecas_compativeis;                     -- quantas linhas restam?

ROLLBACK;                                                   -- desfaz

SELECT COUNT(*) FROM pecas_compativeis;                     -- e agora?

-- Repare COMO você foi salvo: não foi por backup, foi por ter aberto o pacote antes.
SELECT @@autocommit;                                        -- mostra 1 (ligado) ou 0 (desligado)
-- O valor 1 quer dizer que, FORA de um pacote, cada comando é confirmado sozinho,
-- na hora, sem volta. Foi por isso que o DELETE do Capítulo 4 não perdoava.
