-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 6: Cada coisa no seu lugar (de novo)
-- Praticódigo, Partes 3 e 4: arrumar a casa e repetir os experimentos
-- Pré-requisito: 01_planilha_do_nando.sql já rodado (inclusive o INSERT que repõe o pneu).
-- Todos os dados são fictícios.
-- ============================================================
-- Se você usa o MySQL Workbench, os UPDATE desta parte podem pedir
-- SET SQL_SAFE_UPDATES = 0; (e depois = 1). Veja a nota do Capítulo 4.
-- ============================================================

USE e_letrica;

-- Parte 3: antes de tudo, conserte a contradição que o Experimento 1 criou
UPDATE estoque_nando                             -- corrige o telefone...
SET fornecedor_telefone = '0033339999'           -- ...para o número novo...
WHERE fornecedor = 'Voltaço Baterias';           -- ...em TODAS as linhas desse fornecedor

-- Uma tabela só para os fornecedores, cada um UMA vez:
CREATE TABLE fornecedores (                      -- cria a tabela de fornecedores
  id INT AUTO_INCREMENT PRIMARY KEY,             -- número único de cada fornecedor
  nome VARCHAR(80) NOT NULL UNIQUE,              -- nome (obrigatório e sem repetir)
  telefone VARCHAR(20),                          -- telefone
  endereco VARCHAR(120)                          -- endereço
);

INSERT INTO fornecedores (nome, telefone, endereco)         -- grava os fornecedores...
SELECT DISTINCT fornecedor, fornecedor_telefone, fornecedor_endereco   -- ...tirando-os da planilha, sem repetir
FROM estoque_nando;

INSERT INTO fornecedores (nome, telefone)        -- e grava o fornecedor novo, que não tinha peça
VALUES ('Ciclo Rápido', '0033335555');           -- (agora é possível!)

SELECT * FROM fornecedores;                      -- confira: quatro fornecedores, um registro para cada

-- Agora, ligue as peças (a tabela pecas do capítulo anterior) aos fornecedores:
INSERT INTO pecas (nome, estoque_atual)          -- grava as peças que ainda não estão em pecas...
SELECT peca, estoque FROM estoque_nando          -- ...vindas da planilha...
WHERE peca NOT IN (SELECT nome FROM pecas);      -- ...se o nome ainda não existir lá

ALTER TABLE pecas ADD COLUMN fornecedor_id INT;  -- acrescenta a coluna do fornecedor (aceita vazio por enquanto)

UPDATE pecas                                     -- preenche o fornecedor de cada peça:
JOIN estoque_nando ON estoque_nando.peca = pecas.nome            -- junta com a planilha, pelo nome da peça...
JOIN fornecedores ON fornecedores.nome = estoque_nando.fornecedor  -- ...e com a tabela nova de fornecedores...
SET pecas.fornecedor_id = fornecedores.id;                        -- ...gravando o número do fornecedor

-- Antes de exigir que toda peça tenha fornecedor, confira se alguma ficou sem.
-- O resultado deve vir VAZIO:
SELECT id, nome FROM pecas WHERE fornecedor_id IS NULL;   -- peças que ficaram sem fornecedor

-- E se devolveu alguma peça? Quase sempre é o Pneu aro 20: a linha dele não foi
-- reposta no Experimento 3. NUNCA preencha o vazio com um número qualquer só
-- para o comando passar. O conserto honesto é ensinar ao banco o que faltou:
--   INSERT IGNORE INTO fornecedores (nome, telefone, endereco)
--   SELECT DISTINCT fornecedor, fornecedor_telefone, fornecedor_endereco
--   FROM estoque_nando;
--   UPDATE pecas
--   JOIN estoque_nando ON estoque_nando.peca = pecas.nome
--   JOIN fornecedores ON fornecedores.nome = estoque_nando.fornecedor
--   SET pecas.fornecedor_id = fornecedores.id;
-- e repetir a consulta de conferência acima.

ALTER TABLE pecas MODIFY fornecedor_id INT NOT NULL;              -- agora toda peça precisa ter fornecedor
ALTER TABLE pecas
  ADD FOREIGN KEY (fornecedor_id) REFERENCES fornecedores(id);    -- e ele precisa existir na tabela de fornecedores

SELECT id, nome FROM pecas;                      -- anote os números das peças para o próximo passo

-- Por último, a lista de veículos compatíveis, que não pode continuar espremida
-- numa célula. Cada par "peça e modelo" vira uma linha.
-- CONFIRA antes se os números das peças (a consulta acima) são os do exemplo:
-- 1 Bateria, 2 Pastilha, 3 Pneu, 4 Carregador, 5 Controlador. Se não forem, ajuste.
CREATE TABLE pecas_compativeis (                 -- cria a tabela que diz qual peça serve em qual modelo
  peca_id INT NOT NULL,                          -- qual peça
  modelo VARCHAR(60) NOT NULL,                   -- em qual modelo de veículo ela serve
  PRIMARY KEY (peca_id, modelo),                 -- a dupla identifica a linha: não repete o mesmo par
  FOREIGN KEY (peca_id) REFERENCES pecas(id)     -- a peça precisa existir
);

INSERT INTO pecas_compativeis (peca_id, modelo) VALUES    -- uma linha para cada par peça/modelo
(1, 'Moto elétrica 48V'),   (1, 'Scooter elétrica'),      -- peça 1: Bateria 48V
(2, 'Moto elétrica 48V'),   (2, 'Bike urbana elétrica'),  -- peça 2: Pastilha de freio
(3, 'Bike urbana elétrica'),(3, 'Bike elétrica dobrável'),-- peça 3: Pneu aro 20
(4, 'Moto elétrica 48V'),   (4, 'Scooter elétrica'),      -- peça 4: Carregador 48V
(5, 'Moto elétrica 48V');                                  -- peça 5: Controlador 48V

-- Parte 4: repita os experimentos, na casa arrumada
UPDATE fornecedores                              -- muda o telefone da Voltaço...
SET telefone = '0033330000'                      -- ...para outro número...
WHERE nome = 'Voltaço Baterias';                 -- ...em um único lugar

SELECT pecas.nome AS peca, fornecedores.nome AS fornecedor, fornecedores.telefone   -- mostra a peça, o fornecedor e o telefone...
FROM pecas                                                                          -- ...a partir das peças...
JOIN fornecedores ON fornecedores.id = pecas.fornecedor_id;                         -- ...juntando com os fornecedores

SELECT pecas.nome                                                      -- quais peças servem para...
FROM pecas
JOIN pecas_compativeis ON pecas_compativeis.peca_id = pecas.id         -- ...juntando com a tabela de compatibilidade...
WHERE pecas_compativeis.modelo = 'Moto elétrica 48V';                  -- ...a moto elétrica 48V?

SELECT COUNT(DISTINCT modelo) AS modelos FROM pecas_compativeis;      -- quantos modelos diferentes existem?

-- O Ciclo Rápido está no banco, sem nenhuma peça? E a Roda Viva continua aqui,
-- com telefone e endereço, mesmo que um dia o pneu saia da lista de peças?
SELECT * FROM fornecedores WHERE nome = 'Roda Viva Pneus';

-- (Não tente apagar o pneu de pecas agora: ele está ligado à tabela de
-- compatibilidades e o banco recusa, com o erro 1451. Os próximos capítulos
-- usam estes dados.)

-- Limpe a casa: apague a planilha antiga, que já cumpriu o papel.
DROP TABLE estoque_nando;

-- ------------------------------------------------------------
-- Exemplo apenas para LEITURA (você já criou esta tabela acima; não rode de novo):
-- o modelo físico da tabela de fornecedores, com motor e conjunto de caracteres declarados.
--
-- CREATE TABLE fornecedores (
--   id INT AUTO_INCREMENT PRIMARY KEY,
--   nome VARCHAR(80) NOT NULL UNIQUE,
--   telefone VARCHAR(20),
--   endereco VARCHAR(120)
-- ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
-- ------------------------------------------------------------
