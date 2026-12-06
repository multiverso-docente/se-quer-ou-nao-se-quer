-- ============================================================
-- Capítulo 10, Partes 6 e 7: o teste que quase ninguém faz e a recuperação de uma tabela só
-- FERRAMENTA: cliente do MySQL. Pré-requisito: a cópia e_letrica_para_teste.sql
-- feita no 02_fazer_o_backup.sh. Troque SEU-USUARIO pelo seu nome de usuário.
-- ============================================================

-- Parte 6: restaurar num banco de TESTE, e não por cima do banco real
CREATE DATABASE e_letrica_teste;                             -- cria um banco só para testar
USE e_letrica_teste;                                         -- passa a trabalhar dentro dele
-- Restaura a cópia nele (Windows: source C:/backups/e_letrica_para_teste.sql).
-- O comando source é do cliente: não escreva comentário na mesma linha dele.
source /home/SEU-USUARIO/backups/e_letrica_para_teste.sql

SHOW TABLES;                                                 -- as tabelas apareceram?
SELECT COUNT(*) FROM clientes;                               -- e os dados?

-- Parte 7: recuperar uma tabela só
USE e_letrica;                                               -- volta ao banco real
DELETE FROM itens_ordem;                                     -- OOPS: esqueceu o WHERE (ninguém aprendeu nada no Capítulo 4?)
SELECT COUNT(*) FROM itens_ordem;                            -- vazio

-- Há uma cópia da tabela no banco de teste: dá para trazê-la de volta
-- sem refazer o banco inteiro.
INSERT INTO e_letrica.itens_ordem                            -- grava na tabela do banco real...
SELECT * FROM e_letrica_teste.itens_ordem;                   -- ...tudo o que está na cópia do banco de teste

SELECT COUNT(*) FROM itens_ordem;                            -- voltou?

-- Pergunta de ouro: e as ordens feitas DEPOIS do backup? O que acontece com elas?
