-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 3: Cada coisa no seu lugar
-- Praticódigo: clientes, veículos, chave estrangeira e JOIN
-- Pré-requisito: o banco e_letrica e a tabela clientes do Capítulo 2.
-- Todos os dados são fictícios.
-- ============================================================

USE e_letrica;                       -- diz que vamos trabalhar no banco e_letrica
SELECT id, nome FROM clientes;       -- mostra só o número (id) e o nome de cada cliente

INSERT INTO clientes (nome, telefone)          -- vai gravar mais um cliente...
VALUES ('Sandra Lima', '00977773333');         -- ...com este nome e este telefone

CREATE TABLE veiculos (                        -- cria a tabela veiculos
  id INT AUTO_INCREMENT PRIMARY KEY,           -- número único de cada veículo, gerado sozinho
  cliente_id INT NOT NULL,                     -- o número do cliente dono deste veículo
  tipo VARCHAR(20) NOT NULL,                   -- bicicleta, moto ou carro
  modelo VARCHAR(60) NOT NULL,                 -- o modelo do veículo
  placa VARCHAR(10),                           -- a placa (bicicleta não tem, pode ficar vazio)
  FOREIGN KEY (cliente_id) REFERENCES clientes(id)  -- liga cada veículo a um cliente que já existe
);

-- No livro, você descobre o número da Sandra com SELECT id, nome FROM clientes;
-- e troca o "3" pelo número que viu. Aqui, o script descobre sozinho:
SET @sandra = (SELECT id FROM clientes WHERE nome = 'Sandra Lima' LIMIT 1);

INSERT INTO veiculos (cliente_id, tipo, modelo)   -- vai gravar um veículo novo...
VALUES (@sandra, 'bicicleta', 'Bike urbana elétrica');  -- ...da Sandra

INSERT INTO veiculos (cliente_id, tipo, modelo)   -- e mais um...
VALUES (@sandra, 'moto', 'Moto elétrica 48V');    -- ...da mesma cliente

-- ERRO PROPOSITAL (descomente para ver o MySQL recusar):
-- tenta gravar um veículo de um cliente que não existe (o 99).
-- Leia a mensagem: ela fala em "foreign key".
-- INSERT INTO veiculos (cliente_id, tipo, modelo)
-- VALUES (99, 'carro', 'Carro elétrico compacto');

SELECT clientes.nome, veiculos.tipo, veiculos.modelo   -- mostra o nome, o tipo e o modelo...
FROM clientes                                          -- ...juntando a tabela de clientes...
JOIN veiculos ON veiculos.cliente_id = clientes.id;    -- ...com a de veículos, pelo número do cliente
