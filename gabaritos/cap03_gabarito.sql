-- ============================================================
-- Gabarito comentado: Capítulo 3 (Cada coisa no seu lugar)
-- Tente o desafio ANTES de ler. O gabarito só ajuda se você já pensou.
-- Pré-requisito: as tabelas clientes e veiculos do Capítulo 3
-- (scripts/cap03/01_clientes_veiculos.sql).
-- ============================================================

USE e_letrica;

-- 1. O desenho, no papel (as setas leem-se "pertence a"):
--
--    clientes (id PK, nome, telefone)
--       ^
--       |  um cliente tem muitos veículos
--    veiculos (id PK, cliente_id FK, tipo, modelo, placa)
--       ^
--       |  um veículo tem muitas ordens de serviço
--    ordens_servico (id PK, veiculo_id FK, data_entrada, descricao, data_saida)

-- 2. A tabela, com chave primária e chave estrangeira para veiculos:
CREATE TABLE ordens_servico (
  id INT AUTO_INCREMENT PRIMARY KEY,                 -- o crachá de cada ordem
  veiculo_id INT NOT NULL,                           -- de qual veículo é a ordem
  data_entrada DATE NOT NULL,                        -- dia em que entrou
  descricao VARCHAR(120) NOT NULL,                   -- o problema relatado
  data_saida DATE,                                   -- pode ficar vazia enquanto o veículo está na oficina
  FOREIGN KEY (veiculo_id) REFERENCES veiculos(id)   -- nenhuma ordem aponta para o vazio
);

-- 3. Duas ordens (usamos os veículos da Sandra, achados pelo modelo):
INSERT INTO ordens_servico (veiculo_id, data_entrada, descricao)
VALUES ((SELECT id FROM veiculos WHERE modelo = 'Bike urbana elétrica' LIMIT 1),
        '2026-10-14', 'Revisão dos seis meses');

INSERT INTO ordens_servico (veiculo_id, data_entrada, descricao)
VALUES ((SELECT id FROM veiculos WHERE modelo = 'Moto elétrica 48V' LIMIT 1),
        '2026-10-14', 'Bateria fraca');

-- ...e a tentativa que deve FALHAR (veículo 99 não existe).
-- ERRO PROPOSITAL (descomente para ver): o MySQL responde com erro de foreign key.
-- INSERT INTO ordens_servico (veiculo_id, data_entrada, descricao)
-- VALUES (99, '2026-10-15', 'Veículo fantasma');

-- 4. O JOIN de três tabelas: nome do cliente, modelo do veículo, problema:
SELECT clientes.nome, veiculos.modelo, ordens_servico.descricao
FROM ordens_servico
JOIN veiculos ON veiculos.id = ordens_servico.veiculo_id
JOIN clientes ON clientes.id = veiculos.cliente_id;

-- 5. A data de saída vazia: o banco guarda NULL, que não é zero nem texto em branco.
--    Quer dizer "sem valor" ou "ainda não sei". Veja:
SELECT descricao, data_saida, data_saida IS NULL AS ainda_na_oficina
FROM ordens_servico;
