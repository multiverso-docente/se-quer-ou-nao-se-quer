-- ============================================================
-- Capítulo 9, Parte 6: arrumar a casa
-- JANELA: ADM. Apaga os usuários e a visão criados no capítulo.
-- ============================================================

USE e_letrica;

REVOKE SELECT ON e_letrica.pecas                  -- retira uma permissão...
FROM 'loja_virtual'@'localhost';                  -- ...do usuário da loja

SHOW GRANTS FOR 'loja_virtual'@'localhost';       -- confira: ficou só com a compatibilidade

DROP USER 'estagiario'@'localhost';               -- apaga o usuário estagiário
DROP USER 'loja_virtual'@'localhost';             -- apaga o usuário da loja
DROP USER 'atendente'@'localhost';                -- apaga o usuário atendente
DROP VIEW v_clientes_mascarado;                   -- apaga a visão
