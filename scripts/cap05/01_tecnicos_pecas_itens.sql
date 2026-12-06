-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 5: Planta antes da obra
-- Praticódigo, Passo 6: do modelo lógico ao modelo físico
-- (Os passos 1 a 5 são de papel e caneta, sem computador: estão no livro.)
-- Pré-requisito: o banco como ficou no fim do Capítulo 4
-- (scripts/cap04/01_refazer_banco.sql já rodado).
-- Todos os dados são fictícios.
-- ============================================================
-- Sobre os ERROS PROPOSITAIS: os blocos marcados abaixo estão comentados.
-- Descomente UM de cada vez e rode: o MySQL vai recusar o comando, e o
-- objetivo é ler a mensagem. (Use o cliente de linha de comando; num
-- "source" de arquivo inteiro, o primeiro erro interrompe a leitura.)
-- ============================================================
-- Se você usa o MySQL Workbench, o UPDATE sem WHERE mais adiante pode ser
-- recusado com o erro 1175 (safe update mode). Veja a nota no Capítulo 4:
--   SET SQL_SAFE_UPDATES = 0;  ... comando ...  SET SQL_SAFE_UPDATES = 1;
-- ============================================================

USE e_letrica;                                   -- vamos trabalhar no banco e_letrica

CREATE TABLE tecnicos (                          -- cria a tabela de técnicos
  id INT AUTO_INCREMENT PRIMARY KEY,             -- número único de cada técnico
  nome VARCHAR(100) NOT NULL                     -- nome do técnico
);

CREATE TABLE pecas (                             -- cria a tabela de peças
  id INT AUTO_INCREMENT PRIMARY KEY,             -- número único de cada peça
  nome VARCHAR(80) NOT NULL,                     -- nome da peça
  estoque_atual INT NOT NULL DEFAULT 0           -- quantas unidades há no estoque (começa em zero)
);

INSERT INTO tecnicos (nome) VALUES ('Dalva Reis'), ('Rafael Nunes');     -- grava dois técnicos
INSERT INTO pecas (nome, estoque_atual) VALUES                           -- grava três peças
('Bateria 48V', 5), ('Pastilha de freio', 20), ('Pneu aro 20', 8);

-- A tabela do meio (liga ordens e peças e guarda a quantidade usada):
CREATE TABLE itens_ordem (                       -- cria a tabela do meio entre ordens e peças
  ordem_id INT NOT NULL,                         -- qual ordem de serviço usou a peça
  peca_id INT NOT NULL,                          -- qual peça foi usada
  quantidade INT NOT NULL,                       -- quantas unidades foram usadas
  PRIMARY KEY (ordem_id, peca_id),               -- a chave é a DUPLA: a mesma peça não repete na mesma ordem
  FOREIGN KEY (ordem_id) REFERENCES ordens_servico(id),   -- liga à ordem de serviço
  FOREIGN KEY (peca_id) REFERENCES pecas(id)               -- liga à peça
);

INSERT INTO itens_ordem (ordem_id, peca_id, quantidade)  -- grava as peças usadas
VALUES (4, 1, 1), (3, 2, 2);                             -- ordem 4 usou 1 bateria; ordem 3 usou 2 pastilhas

-- >>> ERRO PROPOSITAL 1 (descomente as linhas abaixo): repetir a mesma peça na mesma ordem
-- INSERT INTO itens_ordem (ordem_id, peca_id, quantidade)
-- VALUES (4, 1, 1);
-- <<<
-- Esperado: Error 1062 (Duplicate entry '4-1' for key ...PRIMARY)

-- >>> ERRO PROPOSITAL 2 (descomente as linhas abaixo): usar uma peça (a 99) que não existe
-- INSERT INTO itens_ordem (ordem_id, peca_id, quantidade)
-- VALUES (4, 99, 1);
-- <<<
-- Esperado: Error 1452 (Cannot add or update a child row: a foreign key constraint fails)
-- Pergunta: qual regra o banco defendeu em cada caso?

SELECT ordens_servico.descricao, pecas.nome, itens_ordem.quantidade   -- mostra o serviço, a peça e quantas...
FROM itens_ordem                                                       -- ...a partir da tabela do meio...
JOIN ordens_servico ON ordens_servico.id = itens_ordem.ordem_id        -- ...juntando com as ordens...
JOIN pecas ON pecas.id = itens_ordem.peca_id;                          -- ...e com as peças

-- A regra da Dalva: nenhum serviço sem técnico responsável.
-- Como as ordens que já existem não têm técnico, vamos por etapas:
ALTER TABLE ordens_servico ADD COLUMN tecnico_id INT;          -- acrescenta a coluna do técnico (ainda aceita vazio)
UPDATE ordens_servico SET tecnico_id = 1;                      -- preenche todas as ordens existentes com o técnico 1
ALTER TABLE ordens_servico MODIFY tecnico_id INT NOT NULL;     -- agora proíbe o vazio
ALTER TABLE ordens_servico
  ADD FOREIGN KEY (tecnico_id) REFERENCES tecnicos(id);        -- e liga a coluna à tabela de técnicos

-- >>> ERRO PROPOSITAL 3 (descomente as linhas abaixo): gravar uma ordem SEM técnico
-- INSERT INTO ordens_servico (veiculo_id, data_entrada, descricao, status)
-- VALUES (1, '2026-10-20', 'Ordem sem técnico', 'em andamento');
-- <<<
-- Esperado: Error 1364 (Field 'tecnico_id' doesn't have a default value)

-- Uma última regra, a do estoque: a quantidade nunca pode ficar negativa.
ALTER TABLE pecas
  ADD CONSTRAINT estoque_nao_negativo CHECK (estoque_atual >= 0);   -- cria a regra: o estoque não pode ser negativo

-- >>> ERRO PROPOSITAL 4 (descomente as linhas abaixo): deixar o estoque negativo
-- UPDATE pecas SET estoque_atual = -1 WHERE id = 1;
-- <<<
-- Esperado no MySQL 8: Error 3819 (Check constraint 'estoque_nao_negativo' is violated).
-- (No MariaDB o número do erro é 4025, mas a ideia é a mesma.)
-- Foi o próprio banco que defendeu a regra do estoque, sem ninguém pedir.
