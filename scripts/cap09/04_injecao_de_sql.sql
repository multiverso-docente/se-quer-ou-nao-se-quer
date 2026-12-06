-- ============================================================
-- Capítulo 9, Parte 4: o ataque mais comum (injeção de SQL), simulado só com SQL
-- JANELA: ADM.
-- ============================================================

USE e_letrica;

-- A forma INSEGURA: o programa COLA o texto digitado dentro do comando.
SET @entrada = "x' OR '1'='1";                                -- o que um "usuário" malicioso digitou no campo de nome

SET @sql = CONCAT("SELECT nome, telefone FROM clientes WHERE nome = '", @entrada, "'");   -- o programa COLA o texto no comando

SELECT @sql;                                                  -- veja o comando que foi montado
PREPARE s FROM @sql;                                          -- prepara esse comando...
EXECUTE s;                                                    -- ...e executa
DEALLOCATE PREPARE s;                                         -- libera o comando preparado
-- O que apareceu? Alguém digitou "x" como nome. Por que o banco devolveu todos os clientes?

-- A forma SEGURA: o comando tem um espaço reservado (?) e o valor entra à parte,
-- sempre tratado como texto, nunca como comando.
PREPARE s2 FROM 'SELECT nome, telefone FROM clientes WHERE nome = ?';   -- o comando tem um "buraco" (?) para o valor
EXECUTE s2 USING @entrada;                                              -- o valor entra no buraco, como texto puro
DEALLOCATE PREPARE s2;
-- Dessa vez, o que o banco devolveu?
