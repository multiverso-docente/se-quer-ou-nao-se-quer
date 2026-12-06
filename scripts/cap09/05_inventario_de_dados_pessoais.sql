-- ============================================================
-- Capítulo 9, Parte 5: o que guardamos de dados pessoais?
-- JANELA: ADM.
-- ============================================================

SELECT table_name, column_name                    -- lista, para cada tabela, o nome de cada coluna
FROM information_schema.columns
WHERE table_schema = 'e_letrica'
ORDER BY table_name, ordinal_position;

-- Pegue lápis e papel e, para CADA coluna, responda:
-- (a) isto identifica uma pessoa?  (b) por que guardamos?
-- (c) quem precisa ver?  (d) por quanto tempo vamos guardar?
