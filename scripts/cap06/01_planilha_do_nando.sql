-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 6: Cada coisa no seu lugar (de novo)
-- Praticódigo, Partes 1 e 2: a planilha do Nando e dez minutos de brincadeira
-- Pré-requisito: o banco como ficou no fim do Capítulo 5.
-- Todos os dados são fictícios (telefones com DDD "00").
-- ============================================================
-- Se você usa o MySQL Workbench, alguns UPDATE podem ser recusados com o
-- erro 1175 (safe update mode). A saída está na nota do Capítulo 4.
-- ERROS PROPOSITAIS: os blocos marcados estão comentados; descomente um de
-- cada vez e rode no cliente de linha de comando.
-- ============================================================

USE e_letrica;                                   -- vamos trabalhar no banco e_letrica

-- Parte 1: a planilha do Nando, do jeito que está
CREATE TABLE estoque_nando (                     -- cria a planilha do Nando como tabela
  id INT AUTO_INCREMENT PRIMARY KEY,             -- número único de cada linha
  peca VARCHAR(80) NOT NULL,                     -- nome da peça (obrigatório)
  compatibilidade VARCHAR(150),                  -- lista de veículos em que a peça serve, separados por vírgula
  estoque INT NOT NULL,                          -- quantas unidades há
  fornecedor VARCHAR(80) NOT NULL,               -- nome do fornecedor (obrigatório)
  fornecedor_telefone VARCHAR(20),               -- telefone do fornecedor
  fornecedor_endereco VARCHAR(120)               -- endereço do fornecedor
);

INSERT INTO estoque_nando (peca, compatibilidade, estoque, fornecedor, fornecedor_telefone, fornecedor_endereco) VALUES
('Bateria 48V',       'Moto elétrica 48V, Scooter elétrica',          5, 'Voltaço Baterias', '0033331111', 'Rua das Baterias, 10'),
('Carregador 48V',    'Moto elétrica 48V, Scooter elétrica',          7, 'Voltaço Baterias', '0033331111', 'Rua das Baterias, 10'),
('Pastilha de freio', 'Moto elétrica 48V, Bike urbana elétrica',     20, 'Circuito Norte',   '0033332222', 'Av. do Norte, 250'),
('Pneu aro 20',       'Bike urbana elétrica, Bike elétrica dobrável', 8, 'Roda Viva Pneus',  '0033334444', 'Rua do Aro, 77'),
('Controlador 48V',   'Moto elétrica 48V',                            2, 'Circuito Norte',   '0033332222', 'Av. do Norte, 250');

SELECT * FROM estoque_nando;                     -- mostra a planilha completa

-- Parte 2: dez minutos de brincadeira
-- Experimento 1: o fornecedor mudou de telefone. O Nando corrige só a primeira linha:
UPDATE estoque_nando                             -- muda dados que já existem...
SET fornecedor_telefone = '0033339999'           -- ...trocando o telefone...
WHERE id = 1;                                    -- ...só na linha 1 (o Nando esqueceu a linha 2)

SELECT DISTINCT fornecedor, fornecedor_telefone  -- mostra cada par fornecedor/telefone, sem repetir
FROM estoque_nando
ORDER BY fornecedor;                             -- em ordem alfabética
-- Quantos telefones a Voltaço tem agora?

-- Experimento 2: chegou um fornecedor novo, que ainda não vendeu nada.
-- >>> ERRO PROPOSITAL (descomente as linhas abaixo)
-- INSERT INTO estoque_nando (fornecedor, fornecedor_telefone)
-- VALUES ('Ciclo Rápido', '0033335555');
-- <<<
-- Esperado: Error 1364 (Field 'peca' doesn't have a default value)
-- O que o MySQL reclama? E qual é a consequência para quem só quer guardar o telefone de um fornecedor?

-- Experimento 3: acabou o estoque de pneus e a peça saiu da lista.
DELETE FROM estoque_nando WHERE id = 4;          -- apaga a linha do pneu aro 20

SELECT DISTINCT fornecedor FROM estoque_nando;   -- mostra os fornecedores que ainda existem
-- Onde foi parar a Roda Viva Pneus? Você ainda sabe o telefone e o endereço dela?

-- NÃO PULE ESTE COMANDO: ele repõe a linha do pneu, e a Parte 3 depende dela.
-- (A linha volta com outro número, o id, e isso não atrapalha.)
INSERT INTO estoque_nando (peca, compatibilidade, estoque, fornecedor, fornecedor_telefone, fornecedor_endereco)
VALUES ('Pneu aro 20', 'Bike urbana elétrica, Bike elétrica dobrável', 8, 'Roda Viva Pneus', '0033334444', 'Rua do Aro, 77');

-- Experimento 4: quais peças servem para a "Moto elétrica 48V"?
SELECT peca FROM estoque_nando                   -- mostra as peças...
WHERE compatibilidade LIKE '%Moto elétrica 48V%';   -- ...cuja lista contém esse texto
-- Funcionou? E se alguém digitasse "Moto eletrica 48V" sem acento? E contar os modelos diferentes?
