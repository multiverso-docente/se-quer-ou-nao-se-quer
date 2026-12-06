-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 2: Quem toma conta do armário
-- Praticódigo: o primeiro banco, a primeira tabela, o primeiro dado
-- Todos os dados são fictícios.
-- ============================================================
-- Como usar: entre no MySQL (Windows: MySQL Command Line Client;
-- Linux: sudo mysql) e rode, linha a linha ou com:  source 01_primeiro_banco.sql
-- ============================================================

CREATE DATABASE e_letrica;           -- cria o banco de dados e_letrica
SHOW DATABASES;                      -- lista os bancos que existem neste servidor
USE e_letrica;                       -- diz ao MySQL que vamos trabalhar dentro do e_letrica

CREATE TABLE clientes (              -- cria uma tabela chamada clientes
  id INT AUTO_INCREMENT PRIMARY KEY, -- um número único para cada cliente, gerado sozinho
  nome VARCHAR(100) NOT NULL,        -- o nome (até 100 caracteres); NULL não é aceito
  telefone VARCHAR(20)               -- o telefone, guardado como texto
);

INSERT INTO clientes (nome, telefone)          -- vai gravar um cliente novo...
VALUES ('Maurício Peixoto', '00988881111');    -- ...com este nome e este telefone

SELECT * FROM clientes;              -- mostra todos os clientes gravados

-- Se o acento saiu torto no Windows, tente antes:  SET NAMES utf8mb4;

-- Teste da persistência: reinicie o computador (ou a máquina virtual),
-- entre no MySQL de novo e rode apenas as três linhas abaixo.
-- O Maurício continua lá?
-- USE e_letrica;
-- SELECT * FROM clientes;
