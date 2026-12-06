-- ESTRUTURA do banco e_letrica_massa (para a massa de dados do livro)
-- Como usar (no cliente do MySQL):   source 00_estrutura_massa.sql      (barras normais no Windows)
-- ATENÇÃO: este script APAGA e recria o banco e_letrica_massa. Ele NÃO mexe no seu banco e_letrica.
-- É a mesma estrutura do livro (capítulos 3 a 6), mais duas tabelas novas: baterias_vendidas e leituras_sensores.

DROP DATABASE IF EXISTS e_letrica_massa;
CREATE DATABASE e_letrica_massa CHARACTER SET utf8mb4;
USE e_letrica_massa;

CREATE TABLE clientes (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  telefone VARCHAR(20)
);

CREATE TABLE veiculos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  cliente_id INT NOT NULL,
  tipo VARCHAR(20) NOT NULL,
  modelo VARCHAR(60) NOT NULL,
  placa VARCHAR(10),
  FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

CREATE TABLE tecnicos (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL
);

CREATE TABLE fornecedores (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL UNIQUE,
  telefone VARCHAR(20),
  endereco VARCHAR(120)
);

CREATE TABLE pecas (
  id INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(80) NOT NULL,
  estoque_atual INT NOT NULL DEFAULT 0,
  fornecedor_id INT NOT NULL,
  FOREIGN KEY (fornecedor_id) REFERENCES fornecedores(id),
  CONSTRAINT estoque_nao_negativo CHECK (estoque_atual >= 0)
);

CREATE TABLE pecas_compativeis (
  peca_id INT NOT NULL,
  modelo VARCHAR(60) NOT NULL,
  PRIMARY KEY (peca_id, modelo),
  FOREIGN KEY (peca_id) REFERENCES pecas(id)
);

CREATE TABLE ordens_servico (
  id INT AUTO_INCREMENT PRIMARY KEY,
  veiculo_id INT NOT NULL,
  data_entrada DATE NOT NULL,
  descricao VARCHAR(120) NOT NULL,
  data_saida DATE,
  valor DECIMAL(8,2),
  status VARCHAR(20) NOT NULL,
  tecnico_id INT NOT NULL,
  FOREIGN KEY (veiculo_id) REFERENCES veiculos(id),
  FOREIGN KEY (tecnico_id) REFERENCES tecnicos(id)
);

CREATE TABLE itens_ordem (
  ordem_id INT NOT NULL,
  peca_id INT NOT NULL,
  quantidade INT NOT NULL,
  PRIMARY KEY (ordem_id, peca_id),
  FOREIGN KEY (ordem_id) REFERENCES ordens_servico(id),
  FOREIGN KEY (peca_id) REFERENCES pecas(id)
);

-- Novas, do Capítulo 13:
CREATE TABLE baterias_vendidas (
  codigo VARCHAR(10) PRIMARY KEY,
  cliente_id INT NOT NULL,
  modelo VARCHAR(10) NOT NULL,
  vendida_em DATE NOT NULL,
  FOREIGN KEY (cliente_id) REFERENCES clientes(id)
);

-- As leituras dos sensores, no formato de TABELA (para comparar com o MongoDB).
-- Repare: SEM índices de propósito, para você criá-los e medir (Capítulo 8).
CREATE TABLE leituras_sensores (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  bateria VARCHAR(10) NOT NULL,
  modelo VARCHAR(10) NOT NULL,
  temperatura DECIMAL(4,1) NOT NULL,
  carga INT NOT NULL,
  vibracao DECIMAL(3,2),
  latitude DECIMAL(8,5),
  longitude DECIMAL(8,5),
  momento DATETIME NOT NULL
);
