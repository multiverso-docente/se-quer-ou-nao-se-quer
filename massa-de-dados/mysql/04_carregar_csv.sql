-- CARREGAR OS ARQUIVOS CSV no MySQL (a testar)
-- Os CSVs também servem para abrir no Excel ou no Planilhas Google.
-- LOAD DATA LOCAL INFILE lê um arquivo do SEU computador. Duas exigências:
--   1) abra o cliente assim:   mysql --local-infile=1 -u root -p      (no Windows, na pasta bin do MySQL)
--   2) o servidor precisa permitir:   SET GLOBAL local_infile = 1;    (como administrador)
-- Se as últimas colunas vierem com um caractere estranho (arquivo com final de linha do Windows), troque '\n' por '\r\n' nos comandos.

-- O LOAD DATA exige o caminho escrito dentro do próprio comando: troque, nos CINCO comandos abaixo,
-- o trecho /CAMINHO/COMPLETO/ATÉ/ pela pasta onde você guardou o repositório
-- (exemplo no Windows: C:/livro/massa-de-dados/csv/clientes.csv).

DROP DATABASE IF EXISTS e_letrica_massa_csv;
CREATE DATABASE e_letrica_massa_csv CHARACTER SET utf8mb4;
USE e_letrica_massa_csv;

CREATE TABLE clientes LIKE e_letrica_massa.clientes;
CREATE TABLE veiculos LIKE e_letrica_massa.veiculos;
CREATE TABLE pecas LIKE e_letrica_massa.pecas;
CREATE TABLE ordens_servico LIKE e_letrica_massa.ordens_servico;
CREATE TABLE itens_ordem LIKE e_letrica_massa.itens_ordem;

LOAD DATA LOCAL INFILE '/CAMINHO/COMPLETO/ATÉ/massa-de-dados/csv/clientes.csv'
  INTO TABLE clientes CHARACTER SET utf8mb4
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
  (id, nome, telefone);

LOAD DATA LOCAL INFILE '/CAMINHO/COMPLETO/ATÉ/massa-de-dados/csv/veiculos.csv'
  INTO TABLE veiculos CHARACTER SET utf8mb4
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
  (id, cliente_id, tipo, modelo, @placa)
  SET placa = NULLIF(@placa, '');                       -- célula vazia vira NULL

LOAD DATA LOCAL INFILE '/CAMINHO/COMPLETO/ATÉ/massa-de-dados/csv/pecas.csv'
  INTO TABLE pecas CHARACTER SET utf8mb4
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
  (id, nome, estoque_atual, fornecedor_id);

LOAD DATA LOCAL INFILE '/CAMINHO/COMPLETO/ATÉ/massa-de-dados/csv/ordens_servico.csv'
  INTO TABLE ordens_servico CHARACTER SET utf8mb4
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
  (id, veiculo_id, data_entrada, descricao, @saida, @valor, status, tecnico_id)
  SET data_saida = NULLIF(@saida, ''), valor = NULLIF(@valor, '');

LOAD DATA LOCAL INFILE '/CAMINHO/COMPLETO/ATÉ/massa-de-dados/csv/itens_ordem.csv'
  INTO TABLE itens_ordem CHARACTER SET utf8mb4
  FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n' IGNORE 1 LINES
  (ordem_id, peca_id, quantidade);

SELECT COUNT(*) AS clientes FROM clientes;                -- esperado: 2000
SELECT COUNT(*) AS ordens FROM ordens_servico;            -- esperado: 12000
