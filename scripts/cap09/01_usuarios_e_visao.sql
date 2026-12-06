-- ============================================================
-- Se quer ou não se quer? SQL ou NoSQL (vol. 1)
-- Capítulo 9: Quem tem a chave
-- Praticódigo, Partes 1 e 3: criar usuários e uma visão
-- JANELA: ADM (entre como administrador). Parta do banco como ficou no fim do Cap. 8.
-- ============================================================
-- ATENÇÃO: as senhas deste script são DE EXEMPLO e todo mundo que lê o livro
-- as conhece. Num banco de verdade, NUNCA use uma senha de exemplo: crie uma
-- longa, única e guardada num gerenciador de senhas.
-- ============================================================

USE e_letrica;                                              -- vamos trabalhar no banco e_letrica

-- Parte 1: criar usuários que só podem o necessário
CREATE USER 'estagiario'@'localhost'                        -- cria o usuário "estagiario"...
IDENTIFIED BY 'Senha-de-Exemplo-1';                         -- ...com esta senha (que NÃO vale em lugar nenhum)

GRANT SELECT ON e_letrica.*                                 -- dá a ele permissão só de LER...
TO 'estagiario'@'localhost';                                -- ...todas as tabelas do banco e_letrica

CREATE USER 'loja_virtual'@'localhost'                      -- cria o usuário que o site da loja vai usar...
IDENTIFIED BY 'Senha-de-Exemplo-2';

GRANT SELECT ON e_letrica.pecas                             -- só pode LER o catálogo de peças...
TO 'loja_virtual'@'localhost';

GRANT SELECT ON e_letrica.pecas_compativeis                 -- ...e a lista de compatibilidades
TO 'loja_virtual'@'localhost';

SHOW GRANTS FOR 'estagiario'@'localhost';                   -- mostra o que o estagiário pode
SHOW GRANTS FOR 'loja_virtual'@'localhost';                 -- mostra o que a loja virtual pode
-- Leia as respostas. Em português claro, o que cada usuário pode e NÃO pode?

-- Parte 3: mostrar só uma parte dos dados (uma visão, ou view)
CREATE VIEW v_clientes_mascarado AS                          -- cria uma visão (uma "tabela virtual")...
SELECT id,
       nome,
       CONCAT('*******', RIGHT(telefone, 4)) AS telefone     -- ...que esconde o telefone, mostrando só os 4 últimos dígitos
FROM clientes;

SELECT * FROM v_clientes_mascarado;                          -- confira o resultado

CREATE USER 'atendente'@'localhost'                          -- cria o usuário "atendente"...
IDENTIFIED BY 'Senha-de-Exemplo-3';

GRANT SELECT ON e_letrica.v_clientes_mascarado               -- ...que só enxerga a visão, e não a tabela
TO 'atendente'@'localhost';
