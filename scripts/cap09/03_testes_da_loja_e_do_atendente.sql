-- ============================================================
-- Capítulo 9, Partes 2 e 3: testar a loja virtual e o atendente
-- JANELA: USUÁRIO.
-- (a) Saia (EXIT;) e entre como a loja virtual:  mysql -u loja_virtual -p
--     senha: Senha-de-Exemplo-2.  Rode o bloco A.
-- (b) Saia e entre como o atendente:  mysql -u atendente -p
--     senha: Senha-de-Exemplo-3.  Rode o bloco B.
-- Rode as linhas UMA DE CADA VEZ e leia cada mensagem.
-- ============================================================

-- ---- Bloco A: loja_virtual ----
USE e_letrica;
SELECT nome, estoque_atual FROM pecas;                      -- o catálogo: deve funcionar
SELECT telefone FROM clientes;                              -- o telefone dos clientes: deve ser negado
-- Pense: se alguém invadisse o site COM ESSE usuário, o que conseguiria tirar do banco?
-- E se o site usasse o root?

-- ---- Bloco B: atendente ----
-- USE e_letrica;
-- SELECT * FROM v_clientes_mascarado;                      -- a visão: deve funcionar
-- SELECT * FROM clientes;                                  -- a tabela: deve ser negado
-- O que ele vê? O que não vê?
