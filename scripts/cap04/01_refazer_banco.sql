-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 4: Sem medo
-- Praticódigo, parte 1: refazer o banco com dados de exemplo
-- Todos os dados são fictícios (telefones com DDD "00").
-- ============================================================
-- ATENÇÃO: este script APAGA as tabelas da e-létrica e as recria.
-- É seguro aqui, porque é só o nosso laboratório, mas o DROP TABLE
-- não pede confirmação. Nunca o rode num banco de verdade sem ter
-- certeza (e sem backup).
-- ============================================================

CREATE DATABASE IF NOT EXISTS e_letrica;         -- garante que o banco existe (no livro ele já existe)
USE e_letrica;                                   -- vamos trabalhar no banco e_letrica

DROP TABLE IF EXISTS ordens_servico;             -- apaga a tabela de ordens, se existir
DROP TABLE IF EXISTS veiculos;                   -- apaga a tabela de veículos, se existir
DROP TABLE IF EXISTS clientes;                   -- apaga a tabela de clientes, se existir

CREATE TABLE clientes (                          -- recria a tabela de clientes
  id INT AUTO_INCREMENT PRIMARY KEY,             -- número único de cada cliente
  nome VARCHAR(100) NOT NULL,                    -- nome (obrigatório)
  telefone VARCHAR(20)                           -- telefone, como texto
);

CREATE TABLE veiculos (                          -- recria a tabela de veículos
  id INT AUTO_INCREMENT PRIMARY KEY,             -- número único de cada veículo
  cliente_id INT NOT NULL,                       -- o dono do veículo
  tipo VARCHAR(20) NOT NULL,                     -- bicicleta, moto ou carro
  modelo VARCHAR(60) NOT NULL,                   -- modelo do veículo
  placa VARCHAR(10),                             -- placa (pode ficar vazia)
  FOREIGN KEY (cliente_id) REFERENCES clientes(id)  -- liga o veículo ao cliente
);

CREATE TABLE ordens_servico (                    -- cria a tabela de ordens de serviço
  id INT AUTO_INCREMENT PRIMARY KEY,             -- número único da ordem
  veiculo_id INT NOT NULL,                       -- o veículo que está em serviço
  data_entrada DATE NOT NULL,                    -- dia em que o veículo entrou
  descricao VARCHAR(120) NOT NULL,               -- o problema ou serviço
  data_saida DATE,                               -- dia de saída (vazio enquanto está na oficina)
  valor DECIMAL(8,2),                            -- valor em reais, com duas casas decimais
  status VARCHAR(20) NOT NULL,                   -- em andamento, aguardando peça, pronta ou entregue
  FOREIGN KEY (veiculo_id) REFERENCES veiculos(id)  -- liga a ordem a um veículo
);

INSERT INTO clientes (id, nome, telefone) VALUES      -- grava seis clientes de uma vez
(1, 'Maurício Peixoto', '00988881111'),
(2, 'Helena Duarte',    '00988882222'),
(3, 'Sandra Lima',      '00977773333'),
(4, 'Rogério Matos',    '00966664444'),
(5, 'Tânia Bastos',     '00955555555'),
(6, 'Paulo Cunha',      '00944446666');

INSERT INTO veiculos (id, cliente_id, tipo, modelo, placa) VALUES   -- grava sete veículos
(1, 1, 'bicicleta', 'Bike elétrica dobrável',   NULL),
(2, 2, 'moto',      'Moto elétrica 48V',        'ABC1D23'),
(3, 3, 'bicicleta', 'Bike urbana elétrica',     NULL),
(4, 3, 'moto',      'Moto elétrica 48V',        'QWE4R56'),
(5, 4, 'carro',     'Carro elétrico compacto',  'JKL7M89'),
(6, 5, 'bicicleta', 'Bike elétrica de carga',   NULL),
(7, 6, 'moto',      'Scooter elétrica',         'TYU2I34');

INSERT INTO ordens_servico (id, veiculo_id, data_entrada, descricao, data_saida, valor, status) VALUES
(1, 1, '2026-09-28', 'Troca de bateria',              '2026-10-02', 480.00, 'entregue'),
(2, 2, '2026-10-05', 'Freio traseiro com ruído',      '2026-10-07',  90.00, 'entregue'),
(3, 3, '2026-10-14', 'Revisão dos seis meses',        '2026-10-16', 150.00, 'pronta'),
(4, 4, '2026-10-14', 'Bateria fraca',                 '2026-10-16', 620.00, 'pronta'),
(5, 5, '2026-10-12', 'Atualização do carregador',     NULL,         NULL,   'em andamento'),
(6, 6, '2026-10-15', 'Pneu furado',                   NULL,         NULL,   'em andamento'),
(7, 7, '2026-10-16', 'Controlador com falha',         NULL,         NULL,   'aguardando peça'),
(8, 2, '2026-10-17', 'Revisão geral',                 '2026-10-17', 200.00, 'pronta');
